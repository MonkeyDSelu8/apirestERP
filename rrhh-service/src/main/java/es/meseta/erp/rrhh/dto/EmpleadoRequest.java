package es.meseta.erp.rrhh.dto;

import es.meseta.erp.rrhh.model.RolEmpleado;
import jakarta.validation.constraints.*;

import java.math.BigDecimal;
import java.time.LocalDate;

public record EmpleadoRequest(
        @NotBlank(message = "El DNI es obligatorio") @Dni String dni,
        @NotBlank(message = "El nombre es obligatorio") String nombre,
        @NotBlank(message = "Los apellidos son obligatorios") String apellidos,
        @Email(message = "El email no es válido") String email,
        String telefono,
        String puesto,
        @NotNull(message = "El rol es obligatorio") RolEmpleado rol,
        LocalDate fechaAlta,
        @PositiveOrZero(message = "El salario bruto anual no puede ser negativo") BigDecimal salarioBrutoAnual,
        @DecimalMin(value = "0.0", message = "El IRPF no puede ser negativo")
        @DecimalMax(value = "100.0", message = "El IRPF no puede superar el 100 %") BigDecimal porcentajeIrpf,
        @PositiveOrZero(message = "Los días de vacaciones no pueden ser negativos") Integer diasVacacionesAnuales,
        Boolean activo,
        Long departamentoId) {
}
