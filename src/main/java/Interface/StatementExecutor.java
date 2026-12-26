package Interface;

import java.sql.PreparedStatement;
import java.sql.SQLException;

@FunctionalInterface
public interface StatementExecutor {
  void execute(PreparedStatement paramPreparedStatement) throws SQLException;
}
