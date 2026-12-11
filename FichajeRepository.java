package es.meseta.erp.rrhh.repository;

import es.meseta.erp.rrhh.model.Fichaje;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface FichajeRepository extends JpaRepository<Fichaje, Long> {

    Optional<Fichaje> findFirstByEmpleadoIdAndFechaAndHoraSalidaIsNull(Long empleadoId, LocalDate fecha);

    @Query("""
        select f from Fichaje f
        where f.empleado.id = :empleadoId
          and (:desde is null or f.fecha >= :desde)
          and (:hasta is null or f.fecha <= :hasta)
        order by f.fecha desc, f.horaEntrada desc
        """)
    List<Fichaje> historial(@Param("empleadoId") Long empleadoId,
                            @Param("desde") LocalDate desde,
                            @Param("hasta") LocalDate hasta);
}
