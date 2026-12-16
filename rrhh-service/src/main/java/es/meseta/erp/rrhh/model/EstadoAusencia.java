package es.meseta.erp.rrhh.model;

/**
 * Ciclo de vida de una ausencia:
 * PENDIENTE -> APROBADA o RECHAZADA (estos dos son finales).
 */
public enum EstadoAusencia {
    PENDIENTE,
    APROBADA,
    RECHAZADA
}
