package es.meseta.erp.rrhh.exception;

/** Datos de entrada que no se pueden comprobar con anotaciones (p. ej. fecha fin antes que inicio). Se convierte en 400. */
public class SolicitudInvalidaException extends RuntimeException {
    public SolicitudInvalidaException(String mensaje) { super(mensaje); }
}
