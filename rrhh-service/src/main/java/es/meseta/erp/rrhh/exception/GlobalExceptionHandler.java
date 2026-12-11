package es.meseta.erp.rrhh.exception;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.NoSuchElementException;

@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(ServicioNoDisponibleException.class)
    ResponseEntity<Map<String, Object>> noDisponible(ServicioNoDisponibleException e, HttpServletRequest r) {
        return error(HttpStatus.SERVICE_UNAVAILABLE, e.getMessage(), r);
    }

    @ExceptionHandler(ConflictoException.class)
    ResponseEntity<Map<String, Object>> conflicto(ConflictoException e, HttpServletRequest r) {
        return error(HttpStatus.CONFLICT, e.getMessage(), r);
    }

    @ExceptionHandler(NoSuchElementException.class)
    ResponseEntity<Map<String, Object>> noEncontrado(NoSuchElementException e, HttpServletRequest r) {
        return error(HttpStatus.NOT_FOUND, e.getMessage(), r);
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    ResponseEntity<Map<String, Object>> invalido(MethodArgumentNotValidException e, HttpServletRequest r) {
        return error(HttpStatus.BAD_REQUEST, "Datos de entrada no válidos (mes 1-12, año 2000-2100)", r);
    }

    private ResponseEntity<Map<String, Object>> error(HttpStatus s, String msg, HttpServletRequest r) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("timestamp", LocalDateTime.now().toString());
        body.put("status", s.value());
        body.put("error", s.getReasonPhrase());
        body.put("message", msg);
        body.put("path", r.getRequestURI());
        return ResponseEntity.status(s).body(body);
    }
}