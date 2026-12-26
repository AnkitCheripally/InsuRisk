<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Life Insurance - Insurance Application</title>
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
        <h1 class="display-4">Life Insurance</h1>
        <p class="lead">Life insurance is essential to secure your family's future. It provides financial support in difficult times, covering expenses and ensuring a stable future.</p>
        <img src="https://www.ifse.ca/wp-content/uploads/2018/04/iStock-694457486-2560x1560.jpg" alt="Life Insurance" class="img-fluid my-4" />
        <p class="important-text">Why Choose Life Insurance?</p>
        <p>Life insurance offers essential financial protection for your loved ones in case of the unexpected, providing peace of mind knowing they will be taken care of even when you're not around.</p>
        <p><strong>Key Benefits of Our Life Insurance Plans:</strong></p>
        <ul class="text-start mx-auto" style="max-width: 600px;">
          <li>Comprehensive coverage for your family’s financial security in the event of your passing</li>
          <li>Flexible plans tailored to your specific needs, whether term or whole life insurance</li>
          <li>Options for additional coverage, such as critical illness, disability, or accidental death benefits</li>
          <li>Affordable premiums with coverage that grows over time</li>
          <li>Tax benefits on premiums and payouts, ensuring long-term financial advantages</li>
        </ul>

        <p class="important-text">Protect Your Loved Ones and Their Future</p>
        <p>Our life insurance plans give you the confidence that your family’s future is secure, providing them with financial stability and allowing you to live life fully without worries about what might happen tomorrow.</p>

        <a href="login.jsp" class="btn btn-primary btn-lg mt-3">Get Started with Life Insurance</a>
    </div>

    <!-- Include Footer -->
    <jsp:include page="footer.jsp" />

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
