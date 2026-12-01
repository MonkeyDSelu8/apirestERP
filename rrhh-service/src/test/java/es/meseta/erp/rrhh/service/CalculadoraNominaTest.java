package es.meseta.erp.rrhh.service;

import org.junit.jupiter.api.Test;
import java.math.BigDecimal;
import static org.junit.jupiter.api.Assertions.assertEquals;

class CalculadoraNominaTest {

    private final CalculadoraNomina calc =
            new CalculadoraNomina(new BigDecimal("2"), new BigDecimal("6.35"));

    @Test
    void comercialConComision() {
        var r = calc.calcular(new BigDecimal("30000"), new BigDecimal("15"),
                true, new BigDecimal("18000"));
        assertEquals(new BigDecimal("2500.00"), r.salarioBase());
        assertEquals(new BigDecimal("360.00"), r.comisiones());
        assertEquals(new BigDecimal("181.61"), r.cotizacionSS());
        assertEquals(new BigDecimal("429.00"), r.retencionIrpf());
        assertEquals(new BigDecimal("2249.39"), r.liquido());
    }

    @Test
    void noComercialNoCobraComision() {
        var r = calc.calcular(new BigDecimal("24000"), new BigDecimal("12"),
                false, new BigDecimal("18000"));
        assertEquals(new BigDecimal("0.00"), r.comisiones());
        assertEquals(new BigDecimal("2000.00"), r.salarioBase());
    }

    @Test
    void comercialSinVentasNoTieneComision() {
        var r = calc.calcular(new BigDecimal("30000"), new BigDecimal("15"),
                true, BigDecimal.ZERO);
        assertEquals(new BigDecimal("0.00"), r.comisiones());
    }
}