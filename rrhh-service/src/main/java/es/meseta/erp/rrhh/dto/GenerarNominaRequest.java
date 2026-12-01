package es.meseta.erp.rrhh.dto;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;

public record GenerarNominaRequest(
        @Min(1) @Max(12) int mes,
        @Min(2000) @Max(2100) int anio) {}