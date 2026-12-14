package es.meseta.erp.rrhh.service;

import es.meseta.erp.rrhh.dto.DepartamentoRequest;
import es.meseta.erp.rrhh.dto.DepartamentoResponse;
import es.meseta.erp.rrhh.exception.ConflictoException;
import es.meseta.erp.rrhh.model.Departamento;
import es.meseta.erp.rrhh.repository.DepartamentoRepository;
import es.meseta.erp.rrhh.repository.EmpleadoRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.NoSuchElementException;

@Service
public class DepartamentoService {

    private final DepartamentoRepository departamentos;
    private final EmpleadoRepository empleados;

    public DepartamentoService(DepartamentoRepository departamentos, EmpleadoRepository empleados) {
        this.departamentos = departamentos;
        this.empleados = empleados;
    }

    @Transactional(readOnly = true)
    public List<DepartamentoResponse> listar() {
        return departamentos.findAll().stream().map(DepartamentoResponse::desde).toList();
    }

    @Transactional(readOnly = true)
    public DepartamentoResponse obtener(Long id) {
        return DepartamentoResponse.desde(buscar(id));
    }

    @Transactional
    public DepartamentoResponse crear(DepartamentoRequest req) {
        Departamento d = new Departamento();
        aplicar(d, req);
        return DepartamentoResponse.desde(departamentos.save(d));
    }

    @Transactional
    public DepartamentoResponse actualizar(Long id, DepartamentoRequest req) {
        Departamento d = buscar(id);
        aplicar(d, req);
        return DepartamentoResponse.desde(departamentos.save(d));
    }

    @Transactional
    public void borrar(Long id) {
        Departamento d = buscar(id);
        if (empleados.existsByDepartamentoId(id)) {
            throw new ConflictoException(
                    "No se puede borrar el departamento " + d.getNombre() + " porque tiene empleados");
        }
        departamentos.delete(d);
    }

    private Departamento buscar(Long id) {
        return departamentos.findById(id)
                .orElseThrow(() -> new NoSuchElementException("No existe el departamento " + id));
    }

    private void aplicar(Departamento d, DepartamentoRequest req) {
        if (req.responsableId() != null && !empleados.existsById(req.responsableId())) {
            throw new NoSuchElementException("No existe el empleado responsable " + req.responsableId());
        }
        d.setNombre(req.nombre().trim());
        d.setResponsableId(req.responsableId());
    }
}
