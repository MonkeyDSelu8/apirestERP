package es.meseta.erp.rrhh.exception;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.NoSuchElementException;
import java.util.stream.Collectors;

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

    // 400: Bean Validation (@NotNull, @Min...). El mensaje dice que campo falla, sirve para todos los paquetes
    @ExceptionHandler(MethodArgumentNotValidException.class)
    ResponseEntity<Map<String, Object>> invalido(MethodArgumentNotValidException e, HttpServletRequest r) {
        String msg = e.getBindingResult().getFieldErrors().stream()
                .map(f -> f.getField() + ": " + f.getDefaultMessage())
                .collect(Collectors.joining("; "));
        return error(HttpStatus.BAD_REQUEST, "Datos de entrada no válidos (" + msg + ")", r);
    }

    // 400: reglas de entrada que no se pueden poner con anotaciones (p. ej. fecha fin antes que inicio)
    @ExceptionHandler(SolicitudInvalidaException.class)
    ResponseEntity<Map<String, Object>> solicitudInvalida(SolicitudInvalidaException e, HttpServletRequest r) {
        return error(HttpStatus.BAD_REQUEST, e.getMessage(), r);
    }

    // 400: JSON mal escrito, fecha con formato raro o valor de enum que no existe
    @ExceptionHandler(HttpMessageNotReadableException.class)
    ResponseEntity<Map<String, Object>> jsonIncorrecto(HttpMessageNotReadableException e, HttpServletRequest r) {
        return error(HttpStatus.BAD_REQUEST,
                "El cuerpo de la petición no es válido (revisa el JSON, las fechas AAAA-MM-DD y los valores permitidos)", r);
    }

    // 400: parametro de la URL con un valor que no encaja (p. ej. ?estado=XYZ o /empleados/abc)
    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    ResponseEntity<Map<String, Object>> parametroIncorrecto(MethodArgumentTypeMismatchException e, HttpServletRequest r) {
        return error(HttpStatus.BAD_REQUEST,
                "Valor no válido para el parámetro '" + e.getName() + "': " + e.getValue(), r);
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