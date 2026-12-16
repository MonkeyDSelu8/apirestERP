package es.meseta.erp.rrhh.service;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

public class DniValidatorTest {

	@Test
    void aceptaDniConLetraCorrecta() {
        assertTrue(DniValidator.esValido("12345678Z"));
        assertTrue(DniValidator.esValido("11111111H"));
    }

    @Test
    void aceptaLetraEnMinuscula() {
        assertTrue(DniValidator.esValido("12345678z"));
    }

    @Test
    void rechazaLetraDeControlIncorrecta() {
        assertFalse(DniValidator.esValido("12345678A"));
    }

    @Test
    void rechazaFormatoIncorrecto() {
        assertFalse(DniValidator.esValido("1234567Z"));
        assertFalse(DniValidator.esValido("ABCDEFGHZ"));
        assertFalse(DniValidator.esValido("123456789"));
        assertFalse(DniValidator.esValido(null));
    }
}
