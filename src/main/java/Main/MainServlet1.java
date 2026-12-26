package Main;

import Customer.Customer;
import Customer.PurchasedPolicy;
import DatabaseManager.DatabaseManager;
import InsurancePolicy.InsurancePolicy;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import org.json.JSONObject;

@WebServlet("/main")
public class MainServlet1 extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private DatabaseManager dbManager;

    @Override
    public void init() throws ServletException {
        super.init();
        dbManager = new DatabaseManager();
        viewPolicies();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        if ("true".equals(request.getParameter("checkReload"))) {
            handleReloadCheck(request, response);
            return;
        }
    	
    	String mode = request.getParameter("mode");
        System.out.println(mode);
        switch (mode) {
            case "register":
                registerCustomer(request, response);
                break;
            case "buy_policy":
                buyPolicy(request, response);
                break;
            case "update_info":
                updateCustomer(request, response);
                break;
            case "view_my_policy":
                viewMyPolicy(request, response);
                System.out.println(mode);
                break;
            default:
                doGet(request, response);
                break;
        }
    }
    private void handleReloadCheck(HttpServletRequest request, HttpServletResponse response) throws IOException {
        // Create JSON response for AJAX check
        JSONObject jsonResponse = new JSONObject();
        jsonResponse.put("needReload", request.getAttribute("needReload") != null ? "true" : "false");
        response.setContentType("application/json");
        response.getWriter().write(jsonResponse.toString());
    }

    private void registerCustomer(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String name = request.getParameter("name");
        String mobileNumber = request.getParameter("mobileNumber");
        String email = request.getParameter("email");
        String panNumber = request.getParameter("panNumber");
        String password = request.getParameter("password");

        // First check if the email already exists
        Customer existingCustomer = dbManager.getCustomerByEmail(email);
        if (existingCustomer != null) {
            // If the email exists, set an error message and forward back to the registration page
            request.setAttribute("registerError", "Email is already in use.");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // If email doesn't exist, proceed with registration
        Customer newCustomer = new Customer(name, mobileNumber, email, panNumber, password);
        
        try {
            System.out.println("Registering customer: " + newCustomer.toString());
            dbManager.insertCustomer(newCustomer);
            request.setAttribute("customer", newCustomer);
            request.getRequestDispatcher("registerSuccessful.jsp").forward(request, response);
        } catch (Exception e) {
            request.setAttribute("registerError", "Registration failed. Please try again.");
            request.getRequestDispatcher("register.jsp").forward(request, response);
        }
    }

    private void buyPolicy(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String customerId = (String) request.getSession().getAttribute("customerId");
        int policyId = Integer.parseInt(request.getParameter("policyId"));

        if (customerId != null) {
            try {
                Customer customer = dbManager.getCustomer(customerId);

                boolean success = dbManager.buyPolicy(customerId, policyId);
                if (success) {
                    request.setAttribute("purchaseMessage", "Policy purchased successfully!");
                } else {
                    request.setAttribute("purchaseError", "You have already purchased this policy.");
                    request.setAttribute("alreadyPurchasedPolicyId", policyId);
                }

                request.setAttribute("customer", customer);
                request.setAttribute("policies", dbManager.getAllPolicies());
                request.getRequestDispatcher("customer.jsp").forward(request, response);
            } catch (Exception e) {
                request.setAttribute("purchaseMessage", "Failed to purchase the policy. Please try again.");
                request.getRequestDispatcher("customer.jsp").forward(request, response);
            }
        } else {
            response.sendRedirect("login.jsp");
        }
    }
    
    private void updateCustomer(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String customerId = (String) request.getSession().getAttribute("customerId");

        if (request.getMethod().equalsIgnoreCase("GET")) {
            // Forward to updatecustomerinfo.jsp with customer details
            Customer customer = dbManager.getCustomer(customerId);
            request.setAttribute("customer", customer);
            request.getRequestDispatcher("updatecustomerinfo.jsp").forward(request, response);
        } else if (request.getMethod().equalsIgnoreCase("POST")) {
            // Handle update customer info form submission
            String name = request.getParameter("name");
            String mobileNumber = request.getParameter("mobileNumber");
            String email = request.getParameter("email");
            String password = request.getParameter("password");

            try {
                dbManager.updateCustomerInformation(customerId, name, mobileNumber, email, password);
                Customer updatedCustomer = dbManager.getCustomer(customerId);
                request.setAttribute("customer", updatedCustomer);
                request.getRequestDispatcher("customer.jsp").forward(request, response);
            } catch (Exception e) {
                request.setAttribute("updateError", "Failed to update information. Please try again.");
                request.getRequestDispatcher("updatecustomerinfo.jsp").forward(request, response);
            }
        }
    }
    
    private void viewPolicies() throws ServletException {
        try {
			List<InsurancePolicy> policies = dbManager.getAllPolicies();
			getServletContext().setAttribute("policies", policies);  // Store in application scope
			System.out.println("policy list loaded with " + policies.size() + " policies.");
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
			throw new ServletException("Error fetching policies", e);
		}
    }
    
    private void viewMyPolicy(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String customerId = (String) request.getSession().getAttribute("customerId");

        if (customerId != null) {
            List<PurchasedPolicy> purchasedPolicies = dbManager.getPurchasedPolicies(customerId);
            request.setAttribute("purchasedPolicies", purchasedPolicies);
            request.getRequestDispatcher("mypolicy.jsp").forward(request, response);
        } else {
            response.sendRedirect("customer.jsp");
        }
    }
    
    private void viewMyDetails(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String customerId = (String) request.getSession().getAttribute("customerId");

        if (customerId != null) {
            Customer customer = dbManager.getCustomer(customerId);
            request.setAttribute("customer", customer);
            request.getRequestDispatcher("viewcustomer.jsp").forward(request, response);
        } else {
            response.sendRedirect("login.jsp");
        }
    }


    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String mode = request.getParameter("mode");
        switch (mode) {
            case "view_my_policy":
                viewMyPolicy(request, response);
                break;
            case "view_my_details":
                viewMyDetails(request, response);
                break;
            default:
                response.sendRedirect("customer.jsp");
                break;
        }
    }


}
