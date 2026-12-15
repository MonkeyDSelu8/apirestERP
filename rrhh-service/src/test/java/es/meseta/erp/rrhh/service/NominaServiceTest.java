package es.meseta.erp.rrhh.service;

import es.meseta.erp.rrhh.client.VentasPort;
import es.meseta.erp.rrhh.exception.ConflictoException;
import es.meseta.erp.rrhh.exception.ServicioNoDisponibleException;
import es.meseta.erp.rrhh.model.Empleado;
import es.meseta.erp.rrhh.model.RolEmpleado;
import es.meseta.erp.rrhh.repository.EmpleadoRepository;
import es.meseta.erp.rrhh.repository.NominaRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class NominaServiceTest {

    @Mock NominaRepository nominaRepo;
    @Mock EmpleadoRepository empleadoRepo;
    @Mock VentasPort ventas;

    NominaService service;

    @BeforeEach
    void init() {
        service = new NominaService(nominaRepo, empleadoRepo, ventas,
                new CalculadoraNomina(new BigDecimal("2"), new BigDecimal("6.35")));
    }

    private Empleado comercial() {
        Empleado e = new Empleado();
        e.setId(2L);
        e.setNombre("Lucía");
        e.setApellidos("Pardo");
        e.setRol(RolEmpleado.COMERCIAL);
        e.setSalarioBrutoAnual(new BigDecimal("30000"));
        e.setPorcentajeIrpf(new BigDecimal("15"));
        return e;
    }

    @Test
    void nominaDuplicadaLanzaConflicto() {
        when(empleadoRepo.findByActivoTrue()).thenReturn(List.of(comercial()));
        when(nominaRepo.existsByEmpleadoIdAndMesAndAnio(2L, 11, 2026)).thenReturn(true);

        assertThrows(ConflictoException.class, () -> service.generar(11, 2026));
    }

    @Test
    void ventasCaidoLanzaServicioNoDisponible() {
        when(empleadoRepo.findByActivoTrue()).thenReturn(List.of(comercial()));
        when(nominaRepo.existsByEmpleadoIdAndMesAndAnio(2L, 11, 2026)).thenReturn(false);
        when(ventas.ventasPorComercial(11, 2026))
                .thenThrow(new ServicioNoDisponibleException("Ventas no responde"));

        assertThrows(ServicioNoDisponibleException.class, () -> service.generar(11, 2026));
    }
}