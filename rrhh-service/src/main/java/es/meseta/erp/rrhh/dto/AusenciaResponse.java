package es.meseta.erp.rrhh.dto;

import es.meseta.erp.rrhh.model.Ausencia;
import es.meseta.erp.rrhh.model.EstadoAusencia;
import es.meseta.erp.rrhh.model.TipoAusencia;
import java.time.LocalDate;
import java.time.LocalDateTime;

/** Lo que devuelve la API. El controller nunca devuelve la entidad JPA. */
public record AusenciaResponse(
        Long id,
        Long empleadoId,
        String empleadoNombre,
        TipoAusencia tipo,
        LocalDate fechaInicio,
        LocalDate fechaFin,
        long dias,
        EstadoAusencia estado,
        String motivo,
        LocalDateTime fechaSolicitud,
        LocalDateTime fechaResolucion) {

    public static AusenciaResponse from(Ausencia a) {
        return new AusenciaResponse(
                a.getId(),
                a.getEmpleado().getId(),
                a.getEmpleado().getNombre() + " " + a.getEmpleado().getApellidos(),
                a.getTipo(),
                a.getFechaInicio(),
                a.getFechaFin(),
                a.getDias(),
                a.getEstado(),
                a.getMotivo(),
                a.getFechaSolicitud(),
                a.getFechaResolucion());
    }
}
