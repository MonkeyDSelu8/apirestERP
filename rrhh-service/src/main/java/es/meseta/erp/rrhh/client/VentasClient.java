package es.meseta.erp.rrhh.client;

import es.meseta.erp.rrhh.dto.VentasComercialDto;
import es.meseta.erp.rrhh.exception.ServicioNoDisponibleException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.ResourceAccessException;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientResponseException;
import java.util.List;

@Component
@ConditionalOnProperty(name = "ventas.stub", havingValue = "false", matchIfMissing = true)
public class VentasClient implements VentasPort {

    private final RestClient rest;

    public VentasClient(@Value("${ventas.service.url}") String baseUrl) {
        var factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(3000);   // 3 s, exigido por el documento
        factory.setReadTimeout(3000);
        this.rest = RestClient.builder()
                .baseUrl(baseUrl)
                .requestFactory(factory)
                .build();
    }

    @Override // I9
    public List<VentasComercialDto> ventasPorComercial(int mes, int anio) {
        try {
            return rest.get()
                    .uri("/api/estadisticas/ventas-por-comercial?mes={m}&anio={a}", mes, anio)
                    .retrieve()
                    .body(new ParameterizedTypeReference<List<VentasComercialDto>>() {});
        } catch (ResourceAccessException e) {
            throw new ServicioNoDisponibleException(
                    "El servicio de Ventas no responde. Inténtalo más tarde.");
        } catch (RestClientResponseException e) {
            throw new ServicioNoDisponibleException(
                    "Ventas devolvió un error (" + e.getStatusCode().value() + ").");
        }
    }
}