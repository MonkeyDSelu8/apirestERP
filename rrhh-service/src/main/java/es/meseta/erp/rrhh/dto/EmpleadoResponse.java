package es.meseta.erp.rrhh.dto;

import es.meseta.erp.rrhh.model.Empleado;
import es.meseta.erp.rrhh.model.RolEmpleado;

import java.math.BigDecimal;
import java.time.LocalDate;

public record EmpleadoResponse(
        Long id,
        String dni,
        String nombre,
        String apellidos,
        String email,
        String telefono,
        String puesto,
        RolEmpleado rol,
        LocalDate fechaAlta,
        BigDecimal salarioBrutoAnual,
        BigDecimal porcentajeIrpf,
        int diasVacacionesAnuales,
        boolean activo,
        Long departamentoId,
        String departamentoNombre) {

    public static EmpleadoResponse desde(Empleado e) {
        return new EmpleadoResponse(
                e.getId(), e.getDni(), e.getNombre(), e.getApellidos(), e.getEmail(),
                e.getTelefono(), e.getPuesto(), e.getRol(), e.getFechaAlta(),
                e.getSalarioBrutoAnual(), e.getPorcentajeIrpf(), e.getDiasVacacionesAnuales(),
                e.isActivo(),
                e.getDepartamento() != null ? e.getDepartamento().getId() : null,
                e.getDepartamento() != null ? e.getDepartamento().getNombre() : null);
    }
}
