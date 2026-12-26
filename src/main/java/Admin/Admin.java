package Admin;

import Annotations.ClassMetadata;
import Annotations.Column;
import Annotations.ReflectiveClass;
import DatabaseManager.DatabaseManager;
import java.util.Base64;

@ClassMetadata(tableName = "admins")
public class Admin implements ReflectiveClass {
    @Column(name = "admin_id", type = "VARCHAR(255)", isPrimaryKey = true)
    private String adminId;

    @Column(name = "username", type = "VARCHAR(255)")
    private String username;

    @Column(name = "password", type = "VARCHAR(255)")
    private String password;
  public Admin(String username, String password) {
    setUsername(username);
    setPassword(Base64EncoderDecoder.encode(password));
    this.adminId = AdminIDEnum.generateAdminID();
  }
  
  public static class Base64EncoderDecoder {
    public static String encode(String data) {
      return Base64.getEncoder().encodeToString(data.getBytes());
    }
    
    public static String decode(String encodedData) {
      return new String(Base64.getDecoder().decode(encodedData));
    }
  }
  
  public void viewCustomer(DatabaseManager dbManager, String customerId) {
    dbManager.getCustomer(customerId);
  }
  
  public String getAdminId() {
    return this.adminId;
  }
  
  public void setAdminId(String adminId) {
    this.adminId = adminId;
  }
  
  public String getUsername() {
    return this.username;
  }
  
  public void setUsername(String username) {
    this.username = username;
  }
  
  public String getPassword() {
    return this.password;
  }
  
  public void setPassword(String password) {
    this.password = password;
  }
}
