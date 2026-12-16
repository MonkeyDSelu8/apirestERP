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
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import java.time.LocalDate;
import java.util.List;
import java.util.NoSuchElementException;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * Tests unitarios del paquete C: prueban las reglas SIN base de datos y SIN el codigo
 * de los demas paquetes (los repositorios son "de mentira" gracias a Mockito).
 */
@ExtendWith(MockitoExtension.class)
class AusenciaServiceTest {

    @Mock AusenciaRepository ausenciaRepo;
    @Mock EmpleadoRepository empleadoRepo;
    @InjectMocks AusenciaService service;

    Empleado lucia;

    @BeforeEach
    void preparar() {
        // Empleado 2 de los datos semilla
        lucia = new Empleado();
        lucia.setId(2L);
        lucia.setNombre("Lucía");
        lucia.setApellidos("Pardo Martín");
        lucia.setActivo(true);
        lucia.setDiasVacacionesAnuales(22);
    }

    // ---------- ayudantes ----------

    private AusenciaRequest vacaciones(String inicio, String fin) {
        return new AusenciaRequest(TipoAusencia.VACACIONES, LocalDate.parse(inicio), LocalDate.parse(fin), null);
    }

    private Ausencia ausencia(TipoAusencia tipo, String inicio, String fin, EstadoAusencia estado) {
        Ausencia a = new Ausencia();
        a.setId(100L);
        a.setEmpleado(lucia);
        a.setTipo(tipo);
        a.setFechaInicio(LocalDate.parse(inicio));
        a.setFechaFin(LocalDate.parse(fin));
        a.setEstado(estado);
        return a;
    }

    private void luciaExiste() {
        when(empleadoRepo.findById(2L)).thenReturn(Optional.of(lucia));
    }

    private void guardarDevuelveLoMismo() {
        when(ausenciaRepo.save(any(Ausencia.class))).thenAnswer(i -> i.getArgument(0));
    }

    // ---------- solicitar ----------

    @Test
    void solicitar_correcta_quedaPendienteYCuentaLosDias() {
        luciaExiste();
        when(ausenciaRepo.existeSolape(anyLong(), any(), any())).thenReturn(false);
        guardarDevuelveLoMismo();

        AusenciaResponse r = service.solicitar(2L, vacaciones("2026-08-03", "2026-08-07"));

        assertEquals(EstadoAusencia.PENDIENTE, r.estado());
        assertEquals(5, r.dias());                 // del 3 al 7 = 5 dias
        assertEquals("Lucía Pardo Martín", r.empleadoNombre());
        assertNotNull(r.fechaSolicitud());
        assertNull(r.fechaResolucion());
    }

    @Test
    void solicitar_empleadoQueNoExiste_404() {
        when(empleadoRepo.findById(99L)).thenReturn(Optional.empty());
        assertThrows(NoSuchElementException.class,
                () -> service.solicitar(99L, vacaciones("2026-08-03", "2026-08-07")));
    }

    @Test
    void solicitar_empleadoInactivo_409() {
        lucia.setActivo(false);
        luciaExiste();
        assertThrows(ConflictoException.class,
                () -> service.solicitar(2L, vacaciones("2026-08-03", "2026-08-07")));
    }

    @Test
    void solicitar_finAntesQueInicio_400() {
        luciaExiste();
        assertThrows(SolicitudInvalidaException.class,
                () -> service.solicitar(2L, vacaciones("2026-08-10", "2026-08-03")));
    }

    @Test
    void solicitar_pasaDeUnAnioAOtro_400() {
        luciaExiste();
        assertThrows(SolicitudInvalidaException.class,
                () -> service.solicitar(2L, vacaciones("2026-12-28", "2027-01-03")));
    }

    @Test
    void solicitar_seSolapaConOtra_409YNoSeGuarda() {
        luciaExiste();
        when(ausenciaRepo.existeSolape(eq(2L), any(), any())).thenReturn(true);

        assertThrows(ConflictoException.class,
                () -> service.solicitar(2L, vacaciones("2026-08-05", "2026-08-10")));
        verify(ausenciaRepo, never()).save(any());
    }

    @Test
    void solicitar_vacacionesSinDiasSuficientes_409() {
        luciaExiste();
        when(ausenciaRepo.existeSolape(anyLong(), any(), any())).thenReturn(false);
        // Ya tiene 20 dias aprobados (1-20 de junio): le quedan 2 y pide 5
        when(ausenciaRepo.findByEmpleadoIdAndTipoAndEstadoAndFechaInicioBetween(
                eq(2L), eq(TipoAusencia.VACACIONES), eq(EstadoAusencia.APROBADA), any(), any()))
                .thenReturn(List.of(ausencia(TipoAusencia.VACACIONES, "2026-06-01", "2026-06-20", EstadoAusencia.APROBADA)));

        ConflictoException ex = assertThrows(ConflictoException.class,
                () -> service.solicitar(2L, vacaciones("2026-08-03", "2026-08-07")));
        assertEquals("Días de vacaciones insuficientes en 2026: disponibles 2, solicitados 5", ex.getMessage());
    }

    @Test
    void solicitar_vacacionesJustoConLosDiasQueQuedan_ok() {
        luciaExiste();
        when(ausenciaRepo.existeSolape(anyLong(), any(), any())).thenReturn(false);
        // 17 aprobados -> quedan 5 y pide exactamente 5
        when(ausenciaRepo.findByEmpleadoIdAndTipoAndEstadoAndFechaInicioBetween(
                eq(2L), eq(TipoAusencia.VACACIONES), eq(EstadoAusencia.APROBADA), any(), any()))
                .thenReturn(List.of(ausencia(TipoAusencia.VACACIONES, "2026-06-01", "2026-06-17", EstadoAusencia.APROBADA)));
        guardarDevuelveLoMismo();

        assertEquals(EstadoAusencia.PENDIENTE,
                service.solicitar(2L, vacaciones("2026-08-03", "2026-08-07")).estado());
    }

    @Test
    void solicitar_bajaMedica_noGastaVacaciones() {
        luciaExiste();
        when(ausenciaRepo.existeSolape(anyLong(), any(), any())).thenReturn(false);
        guardarDevuelveLoMismo();

        service.solicitar(2L, new AusenciaRequest(TipoAusencia.BAJA_MEDICA,
                LocalDate.parse("2026-03-01"), LocalDate.parse("2026-04-30"), "Gripe"));

        verify(ausenciaRepo, never())
                .findByEmpleadoIdAndTipoAndEstadoAndFechaInicioBetween(anyLong(), any(), any(), any(), any());
    }

    // ---------- aprobar / rechazar ----------

    @Test
    void aprobar_pendiente_pasaAAprobada() {
        Ausencia a = ausencia(TipoAusencia.PERMISO, "2026-05-04", "2026-05-04", EstadoAusencia.PENDIENTE);
        when(ausenciaRepo.findById(100L)).thenReturn(Optional.of(a));
        guardarDevuelveLoMismo();

        AusenciaResponse r = service.aprobar(100L);

        assertEquals(EstadoAusencia.APROBADA, r.estado());
        assertNotNull(r.fechaResolucion());
    }

    @Test
    void aprobar_yaRechazada_409() {
        Ausencia a = ausencia(TipoAusencia.PERMISO, "2026-05-04", "2026-05-04", EstadoAusencia.RECHAZADA);
        when(ausenciaRepo.findById(100L)).thenReturn(Optional.of(a));
        assertThrows(ConflictoException.class, () -> service.aprobar(100L));
    }

    @Test
    void aprobar_vacacionesSiYaNoQuedanDias_409() {
        Ausencia a = ausencia(TipoAusencia.VACACIONES, "2026-08-03", "2026-08-07", EstadoAusencia.PENDIENTE);
        when(ausenciaRepo.findById(100L)).thenReturn(Optional.of(a));
        // Mientras esperaba, le aprobaron otras 22 (1-22 de junio)
        when(ausenciaRepo.findByEmpleadoIdAndTipoAndEstadoAndFechaInicioBetween(
                eq(2L), eq(TipoAusencia.VACACIONES), eq(EstadoAusencia.APROBADA), any(), any()))
                .thenReturn(List.of(ausencia(TipoAusencia.VACACIONES, "2026-06-01", "2026-06-22", EstadoAusencia.APROBADA)));

        assertThrows(ConflictoException.class, () -> service.aprobar(100L));
        verify(ausenciaRepo, never()).save(any());
    }

    @Test
    void aprobar_ausenciaQueNoExiste_404() {
        when(ausenciaRepo.findById(77L)).thenReturn(Optional.empty());
        assertThrows(NoSuchElementException.class, () -> service.aprobar(77L));
    }

    @Test
    void rechazar_pendiente_pasaARechazada() {
        Ausencia a = ausencia(TipoAusencia.VACACIONES, "2026-08-03", "2026-08-07", EstadoAusencia.PENDIENTE);
        when(ausenciaRepo.findById(100L)).thenReturn(Optional.of(a));
        guardarDevuelveLoMismo();

        assertEquals(EstadoAusencia.RECHAZADA, service.rechazar(100L).estado());
    }

    @Test
    void rechazar_yaAprobada_409() {
        Ausencia a = ausencia(TipoAusencia.VACACIONES, "2026-08-03", "2026-08-07", EstadoAusencia.APROBADA);
        when(ausenciaRepo.findById(100L)).thenReturn(Optional.of(a));
        assertThrows(ConflictoException.class, () -> service.rechazar(100L));
    }

    // ---------- listados ----------

    @Test
    void listarPorEmpleado_empleadoQueNoExiste_404() {
        when(empleadoRepo.findById(99L)).thenReturn(Optional.empty());
        assertThrows(NoSuchElementException.class, () -> service.listarPorEmpleado(99L));
    }

    @Test
    void listarPorEstado_sinFiltro_devuelveTodas() {
        when(ausenciaRepo.findAllByOrderByFechaSolicitudDesc()).thenReturn(List.of(
                ausencia(TipoAusencia.PERMISO, "2026-05-04", "2026-05-04", EstadoAusencia.PENDIENTE)));

        assertEquals(1, service.listarPorEstado(null).size());
        verify(ausenciaRepo, never()).findByEstadoOrderByFechaSolicitudAsc(any());
    }
}
