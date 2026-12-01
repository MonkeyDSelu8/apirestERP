package es.meseta.erp.rrhh.repository;

import es.meseta.erp.rrhh.model.Nomina;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;

public interface NominaRepository extends JpaRepository<Nomina, Long> {

    boolean existsByEmpleadoIdAndMesAndAnio(Long empleadoId, int mes, int anio);

    @Query("""
        select n from Nomina n
        where (:mes is null or n.mes = :mes)
          and (:anio is null or n.anio = :anio)
          and (:empleadoId is null or n.empleado.id = :empleadoId)
        order by n.anio desc, n.mes desc, n.empleado.apellidos
        """)
    List<Nomina> buscar(@Param("mes") Integer mes,
                        @Param("anio") Integer anio,
                        @Param("empleadoId") Long empleadoId);
}