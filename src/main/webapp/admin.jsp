<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page import="InsurancePolicy.InsurancePolicy,Customer.Customer,java.util.List, DatabaseManager.ExpiredPolicyData, DatabaseManager.DatabaseManagerInterface, DatabaseManager.DatabaseManager" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Admin Dashboard</title>
<style>
    /* Main styling for the table */
    .content h2 {
        color: violet;
        text-align: center;
        font-family: Arial, sans-serif;
    }
    .table {
        width: 90%;
        margin: 20px auto;
        border-collapse: collapse;
        box-shadow: 0px 4px 8px rgba(0, 0, 0, 0.2);
        border-radius: 8px;
        overflow: hidden;
        font-family: Arial, sans-serif;
    }
    .table th, .table td {
        padding: 15px;
        text-align: center;
    }
    .table th {
        background-color: #4CAF50;
        color: black;
        font-weight: bold;
    }
    .table tbody tr {
        background-color: #e6f2ff;
        transition: all 0.3s ease;
    }
    .table tbody tr:hover {
        background-color: #f1f1f1;
    }
    .table td {
        border-bottom: 1px solid #ddd;
    }
    .table a {
        color: #333;
        text-decoration: none;
        padding: 8px 15px;
        display: inline-block;
        border-radius: 4px;
        transition: transform 0.3s, background-color 0.3s;
        margin: 0 5px;
        font-size: 14px;
    }
    .table a:hover {
        background-color: #4CAF50;
        color: #fff;
        transform: scale(1.1);
    }
    /* Floating effect for buttons */
    .table a {
        box-shadow: 0px 4px 6px rgba(0, 0, 0, 0.1);
    }
    .table a:hover {
        box-shadow: 0px 8px 12px rgba(0, 0, 0, 0.2);
    }
</style>
<script>
    function checkForReload() {
        fetch("AdminServlet?checkReload=true")
            .then(response => response.json())
            .then(data => {
                if (data.needReload === "true") {
                    window.location.reload(); // Refresh the page
                }
            })
            .catch(error => console.error("Error checking reload status:", error));
    }

    setInterval(checkForReload, 5000); // Check every 5 seconds
</script>

</head>
<body>

<jsp:include page="navbar.jsp" />
<br>
<br>
<br>
<br>
<br>
<br>
<div class="content">
    <h2>Customer List</h2>
    <table class="table">
        <thead>
            <tr>
                <th>Customer ID</th>
                <th>Name</th>
                <th>Mobile Number</th>
                <th>Email</th>
                <th>PAN Number</th>
            </tr>
        </thead>
        <tbody>
            <c:forEach var="customer" items="${customers}" varStatus="status">
                <tr>
                    <td>${customer.customerId}</td>
                    <td>${customer.name}</td>
                    <td>${customer.mobileNumber}</td>
                    <td>${customer.email}</td>
                    <td>${customer.panNumber}</td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
<br>
<br>
<br><br>
<h2>Expired Policy Purchases</h2>
<table class="table">
    <thead>
        <tr>
            <th>Customer ID</th>
            <th>Customer Name</th>
            <th>Mobile Number</th>
            <th>Policy ID</th>
            <th>Policy Name</th>
            <th>Expiry Date</th>
        </tr>
    </thead>
    <tbody>
        <c:forEach var="expired" items="${expiredPolicies}">
            <tr>
                <td>${expired.customerId}</td>
                <td>${expired.customerName}</td>
                <td>${expired.mobileNumber}</td>
                <td>${expired.policyId}</td>
                <td>${expired.policyName}</td>
                <td>${expired.expiryDate}</td>
            </tr>
        </c:forEach>
    </tbody>
</table>

<br>
<br>
    <h2>Insurance Policies</h2>
            <c:if test="${not empty errorMessage}">
                <div class="alert alert-info" style="color:red;">${errorMessage}</div>
            </c:if>
    <table class="table">
        <thead>
            <tr>
                <th>Policy Id</th>
                <th>Policy Name</th>
                <th>Policy Amount</th>
                <th>Policy Details</th>
                <th colspan="2"><a href="addpolicy.jsp?mode=add" style="background-color:#007bff; color:white;">Add Policy</a></th>
            </tr>
        </thead>
        <tbody>
            <c:forEach var="policy" items="${policies}">
            <tr>
                <td>${policy.policyId}</td>
                <td>${policy.policyName}</td>
                <td>${policy.premiumAmount}</td>
                <td>${policy.coverageDetails}</td>
                <td><a href="./AdminServlet?mode=delete&id=${policy.policyId}" style="background-color:#f44336; color:white;">DELETE</a></td>
                <td><a href="addpolicy.jsp?mode=update&id=${policy.policyId}" style="background-color:#ff9800; color:white;">Edit</a></td>
            </tr>
            </c:forEach>
        </tbody>
    </table>
</div>
<br>
<br><br><br>
<jsp:include page="footer.jsp" />
</body>
</html>
