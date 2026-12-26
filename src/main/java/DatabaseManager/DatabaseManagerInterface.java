package DatabaseManager;

import Admin.Admin;
import Customer.Customer;
import Customer.PurchasedPolicy;
import InsurancePolicy.InsurancePolicy;

import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;

public interface DatabaseManagerInterface {
  void insertAdmin(Admin paramAdmin);
  
  Admin getAdmin(String paramString) throws SQLException;
    
  void createTables();
  
  void insertCustomer(Customer paramCustomer);
  
  int insertPolicy(InsurancePolicy paramInsurancePolicy);
  
  Customer getCustomer(String paramString);
    
  public List<PurchasedPolicy> getPurchasedPolicies(String customerId);
  
  InsurancePolicy getPolicyById(int paramInt);
    
  List<Customer> getAllCustomers();
  
  List<InsurancePolicy> getAllPolicies();
  
int deletePolicy(InsurancePolicy s);

int editPolicy(InsurancePolicy s);

List<ExpiredPolicyData> getExpiredPolicyPurchases();

}
