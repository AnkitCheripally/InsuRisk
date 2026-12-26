<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Admin Login</title>
    <style>
        /* Basic styling */
        body {
            font-family: Arial, sans-serif;
            background-color: #f4f4f4;
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 100vh;
            margin: 0;
        }
        .login-container {
            width: 320px;
            padding: 30px;
            background-color: #fff;
            border-radius: 8px;
            box-shadow: 0 8px 16px rgba(0, 0, 0, 0.2);
            text-align: center;
        }
        .login-container h2 {
            color: #333;
            margin-bottom: 20px;
            font-weight: 600;
            font-size: 24px;
        }
        .login-container label {
            font-size: 14px;
            color: #555;
            text-align: left;
            display: block;
            margin-top: 10px;
        }
        .login-container input[type="text"], 
        .login-container input[type="password"] {
            width: 100%;
            padding: 12px;
            margin-top: 8px;
            border: 1px solid #ddd;
            border-radius: 4px;
            box-sizing: border-box;
            font-size: 14px;
        }
        .login-container input[type="submit"] {
            width: 100%;
            padding: 12px;
            background-color: #5cb85c;
            border: none;
            border-radius: 4px;
            color: white;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
            transition: background-color 0.3s;
            margin-top: 20px;
        }
        .login-container input[type="submit"]:hover {
            background-color: #4cae4c;
        }
        .error {
            color: red;
            font-size: 0.9em;
            margin-top: 5px;
            text-align: left;
        }
    </style>
</head>
<body>
    <div class="login-container">
        <h2>Admin Login</h2>
        <form action="./login" method="POST">
            <input type="hidden" name="mode" value="admin">

            <label for="userId">Admin ID:</label>
            <input type="text" id="userId" name="userId" required>
            <div id="userIdError" class="error"><%= request.getAttribute("userIdError") != null ? request.getAttribute("userIdError") : "" %></div>

            <label for="password">Password:</label>
            <input type="password" id="password" name="password" required>
            <div id="passwordError" class="error"><%= request.getAttribute("passwordError") != null ? request.getAttribute("passwordError") : "" %></div>
            <div id="loginError" class="error"><%= request.getAttribute("loginError") != null ? request.getAttribute("loginError") : "" %></div>

            <input type="submit" value="Login">
        </form>
    </div>
</body>
</html>
