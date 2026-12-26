package Customer;

import java.util.HashSet;
import java.util.Random;
import java.util.Set;

enum CustomerIDEnum {
  INSTANCE;
  
  private static final Set<String> usedIDs;
  
  private static final Random random;
  
  static {
    usedIDs = new HashSet<>();
    random = new Random();
  }
  
  public static String generateCustomerID() {
    String newId;
    do {
      int randomNumber = 10000 + random.nextInt(90000);
      newId = "INS" + randomNumber;
    } while (usedIDs.contains(newId));
    usedIDs.add(newId);
    return newId;
  }
}
