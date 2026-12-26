<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    <%@ page import="Customer.Customer" %>
<!-- registerSuccessful.jsp -->
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Registration Successful</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f9f9f9;
            margin: 0;
            padding: 0;
        }
        .container {
            width: 300px;
            margin: 100px auto;
            background-color: #fff;
            padding: 20px;
            box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
            text-align: center;
        }
        .button {
            display: inline-block;
            padding: 10px 20px;
            background-color: #5cb85c;
            color: white;
            text-decoration: none;
            border-radius: 4px;
            cursor: pointer;
        }
        .button:hover {
            background-color: #4cae4c;
        }
    </style>
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <div class="container">
        <h2>Registration Successful!</h2>
        <p>Thank you for registering, <strong><%= ((Customer) request.getAttribute("customer")).getName() %></strong>.</p>
        <p>Your Customer ID is: <strong><%= ((Customer) request.getAttribute("customer")).getCustomerId() %></strong></p>
        <p>Please remember this Customer ID for future logins.</p>
        
        <a href="login.jsp" class="button">Back to Login</a>
    </div>

    <jsp:include page="footer.jsp" />
</body>
</html>
