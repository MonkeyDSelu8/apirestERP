package es.meseta.erp.rrhh.controller;

import es.meseta.erp.rrhh.dto.GenerarNominaRequest;
import es.meseta.erp.rrhh.dto.NominaResponse;
import es.meseta.erp.rrhh.service.NominaService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/nominas")
public class NominaController {

    private final NominaService service;

    public NominaController(NominaService service) {
        this.service = service;
    }

    @PostMapping("/generar")
    public ResponseEntity<List<NominaResponse>> generar(@Valid @RequestBody GenerarNominaRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.generar(req.mes(), req.anio()));
    }

    @GetMapping
    public List<NominaResponse> listar(@RequestParam(required = false) Integer mes,
                                       @RequestParam(required = false) Integer anio,
                                       @RequestParam(required = false) Long empleadoId) {
        return service.buscar(mes, anio, empleadoId);
    }

    @GetMapping("/{id}")
    public NominaResponse detalle(@PathVariable Long id) {
        return service.obtener(id);
    }
}