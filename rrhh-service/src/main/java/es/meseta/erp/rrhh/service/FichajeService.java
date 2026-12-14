package es.meseta.erp.rrhh.service;

import es.meseta.erp.rrhh.dto.FichajeResponse;
import es.meseta.erp.rrhh.exception.ConflictoException;
import es.meseta.erp.rrhh.model.Empleado;
import es.meseta.erp.rrhh.model.Fichaje;
import es.meseta.erp.rrhh.repository.EmpleadoRepository;
import es.meseta.erp.rrhh.repository.FichajeRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalTime;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.NoSuchElementException;

@Service
public class FichajeService {

    private final FichajeRepository fichajes;
    private final EmpleadoRepository empleados;

    public FichajeService(FichajeRepository fichajes, EmpleadoRepository empleados) {
        this.fichajes = fichajes;
        this.empleados = empleados;
    }

    @Transactional
    public FichajeResponse ficharEntrada(Long empleadoId) {
        Empleado empleado = empleadoActivo(empleadoId);
        LocalDate hoy = LocalDate.now();
        if (fichajes.findFirstByEmpleadoIdAndFechaAndHoraSalidaIsNull(empleadoId, hoy).isPresent()) {
            throw new ConflictoException(
                    "No se puede fichar la entrada: ya hay una entrada sin salida hoy");
        }
        Fichaje f = new Fichaje();
        f.setEmpleado(empleado);
        f.setFecha(hoy);
        f.setHoraEntrada(ahora());
        return FichajeResponse.desde(fichajes.save(f));
    }

    @Transactional
    public FichajeResponse ficharSalida(Long empleadoId) {
        empleadoActivo(empleadoId);
        Fichaje f = fichajes.findFirstByEmpleadoIdAndFechaAndHoraSalidaIsNull(empleadoId, LocalDate.now())
                .orElseThrow(() -> new ConflictoException(
                        "No se puede fichar la salida: no hay ninguna entrada abierta hoy"));
        f.setHoraSalida(ahora());
        return FichajeResponse.desde(fichajes.save(f));
    }

    @Transactional(readOnly = true)
    public List<FichajeResponse> historial(Long empleadoId, LocalDate desde, LocalDate hasta) {
        buscarEmpleado(empleadoId);
        return fichajes.historial(empleadoId, desde, hasta).stream()
                .map(FichajeResponse::desde).toList();
    }

    private Empleado buscarEmpleado(Long id) {
        return empleados.findById(id)
                .orElseThrow(() -> new NoSuchElementException("No existe el empleado " + id));
    }

    private Empleado empleadoActivo(Long id) {
        Empleado e = buscarEmpleado(id);
        if (!e.isActivo()) {
            throw new ConflictoException("El empleado " + id + " está dado de baja y no puede fichar");
        }
        return e;
    }

    private LocalTime ahora() {
        return LocalTime.now().truncatedTo(ChronoUnit.SECONDS);
    }
}
