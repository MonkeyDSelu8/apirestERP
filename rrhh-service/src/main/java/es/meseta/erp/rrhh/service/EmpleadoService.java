package es.meseta.erp.rrhh.service;

import es.meseta.erp.rrhh.dto.EmpleadoRequest;
import es.meseta.erp.rrhh.dto.EmpleadoResponse;
import es.meseta.erp.rrhh.exception.ConflictoException;
import es.meseta.erp.rrhh.model.Departamento;
import es.meseta.erp.rrhh.model.Empleado;
import es.meseta.erp.rrhh.model.RolEmpleado;
import es.meseta.erp.rrhh.repository.DepartamentoRepository;
import es.meseta.erp.rrhh.repository.EmpleadoRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.NoSuchElementException;

@Service
public class EmpleadoService {

    private final EmpleadoRepository empleados;
    private final DepartamentoRepository departamentos;

    public EmpleadoService(EmpleadoRepository empleados, DepartamentoRepository departamentos) {
        this.empleados = empleados;
        this.departamentos = departamentos;
    }

    @Transactional(readOnly = true)
    public List<EmpleadoResponse> listar(RolEmpleado rol, Long departamentoId, Boolean activo) {
        return empleados.filtrar(rol, departamentoId, activo).stream()
                .map(EmpleadoResponse::desde).toList();
    }

    @Transactional(readOnly = true)
    public EmpleadoResponse obtener(Long id) {
        return EmpleadoResponse.desde(buscar(id));
    }

    @Transactional
    public EmpleadoResponse crear(EmpleadoRequest req) {
        String dni = normalizar(req.dni());
        if (empleados.existsByDni(dni)) {
            throw new ConflictoException("Ya existe un empleado con el DNI " + dni);
        }
        Empleado e = new Empleado();
        aplicar(e, req, dni);
        return EmpleadoResponse.desde(empleados.save(e));
    }

    @Transactional
    public EmpleadoResponse actualizar(Long id, EmpleadoRequest req) {
        Empleado e = buscar(id);
        String dni = normalizar(req.dni());
        if (empleados.existsByDniAndIdNot(dni, id)) {
            throw new ConflictoException("Ya existe otro empleado con el DNI " + dni);
        }
        aplicar(e, req, dni);
        return EmpleadoResponse.desde(empleados.save(e));
    }

   
    @Transactional
    public void darDeBaja(Long id) {
        Empleado e = buscar(id);
        e.setActivo(false);
        empleados.save(e);
    }

    private Empleado buscar(Long id) {
        return empleados.findById(id)
                .orElseThrow(() -> new NoSuchElementException("No existe el empleado " + id));
    }

    private String normalizar(String dni) {
        return dni.trim().toUpperCase();
    }

    private void aplicar(Empleado e, EmpleadoRequest req, String dni) {
        Departamento departamento = null;
        if (req.departamentoId() != null) {
            departamento = departamentos.findById(req.departamentoId())
                    .orElseThrow(() -> new NoSuchElementException(
                            "No existe el departamento " + req.departamentoId()));
        }
        e.setDni(dni);
        e.setNombre(req.nombre().trim());
        e.setApellidos(req.apellidos().trim());
        e.setEmail(req.email());
        e.setTelefono(req.telefono());
        e.setPuesto(req.puesto());
        e.setRol(req.rol());
        e.setFechaAlta(req.fechaAlta());
        e.setSalarioBrutoAnual(req.salarioBrutoAnual());
        e.setPorcentajeIrpf(req.porcentajeIrpf());
        if (req.diasVacacionesAnuales() != null) {
            e.setDiasVacacionesAnuales(req.diasVacacionesAnuales());
        }
        if (req.activo() != null) {
            e.setActivo(req.activo());
        }
        e.setDepartamento(departamento);
    }
}
