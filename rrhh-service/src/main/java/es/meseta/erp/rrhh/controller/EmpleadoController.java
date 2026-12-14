package es.meseta.erp.rrhh.controller;

import es.meseta.erp.rrhh.dto.EmpleadoRequest;
import es.meseta.erp.rrhh.dto.EmpleadoResponse;
import es.meseta.erp.rrhh.model.RolEmpleado;
import es.meseta.erp.rrhh.service.EmpleadoService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/empleados")
public class EmpleadoController {

    private final EmpleadoService servicio;

    public EmpleadoController(EmpleadoService servicio) {
        this.servicio = servicio;
    }

    @GetMapping
    public List<EmpleadoResponse> listar(
            @RequestParam(name = "rol", required = false) RolEmpleado rol,
            @RequestParam(name = "departamentoId", required = false) Long departamentoId,
            @RequestParam(name = "activo", required = false) Boolean activo) {
        return servicio.listar(rol, departamentoId, activo);
    }

    @GetMapping("/{id}")
    public EmpleadoResponse obtener(@PathVariable("id") Long id) {
        return servicio.obtener(id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public EmpleadoResponse crear(@Valid @RequestBody EmpleadoRequest req) {
        return servicio.crear(req);
    }

    @PutMapping("/{id}")
    public EmpleadoResponse actualizar(@PathVariable("id") Long id,
                                       @Valid @RequestBody EmpleadoRequest req) {
        return servicio.actualizar(id, req);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void darDeBaja(@PathVariable("id") Long id) {
        servicio.darDeBaja(id);
    }
}
