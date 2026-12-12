package es.meseta.erp.rrhh.controller;

import es.meseta.erp.rrhh.dto.AusenciaResponse;
import es.meseta.erp.rrhh.exception.ConflictoException;
import es.meseta.erp.rrhh.model.EstadoAusencia;
import es.meseta.erp.rrhh.model.TipoAusencia;
import es.meseta.erp.rrhh.service.AusenciaService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.NoSuchElementException;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/**
 * Prueba la capa web (URLs, codigos HTTP y formato de error) sin base de datos:
 * el servicio es "de mentira". Solo arranca el controller de ausencias y el manejador de errores.
 */
@WebMvcTest(AusenciaController.class)
class AusenciaControllerTest {

    @Autowired MockMvc mvc;
    @MockitoBean AusenciaService service;

    private AusenciaResponse ejemplo(EstadoAusencia estado) {
        return new AusenciaResponse(100L, 2L, "Lucía Pardo Martín", TipoAusencia.VACACIONES,
                LocalDate.parse("2026-08-03"), LocalDate.parse("2026-08-07"), 5, estado, null,
                LocalDateTime.parse("2026-07-01T10:30:00"), null);
    }

    @Test
    void solicitar_devuelve201YElJson() throws Exception {
        when(service.solicitar(eq(2L), any())).thenReturn(ejemplo(EstadoAusencia.PENDIENTE));

        mvc.perform(post("/api/empleados/2/ausencias")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"tipo":"VACACIONES","fechaInicio":"2026-08-03","fechaFin":"2026-08-07"}
                                """))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.estado").value("PENDIENTE"))
                .andExpect(jsonPath("$.dias").value(5))
                .andExpect(jsonPath("$.fechaInicio").value("2026-08-03"))
                .andExpect(jsonPath("$.fechaSolicitud").value("2026-07-01T10:30:00"));
    }

    @Test
    void solicitar_sinTipo_400ConFormatoComun() throws Exception {
        mvc.perform(post("/api/empleados/2/ausencias")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"fechaInicio":"2026-08-03","fechaFin":"2026-08-07"}
                                """))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.status").value(400))
                .andExpect(jsonPath("$.path").value("/api/empleados/2/ausencias"))
                .andExpect(jsonPath("$.message").exists());
    }

    @Test
    void solicitar_tipoQueNoExiste_400() throws Exception {
        mvc.perform(post("/api/empleados/2/ausencias")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"tipo":"FIESTA","fechaInicio":"2026-08-03","fechaFin":"2026-08-07"}
                                """))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.status").value(400));
    }

    @Test
    void bandeja_estadoQueNoExiste_400() throws Exception {
        mvc.perform(get("/api/ausencias").param("estado", "XYZ"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.status").value(400));
    }

    @Test
    void bandeja_filtraPorEstado() throws Exception {
        when(service.listarPorEstado(EstadoAusencia.PENDIENTE))
                .thenReturn(java.util.List.of(ejemplo(EstadoAusencia.PENDIENTE)));

        mvc.perform(get("/api/ausencias").param("estado", "PENDIENTE"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].id").value(100));
    }

    @Test
    void aprobar_yaResuelta_409() throws Exception {
        when(service.aprobar(100L)).thenThrow(new ConflictoException("No se puede aprobar la ausencia 100: ya está RECHAZADA"));

        mvc.perform(post("/api/ausencias/100/aprobar"))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("No se puede aprobar la ausencia 100: ya está RECHAZADA"));
    }

    @Test
    void ausenciasDeEmpleadoQueNoExiste_404() throws Exception {
        when(service.listarPorEmpleado(99L)).thenThrow(new NoSuchElementException("No existe el empleado con id 99"));

        mvc.perform(get("/api/empleados/99/ausencias"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.status").value(404));
    }
}
