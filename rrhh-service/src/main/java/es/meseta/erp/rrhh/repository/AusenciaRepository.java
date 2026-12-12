package es.meseta.erp.rrhh.repository;

import es.meseta.erp.rrhh.model.Ausencia;
import es.meseta.erp.rrhh.model.EstadoAusencia;
import es.meseta.erp.rrhh.model.TipoAusencia;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.time.LocalDate;
import java.util.List;

public interface AusenciaRepository extends JpaRepository<Ausencia, Long> {

    // GET /api/empleados/{id}/ausencias -> de la mas nueva a la mas vieja
    List<Ausencia> findByEmpleadoIdOrderByFechaInicioDesc(Long empleadoId);

    // GET /api/ausencias?estado=PENDIENTE -> las mas antiguas primero (se atienden antes)
    List<Ausencia> findByEstadoOrderByFechaSolicitudAsc(EstadoAusencia estado);

    // GET /api/ausencias (sin filtro) -> las mas recientes primero
    List<Ausencia> findAllByOrderByFechaSolicitudDesc();

    /**
     * Regla: las ausencias de un empleado no pueden solaparse.
     * Dos rangos de fechas se pisan si: inicioExistente <= finNuevo Y finExistente >= inicioNuevo.
     * Las RECHAZADAS no ocupan dias, asi que no cuentan.
     */
    @Query("""
        select count(a) > 0 from Ausencia a
        where a.empleado.id = :empleadoId
          and a.estado <> es.meseta.erp.rrhh.model.EstadoAusencia.RECHAZADA
          and a.fechaInicio <= :fin
          and a.fechaFin >= :inicio
        """)
    boolean existeSolape(@Param("empleadoId") Long empleadoId,
                         @Param("inicio") LocalDate inicio,
                         @Param("fin") LocalDate fin);

    // Absentismo: ausencias en un estado que tocan algun dia del rango (p. ej. un mes)
    List<Ausencia> findByEstadoAndFechaInicioLessThanEqualAndFechaFinGreaterThanEqual(
            EstadoAusencia estado, LocalDate hasta, LocalDate desde);

    // Regla de vacaciones: ausencias de un tipo y estado cuyo inicio cae en el rango (p. ej. todo un anio)
    List<Ausencia> findByEmpleadoIdAndTipoAndEstadoAndFechaInicioBetween(
            Long empleadoId, TipoAusencia tipo, EstadoAusencia estado, LocalDate desde, LocalDate hasta);
}
