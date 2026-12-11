package es.meseta.erp.rrhh.service;

import es.meseta.erp.rrhh.dto.EstadisticasResponse;
import es.meseta.erp.rrhh.dto.EstadisticasResponse.Kpi;
import es.meseta.erp.rrhh.dto.EstadisticasResponse.Punto;
import es.meseta.erp.rrhh.dto.EstadisticasResponse.Serie;
import es.meseta.erp.rrhh.repository.EmpleadoRepository;
import es.meseta.erp.rrhh.repository.NominaRepository;
import org.springframework.stereotype.Service;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.util.List;

@Service
public class EstadisticasService {

    private final NominaRepository nominaRepo;
    private final EmpleadoRepository empleadoRepo;
    private final OrigenDatosRrhh origen;

    public EstadisticasService(NominaRepository nominaRepo, EmpleadoRepository empleadoRepo,
                               OrigenDatosRrhh origen) {
        this.nominaRepo = nominaRepo;
        this.empleadoRepo = empleadoRepo;
        this.origen = origen;
    }

    public EstadisticasResponse generar() {
        YearMonth ahora = YearMonth.now();

        List<Kpi> kpis = List.of(
                new Kpi("costeSalarialMes", "Coste salarial del mes",
                        nominaRepo.costeSalarial(ahora.getMonthValue(), ahora.getYear()), "€"),
                new Kpi("horasTrabajadas", "Horas trabajadas (mes)", dos(origen.horasTrabajadas(ahora)), "h"),
                new Kpi("absentismo", "Absentismo", dos(origen.absentismo(ahora)), "%"));

        List<Punto> plantilla = empleadoRepo.plantillaPorRol().stream()
                .map(f -> new Punto(String.valueOf(f[0]), BigDecimal.valueOf((Long) f[1])))
                .toList();

        List<Punto> coste = nominaRepo.costePorMes().stream()
                .map(f -> new Punto(String.format("%d-%02d", (Integer) f[0], (Integer) f[1]),
                        (BigDecimal) f[2]))
                .toList();

        return new EstadisticasResponse("rrhh", LocalDateTime.now(), kpis, List.of(
                new Serie("plantillaPorRol", "Plantilla por rol", plantilla),
                new Serie("costeSalarialPorMes", "Coste salarial por mes", coste)));
    }

    private static BigDecimal dos(double v) {
        return BigDecimal.valueOf(v).setScale(2, RoundingMode.HALF_UP);
    }
}