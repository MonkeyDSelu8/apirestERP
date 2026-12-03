package es.meseta.erp.rrhh.service;

import es.meseta.erp.rrhh.client.VentasPort;
import es.meseta.erp.rrhh.dto.NominaResponse;
import es.meseta.erp.rrhh.dto.VentasComercialDto;
import es.meseta.erp.rrhh.exception.ConflictoException;
import es.meseta.erp.rrhh.model.Empleado;
import es.meseta.erp.rrhh.model.Nomina;
import es.meseta.erp.rrhh.model.RolEmpleado;
import es.meseta.erp.rrhh.repository.EmpleadoRepository;
import es.meseta.erp.rrhh.repository.NominaRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.NoSuchElementException;
import java.util.stream.Collectors;

@Service
public class NominaService {

    private final NominaRepository nominaRepo;
    private final EmpleadoRepository empleadoRepo;
    private final VentasPort ventas;
    private final CalculadoraNomina calculadora;

    public NominaService(NominaRepository nominaRepo, EmpleadoRepository empleadoRepo,
                         VentasPort ventas, CalculadoraNomina calculadora) {
        this.nominaRepo = nominaRepo;
        this.empleadoRepo = empleadoRepo;
        this.ventas = ventas;
        this.calculadora = calculadora;
    }

    @Transactional
    public List<NominaResponse> generar(int mes, int anio) {
        List<Empleado> empleados = empleadoRepo.findByActivoTrue();

        // Regla: no se genera dos veces la nómina del mismo empleado y mes (409)
        for (Empleado e : empleados) {
            if (nominaRepo.existsByEmpleadoIdAndMesAndAnio(e.getId(), mes, anio)) {
                throw new ConflictoException("Ya existe la nómina de " + e.getNombre() + " "
                        + e.getApellidos() + " para " + mes + "/" + anio);
            }
        }

        // I9: una sola llamada a Ventas, solo si hay comerciales
        Map<Long, BigDecimal> facturado = new HashMap<>();
        if (empleados.stream().anyMatch(e -> e.getRol() == RolEmpleado.COMERCIAL)) {
            facturado = ventas.ventasPorComercial(mes, anio).stream()
                    .collect(Collectors.toMap(VentasComercialDto::comercialId,
                            VentasComercialDto::totalFacturado, BigDecimal::add));
        }

        List<NominaResponse> creadas = new ArrayList<>();
        for (Empleado e : empleados) {
            var r = calculadora.calcular(e.getSalarioBrutoAnual(), e.getPorcentajeIrpf(),
                    e.getRol() == RolEmpleado.COMERCIAL, facturado.get(e.getId()));
            Nomina n = new Nomina();
            n.setEmpleado(e);
            n.setMes(mes);
            n.setAnio(anio);
            n.setSalarioBase(r.salarioBase());
            n.setComisiones(r.comisiones());
            n.setCotizacionSS(r.cotizacionSS());
            n.setRetencionIrpf(r.retencionIrpf());
            n.setLiquido(r.liquido());
            creadas.add(NominaResponse.from(nominaRepo.save(n)));
        }
        return creadas;
    }

    @Transactional(readOnly = true)
    public List<NominaResponse> buscar(Integer mes, Integer anio, Long empleadoId) {
        return nominaRepo.buscar(mes, anio, empleadoId).stream().map(NominaResponse::from).toList();
    }

    @Transactional(readOnly = true)
    public NominaResponse obtener(Long id) {
        return nominaRepo.findById(id).map(NominaResponse::from)
                .orElseThrow(() -> new NoSuchElementException("Nómina " + id + " no encontrada"));
    }
}