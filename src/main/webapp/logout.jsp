<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="javax.servlet.http.Cookie" %>
<%@ page import="javax.servlet.http.HttpSession" %>

<%
    // Invalidate the current session
    HttpSession session1 = request.getSession(false);
    if (session1 != null) {
        session1.invalidate(); // Invalidate session
    }

    // Set a cookie to indicate the user is logged out and expire it immediately
    javax.servlet.http.Cookie logoutCookie = new javax.servlet.http.Cookie("loggedIn", "false");
    logoutCookie.setMaxAge(0); // Immediately invalidate the cookie
    response.addCookie(logoutCookie);

    // Ensure that any cached pages cannot be shown after logout
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate"); // HTTP 1.1
    response.setHeader("Pragma", "no-cache"); // HTTP 1.0
    response.setDateHeader("Expires", 0); // Prevent caching
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Logged Out</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <jsp:include page="navbar.jsp" />
    <br>
    <br>
    <br>
    <br>
    <div class="container mt-5 text-center">
        <h2>You have been logged out.</h2>
        <br>
        <br>
        <br>
        <br>
        <p><a href="login.jsp" class="btn btn-primary">Login Again</a></p>
    </div>
    <br>
    <br>
    <br>
    <br>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <jsp:include page="footer.jsp" />
</body>
</html>
