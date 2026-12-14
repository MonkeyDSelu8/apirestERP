
package es.meseta.erp.rrhh.model;

import java.math.BigDecimal;
import java.time.LocalDate;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;

@Entity
public class Empleado {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(unique = true)
    private String dni;

    private String nombre;
    private String apellidos;
    private String email;
    private String telefono;
    private String puesto;

    @Enumerated(EnumType.STRING)
    private RolEmpleado rol;

    private LocalDate fechaAlta;

    @Column(precision = 10, scale = 2)
    private BigDecimal salarioBrutoAnual;

    @Column(precision = 5, scale = 2)
    private BigDecimal porcentajeIrpf;

    private int diasVacacionesAnuales = 22;
    private boolean activo = true;

    @ManyToOne
    @JoinColumn(name = "departamento_id")
    private Departamento departamento;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getDni() { return dni; }
    public void setDni(String dni) { this.dni = dni; }

    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }

    public String getApellidos() { return apellidos; }
    public void setApellidos(String apellidos) { this.apellidos = apellidos; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getTelefono() { return telefono; }
    public void setTelefono(String telefono) { this.telefono = telefono; }

    public String getPuesto() { return puesto; }
    public void setPuesto(String puesto) { this.puesto = puesto; }

    public RolEmpleado getRol() { return rol; }
    public void setRol(RolEmpleado rol) { this.rol = rol; }

    public LocalDate getFechaAlta() { return fechaAlta; }
    public void setFechaAlta(LocalDate fechaAlta) { this.fechaAlta = fechaAlta; }

    public BigDecimal getSalarioBrutoAnual() { return salarioBrutoAnual; }
    public void setSalarioBrutoAnual(BigDecimal salarioBrutoAnual) { this.salarioBrutoAnual = salarioBrutoAnual; }

    public BigDecimal getPorcentajeIrpf() { return porcentajeIrpf; }
    public void setPorcentajeIrpf(BigDecimal porcentajeIrpf) { this.porcentajeIrpf = porcentajeIrpf; }

    public int getDiasVacacionesAnuales() { return diasVacacionesAnuales; }
    public void setDiasVacacionesAnuales(int diasVacacionesAnuales) { this.diasVacacionesAnuales = diasVacacionesAnuales; }

    public boolean isActivo() { return activo; }
    public void setActivo(boolean activo) { this.activo = activo; }

    public Departamento getDepartamento() { return departamento; }
    public void setDepartamento(Departamento departamento) { this.departamento = departamento; }
}
