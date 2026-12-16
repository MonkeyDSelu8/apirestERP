package es.meseta.erp.rrhh.dto;

import jakarta.validation.constraints.NotBlank;

public record DepartamentoRequest(
        @NotBlank(message = "El nombre del departamento es obligatorio") String nombre,
        Long responsableId) {
}
