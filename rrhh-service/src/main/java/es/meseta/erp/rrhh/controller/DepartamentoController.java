package es.meseta.erp.rrhh.controller;

import es.meseta.erp.rrhh.dto.DepartamentoRequest;
import es.meseta.erp.rrhh.dto.DepartamentoResponse;
import es.meseta.erp.rrhh.service.DepartamentoService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/departamentos")
public class DepartamentoController {

    private final DepartamentoService servicio;

    public DepartamentoController(DepartamentoService servicio) {
        this.servicio = servicio;
    }

    @GetMapping
    public List<DepartamentoResponse> listar() {
        return servicio.listar();
    }

    @GetMapping("/{id}")
    public DepartamentoResponse obtener(@PathVariable("id") Long id) {
        return servicio.obtener(id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public DepartamentoResponse crear(@Valid @RequestBody DepartamentoRequest req) {
        return servicio.crear(req);
    }

    @PutMapping("/{id}")
    public DepartamentoResponse actualizar(@PathVariable("id") Long id,
                                           @Valid @RequestBody DepartamentoRequest req) {
        return servicio.actualizar(id, req);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void borrar(@PathVariable("id") Long id) {
        servicio.borrar(id);
    }
}
