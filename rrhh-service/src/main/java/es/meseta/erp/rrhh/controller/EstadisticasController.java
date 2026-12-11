package es.meseta.erp.rrhh.controller;

import es.meseta.erp.rrhh.dto.EstadisticasResponse;
import es.meseta.erp.rrhh.service.EstadisticasService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/estadisticas")
public class EstadisticasController {

    private final EstadisticasService service;

    public EstadisticasController(EstadisticasService service) {
        this.service = service;
    }

    @GetMapping
    public EstadisticasResponse estadisticas() {
        return service.generar();
    }
}