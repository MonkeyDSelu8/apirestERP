package es.meseta.erp.rrhh.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import java.math.BigDecimal;
import java.math.RoundingMode;

@Component
public class CalculadoraNomina {

    private static final BigDecimal CIEN = new BigDecimal("100");
    private static final BigDecimal DOCE = new BigDecimal("12");

    private final BigDecimal comisionPct;
    private final BigDecimal ssPct;

    public CalculadoraNomina(
            @Value("${nomina.comision-porcentaje:2}") BigDecimal comisionPct,
            @Value("${nomina.ss-porcentaje:6.35}") BigDecimal ssPct) {
        this.comisionPct = comisionPct;
        this.ssPct = ssPct;
    }

    public record Resultado(BigDecimal salarioBase, BigDecimal comisiones,
                            BigDecimal cotizacionSS, BigDecimal retencionIrpf,
                            BigDecimal liquido) {}

    public Resultado calcular(BigDecimal brutoAnual, BigDecimal porcentajeIrpf,
                              boolean esComercial, BigDecimal facturadoMes) {

        BigDecimal base = brutoAnual.divide(DOCE, 2, RoundingMode.HALF_UP);

        BigDecimal comisiones = (esComercial && facturadoMes != null)
                ? porcentaje(facturadoMes, comisionPct)
                : BigDecimal.ZERO.setScale(2);

        BigDecimal devengado = base.add(comisiones);
        BigDecimal ss = porcentaje(devengado, ssPct);
        BigDecimal irpf = porcentaje(devengado, porcentajeIrpf);
        BigDecimal liquido = devengado.subtract(ss).subtract(irpf);

        return new Resultado(base, comisiones, ss, irpf, liquido);
    }

    private static BigDecimal porcentaje(BigDecimal importe, BigDecimal pct) {
        return importe.multiply(pct).divide(CIEN, 2, RoundingMode.HALF_UP);
    }
}