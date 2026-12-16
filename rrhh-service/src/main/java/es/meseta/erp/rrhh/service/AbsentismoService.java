package es.meseta.erp.rrhh.service;

import es.meseta.erp.rrhh.model.Ausencia;
import es.meseta.erp.rrhh.model.EstadoAusencia;
import es.meseta.erp.rrhh.model.TipoAusencia;
import es.meseta.erp.rrhh.repository.AusenciaRepository;
import es.meseta.erp.rrhh.repository.EmpleadoRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.List;

/**
 * Paquete C - KPI de absentismo para /api/estadisticas (lo pide OrigenDatosRrhh).
 *
 * absentismo % = dias laborables de ausencia APROBADA en el mes / (dias laborables del mes x plantilla activa) x 100
 *
 * Decision: las VACACIONES no cuentan como absentismo (son ausencias planificadas y pagadas);
 * si el grupo decide contarlas, basta con quitar el filtro de tipoCuenta().
 */
@Service
public class AbsentismoService {

    private final AusenciaRepository ausenciaRepo;
    private final EmpleadoRepository empleadoRepo;

    public AbsentismoService(AusenciaRepository ausenciaRepo, EmpleadoRepository empleadoRepo) {
        this.ausenciaRepo = ausenciaRepo;
        this.empleadoRepo = empleadoRepo;
    }

    @Transactional(readOnly = true)
    public double porcentaje(YearMonth mes) {
        LocalDate primero = mes.atDay(1);
        LocalDate ultimo = mes.atEndOfMonth();

        long plantilla = empleadoRepo.findByActivoTrue().size();
        long laborablesMes = laborables(primero, ultimo);
        if (plantilla == 0 || laborablesMes == 0) {
            return 0.0; // sin plantilla no hay absentismo (evita dividir entre 0)
        }

        List<Ausencia> aprobadas = ausenciaRepo
                .findByEstadoAndFechaInicioLessThanEqualAndFechaFinGreaterThanEqual(EstadoAusencia.APROBADA, ultimo, primero);

        long diasAusencia = aprobadas.stream()
                .filter(a -> tipoCuenta(a.getTipo()))
                // solo la parte de la ausencia que cae dentro del mes
                .mapToLong(a -> laborables(max(a.getFechaInicio(), primero), min(a.getFechaFin(), ultimo)))
                .sum();

        return diasAusencia * 100.0 / (laborablesMes * plantilla);
    }

    static boolean tipoCuenta(TipoAusencia tipo) {
        return tipo != TipoAusencia.VACACIONES;
    }

    /** Dias de lunes a viernes entre dos fechas, ambas incluidas. */
    static long laborables(LocalDate desde, LocalDate hasta) {
        long total = 0;
        for (LocalDate d = desde; !d.isAfter(hasta); d = d.plusDays(1)) {
            if (d.getDayOfWeek() != DayOfWeek.SATURDAY && d.getDayOfWeek() != DayOfWeek.SUNDAY) {
                total++;
            }
        }
        return total;
    }

    private static LocalDate max(LocalDate a, LocalDate b) { return a.isAfter(b) ? a : b; }

    private static LocalDate min(LocalDate a, LocalDate b) { return a.isBefore(b) ? a : b; }
}
