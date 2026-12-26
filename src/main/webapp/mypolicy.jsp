<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page import="InsurancePolicy.InsurancePolicy, Customer.PurchasedPolicy" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Policy - Insurance Application</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        .policy-details {
            animation: fadeIn 1s;
        }
        @keyframes fadeIn {
            from { opacity: 0; }
            to { opacity: 1; }
        }
    </style>
</head>
<body>
    <jsp:include page="navbar.jsp" />
        <br><br><br><br><br><br><br>
    <div class="container mt-5">
        <h2 class="text-center">My Policy Details</h2>
       <c:if test="${not empty purchasedPolicies}">
            <table class="table table-bordered table-hover mt-4 policy-table">
                <thead class="table-dark">
                    <tr>
                        <th>Policy ID</th>
                        <th>Policy Name</th>
                        <th>Premium Amount</th>
                        <th>Purchase Date</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="p" items="${purchasedPolicies}">
                        <tr>
                            <td>${p.policyId}</td>
                            <td>${p.policyName}</td>
                            <td>${p.price}</td>
                            <td>${p.purchaseDate}</td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </c:if>

        <c:if test="${empty purchasedpolicies}">
            <div class="alert alert-warning text-center mt-4">
                You have not purchased any policies yet.
            </div>
        </c:if>

        <div class="text-center mt-4">
            <a href="customer.jsp" class="btn btn-secondary">Back to Dashboard</a>
        </div>
    </div>
        <br><br><br><br><br><br><br>
    <jsp:include page="footer.jsp" />
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
