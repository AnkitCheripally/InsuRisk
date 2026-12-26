<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Home - Insurance Application</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            padding-top: 56px;
        }
        .hero-section {
            background-color: #f8f9fa;
            padding: 50px 0;
            text-align: center;
        }
        .card {
            overflow: hidden;
            transition: transform 0.3s ease;
        }
        .card:hover {
            transform: scale(1.05);
            box-shadow: 0 8px 16px rgba(0, 0, 0, 0.3);
        }
        .learn-more-btn {
    color: #fff;
    background-color: #007bff;
    padding: 10px 20px;
    border: none;
    font-size: 1rem;
    font-weight: bold;
    cursor: pointer;
    transition: transform 0.3s ease;
    animation: rainbow 3s linear infinite; /* Adds the rainbow animation */
}
        .learn-more-btn:hover {
            background-color: #0056b3;
            transform: scale(1.1);
            box-shadow: 0 4px 8px rgba(0, 123, 255, 0.5);
        }
        @keyframes rainbow {
    0% { background-color: #ff0000; }    /* Red */
    16% { background-color: #ff7f00; }   /* Orange */
    33% { background-color: #ffff00; }   /* Yellow */
    50% { background-color: #00ff00; }   /* Green */
    66% { background-color: #0000ff; }   /* Blue */
    83% { background-color: #4b0082; }   /* Indigo */
    100% { background-color: #9400d3; }  /* Violet */
}
        .service-title {
            text-align: center;
            margin-top: 20px;
            font-size: 1.5rem;
        }
    </style>
</head>
<body>
    <!-- Include Navbar -->
    <jsp:include page="navbar.jsp" />

    <!-- Hero Section -->
    <div class="hero-section">
        <div class="container">
            <h1 class="display-4">Welcome to Insurance Management System</h1>
            <p class="lead">Secure your future with our reliable insurance policies. Manage your plans, payments, and policies with ease.</p>
            <a href="login.jsp" class="btn btn-primary btn-lg">Get Started</a>
        </div>
    </div>

    <div class="container mt-5">
        <h2 class="text-center">Our Services</h2>
        <div class="row">
            <!-- Life Insurance Tile -->
            <div class="col-md-4">
                <div class="card mb-4">
                    <img src="https://www.ifse.ca/wp-content/uploads/2018/04/iStock-694457486-2560x1560.jpg" class="card-img-top" alt="Life Insurance">
                    <div class="card-body text-center">
                        <h5 class="service-title">Life Insurance</h5>
                        <p class="card-text">Protect your family's future with our comprehensive life insurance plans.</p>
                        <a href="lifeInsurance.jsp" class="btn learn-more-btn">Learn More</a>
                    </div>
                </div>
            </div>

            <!-- Health Insurance Tile -->
            <div class="col-md-4">
                <div class="card mb-4">
                    <img src="https://thumbor.forbes.com/thumbor/fit-in/900x510/https://www.forbes.com/advisor/in/wp-content/uploads/2021/03/Dhirendra.jpg" class="card-img-top" alt="Health Insurance">
                    <div class="card-body text-center">
                        <h5 class="service-title">Health Insurance</h5>
                        <p class="card-text">Get access to the best healthcare with our affordable health insurance plans.</p>
                        <a href="healthInsurance.jsp" class="btn learn-more-btn">Learn More</a>
                    </div>
                </div>
            </div>

            <!-- Vehicle Insurance Tile -->
            <div class="col-md-4">
                <div class="card mb-4">
                    <img src="https://3.bp.blogspot.com/-baeEJ-mbiK0/VRlp8xw3lzI/AAAAAAAABS4/Cqzd1nvHspM/s1600/List-of-best-Car-Auto-Insurance-Companies-in-Pakistan-with-cheap-rates.jpg" class="card-img-top" alt="Vehicle Insurance">
                    <div class="card-body text-center">
                        <h5 class="service-title">Vehicle Insurance</h5>
                        <p class="card-text">Secure your vehicle with our reliable insurance coverage.</p>
                        <a href="vehicleInsurance.jsp" class="btn learn-more-btn">Learn More</a>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Include Footer -->
    <jsp:include page="footer.jsp" />

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
