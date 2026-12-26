package Annotations;

import java.lang.annotation.*;

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.FIELD)
public @interface Column {
    String name();
    String type();
    boolean isPrimaryKey() default false;
    boolean isForeignKey() default false;
    String references() default "";  // For foreign keys, e.g., "table(column)"
    boolean autoIncrement() default false;  // New property for auto-increment
    boolean unique() default false;  // New property for unique constraint
}
