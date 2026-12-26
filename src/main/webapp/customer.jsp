<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page import="DatabaseManager.DatabaseManager" %>
<%@ page import="Customer.Customer" %>
<%@ page import="InsurancePolicy.InsurancePolicy" %>
<%@ page import="javax.servlet.http.Cookie" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Customer Dashboard - Insurance Application</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { padding-top: 56px; }
        #policies { margin-top: 50px; }
        .error-message { color: red; font-size: 0.9em; }
    </style>
</head>
<script>
    function checkForReload() {
        fetch("main?checkReload=true", { method: "POST" })
            .then(response => response.json())
            .then(data => {
                if (data.needReload === "true") {
                    window.location.reload(); // Refresh the page
                }
            })
            .catch(error => console.error("Error checking reload status:", error));
    }

    setInterval(checkForReload, 5000); // Poll every 5 seconds
</script>
<body>
    <jsp:include page="navbar.jsp" />

    <div class="container mt-5">
        <%-- Check for the logout cookie --%>
        <%
            javax.servlet.http.Cookie[] cookies = request.getCookies();
            boolean loggedIn = true;

            if (cookies != null) {
                for (javax.servlet.http.Cookie cookie : cookies) {
                    if ("loggedIn".equals(cookie.getName()) && "false".equals(cookie.getValue())) {
                        loggedIn = false;
                        break;
                    }
                }
            }

            if (!loggedIn) {
            	response.sendRedirect("login.jsp");
                return;
            }

            String customerId = (String) session.getAttribute("customerId");
            if (customerId != null) {
                DatabaseManager dbManager = new DatabaseManager();
                Customer customer = dbManager.getCustomer(customerId);
                String customerName = customer != null ? customer.getName() : "Customer";
        %>
            <h2>Welcome, <%= customerName %>!</h2>
        <%  } else {
        	response.sendRedirect("login.jsp");
        } %>
        
        <p class="lead text-center">Manage your insurance policies, view and update your information, and explore new policies.</p>
        
        <div class="row">
            <div class="col-md-6 offset-md-3">
                <div class="list-group">
                    <a href="#" id="viewPoliciesBtn" class="list-group-item list-group-item-action">View All Policies</a>
                    <a href="main?mode=view_my_policy" class="list-group-item list-group-item-action">View My Policy</a>
                    <a href="main?mode=view_my_details" class="list-group-item list-group-item-action">View My Details</a>
                    <a href="updatecustomerinfo.jsp?mode=update_info" class="list-group-item list-group-item-action">Update My Information</a>
                    <a href="logout.jsp" class="list-group-item list-group-item-action">Logout</a>
                </div>
            </div>
        </div>

        <div id="policies">
            <h2>Available Policies</h2>
            
            <c:if test="${not empty purchaseMessage}">
                <div class="alert alert-info">${purchaseMessage}</div>
            </c:if>

            <%-- Table to display policies --%>
            <table class="table table-striped">
                <thead>
                    <tr>
                        <th>Policy ID</th>
                        <th>Policy Name</th>
                        <th>Premium Amount</th>
                        <th>Coverage Details</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="policy" items="${policies}">
                        <tr>
                            <td>${policy.policyId}</td>
                            <td>${policy.policyName}</td>
                            <td>${policy.premiumAmount}</td>
                            <td>${policy.coverageDetails}</td>
                            <td>
                                <%-- Web3 hook: see js/web3-pay.js. Set data-web3-recipient to the
                                     insurer wallet address to enable ETH premium payment via MetaMask;
                                     empty = connect-only demo, no wallet = normal purchase. --%>
                                <form action="main" method="post" class="web3-buy-form" data-web3-recipient="">
                                    <input type="hidden" name="mode" value="buy_policy">
                                    <input type="hidden" name="policyId" value="${policy.policyId}">
                                    <input type="hidden" name="premiumAmount" value="${policy.premiumAmount}">
                                    <button type="submit" class="btn btn-primary">
                                        Buy Policy
                                    </button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </div>

    <script>
        document.addEventListener("DOMContentLoaded", function() {
            document.getElementById("viewPoliciesBtn").addEventListener("click", function(event) {
                event.preventDefault();
                document.getElementById("policies").scrollIntoView({ behavior: "smooth" });
            });
        });
    </script>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script src="js/web3-pay.js"></script>
    <jsp:include page="footer.jsp" />
</body>
</html>
