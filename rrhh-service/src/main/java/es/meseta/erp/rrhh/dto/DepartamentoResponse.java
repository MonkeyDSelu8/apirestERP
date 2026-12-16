package es.meseta.erp.rrhh.dto;

import es.meseta.erp.rrhh.model.Departamento;

public record DepartamentoResponse(Long id, String nombre, Long responsableId) {

    public static DepartamentoResponse desde(Departamento d) {
        return new DepartamentoResponse(d.getId(), d.getNombre(), d.getResponsableId());
    }
}
