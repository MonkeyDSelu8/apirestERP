package es.meseta.erp.rrhh.dto;

import es.meseta.erp.rrhh.model.TipoAusencia;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;

/** Cuerpo de POST /api/empleados/{empleadoId}/ausencias. */
public record AusenciaRequest(
        @NotNull(message = "el tipo de ausencia es obligatorio") TipoAusencia tipo,
        @NotNull(message = "la fecha de inicio es obligatoria") LocalDate fechaInicio,
        @NotNull(message = "la fecha de fin es obligatoria") LocalDate fechaFin,
        @Size(max = 500, message = "el motivo no puede superar 500 caracteres") String motivo) {
}
