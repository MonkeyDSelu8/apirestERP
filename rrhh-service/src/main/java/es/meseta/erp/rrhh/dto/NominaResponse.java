package es.meseta.erp.rrhh.dto;

import es.meseta.erp.rrhh.model.Nomina;
import java.math.BigDecimal;

public record NominaResponse(
        Long id, Long empleadoId, String empleadoNombre,
        int mes, int anio,
        BigDecimal salarioBase, BigDecimal comisiones,
        BigDecimal cotizacionSS, BigDecimal retencionIrpf,
        BigDecimal liquido) {

    public static NominaResponse from(Nomina n) {
        return new NominaResponse(
                n.getId(), n.getEmpleado().getId(),
                n.getEmpleado().getNombre() + " " + n.getEmpleado().getApellidos(),
                n.getMes(), n.getAnio(),
                n.getSalarioBase(), n.getComisiones(),
                n.getCotizacionSS(), n.getRetencionIrpf(),
                n.getLiquido());
    }
}