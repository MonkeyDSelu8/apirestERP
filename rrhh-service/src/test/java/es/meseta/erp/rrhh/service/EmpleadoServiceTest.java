package es.meseta.erp.rrhh.service;

import es.meseta.erp.rrhh.dto.EmpleadoRequest;
import es.meseta.erp.rrhh.dto.EmpleadoResponse;
import es.meseta.erp.rrhh.exception.ConflictoException;
import es.meseta.erp.rrhh.model.Empleado;
import es.meseta.erp.rrhh.model.RolEmpleado;
import es.meseta.erp.rrhh.repository.DepartamentoRepository;
import es.meseta.erp.rrhh.repository.EmpleadoRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.NoSuchElementException;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)

public class EmpleadoServiceTest {

	 @Mock EmpleadoRepository empleados;
	    @Mock DepartamentoRepository departamentos;
	    @InjectMocks EmpleadoService servicio;

	    private EmpleadoRequest peticion(String dni, Long departamentoId) {
	        return new EmpleadoRequest(dni, "Ana", "López", "ana@meseta.es", null, "Comercial",
	                RolEmpleado.COMERCIAL, null, null, null, null, null, departamentoId);
	    }

	    @Test
	    void crearConDniDuplicadoLanza409() {
	        when(empleados.existsByDni("12345678Z")).thenReturn(true);

	        assertThrows(ConflictoException.class, () -> servicio.crear(peticion("12345678Z", null)));
	        verify(empleados, never()).save(any());
	    }

	    @Test
	    void crearGuardaElDniEnMayusculasYConVacacionesPorDefecto() {
	        when(empleados.existsByDni("12345678Z")).thenReturn(false);
	        when(empleados.save(any(Empleado.class))).thenAnswer(inv -> inv.getArgument(0));

	        EmpleadoResponse r = servicio.crear(peticion("12345678z", null));

	        assertEquals("12345678Z", r.dni());
	        assertEquals(22, r.diasVacacionesAnuales());
	        assertTrue(r.activo());
	    }

	    @Test
	    void crearConDepartamentoInexistenteLanza404() {
	        when(empleados.existsByDni("12345678Z")).thenReturn(false);
	        when(departamentos.findById(99L)).thenReturn(Optional.empty());

	        assertThrows(NoSuchElementException.class, () -> servicio.crear(peticion("12345678Z", 99L)));
	    }

	    @Test
	    void darDeBajaMarcaInactivoSinBorrar() {
	        Empleado e = new Empleado();
	        e.setId(5L);
	        when(empleados.findById(5L)).thenReturn(Optional.of(e));

	        servicio.darDeBaja(5L);

	        assertFalse(e.isActivo());
	        verify(empleados, never()).delete(any());
	    }

	    @Test
	    void obtenerInexistenteLanza404() {
	        when(empleados.findById(7L)).thenReturn(Optional.empty());

	        assertThrows(NoSuchElementException.class, () -> servicio.obtener(7L));
	    }	
}
