package Main;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import Customer.Customer;
import Customer.Customer.Base64EncoderDecoder;
import DatabaseManager.DatabaseManager;
import DatabaseManager.ExpiredPolicyData;
import InsurancePolicy.InsurancePolicy;

import java.util.ArrayList;
import java.util.Base64;
import java.util.List;

@WebServlet({"/login"})
public class LoginServlet1 extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String mode = request.getParameter("mode"); // "admin" or "customer"
        String userId = request.getParameter("userId");
        String password = request.getParameter("password");
        String email = request.getParameter("email");

        String userIdError = null;
        String passwordError = null;
        String emailError = null;
        String loginError = null;

        // Field validation
        if (password == null || password.trim().isEmpty()) passwordError = "Password is required.";
        if ("customer".equals(mode) && (userId == null || userId.trim().isEmpty()) && (email == null || email.trim().isEmpty())) {
            emailError = "Please enter either Customer ID or Email ID.";
        }

        String destinationPage = "login.jsp";
        if ("admin".equals(mode)) {
            destinationPage = "adminlogin.jsp";
        }

        // Redirect with errors if validation fails
        if (userIdError != null || passwordError != null || emailError != null) {
            request.setAttribute("userIdError", userIdError);
            request.setAttribute("passwordError", passwordError);
            request.setAttribute("emailError", emailError);
            request.getRequestDispatcher(destinationPage).forward(request, response);
            return;
        }

        // Customer login
        if ("customer".equals(mode) && validateCustomerLogin(userId, email, password)) {
            DatabaseManager dbManager = new DatabaseManager();
            Customer customer = null;

            // Fetch customer by email or userId
            if (email != null && !email.isEmpty()) {
                customer = (Customer) dbManager.getCustomerByEmail(email);
            } else if (userId != null && !userId.isEmpty()) {
                customer = (Customer) dbManager.getCustomer(userId);
            }

            if (customer != null) {
                request.getSession().setAttribute("customer", customer);
                request.getSession().setAttribute("customerId", customer.getCustomerId());
                List<InsurancePolicy> policies = dbManager.getAllPolicies();
                request.getSession().setAttribute("policies", policies);
                
                // Set loggedIn cookie
                Cookie cookie = new Cookie("loggedIn", "true");
                response.addCookie(cookie);
                
                response.sendRedirect("customer.jsp");
                return;
            } else {
                loginError = "Invalid customer credentials.";
            }
        } 
        // Admin login
        else if ("admin".equals(mode) && validateAdminLogin(userId, password)) {
            DatabaseManager dbManager = new DatabaseManager();
            List<Customer> customers = dbManager.getAllCustomers();
            List<InsurancePolicy> policies = dbManager.getAllPolicies();
            List<ExpiredPolicyData> expiredPolicies = dbManager.getExpiredPolicyPurchases();


            // Pass the customers list to the JSP page
            request.setAttribute("policies", policies);
            request.setAttribute("customers", customers);
            request.setAttribute("expiredPolicies", expiredPolicies);

            // Forward to admin.jsp instead of redirecting
            RequestDispatcher dispatcher = request.getRequestDispatcher("admin.jsp");
            dispatcher.forward(request, response);
            return;
        } else {
            loginError = "Invalid credentials.";
        }

        // If login fails, set login error and redirect back
        request.setAttribute("loginError", loginError);
        request.getRequestDispatcher(destinationPage).forward(request, response);
    }

    // Validates customer login by userId or email
    private boolean validateCustomerLogin(String userId, String email, String password) {
        DatabaseManager dbManager = new DatabaseManager();
        Customer customer = null;

        // Retrieve customer by email or userId
        if (email != null && !email.isEmpty()) {
            customer = (Customer) dbManager.getCustomerByEmail(email);
        } else if (userId != null && !userId.isEmpty()) {
            customer = (Customer) dbManager.getCustomer(userId);
        }

        if (customer != null) {
            String decryptedPassword = new String(Base64EncoderDecoder.decode(customer.getPassword()));
            return decryptedPassword.equals(password);
        }
        return false;
    }

    // Validates admin login by userId
    private boolean validateAdminLogin(String userId, String password) {
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        String query = "SELECT password FROM admins WHERE admin_id = ?";

        try {
            conn = DatabaseManager.openConnection(); // credentials from db.properties
            stmt = conn.prepareStatement(query);
            stmt.setString(1, userId);
            rs = stmt.executeQuery();

            if (rs.next()) {
                String passwordFromDB = rs.getString("password"); // Base64-encoded
                String decoded = passwordFromDB;
                try { decoded = new String(Base64.getDecoder().decode(passwordFromDB)); } catch (Exception ignored) { }
                return password != null && (password.equals(decoded) || password.equals(passwordFromDB));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (stmt != null) stmt.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
        return false;
    }
}
