package es.meseta.erp.rrhh.controller;

import es.meseta.erp.rrhh.dto.AusenciaRequest;
import es.meseta.erp.rrhh.dto.AusenciaResponse;
import es.meseta.erp.rrhh.model.EstadoAusencia;
import es.meseta.erp.rrhh.service.AusenciaService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;

/** Controlador "delgado": recibe la peticion, llama al servicio y devuelve DTO. */
@RestController
@RequestMapping("/api")
public class AusenciaController {

    private final AusenciaService service;

    public AusenciaController(AusenciaService service) {
        this.service = service;
    }

    @GetMapping("/empleados/{empleadoId}/ausencias")
    public List<AusenciaResponse> listarDeEmpleado(@PathVariable Long empleadoId) {
        return service.listarPorEmpleado(empleadoId);
    }

    @PostMapping("/empleados/{empleadoId}/ausencias")
    public ResponseEntity<AusenciaResponse> solicitar(@PathVariable Long empleadoId,
                                                      @Valid @RequestBody AusenciaRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.solicitar(empleadoId, req));
    }

    @GetMapping("/ausencias")
    public List<AusenciaResponse> bandeja(@RequestParam(required = false) EstadoAusencia estado) {
        return service.listarPorEstado(estado);
    }

    @PostMapping("/ausencias/{id}/aprobar")
    public AusenciaResponse aprobar(@PathVariable Long id) {
        return service.aprobar(id);
    }

    @PostMapping("/ausencias/{id}/rechazar")
    public AusenciaResponse rechazar(@PathVariable Long id) {
        return service.rechazar(id);
    }
}
