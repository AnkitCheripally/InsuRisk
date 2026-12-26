package Main;

import Admin.Admin;
import Customer.Customer;
import InsurancePolicy.InsurancePolicy;
import DatabaseManager.DatabaseManager;
import DatabaseManager.DatabaseManagerInterface;
import DatabaseManager.ExpiredPolicyData;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

import org.json.JSONObject;

@WebServlet("/AdminServlet")
public class AdminServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private DatabaseManagerInterface dbManager;

    @Override
    public void init() throws ServletException {
        dbManager = new DatabaseManager();
        viewCustomers();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String checkReload = request.getParameter("checkReload");
        if (checkReload != null && checkReload.equals("true")) {
            // Return JSON response for needReload status check
            JSONObject jsonResponse = new JSONObject();
            jsonResponse.put("needReload", request.getAttribute("needReload") != null ? "true" : "false");

            response.setContentType("application/json");
            PrintWriter out = response.getWriter();
            out.print(jsonResponse);
            out.flush();
            return;
        }

        // Fetch customers and check policy expiry status
        @SuppressWarnings("unchecked")
        List<Customer> customers = (List<Customer>) getServletContext().getAttribute("customers");
        List<ExpiredPolicyData> expiredPolicies = dbManager.getExpiredPolicyPurchases();

        request.setAttribute("customers", customers);
        request.setAttribute("expiredPolicies", expiredPolicies);

        String mode = request.getParameter("mode");
        if (mode != null) {
            switch (mode) {
                case "add":
                    addPolicy(request, response);
                    break;
                case "delete":
                    deletePolicy(request, response);
                    break;
                case "edit":
                    editPolicy(request, response);
                    break;
                default:
                    response.getWriter().print("Invalid mode");
                    break;
            }
        } else {
            RequestDispatcher dispatcher = request.getRequestDispatcher("admin.jsp");
            dispatcher.forward(request, response);
        }
    }

    private void addPolicy(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        String name = request.getParameter("pname");
        String amountParam = request.getParameter("pamount");
        String details = request.getParameter("pdetails");

        String errorMessage = null;
        double amount = 0;

        // Validation
        if (name == null || name.isEmpty()) {
            errorMessage = "Policy name is required.";
            request.setAttribute("pnameError", errorMessage);
        }
        try {
            amount = Double.parseDouble(amountParam);
            if (amount <= 0) {
                request.setAttribute("pamountError", "Premium amount must be a positive number.");
            }
        } catch (NumberFormatException e) {
            request.setAttribute("pamountError", "Enter a valid number for the premium amount.");
        }
        if (details == null || details.isEmpty()) {
            request.setAttribute("pdetailsError", "Coverage details are required.");
        }

        // If errors exist, forward back to the form
        if (request.getAttribute("pnameError") != null || request.getAttribute("pamountError") != null || request.getAttribute("pdetailsError") != null) {
            request.getRequestDispatcher("addpolicy.jsp").forward(request, response);
            return;
        }

        // Proceed if no errors
        InsurancePolicy policy = new InsurancePolicy(name, amount, details);
        int result = dbManager.insertPolicy(policy);
        if (result > 0) {
            List<InsurancePolicy> policies = dbManager.getAllPolicies();
            request.getSession().setAttribute("policies", policies);
            request.setAttribute("needReload", "true");
        }
        request.getRequestDispatcher("admin.jsp").include(request, response);
    }

    private void deletePolicy(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        String idParam = request.getParameter("id");
        int id = 0;

        try {
            id = Integer.parseInt(idParam);
        } catch (NumberFormatException e) {
            System.err.println("Invalid policy ID: " + idParam);
            response.getWriter().print("Invalid policy ID provided.");
            request.getRequestDispatcher("admin.jsp").include(request, response);
            return;
        }

        InsurancePolicy deletingPolicy = dbManager.getPolicyById(id);
        int result = dbManager.deletePolicy(deletingPolicy);
        if (result > 0) {
            List<InsurancePolicy> policies = dbManager.getAllPolicies();
            request.getSession().setAttribute("policies", policies);
            request.setAttribute("needReload", "true"); // Set reload flag
        }else {
            List<InsurancePolicy> policies = dbManager.getAllPolicies();
            request.getSession().setAttribute("policies", policies);
            request.setAttribute("needReload", "true");
            request.setAttribute("errorMessage", "This policy is owned by a customer and cannot be deleted.");
        }
        request.getRequestDispatcher("admin.jsp").include(request, response);
    }

    private void editPolicy(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        // Navigation (no form fields yet): open the edit form pre-filled.
        // Reached from admin.jsp: AdminServlet?mode=edit&id=<policyId>
        if (request.getParameter("pname") == null && request.getParameter("pamount") == null) {
            String idParam = request.getParameter("pid") != null ? request.getParameter("pid") : request.getParameter("id");
            try {
                InsurancePolicy existing = dbManager.getPolicyById(Integer.parseInt(idParam));
                if (existing == null) throw new NumberFormatException("unknown policy");
                request.setAttribute("policy", existing);
                request.getRequestDispatcher("editPolicy.jsp").forward(request, response);
            } catch (Exception e) {
                request.setAttribute("errorMessage", "Invalid policy ID provided.");
                request.getRequestDispatcher("admin.jsp").include(request, response);
            }
            return;
        }
        int id = Integer.parseInt(request.getParameter("pid"));
        String name = request.getParameter("pname");
        String amountParam = request.getParameter("pamount");
        String details = request.getParameter("pdetails");

        double amount = 0;

        // Validation
        if (name == null || name.isEmpty()) {
            request.setAttribute("pnameError", "Policy name is required.");
        }
        try {
            amount = Double.parseDouble(amountParam);
            if (amount <= 0) {
                request.setAttribute("pamountError", "Premium amount must be a positive number.");
            }
        } catch (NumberFormatException e) {
            request.setAttribute("pamountError", "Enter a valid number for the premium amount.");
        }
        if (details == null || details.isEmpty()) {
            request.setAttribute("pdetailsError", "Coverage details are required.");
        }

        // If errors exist, forward back to the form
        if (request.getAttribute("pnameError") != null || request.getAttribute("pamountError") != null || request.getAttribute("pdetailsError") != null) {
            request.getRequestDispatcher("editPolicy.jsp").forward(request, response);
            return;
        }

        // Proceed if no errors
        InsurancePolicy policy = new InsurancePolicy(id, name, amount, details);
        int result = dbManager.editPolicy(policy);
        if (result > 0) {
            List<InsurancePolicy> policies = dbManager.getAllPolicies();
            request.getSession().setAttribute("policies", policies);
            request.setAttribute("needReload", "true");
        }
        request.getRequestDispatcher("admin.jsp").include(request, response);
    }
    private void viewCustomers() {
        List<Customer> customers = dbManager.getAllCustomers();
        getServletContext().setAttribute("customers", customers);	
        System.out.println("Customer list loaded with " + customers.size() + " customers.");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doGet(request, response);
    }
}
