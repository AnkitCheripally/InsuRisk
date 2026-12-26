<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>View My Details</title>
    <link rel="stylesheet" href="styles.css">
    <style>
        /* Basic styling for the layout */
        .container {
            width: 50%;
            margin: auto;
            padding: 20px;
            background-color: #f7f7f7;
            border-radius: 10px;
            box-shadow: 0px 0px 10px rgba(0,0,0,0.2);
            font-family: Arial, sans-serif;
        }
        h2 {
            text-align: center;
            color: #333;
        }
        .detail {
            margin: 10px 0;
        }
        .detail label {
            font-weight: bold;
            color: #555;
        }
        .buttons {
            text-align: center;
            margin-top: 20px;
        }
        .button {
            padding: 10px 20px;
            margin: 5px;
            border: none;
            border-radius: 5px;
            color: #fff;
            cursor: pointer;
        }
        .back-button {
            background-color: #6c757d;
        }
        .update-button {
            background-color: #007bff;
        }
    </style>
</head>
<body>

<div class="container">
    <h2>My Details</h2>
    <div class="detail">
        <label>Name:</label> <span>${customer.name}</span>
    </div>
    <div class="detail">
        <label>Mobile Number:</label> <span>${customer.mobileNumber}</span>
    </div>
    <div class="detail">
        <label>Email:</label> <span>${customer.email}</span>
    </div>
    <div class="detail">
        <label>PAN Number:</label> <span>${customer.panNumber}</span>
    </div>
    <div class="detail">
        <label>My Policy ID:</label> <span>${customer.policyId}</span>
    </div>

    <div class="buttons">
        <button class="button back-button" onclick="window.location.href='customer.jsp'">Back</button>
        <button class="button update-button" onclick="window.location.href='updatecustomerinfo.jsp'">Update My Information</button>
    </div>
</div>

</body>
</html>
