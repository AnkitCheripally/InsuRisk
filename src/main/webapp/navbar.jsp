<nav class="navbar navbar-expand-lg navbar-dark fixed-top custom-navbar">
    <div class="container-fluid">
        <a class="navbar-brand" href="index.jsp">
            <img src="https://static.vecteezy.com/system/resources/previews/012/068/245/non_2x/insurance-logo-design-vector.jpg" alt="Logo" class="logo" />
            <span class="insurisk-text">InsuRisk Insurance</span>
        </a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav" aria-controls="navbarNav" aria-expanded="false" aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="navbarNav">
            <ul class="navbar-nav ms-auto">
                <li class="nav-item">
                    <a class="nav-link" href="index.jsp">Home</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="login.jsp">Customer Login</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="adminlogin.jsp">Admin Login</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="#contact">Contact Us</a>
                </li>
            </ul>
        </div>
    </div>
</nav>

<!-- Bootstrap CSS and JS links -->
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>

<!-- Custom Styles -->
<style>
    .custom-navbar {
        background: linear-gradient(to bottom, #ffd480, #ff8c00); /* Orange gradient */
        border-radius: 0 0 20px 20px; /* Curved bottom edge */
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15); /* 3D shadow effect */
        padding: 0.8rem 1rem;
    }

    .logo {
        width: 60px;
        height: 60px;
        border-radius: 50%;
        margin-right: 8px;
    }

    .insurisk-text {
        font-size: 32px; /* Increase font size */
        font-weight: bold; /* Make the font bold */
        font-family: 'Poppins', sans-serif; /* Elegant font-family */
        color: blue; /* Dark blue color for the text */
    }

    /* Optional: Link to Google Fonts for a custom font */
    @import url('https://fonts.googleapis.com/css2?family=Poppins:wght@600&display=swap');

    .nav-link {
        color: #003366; /* Dark blue link color */
        font-weight: 600; /* Semi-bold for slightly thicker text */
        transition: transform 0.3s ease, background-color 0.3s ease, box-shadow 0.3s ease;
        border: 2px solid transparent;
        border-radius: 5px;
    }

    .nav-link:hover {
        transform: scale(1.1);
        background-color: #ff8c00;
        box-shadow: 0 4px 8px rgba(0, 0, 0, 0.2);
        border-color: #ffffff;
    }
</style>
