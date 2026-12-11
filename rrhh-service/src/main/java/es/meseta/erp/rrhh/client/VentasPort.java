package es.meseta.erp.rrhh.client;

import es.meseta.erp.rrhh.dto.VentasComercialDto;
import java.util.List;

public interface VentasPort {
    List<VentasComercialDto> ventasPorComercial(int mes, int anio);   // I9
}