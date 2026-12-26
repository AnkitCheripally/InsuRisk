package Admin;

import java.util.HashSet;
import java.util.Random;
import java.util.Set;

enum AdminIDEnum {
  INSTANCE;
  
  private static final Set<String> usedAdminIDs;
  
  private static final Random random;
  
  static {
    usedAdminIDs = new HashSet<>();
    random = new Random();
  }
  
  public static String generateAdminID() {
    String newId;
    do {
      int randomNumber = 10000 + random.nextInt(90000);
      newId = "ADM" + randomNumber;
    } while (usedAdminIDs.contains(newId));
    usedAdminIDs.add(newId);
    return newId;
  }
}
