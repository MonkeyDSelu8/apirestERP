// PROVISIONAL: lo completan los alumnos B (fichajes) y C (ausencias)
package es.meseta.erp.rrhh.service;

import org.springframework.stereotype.Component;
import java.time.YearMonth;

@Component
public class OrigenDatosRrhh {

    private final AbsentismoService absentismo;

    public OrigenDatosRrhh(AbsentismoService absentismo) {
        this.absentismo = absentismo;
    }

    // TODO alumno B: sumar las horas trabajadas de los fichajes del mes
    public double horasTrabajadas(YearMonth mes) { return 0.0; }

    // Alumno C: % = días laborables de ausencia aprobados / (días laborables x plantilla) x 100
    public double absentismo(YearMonth mes) { return absentismo.porcentaje(mes); }
}
