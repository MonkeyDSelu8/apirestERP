package es.meseta.erp.rrhh.service;

import es.meseta.erp.rrhh.dto.FichajeResponse;
import es.meseta.erp.rrhh.exception.ConflictoException;
import es.meseta.erp.rrhh.model.Empleado;
import es.meseta.erp.rrhh.model.Fichaje;
import es.meseta.erp.rrhh.repository.EmpleadoRepository;
import es.meseta.erp.rrhh.repository.FichajeRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
public class FichajeServiceTest {
	  @Mock FichajeRepository fichajes;
	    @Mock EmpleadoRepository empleados;
	    @InjectMocks FichajeService servicio;

	    private Empleado empleado() {
	        Empleado e = new Empleado();
	        e.setId(2L);
	        return e;
	    }

	    @Test
	    void entradaConEntradaAbiertaLanza409() {
	        when(empleados.findById(2L)).thenReturn(Optional.of(empleado()));
	        when(fichajes.findFirstByEmpleadoIdAndFechaAndHoraSalidaIsNull(eq(2L), any(LocalDate.class)))
	                .thenReturn(Optional.of(new Fichaje()));

	        assertThrows(ConflictoException.class, () -> servicio.ficharEntrada(2L));
	        verify(fichajes, never()).save(any());
	    }

	    @Test
	    void entradaSinEntradaAbiertaCreaFichajeSinSalida() {
	        when(empleados.findById(2L)).thenReturn(Optional.of(empleado()));
	        when(fichajes.findFirstByEmpleadoIdAndFechaAndHoraSalidaIsNull(eq(2L), any(LocalDate.class)))
	                .thenReturn(Optional.empty());
	        when(fichajes.save(any(Fichaje.class))).thenAnswer(inv -> inv.getArgument(0));

	        FichajeResponse r = servicio.ficharEntrada(2L);

	        assertNotNull(r.horaEntrada());
	        assertNull(r.horaSalida());
	        assertEquals(0.0, r.horasTrabajadas());
	    }

	    @Test
	    void salidaSinEntradaLanza409() {
	        when(empleados.findById(2L)).thenReturn(Optional.of(empleado()));
	        when(fichajes.findFirstByEmpleadoIdAndFechaAndHoraSalidaIsNull(eq(2L), any(LocalDate.class)))
	                .thenReturn(Optional.empty());

	        assertThrows(ConflictoException.class, () -> servicio.ficharSalida(2L));
	    }

	    @Test
	    void salidaCierraElFichajeAbierto() {
	        Fichaje abierto = new Fichaje();
	        abierto.setEmpleado(empleado());
	        abierto.setFecha(LocalDate.now());
	        abierto.setHoraEntrada(LocalTime.of(8, 0));
	        when(empleados.findById(2L)).thenReturn(Optional.of(empleado()));
	        when(fichajes.findFirstByEmpleadoIdAndFechaAndHoraSalidaIsNull(eq(2L), any(LocalDate.class)))
	                .thenReturn(Optional.of(abierto));
	        when(fichajes.save(any(Fichaje.class))).thenAnswer(inv -> inv.getArgument(0));

	        FichajeResponse r = servicio.ficharSalida(2L);

	        assertNotNull(r.horaSalida());
	    }

	    @Test
	    void empleadoDadoDeBajaNoPuedeFichar() {
	        Empleado baja = empleado();
	        baja.setActivo(false);
	        when(empleados.findById(2L)).thenReturn(Optional.of(baja));

	        assertThrows(ConflictoException.class, () -> servicio.ficharEntrada(2L));
	    }

	    @Test
	    void horasTrabajadasSeCalculanConDosDecimales() {
	        Fichaje f = new Fichaje();
	        f.setHoraEntrada(LocalTime.of(8, 0));
	        f.setHoraSalida(LocalTime.of(16, 30));

	        assertEquals(8.5, f.getHorasTrabajadas());

	        f.setHoraSalida(LocalTime.of(8, 20));
	        assertEquals(0.33, f.getHorasTrabajadas());
	    }
}
