package es.meseta.erp.rrhh.model;

import jakarta.persistence.*;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;

@Entity
public class Ausencia {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    // Muchas ausencias pertenecen a un mismo empleado
    @ManyToOne(optional = false)
    @JoinColumn(name = "empleado_id")
    private Empleado empleado;

    // STRING guarda el nombre ("VACACIONES") y no la posicion (0, 1, 2...)
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private TipoAusencia tipo;

    @Column(nullable = false)
    private LocalDate fechaInicio;

    @Column(nullable = false)
    private LocalDate fechaFin;

    // Toda ausencia nace PENDIENTE
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private EstadoAusencia estado = EstadoAusencia.PENDIENTE;

    @Column(length = 500)
    private String motivo;

    @Column(nullable = false)
    private LocalDateTime fechaSolicitud;

    // Vacia (null) mientras la ausencia esta PENDIENTE
    private LocalDateTime fechaResolucion;

    /** Se ejecuta solo, justo antes de guardar la ausencia por primera vez. */
    @PrePersist
    void alCrear() {
        if (fechaSolicitud == null) {
            fechaSolicitud = LocalDateTime.now().truncatedTo(ChronoUnit.SECONDS);
        }
    }

    /** Dias naturales contando el primero y el ultimo: del 3 al 7 de agosto = 5 dias. */
    public long getDias() {
        return ChronoUnit.DAYS.between(fechaInicio, fechaFin) + 1;
    }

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

    public TipoAusencia getTipo() {
        return tipo;
    }

    public void setTipo(TipoAusencia tipo) {
        this.tipo = tipo;
    }

    public LocalDate getFechaInicio() {
        return fechaInicio;
    }

    public void setFechaInicio(LocalDate fechaInicio) {
        this.fechaInicio = fechaInicio;
    }

    public LocalDate getFechaFin() {
        return fechaFin;
    }

    public void setFechaFin(LocalDate fechaFin) {
        this.fechaFin = fechaFin;
    }

    public EstadoAusencia getEstado() {
        return estado;
    }

    public void setEstado(EstadoAusencia estado) {
        this.estado = estado;
    }

    public String getMotivo() {
        return motivo;
    }

    public void setMotivo(String motivo) {
        this.motivo = motivo;
    }

    public LocalDateTime getFechaSolicitud() {
        return fechaSolicitud;
    }

    public void setFechaSolicitud(LocalDateTime fechaSolicitud) {
        this.fechaSolicitud = fechaSolicitud;
    }

    public LocalDateTime getFechaResolucion() {
        return fechaResolucion;
    }

    public void setFechaResolucion(LocalDateTime fechaResolucion) {
        this.fechaResolucion = fechaResolucion;
    }
}
