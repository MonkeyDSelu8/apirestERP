package es.meseta.erp.rrhh.client;

import es.meseta.erp.rrhh.dto.VentasComercialDto;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;
import java.math.BigDecimal;
import java.util.List;

@Component
@ConditionalOnProperty(name = "ventas.stub", havingValue = "true")
public class VentasStub implements VentasPort {

    @Override
    public List<VentasComercialDto> ventasPorComercial(int mes, int anio) {
        return List.of(
                new VentasComercialDto(2L, new BigDecimal("18000.00")),
                new VentasComercialDto(3L, new BigDecimal("9000.00")));
    }
}