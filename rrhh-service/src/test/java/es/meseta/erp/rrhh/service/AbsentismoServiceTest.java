package es.meseta.erp.rrhh.service;

import es.meseta.erp.rrhh.model.Ausencia;
import es.meseta.erp.rrhh.model.Empleado;
import es.meseta.erp.rrhh.model.EstadoAusencia;
import es.meseta.erp.rrhh.model.TipoAusencia;
import es.meseta.erp.rrhh.repository.AusenciaRepository;
import es.meseta.erp.rrhh.repository.EmpleadoRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class AbsentismoServiceTest {

    @Mock AusenciaRepository ausenciaRepo;
    @Mock EmpleadoRepository empleadoRepo;
    @InjectMocks AbsentismoService service;

    // Noviembre 2026: empieza en domingo -> 21 dias laborables
    static final YearMonth NOVIEMBRE = YearMonth.of(2026, 11);

    private Ausencia aprobada(TipoAusencia tipo, String inicio, String fin) {
        Ausencia a = new Ausencia();
        a.setTipo(tipo);
        a.setEstado(EstadoAusencia.APROBADA);
        a.setFechaInicio(LocalDate.parse(inicio));
        a.setFechaFin(LocalDate.parse(fin));
        return a;
    }

    private void plantillaDe(int personas) {
        when(empleadoRepo.findByActivoTrue()).thenReturn(Collections.nCopies(personas, new Empleado()));
    }

    private void ausenciasDelMes(Ausencia... ausencias) {
        when(ausenciaRepo.findByEstadoAndFechaInicioLessThanEqualAndFechaFinGreaterThanEqual(
                eq(EstadoAusencia.APROBADA), any(), any())).thenReturn(List.of(ausencias));
    }

    @Test
    void cuentaLosLaborablesDeLunesAViernes() {
        assertEquals(21, AbsentismoService.laborables(LocalDate.of(2026, 11, 1), LocalDate.of(2026, 11, 30)));
        assertEquals(5, AbsentismoService.laborables(LocalDate.of(2026, 11, 2), LocalDate.of(2026, 11, 8)));
    }

    @Test
    void bajaDeUnaSemana_conSeisEmpleados() {
        plantillaDe(6);
        // Baja del lunes 2 al viernes 6 de noviembre = 5 laborables
        ausenciasDelMes(aprobada(TipoAusencia.BAJA_MEDICA, "2026-11-02", "2026-11-06"));

        // 5 / (21 x 6) x 100 = 3,968...
        assertEquals(3.968, service.porcentaje(NOVIEMBRE), 0.001);
    }

    @Test
    void lasVacacionesNoSonAbsentismo() {
        plantillaDe(6);
        ausenciasDelMes(aprobada(TipoAusencia.VACACIONES, "2026-11-02", "2026-11-06"));

        assertEquals(0.0, service.porcentaje(NOVIEMBRE));
    }

    @Test
    void soloCuentaLaParteQueCaeDentroDelMes() {
        plantillaDe(1);
        // Del 26 oct al 4 nov: en noviembre solo caen 2, 3 y 4 (3 laborables)
        ausenciasDelMes(aprobada(TipoAusencia.BAJA_MEDICA, "2026-10-26", "2026-11-04"));

        assertEquals(3 * 100.0 / 21, service.porcentaje(NOVIEMBRE), 0.001);
    }

    @Test
    void sinPlantillaEsCero() {
        plantillaDe(0);
        assertEquals(0.0, service.porcentaje(NOVIEMBRE));
    }
}
