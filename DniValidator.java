package es.meseta.erp.rrhh.service;

import es.meseta.erp.rrhh.dto.Dni;
import jakarta.validation.ConstraintValidator;
import jakarta.validation.ConstraintValidatorContext;

import java.util.regex.Pattern;

public class DniValidator implements ConstraintValidator<Dni, String> {

    private static final String LETRAS = "TRWAGMYFPDXBNJZSQVHLCKE";
    private static final Pattern FORMATO = Pattern.compile("^\\d{8}[A-Za-z]$");

    public static boolean esValido(String dni) {
        if (dni == null || !FORMATO.matcher(dni).matches()) {
            return false;
        }
        int numero = Integer.parseInt(dni.substring(0, 8));
        char letraEsperada = LETRAS.charAt(numero % 23);
        return Character.toUpperCase(dni.charAt(8)) == letraEsperada;
    }

    @Override
    public boolean isValid(String valor, ConstraintValidatorContext contexto) {
        return valor == null || valor.isBlank() || esValido(valor.trim());
    }
}
