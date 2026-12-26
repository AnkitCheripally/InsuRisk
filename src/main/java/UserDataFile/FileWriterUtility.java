package UserDataFile;

import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.HashMap;
import java.util.Map;

/** Legacy helper, retained for compatibility. No credentials are persisted by this class. */
public class FileWriterUtility {
  private static final Path FILE_PATH = Paths.get(
      System.getProperty("insurisk.dataDir", "data"), "credentials");

  static {
    try {
      if (FILE_PATH.getParent() != null) Files.createDirectories(FILE_PATH.getParent());
      if (!Files.exists(FILE_PATH)) Files.createFile(FILE_PATH);
    } catch (Exception e) {
      System.err.println("Could not initialise credentials file: " + e.getMessage());
    }
  }

  public static void writeToFile(String username, String password) {
    // Intentionally a no-op: passwords must never be written to a plaintext file.
  }

  public static void readFromFile() {
    Map<String, String> credentials = new HashMap<>();
    System.out.println(credentials);
  }
}
