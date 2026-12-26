<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Vehicle Insurance - Insurance Application</title>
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
        <h1 class="display-4">Vehicle Insurance</h1>
        <p class="lead">Protect your vehicle with comprehensive coverage. Our vehicle insurance plans ensure you are shielded from unexpected repairs and damages.</p>
        <img src="https://3.bp.blogspot.com/-baeEJ-mbiK0/VRlp8xw3lzI/AAAAAAAABS4/Cqzd1nvHspM/s1600/List-of-best-Car-Auto-Insurance-Companies-in-Pakistan-with-cheap-rates.jpg" alt="Vehicle Insurance" class="img-fluid my-4" />
        
        <p class="important-text">Why Choose Vehicle Insurance?</p>
        <p>Vehicle insurance provides financial protection against accidents, theft, natural disasters, and more, giving you the confidence to enjoy the road ahead.</p>
        
        <p><strong>Key Benefits of Our Vehicle Insurance Plans:</strong></p>
        <ul class="text-start mx-auto" style="max-width: 600px;">
            <li>Comprehensive coverage for both own damage and third-party liability</li>
            <li>Protection against loss due to theft, vandalism, and natural calamities</li>
            <li>Cashless repairs at a wide network of partner garages</li>
            <li>Roadside assistance for emergencies like towing, fuel delivery, and minor repairs</li>
            <li>Affordable premium options to suit different vehicle types and usage</li>
        </ul>
        
        <p class="important-text">Drive with Confidence</p>
        <p>Whether you're commuting or on a long drive, our vehicle insurance provides the coverage you need for peace of mind on the road.</p>
        <a href="login.jsp" class="btn btn-primary btn-lg mt-3">Get Started with Vehicle Insurance</a>
    </div>

    <!-- Include Footer -->
    <jsp:include page="footer.jsp" />

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
