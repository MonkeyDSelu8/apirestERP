package es.meseta.erp.rrhh.dto;

import es.meseta.erp.rrhh.service.DniValidator;
import jakarta.validation.Constraint;
import jakarta.validation.Payload;

import java.lang.annotation.*;

@Documented
@Constraint(validatedBy = DniValidator.class)
@Target({ ElementType.METHOD, ElementType.FIELD, ElementType.ANNOTATION_TYPE,
        ElementType.CONSTRUCTOR, ElementType.PARAMETER, ElementType.TYPE_USE })
@Retention(RetentionPolicy.RUNTIME)
public @interface Dni {
    String message() default "El DNI no tiene un formato o una letra de control válidos";
    Class<?>[] groups() default {};
    Class<? extends Payload>[] payload() default {};
}
