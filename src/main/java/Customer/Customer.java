package Customer;

import Annotations.ClassMetadata;
import Annotations.Column;
import Annotations.ReflectiveClass;
import DatabaseManager.DatabaseManager;
import java.time.LocalDate;

import java.util.Base64;

import javax.xml.bind.annotation.XmlRootElement;
import javax.xml.bind.annotation.adapters.XmlJavaTypeAdapter;
@XmlRootElement
@ClassMetadata(tableName = "customers")
public class Customer implements ReflectiveClass {


    @Column(name = "customer_id", type = "VARCHAR(255)", isPrimaryKey = true)
    private String customerId;

    @Column(name = "name", type = "VARCHAR(255)")
    private String name;

    @Column(name = "mobile_number", type = "VARCHAR(255)")
    private String mobileNumber;

    @Column(name = "email", type = "VARCHAR(255)", unique = true)
    private String email;

    @Column(name = "pan_number", type = "VARCHAR(255)")
    private String panNumber;

    @Column(name = "password", type = "VARCHAR(255)")
    private String password;

  
  public Customer(String name, String mobileNumber, String email, String panNumber, String password) {
    this.name = name;
    this.mobileNumber = mobileNumber;
    this.email = email;
    this.panNumber = panNumber;
    this.password = Base64EncoderDecoder.encode(password);
    setCustomerId(CustomerIDEnum.generateCustomerID());
  }
  
  public Customer() {
	// TODO Auto-generated constructor stub
}

public static  class Base64EncoderDecoder {
    public static String encode(String data) {
      return Base64.getEncoder().encodeToString(data.getBytes());
    }
    
    public static String decode(String encodedData) {
      return new String(Base64.getDecoder().decode(encodedData));
    }
  }
  
 
public String getCustomerId() {
    return this.customerId;
  }
  
  public void setCustomerId(String customerId) {
    this.customerId = customerId;
  }
  
  public String getName() {
    return this.name;
  }
  
  public void setName(String name) {
    this.name = name;
  }
  
  public String getMobileNumber() {
    return this.mobileNumber;
  }
  
  public void setMobileNumber(String mobileNumber) {
    this.mobileNumber = mobileNumber;
  }
  
  public String getEmail() {
    return this.email;
  }
  
  public void setEmail(String email) {
    this.email = email;
  }
  
  public String getPanNumber() {
    return this.panNumber;
  }
  
  public void setPanNumber(String panNumber) {
    this.panNumber = panNumber;
  }
  
  public String getPassword() {
    return this.password;
  }
  
  public void setPassword(String password) {
    this.password = password;
  }
  


@Override
public String toString() {
	return "Customer [customerId=" + customerId + ", name=" + name + ", mobileNumber=" + mobileNumber + ", email="
			+ email + ", panNumber=" + panNumber + ", password=" + password + "]";
}

public void buyPolicy(DatabaseManager dbManager, int policyId2) {
	// TODO Auto-generated method stub
	
}
}
