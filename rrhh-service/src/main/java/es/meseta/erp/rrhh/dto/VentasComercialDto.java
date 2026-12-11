package es.meseta.erp.rrhh.dto;

import java.math.BigDecimal;

// FORMATO SUPUESTO: confirmar con el grupo 3 y su openapi.yaml
public record VentasComercialDto(Long comercialId, BigDecimal totalFacturado) {}