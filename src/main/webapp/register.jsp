<!-- register.jsp -->

<!DOCTYPE html>

<html>

<head>

    <meta charset="UTF-8">

    <title>Customer Registration</title>

    <style>

               body {

            font-family: Arial, sans-serif;

            margin: 0;

            padding: 0;

            background-color: #f4f4f4;

        }

        .login-container {

            width: 300px;

            margin: 100px auto;

            background-color: #fff;

            padding: 20px;

            box-shadow: 0 0 10px rgba(0,0,0,0.1);

        }

        input[type="text"], input[type="password"], input[type="email"]{

            width: 100%;

            padding: 10px;

            margin: 10px 0;

            border: 1px solid #ccc;

            border-radius: 4px;

        }

        input[type="submit"] {

            width: 100%;

            padding: 10px;

            background-color: #5cb85c;

            border: none;

            border-radius: 4px;

            color: white;

            cursor: pointer;

        }

        input[type="submit"]:hover {

            background-color: #4cae4c;

        }

       .error {

            color: red;

            margin-top: 5px;

            font-size: 0.9em;

        }

 

    </style>

    <script>

        function validateRegistrationForm() {

            let isValid = true;

            // Add additional validation if needed

            return isValid;

        }

    </script>

</head>

<body>

    <jsp:include page="navbar.jsp" />

   

    <div class="login-container">

        <h2>Customer Registration</h2>

        <form action="main" method="POST" onsubmit="return validateRegistrationForm();">

            <input type="hidden" name="mode" value="register">

 

            <label for="name">Name:</label>

            <input type="text" id="name" name="name" required>

           

            <label for="mobileNumber">Mobile Number:</label>

            <input type="text" id="mobileNumber" name="mobileNumber" required>

 

            <label for="email">Email:</label>

            <input type="email" id="email" name="email" required>

            

            <label for="panNumber">PAN Number:</label>

            <input type="text" id="panNumber" name="panNumber" required>

           

            <label for="password">Password:</label>

            <input type="password" id="password" name="password" required>

           

            <input type="submit" value="Register">

            <div id="registerError" class="error"><%= request.getAttribute("registerError") != null ? request.getAttribute("registerError") : "" %></div>

        </form>

   </div>

    <jsp:include page="footer.jsp" />

</body>

</html>