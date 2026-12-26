<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="InsurancePolicy.InsurancePolicy, DatabaseManager.DatabaseManagerInterface, DatabaseManager.DatabaseManager" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Add New Policy</title>
<style>
    /* General styling */
    body {
        font-family: Arial, sans-serif;
        background-color: #f5f5f5;
        display: flex;
        align-items: center;
        justify-content: center;
        height: 100vh;
        margin: 0;
    }

    /* Form styling */
    .form-container {
        background-color: #fff;
        padding: 30px;
        border-radius: 8px;
        box-shadow: 0px 8px 16px rgba(0, 0, 0, 0.2);
        max-width: 400px;
        width: 100%;
        animation: fadeIn 1s ease;
    }
    
    h2 {
        text-align: center;
        color: #333;
        margin-bottom: 20px;
    }
    
    label {
        display: block;
        margin-bottom: 5px;
        font-weight: bold;
    }

    input[type="text"] {
        width: 100%;
        padding: 10px;
        margin: 10px 0;
        border: 1px solid #ccc;
        border-radius: 4px;
        transition: border-color 0.3s;
    }

    input[type="text"]:focus {
        border-color: #4CAF50;
    }

    .error-message {
        color: #f44336;
        font-size: 0.85em;
        display: none;
    }

    .submit-btn {
        width: 100%;
        padding: 12px;
        background-color: #4CAF50;
        border: none;
        color: #fff;
        font-size: 16px;
        border-radius: 4px;
        cursor: pointer;
        transition: background-color 0.3s;
    }

    .submit-btn:hover {
        background-color: #45a049;
    }

    /* Fade-in animation */
    @keyframes fadeIn {
        from {
            opacity: 0;
            transform: translateY(-10px);
        }
        to {
            opacity: 1;
            transform: translateY(0);
        }
    }
</style>
    <script>
        function validateForm() {
            let isValid = true;

            // Get form inputs
            const pname = document.querySelector("input[name='pname']");
            const pamount = document.querySelector("input[name='pamount']");
            const pdetails = document.querySelector("input[name='pdetails']");

            // Reset error messages
            document.getElementById("pname-error").style.display = "none";
            document.getElementById("pamount-error").style.display = "none";
            document.getElementById("pdetails-error").style.display = "none";

            // Policy Name validation
            if (!pname.value.trim()) {
                document.getElementById("pname-error").innerText = "Policy Name is required.";
                document.getElementById("pname-error").style.display = "block";
                isValid = false;
            }

            // Premium Amount validation
            if (!pamount.value.trim()) {
                document.getElementById("pamount-error").innerText = "Premium Amount is required.";
                document.getElementById("pamount-error").style.display = "block";
                isValid = false;
            } else if (isNaN(pamount.value) || parseFloat(pamount.value) <= 0) {
                document.getElementById("pamount-error").innerText = "Enter a valid numeric Premium Amount.";
                document.getElementById("pamount-error").style.display = "block";
                isValid = false;
            }

            // Coverage Details validation
            if (!pdetails.value.trim()) {
                document.getElementById("pdetails-error").innerText = "Coverage Details are required.";
                document.getElementById("pdetails-error").style.display = "block";
                isValid = false;
            }

            return isValid;
        }
    </script>
</head>
<body>
<div class="form-container">
    <h2><%= "update".equals(request.getParameter("mode")) ? "Update Policy" : "Add New Policy" %></h2>
    <form action="AdminServlet?mode=<%= "update".equals(request.getParameter("mode")) ? "edit" : "add" %>" method="post" onsubmit="return validateForm();">
        <% 
            // Check if we are updating an existing policy and retrieve it if so
            InsurancePolicy policy = null;
            if ("update".equals(request.getParameter("mode"))) {
                int id = Integer.parseInt(request.getParameter("id"));
                DatabaseManagerInterface dbManager = new DatabaseManager();
                policy = dbManager.getPolicyById(id);
        %>
            <input type="hidden" name="pid" value="<%= id %>">
            <label>Policy ID: <%= id %></label>
        <% 
            } 
        %>
        
        <label for="pname">Enter Policy Name:</label>
        <input type="text" name="pname" value="<%= "update".equals(request.getParameter("mode")) ? policy.getPolicyName() : "" %>">
        <div id="pname-error" class="error-message"></div>

        <label for="pamount">Enter Policy Amount:</label>
        <input type="text" name="pamount" value="<%= "update".equals(request.getParameter("mode")) ? policy.getPremiumAmount() : "" %>">
        <div id="pamount-error" class="error-message"></div>

        <label for="pdetails">Enter Policy Details:</label>
        <input type="text" name="pdetails" value="<%= "update".equals(request.getParameter("mode")) ? policy.getCoverageDetails() : "" %>">
        <div id="pdetails-error" class="error-message"></div>

        <input type="submit" value="<%= "update".equals(request.getParameter("mode")) ? "Update" : "Register" %>" class="submit-btn">
    </form>
</div>
</body>
</html>
