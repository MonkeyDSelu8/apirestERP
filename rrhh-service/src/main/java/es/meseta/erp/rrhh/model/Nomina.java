package es.meseta.erp.rrhh.model;

import jakarta.persistence.*;
import java.math.BigDecimal;

@Entity
@Table(uniqueConstraints = @UniqueConstraint(columnNames = { "empleado_id", "mes", "anio" }))
public class Nomina {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(optional = false)
    @JoinColumn(name = "empleado_id")
    private Empleado empleado;

    private int mes;
    private int anio;

    @Column(precision = 10, scale = 2)
    private BigDecimal salarioBase;
    @Column(precision = 10, scale = 2)
    private BigDecimal comisiones;
    @Column(precision = 10, scale = 2)
    private BigDecimal retencionIrpf;
    @Column(precision = 10, scale = 2)
    private BigDecimal cotizacionSS;
    @Column(precision = 10, scale = 2)
    private BigDecimal liquido;

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Empleado getEmpleado() {
        return empleado;
    }

    public void setEmpleado(Empleado empleado) {
        this.empleado = empleado;
    }

    public int getMes() {
        return mes;
    }

    public void setMes(int mes) {
        this.mes = mes;
    }

    public int getAnio() {
        return anio;
    }

    public void setAnio(int anio) {
        this.anio = anio;
    }

    public BigDecimal getSalarioBase() {
        return salarioBase;
    }

    public void setSalarioBase(BigDecimal salarioBase) {
        this.salarioBase = salarioBase;
    }

    public BigDecimal getComisiones() {
        return comisiones;
    }

    public void setComisiones(BigDecimal comisiones) {
        this.comisiones = comisiones;
    }

    public BigDecimal getRetencionIrpf() {
        return retencionIrpf;
    }

    public void setRetencionIrpf(BigDecimal retencionIrpf) {
        this.retencionIrpf = retencionIrpf;
    }

    public BigDecimal getCotizacionSS() {
        return cotizacionSS;
    }

    public void setCotizacionSS(BigDecimal cotizacionSS) {
        this.cotizacionSS = cotizacionSS;
    }

    public BigDecimal getLiquido() {
        return liquido;
    }

    public void setLiquido(BigDecimal liquido) {
        this.liquido = liquido;
    }
}