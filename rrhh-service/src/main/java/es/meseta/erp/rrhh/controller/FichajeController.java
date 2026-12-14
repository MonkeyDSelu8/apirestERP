package es.meseta.erp.rrhh.controller;

import es.meseta.erp.rrhh.dto.FichajeResponse;
import es.meseta.erp.rrhh.service.FichajeService;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/empleados/{empleadoId}/fichajes")
public class FichajeController {

    private final FichajeService servicio;

    public FichajeController(FichajeService servicio) {
        this.servicio = servicio;
    }

    @PostMapping("/entrada")
    @ResponseStatus(HttpStatus.CREATED)
    public FichajeResponse entrada(@PathVariable("empleadoId") Long empleadoId) {
        return servicio.ficharEntrada(empleadoId);
    }

    @PostMapping("/salida")
    public FichajeResponse salida(@PathVariable("empleadoId") Long empleadoId) {
        return servicio.ficharSalida(empleadoId);
    }

    @GetMapping
    public List<FichajeResponse> historial(
            @PathVariable("empleadoId") Long empleadoId,
            @RequestParam(name = "desde", required = false)
            @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate desde,
            @RequestParam(name = "hasta", required = false)
            @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate hasta) {
        return servicio.historial(empleadoId, desde, hasta);
    }
}
