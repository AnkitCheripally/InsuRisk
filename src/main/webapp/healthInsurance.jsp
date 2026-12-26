<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Health Insurance - Insurance Application</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        .content-section {
            padding: 50px 0;
            text-align: center;
        }
        .important-text {
            font-weight: bold;
            color: #007bff;
        }
    </style>
</head>
<body>
    <!-- Include Navbar -->
    <jsp:include page="navbar.jsp" />

    <div class="container content-section">
        <br><br>
        <h1 class="display-4">Health Insurance</h1>
        <p class="lead">Ensure access to quality healthcare without the financial burden. Our health insurance plans help you stay protected against medical expenses.</p>
        <img src="https://thumbor.forbes.com/thumbor/fit-in/900x510/https://www.forbes.com/advisor/in/wp-content/uploads/2021/03/Dhirendra.jpg" alt="Health Insurance" class="img-fluid my-4" />
        
        <p class="important-text">Why Choose Health Insurance?</p>
        <p>Health insurance provides crucial support for medical emergencies, routine check-ups, and hospitalizations, ensuring that you and your loved ones can focus on recovery without worrying about costs.</p>
        
        <p><strong>Key Benefits of Our Health Insurance Plans:</strong></p>
        <ul class="text-start mx-auto" style="max-width: 600px;">
            <li>Access to a wide network of quality hospitals and healthcare providers</li>
            <li>Comprehensive coverage for surgeries, treatments, and diagnostic tests</li>
            <li>Options for cashless claims to simplify your healthcare journey</li>
            <li>Coverage for pre-existing conditions, maternity, and post-hospitalization expenses</li>
            <li>Affordable plans tailored to meet individual and family needs</li>
        </ul>
        
        <p class="important-text">Secure Health for You and Your Family</p>
        <p>Our health insurance plans ensure you have the support you need when it matters most, giving you peace of mind to enjoy life without health worries.</p>
        <a href="login.jsp" class="btn btn-primary btn-lg mt-3">Get Started with Health Insurance</a>
    </div>

    <!-- Include Footer -->
    <jsp:include page="footer.jsp" />

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
