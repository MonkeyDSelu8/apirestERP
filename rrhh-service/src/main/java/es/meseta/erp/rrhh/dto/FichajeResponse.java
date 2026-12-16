package es.meseta.erp.rrhh.dto;

import es.meseta.erp.rrhh.model.Fichaje;

import java.time.LocalDate;
import java.time.LocalTime;

public record FichajeResponse(
        Long id,
        Long empleadoId,
        LocalDate fecha,
        LocalTime horaEntrada,
        LocalTime horaSalida,
        double horasTrabajadas) {

    public static FichajeResponse desde(Fichaje f) {
        return new FichajeResponse(f.getId(), f.getEmpleado().getId(), f.getFecha(),
                f.getHoraEntrada(), f.getHoraSalida(), f.getHorasTrabajadas());
    }
}
