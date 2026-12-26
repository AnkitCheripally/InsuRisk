<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Customer Login</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 0;
            padding: 0;
            background-color: #f4f4f4;
            display: flex;
            align-items: center;
            justify-content: center;
            height: 100vh;
        }
        .login-container {
            width: 350px;
            background-color: #fff;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 0 15px rgba(0, 0, 0, 0.2);
            text-align: center;
        }
        h2 {
            margin-bottom: 20px;
            color: #333;
        }
        label {
            display: block;
            margin: 10px 0 5px;
            color: #555;
            text-align: left;
        }
        input[type="text"], input[type="password"] {
            width: 100%;
            padding: 10px;
            margin-bottom: 10px;
            border: 1px solid #ccc;
            border-radius: 4px;
            font-size: 1em;
        }
        input[type="submit"], .register-btn {
            width: 100%;
            padding: 10px;
            margin-top: 10px;
            background-color: #5cb85c;
            border: none;
            border-radius: 4px;
            color: white;
            cursor: pointer;
            font-size: 1em;
            font-weight: bold;
        }
        input[type="submit"]:hover {
            background-color: #4cae4c;
        }
        .register-btn {
            background-color: #0275d8;
            margin-top: 5px;
        }
        .register-btn:hover {
            background-color: #025aa5;
        }
        .error {
            color: red;
            font-size: 0.9em;
            margin-top: -5px;
            margin-bottom: 10px;
            text-align: left;
        }
        .note {
            font-size: 0.9em;
            color: #666;
            text-align: left;
            margin-bottom: 10px;
        }
    </style>
</head>
<body>
    <jsp:include page="navbar.jsp" />
    <div class="login-container">
    <br><br><br><br><br><br><br>
        <h2>Customer Login</h2>
        <form action="./login" method="POST">
            <input type="hidden" name="mode" value="customer">
            
            <label for="userId">Customer ID:</label>
            <input type="text" id="userId" name="userId">
            <div id="userIdError" class="error"><%= request.getAttribute("userIdError") != null ? request.getAttribute("userIdError") : "" %></div>

            <label for="email">Email ID:</label>
            <input type="text" id="email" name="email">
            <div id="emailError" class="error"><%= request.getAttribute("emailError") != null ? request.getAttribute("emailError") : "" %></div>

            <p class="note">* You can login with either Customer ID or Email ID.</p>

            <label for="password">Password:</label>
            <input type="password" id="password" name="password" required>
            <div id="passwordError" class="error"><%= request.getAttribute("passwordError") != null ? request.getAttribute("passwordError") : "" %></div>
            <div id="loginError" class="error"><%= request.getAttribute("loginError") != null ? request.getAttribute("loginError") : "" %></div>

            <input type="submit" value="Login">
            <button type="button" class="register-btn" onclick="window.location.href='register.jsp'">Register as New Customer</button>
        </form>
    </div>
        <jsp:include page="footer.jsp" />
</body>
</html>
