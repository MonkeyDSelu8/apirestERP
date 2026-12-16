package es.meseta.erp.rrhh.repository;

import es.meseta.erp.rrhh.model.Empleado;
import es.meseta.erp.rrhh.model.RolEmpleado;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface EmpleadoRepository extends JpaRepository<Empleado, Long> {

    List<Empleado> findByActivoTrue();

    // Lo usa EstadisticasService (paquete D): plantilla activa agrupada por rol -> [rol, cantidad]
    @Query("select e.rol, count(e) from Empleado e where e.activo = true group by e.rol")
    List<Object[]> plantillaPorRol();

    boolean existsByDni(String dni);

    boolean existsByDniAndIdNot(String dni, Long id);

    boolean existsByDepartamentoId(Long departamentoId);

    @Query("""
        select e from Empleado e
        where (:rol is null or e.rol = :rol)
          and (:departamentoId is null or e.departamento.id = :departamentoId)
          and (:activo is null or e.activo = :activo)
        order by e.apellidos, e.nombre
        """)
    List<Empleado> filtrar(@Param("rol") RolEmpleado rol,
                           @Param("departamentoId") Long departamentoId,
                           @Param("activo") Boolean activo);
}
