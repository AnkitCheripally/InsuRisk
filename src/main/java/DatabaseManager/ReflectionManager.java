package DatabaseManager;

import Annotations.ClassMetadata;
import Annotations.Column;
import java.lang.reflect.Field;
import java.util.StringJoiner;

public class ReflectionManager {
    public static String createTable(Class<?> clazz) {
        if (clazz.isAnnotationPresent(ClassMetadata.class)) {  
            ClassMetadata metadata = clazz.getAnnotation(ClassMetadata.class);
            StringBuilder sql = new StringBuilder("CREATE TABLE IF NOT EXISTS " + metadata.tableName() + " (");
            Field[] fields = clazz.getDeclaredFields();
            StringJoiner columnDefinitions = new StringJoiner(", ");
            String primaryKey = "";
            StringJoiner foreignKeys = new StringJoiner(", ");

            for (Field field : fields) {
                if (field.isAnnotationPresent(Column.class)) {  
                    Column column = field.getAnnotation(Column.class);
                    StringBuilder columnDefinition = new StringBuilder(column.name() + " " + column.type());

                    // Check for auto-increment
                    if (column.autoIncrement()) {
                        columnDefinition.append(" AUTO_INCREMENT");
                    }
                    
                    // Check for unique constraint
                    if (column.unique()) {
                        columnDefinition.append(" UNIQUE");
                    }
                    
                    columnDefinitions.add(columnDefinition.toString());

                    if (column.isPrimaryKey()) {
                        primaryKey = "PRIMARY KEY (" + column.name() + ")";
                    }
                    if (column.isForeignKey() && !column.references().isEmpty()) {
                        foreignKeys.add("FOREIGN KEY (" + column.name() + ") REFERENCES " + column.references());
                    }
                }
            }

            sql.append(columnDefinitions.toString());
            if (!primaryKey.isEmpty()) {
                sql.append(", ").append(primaryKey);
            }
            if (foreignKeys.length() > 0) {
                sql.append(", ").append(foreignKeys.toString());
            }

            sql.append(");");
            System.out.println(metadata.tableName() + " table created");
            return sql.toString();
        } else {
            return "";  // Skip if annotation is missing
        }
    }
}
