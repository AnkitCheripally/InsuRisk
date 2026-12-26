package DatabaseManager;

import Admin.Admin;
import Customer.Customer;
import Customer.PurchasedPolicy;
import DatabaseManager.DatabaseManager.Base64EncoderDecoder;
import InsurancePolicy.InsurancePolicy;
import Interface.StatementExecutor;
import java.sql.Connection;
import java.sql.Date;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDate;
import java.time.Period;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Base64;
import java.util.List;
import java.util.Properties;

import javax.sql.rowset.CachedRowSet;
import javax.sql.rowset.RowSetProvider;

@SuppressWarnings("unused")
public class DatabaseManager implements DatabaseManagerInterface {
    private Connection conn;
    private static final Properties DB_PROPERTIES = loadDbProperties();

    /**
     * Loads db.url / db.username / db.password from classpath db.properties
     * (src/main/resources/db.properties, git-ignored — copy the .example).
     * System properties db.url/db.username/db.password and env vars
     * DB_URL/DB_USERNAME/DB_PASSWORD override it. No credentials in code.
     */
    private static Properties loadDbProperties() {
        Properties props = new Properties();
        try (InputStream in = DatabaseManager.class.getResourceAsStream("/db.properties")) {
            if (in != null) props.load(in);
        } catch (Exception e) {
            System.err.println("db.properties not loaded: " + e.getMessage());
        }
        if (System.getenv("DB_URL") != null) props.setProperty("db.url", System.getenv("DB_URL"));
        if (System.getenv("DB_USERNAME") != null) props.setProperty("db.username", System.getenv("DB_USERNAME"));
        if (System.getenv("DB_PASSWORD") != null) props.setProperty("db.password", System.getenv("DB_PASSWORD"));
        for (String key : new String[] { "db.url", "db.username", "db.password" }) {
            if (System.getProperty(key) != null) props.setProperty(key, System.getProperty(key));
        }
        props.putIfAbsent("db.url", "jdbc:mysql://localhost:3306/insurance_db");
        props.putIfAbsent("db.username", "root");
        props.putIfAbsent("db.password", "");
        return props;
    }

    public static Properties getDbProperties() { return DB_PROPERTIES; }

    public static Connection openConnection() throws SQLException {
        try { Class.forName("com.mysql.cj.jdbc.Driver"); }
        catch (ClassNotFoundException e) { throw new SQLException("JDBC Driver not found", e); }
        return DriverManager.getConnection(
            DB_PROPERTIES.getProperty("db.url"),
            DB_PROPERTIES.getProperty("db.username"),
            DB_PROPERTIES.getProperty("db.password"));
    }

    public DatabaseManager() {
        initializeConnection();
    }

    private void initializeConnection() {
        try {
            conn = openConnection();
            System.out.println("Database connection initialized.");
        } catch (SQLException e) {
            System.err.println("Failed to connect to the database (copy db.properties.example to db.properties).");
            e.printStackTrace();
        }
    }

    // Example method to close the connection when it's no longer needed
    public void closeConnection() {
        if (conn != null) {
            try {
                conn.close();
                System.out.println("Database connection closed.");
            } catch (SQLException e) {
                System.err.println("Failed to close the connection.");
                e.printStackTrace();
            }
        }
    }
  public void insertAdmin(Admin admin) {
    String insertAdminSQL = "INSERT INTO admins (admin_id, username, password) VALUES (?, ?, ?)";
    executePreparedStatement(insertAdminSQL, pstmt -> {
          pstmt.setString(1, admin.getAdminId());
          pstmt.setString(2, admin.getUsername());
          pstmt.setString(3, admin.getPassword());
        });
    System.out.println("Admin " + admin.getUsername() + " inserted successfully.");
  }
  
  public Admin getAdmin(String adminId) {
      String selectAdminSQL = "SELECT * FROM admins WHERE adminId = ?";
      Admin admin = null;
      try (PreparedStatement pstmt = conn.prepareStatement(selectAdminSQL)) {
          pstmt.setString(1, adminId);
          ResultSet rs = pstmt.executeQuery();
          if (rs.next()) {
              String username = rs.getString("username");
              String password = rs.getString("password"); // This is the Base64-encoded password from the database
              admin = new Admin(username, password);      // Create admin with encoded password
              admin.setAdminId(adminId);
          }
      } catch (SQLException e) {
          System.out.println("Error retrieving admin: " + e.getMessage());
      }
      return admin;
  }
  
  public void insertCustomer(Customer customer) {
	    if (conn == null) initializeConnection();
	    String sql = "INSERT INTO customers (customer_id, name, mobile_number, email, pan_number, password) VALUES (?, ?, ?, ?, ?, ?)";
	    try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	        pstmt.setString(1, customer.getCustomerId());
	        pstmt.setString(2, customer.getName());
	        pstmt.setString(3, customer.getMobileNumber());
	        pstmt.setString(4, customer.getEmail());
	        pstmt.setString(5, customer.getPanNumber());
	        pstmt.setString(6, customer.getPassword());
	        pstmt.executeUpdate();
	    } catch (SQLException e) {
	        e.printStackTrace();
	        throw new RuntimeException("Error inserting customer into the database");
	    }
	}

  
  public int insertPolicy(InsurancePolicy policy) {
      if (conn == null) {
          initializeConnection();  // Ensure connection is initialized
      }
	    String query = "INSERT INTO policies (policy_name, premium_amount, coverage_details) VALUES (?, ?, ?)";
	    try (PreparedStatement pstmt = conn.prepareStatement(query)) {
	        pstmt.setString(1, policy.getPolicyName());
	        pstmt.setDouble(2, policy.getPremiumAmount());
	        pstmt.setString(3, policy.getCoverageDetails());
	        pstmt.executeUpdate();
	        return 1; // Success
	    } catch (SQLException e) {
	        e.printStackTrace(); // Log the exception
	        return 0; // Unsuccess
	    }
	}
  
  public int editPolicy(InsurancePolicy policy) {
      if (conn == null) {
          initializeConnection();  // Ensure connection is initialized
      }
	    String query = "UPDATE policies SET policy_name = ?, premium_amount = ?, coverage_details = ? WHERE policy_id = ?";
	    try (PreparedStatement pstmt = conn.prepareStatement(query)) {
	        pstmt.setString(1, policy.getPolicyName());
	        pstmt.setDouble(2, policy.getPremiumAmount());
	        pstmt.setString(3, policy.getCoverageDetails());
	        pstmt.setInt(4, policy.getPolicyId()); // Assuming getPolicyId() exists

	        int rowsAffected = pstmt.executeUpdate();
	        return 1; // Returns true if the update was successful
	    } catch (SQLException e) {
	        e.printStackTrace();
	        return 0; // Returns false if an exception occurs
	    }
	}
  
  public int deletePolicy(InsurancePolicy policy) {
      if (conn == null) {
          initializeConnection();  // Ensure connection is initialized
      }
      String query = "DELETE FROM policies WHERE policy_id = ?";
      try (PreparedStatement pstmt = conn.prepareStatement(query)) {
          pstmt.setInt(1, policy.getPolicyId());
          int rowsAffected = pstmt.executeUpdate();

          if (rowsAffected > 0) {
              System.out.println("Policy with ID: " + policy.getPolicyId() + " deleted successfully.");
              return 1; // Success
          } else {
              System.out.println("No policy found with ID: " + policy.getPolicyId());
              return 0; // Unsuccessful
          }
      } catch (SQLException e) {
          System.err.println("Error deleting policy: " + e.getMessage());
          return 0; // Unsuccessful
      }
  }

  public List<PurchasedPolicy> getPurchasedPolicies(String customerId) {
	    List<PurchasedPolicy> policies = new ArrayList<>();
	    String query = "SELECT p.fk_policy_id, i.policy_name, i.premium_amount, p.purchase_date " +
	                   "FROM purchases p " +
	                   "JOIN policies i ON p.fk_policy_id = i.policy_id " +
	                   "WHERE p.fk_customer_id = ?";

	    try (PreparedStatement pstmt = conn.prepareStatement(query)) {
	        pstmt.setString(1, customerId);
	        ResultSet rs = pstmt.executeQuery();
	        while (rs.next()) {
	            int policyId = rs.getInt("fk_policy_id");
	            String policyName = rs.getString("policy_name");
	            double amount = rs.getDouble("premium_amount");
	            LocalDate date = rs.getDate("purchase_date").toLocalDate();
	            policies.add(new PurchasedPolicy(policyId, policyName, amount, date));
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	    }

	    return policies;
	}

  public Customer getCustomer(String customerId) {
	    String query = "SELECT * FROM customers WHERE customer_id = ?";
	    try (PreparedStatement pstmt = conn.prepareStatement(query)) {
	        pstmt.setString(1, customerId);
	        ResultSet rs = pstmt.executeQuery();
	        if (rs.next()) {
	            Customer customer = new Customer(
	                rs.getString("name"),
	                rs.getString("mobile_number"),
	                rs.getString("email"),
	                rs.getString("pan_number"),
	                Base64EncoderDecoder.decode(rs.getString("password"))
	            );
	            customer.setCustomerId(customerId);
	            return customer;
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	    }
	    return null;
	}

	
	public Customer getCustomerByEmail(String email) {
	    String query = "SELECT * FROM customers WHERE email = ?";
	    try (PreparedStatement pstmt = conn.prepareStatement(query)) {
	        pstmt.setString(1, email);
	        ResultSet rs = pstmt.executeQuery();
	        
	        if (rs.next()) {
	            // Initialize the Customer object with retrieved data
	            Customer customer = new Customer(
	                    rs.getString("name"),
	                    rs.getString("mobile_number"),
	                    rs.getString("email"),
	                    rs.getString("pan_number"),
	                    Base64EncoderDecoder.decode(rs.getString("password"))
	            );
	            customer.setCustomerId(rs.getString("customer_id"));
	            return customer;
	        } else {
	            System.out.println("Customer with email ID: " + email + " not found.");
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	    }
	    return null;
	}
  
  static abstract class Base64EncoderDecoder {
    public static String encode(String data) {
      return Base64.getEncoder().encodeToString(data.getBytes());
    }
    
    public static String decode(String encodedData) {
      return new String(Base64.getDecoder().decode(encodedData));
    }
  }
  
  
  public void updateCustomerInformation(String customerId, String name, String mobileNumber, String email, String password) {
      if (conn == null) {
          initializeConnection();  // Ensure connection is initialized
      }
      String query = "UPDATE customers SET name = ?, mobile_number = ?, email = ?, password = ? WHERE customer_id = ?";
      executePreparedStatement(query, pstmt -> {
          pstmt.setString(1, name);
          pstmt.setString(2, mobileNumber);
          pstmt.setString(3, email);
          pstmt.setString(4, Customer.Base64EncoderDecoder.encode(password));
          pstmt.setString(5, customerId);
      });
  }
  
  private void executePreparedStatement(String query, StatementExecutor executor) {
      try (PreparedStatement pstmt = conn.prepareStatement(query)) {
          executor.execute(pstmt);
          pstmt.executeUpdate();
      } catch (SQLException e) {
          e.printStackTrace();
      }
  }
  
  public InsurancePolicy getPolicyById(int policyId) {
      if (conn == null) {
          initializeConnection();  // Ensure connection is initialized
      }
      String query = "SELECT * FROM policies WHERE policy_id = ?";
      try (PreparedStatement pstmt = conn.prepareStatement(query)) {
          pstmt.setInt(1, policyId);
          ResultSet rs = pstmt.executeQuery();
          if (rs.next()) {
              return new InsurancePolicy(rs.getInt("policy_id"), rs.getString("policy_name"), rs.getDouble("premium_amount"), rs.getString("coverage_details"));
          }
      } catch (SQLException e) {
          e.printStackTrace();
      }
      return null;
  }
  
  public void notifyAdminForOldPolicies() {


  }
  
  public boolean isPolicyExpired(String customerId, int policyId) {
	    if (conn == null) initializeConnection();
	    String query = "SELECT purchase_date FROM purchases WHERE customer_id = ? AND policy_id = ?";
	    try (PreparedStatement pstmt = conn.prepareStatement(query)) {
	        pstmt.setString(1, customerId);
	        pstmt.setInt(2, policyId);
	        ResultSet rs = pstmt.executeQuery();
	        if (rs.next()) {
	            LocalDate purchaseDate = rs.getDate("purchase_date").toLocalDate();
	            return Period.between(purchaseDate, LocalDate.now()).getYears() >= 3;
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	    }
	    return false;
	}


  public void createTables() {
      if (conn == null) {
          initializeConnection();  // Ensure connection is initialized
      }
      try {
		System.out.println("Connected to database: " + conn.getCatalog());
	} catch (SQLException e) {
		// TODO Auto-generated catch block
		e.printStackTrace();
	}
      try (Statement stmt = conn.createStatement()) {
          String customerTable = ReflectionManager.createTable(Customer.class);
          String policyTable = ReflectionManager.createTable(InsurancePolicy.class);
          String adminTable = ReflectionManager.createTable(Admin.class);
          if (!policyTable.isEmpty()) stmt.execute(policyTable);
          if (!customerTable.isEmpty()) stmt.execute(customerTable);
          if (!adminTable.isEmpty()) stmt.execute(adminTable);
          createPurchases();
      } catch (SQLException e) {
          e.printStackTrace();
      }
  }
  
  public void createPurchases() {
	    if (conn == null) {
	        initializeConnection();  // Ensure connection is initialized
	    }

	    String createTableSQL = "CREATE TABLE IF NOT EXISTS purchases (" +
	        "purchase_id INT AUTO_INCREMENT PRIMARY KEY, " +
	        "fk_policy_id INT, " +
	        "fk_customer_id VARCHAR(255), " +
	        "purchase_date DATE, " +
	        "FOREIGN KEY (fk_policy_id) REFERENCES policies(policy_id), " +
	        "FOREIGN KEY (fk_customer_id) REFERENCES customers(customer_id)" +
	        ")";

	    try (Statement stmt = conn.createStatement()) {
	        stmt.execute(createTableSQL);
	        System.out.println("Purchases table created successfully.");
	    } catch (SQLException e) {
	        System.err.println("Failed to create purchases table.");
	        e.printStackTrace();
	    }
	}
  
  public List<Customer> getAllCustomers() {
      if (conn == null) {
          initializeConnection();  // Ensure connection is initialized
      }
	    List<Customer> customers = new ArrayList<>();
	    String query = "SELECT * FROM customers";
	    
	    try (Statement stmt = conn.createStatement();
	         ResultSet rs = stmt.executeQuery(query)) {
	        
	        while (rs.next()) {
	            Customer customer = new Customer(
	                rs.getString("name"),
	                rs.getString("mobile_number"),
	                rs.getString("email"),
	                rs.getString("pan_number"),
	                Base64EncoderDecoder.encode(rs.getString("password"))
	            );
	            customer.setCustomerId(rs.getString("customer_id"));
	            customers.add(customer);
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	    }
	    return customers;
	}



  public List<InsurancePolicy> getAllPolicies() {
      List<InsurancePolicy> policies = new ArrayList<>();
      String query = "SELECT * FROM Policies";

      try (PreparedStatement stmt = conn.prepareStatement(query);
           ResultSet rs = stmt.executeQuery()) {
          while (rs.next()) {
              InsurancePolicy policy = new InsurancePolicy();
              policy.setPolicyId(rs.getInt("policy_id"));
              policy.setPolicyName(rs.getString("policy_name"));
              policy.setPremiumAmount(rs.getDouble("premium_amount"));
              policy.setCoverageDetails(rs.getString("coverage_details"));
              policies.add(policy);
          }
      } catch (Exception e) {
          e.printStackTrace();
      }
      return policies;
  }
  
  public boolean buyPolicy(String customerId, int policyId) {
	    if (conn == null) initializeConnection();

	    // Check if the purchase already exists
	    String checkQuery = "SELECT COUNT(*) FROM purchases WHERE fk_customer_id = ? AND fk_policy_id = ?";
	    try (PreparedStatement checkStmt = conn.prepareStatement(checkQuery)) {
	        checkStmt.setString(1, customerId);
	        checkStmt.setInt(2, policyId);
	        ResultSet rs = checkStmt.executeQuery();
	        if (rs.next() && rs.getInt(1) > 0) {
	            return false; // Purchase already exists
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	        return false;
	    }

	    // Insert the new purchase
	    String insertQuery = "INSERT INTO purchases (fk_customer_id, fk_policy_id, purchase_date) VALUES (?, ?, NOW())";
	    try (PreparedStatement insertStmt = conn.prepareStatement(insertQuery)) {
	        insertStmt.setString(1, customerId);
	        insertStmt.setInt(2, policyId);
	        insertStmt.executeUpdate();
	        return true;
	    } catch (SQLException e) {
	        e.printStackTrace();
	        return false;
	    }
	}
  
  public List<ExpiredPolicyData> getExpiredPolicyPurchases() {
	    List<ExpiredPolicyData> expiredList = new ArrayList<>();
	    String query = "SELECT c.customer_id, c.name AS customer_name, c.mobile_number, " +
	                   "p.policy_id, p.policy_name, pr.expiry_date " +
	                   "FROM purchases pr " +
	                   "JOIN customers c ON pr.fk_customer_id = c.customer_id " +
	                   "JOIN policies p ON pr.fk_policy_id = p.policy_id " +
	                   "WHERE pr.purchase_date < CURDATE()";

	    try (PreparedStatement pstmt = conn.prepareStatement(query)) {
	        ResultSet rs = pstmt.executeQuery();
	        while (rs.next()) {
	            ExpiredPolicyData data = new ExpiredPolicyData();
	            data.setCustomerId(rs.getString("customer_id"));
	            data.setCustomerName(rs.getString("customer_name"));
	            data.setMobileNumber(rs.getString("mobile_number"));
	            data.setPolicyId(rs.getInt("policy_id"));
	            data.setPolicyName(rs.getString("policy_name"));
	            data.setExpiryDate(rs.getDate("expiry_date").toLocalDate());

	            expiredList.add(data);
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	    }
	    return expiredList;
	}


}
