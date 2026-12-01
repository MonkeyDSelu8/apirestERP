// PROVISIONAL (alumno A): sustituir/ampliar por la versión definitiva
package es.meseta.erp.rrhh.repository;

import es.meseta.erp.rrhh.model.Empleado;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface EmpleadoRepository extends JpaRepository<Empleado, Long> {
    List<Empleado> findByActivoTrue();
}