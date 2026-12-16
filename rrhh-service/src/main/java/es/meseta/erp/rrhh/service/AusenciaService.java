package es.meseta.erp.rrhh.service;

import es.meseta.erp.rrhh.dto.AusenciaRequest;
import es.meseta.erp.rrhh.dto.AusenciaResponse;
import es.meseta.erp.rrhh.exception.ConflictoException;
import es.meseta.erp.rrhh.exception.SolicitudInvalidaException;
import es.meseta.erp.rrhh.model.Ausencia;
import es.meseta.erp.rrhh.model.Empleado;
import es.meseta.erp.rrhh.model.EstadoAusencia;
import es.meseta.erp.rrhh.model.TipoAusencia;
import es.meseta.erp.rrhh.repository.AusenciaRepository;
import es.meseta.erp.rrhh.repository.EmpleadoRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.NoSuchElementException;

/**
 * Paquete C - Ausencias.
 * Solo depende de EmpleadoRepository (no del servicio de empleados), para que
 * esta parte siga funcionando aunque cambie la logica de otro paquete.
 */
@Service
public class AusenciaService {

    private final AusenciaRepository ausenciaRepo;
    private final EmpleadoRepository empleadoRepo;

    public AusenciaService(AusenciaRepository ausenciaRepo, EmpleadoRepository empleadoRepo) {
        this.ausenciaRepo = ausenciaRepo;
        this.empleadoRepo = empleadoRepo;
    }

    @Transactional(readOnly = true)
    public List<AusenciaResponse> listarPorEmpleado(Long empleadoId) {
        buscarEmpleado(empleadoId); // 404 si no existe
        return ausenciaRepo.findByEmpleadoIdOrderByFechaInicioDesc(empleadoId).stream()
                .map(AusenciaResponse::from)
                .toList();
    }

    /** Bandeja: si estado es null devuelve todas. */
    @Transactional(readOnly = true)
    public List<AusenciaResponse> listarPorEstado(EstadoAusencia estado) {
        List<Ausencia> ausencias = (estado == null)
                ? ausenciaRepo.findAllByOrderByFechaSolicitudDesc()
                : ausenciaRepo.findByEstadoOrderByFechaSolicitudAsc(estado);
        return ausencias.stream().map(AusenciaResponse::from).toList();
    }

    @Transactional
    public AusenciaResponse solicitar(Long empleadoId, AusenciaRequest req) {
        Empleado empleado = buscarEmpleado(empleadoId);

        // Regla: un empleado dado de baja no puede pedir ausencias (409)
        if (!empleado.isActivo()) {
            throw new ConflictoException("El empleado " + empleadoId + " no está activo y no puede solicitar ausencias");
        }
        validarFechas(req.fechaInicio(), req.fechaFin());

        // Regla: no puede solaparse con otra PENDIENTE o APROBADA (409)
        if (ausenciaRepo.existeSolape(empleadoId, req.fechaInicio(), req.fechaFin())) {
            throw new ConflictoException("La ausencia se solapa con otra ya solicitada o aprobada del empleado");
        }

        Ausencia ausencia = new Ausencia();
        ausencia.setEmpleado(empleado);
        ausencia.setTipo(req.tipo());
        ausencia.setFechaInicio(req.fechaInicio());
        ausencia.setFechaFin(req.fechaFin());
        ausencia.setMotivo(req.motivo());
        ausencia.setEstado(EstadoAusencia.PENDIENTE);
        ausencia.setFechaSolicitud(LocalDateTime.now().truncatedTo(ChronoUnit.SECONDS));

        // Regla: las vacaciones no pueden superar los dias disponibles del anio (409)
        if (ausencia.getTipo() == TipoAusencia.VACACIONES) {
            comprobarDiasDisponibles(empleado, ausencia);
        }
        return AusenciaResponse.from(ausenciaRepo.save(ausencia));
    }

    @Transactional
    public AusenciaResponse aprobar(Long ausenciaId) {
        Ausencia ausencia = buscarAusencia(ausenciaId);
        comprobarPendiente(ausencia, "aprobar");
        if (ausencia.getTipo() == TipoAusencia.VACACIONES) {
            // Se comprueba otra vez: desde que se pidio pueden haberse aprobado otras
            comprobarDiasDisponibles(ausencia.getEmpleado(), ausencia);
        }
        ausencia.setEstado(EstadoAusencia.APROBADA);
        ausencia.setFechaResolucion(LocalDateTime.now().truncatedTo(ChronoUnit.SECONDS));
        return AusenciaResponse.from(ausenciaRepo.save(ausencia));
    }

    @Transactional
    public AusenciaResponse rechazar(Long ausenciaId) {
        Ausencia ausencia = buscarAusencia(ausenciaId);
        comprobarPendiente(ausencia, "rechazar");
        ausencia.setEstado(EstadoAusencia.RECHAZADA);
        ausencia.setFechaResolucion(LocalDateTime.now().truncatedTo(ChronoUnit.SECONDS));
        return AusenciaResponse.from(ausenciaRepo.save(ausencia));
    }

    // ---------------- reglas privadas ----------------

    /** 400 si las fechas no tienen sentido. */
    private void validarFechas(LocalDate inicio, LocalDate fin) {
        if (fin.isBefore(inicio)) {
            throw new SolicitudInvalidaException("La fecha de fin no puede ser anterior a la de inicio");
        }
        // Simplifica contar los dias de vacaciones de cada anio
        if (inicio.getYear() != fin.getYear()) {
            throw new SolicitudInvalidaException(
                    "La ausencia no puede pasar de un año a otro: solicita dos ausencias separadas");
        }
    }

    /** 409 si la ausencia ya esta APROBADA o RECHAZADA (estados finales). */
    private void comprobarPendiente(Ausencia ausencia, String accion) {
        if (ausencia.getEstado() != EstadoAusencia.PENDIENTE) {
            throw new ConflictoException("No se puede " + accion + " la ausencia " + ausencia.getId()
                    + ": ya está " + ausencia.getEstado());
        }
    }

    /** Vacaciones APROBADAS del anio + las de esta ausencia <= dias anuales del empleado (22 por defecto). */
    private void comprobarDiasDisponibles(Empleado empleado, Ausencia ausencia) {
        int anio = ausencia.getFechaInicio().getYear();
        long yaAprobados = ausenciaRepo
                .findByEmpleadoIdAndTipoAndEstadoAndFechaInicioBetween(
                        empleado.getId(), TipoAusencia.VACACIONES, EstadoAusencia.APROBADA,
                        LocalDate.of(anio, 1, 1), LocalDate.of(anio, 12, 31))
                .stream()
                .mapToLong(Ausencia::getDias)
                .sum();
        long disponibles = empleado.getDiasVacacionesAnuales() - yaAprobados;
        if (ausencia.getDias() > disponibles) {
            throw new ConflictoException("Días de vacaciones insuficientes en " + anio
                    + ": disponibles " + disponibles + ", solicitados " + ausencia.getDias());
        }
    }

    private Empleado buscarEmpleado(Long id) {
        return empleadoRepo.findById(id)
                .orElseThrow(() -> new NoSuchElementException("No existe el empleado con id " + id));
    }

    private Ausencia buscarAusencia(Long id) {
        return ausenciaRepo.findById(id)
                .orElseThrow(() -> new NoSuchElementException("No existe la ausencia con id " + id));
    }
}
