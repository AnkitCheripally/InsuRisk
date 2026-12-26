<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="InsurancePolicy.InsurancePolicy, DatabaseManager.DatabaseManagerInterface, DatabaseManager.DatabaseManager" %>
<%
    // Policy to edit: supplied by AdminServlet (mode=edit navigation / validation
    // error forward), or loaded here from ?pid= / ?id= as a fallback.
    InsurancePolicy policy = (InsurancePolicy) request.getAttribute("policy");
    if (policy == null) {
        String pidParam = request.getParameter("pid") != null ? request.getParameter("pid") : request.getParameter("id");
        if (pidParam != null) {
            try {
                DatabaseManagerInterface dbManager = new DatabaseManager();
                policy = dbManager.getPolicyById(Integer.parseInt(pidParam));
            } catch (NumberFormatException ignored) { }
        }
    }
    if (policy == null) {
        response.sendRedirect("admin.jsp");
        return;
    }
    // On validation-error forward, AdminServlet sets these attributes; the
    // submitted values are in request parameters, so prefer those below.
    String pnameVal = request.getParameter("pname") != null ? request.getParameter("pname") : policy.getPolicyName();
    String pamountVal = request.getParameter("pamount") != null ? request.getParameter("pamount") : String.valueOf(policy.getPremiumAmount());
    String pdetailsVal = request.getParameter("pdetails") != null ? request.getParameter("pdetails") : policy.getCoverageDetails();
    java.util.function.Function<String,String> esc = s -> s == null ? "" : s.replace("&","&amp;").replace("\"","&quot;").replace("<","&lt;");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Edit Policy</title>
<style>
    body { font-family: Arial, sans-serif; background-color: #f5f5f5; display: flex; align-items: center; justify-content: center; height: 100vh; margin: 0; }
    .form-container { background-color: #fff; padding: 30px; border-radius: 8px; box-shadow: 0px 8px 16px rgba(0,0,0,0.2); max-width: 400px; width: 100%; }
    h2 { text-align: center; color: #333; margin-bottom: 20px; }
    label { display: block; margin-bottom: 5px; font-weight: bold; }
    input[type="text"] { width: 100%; padding: 10px; margin: 10px 0; border: 1px solid #ccc; border-radius: 4px; transition: border-color 0.3s; box-sizing: border-box; }
    input[type="text"]:focus { border-color: #ff9800; }
    .error-message { color: #f44336; font-size: 0.85em; display: none; margin-bottom: 10px; }
    .submit-btn { width: 100%; padding: 12px; background-color: #ff9800; border: none; color: #fff; font-size: 16px; border-radius: 4px; cursor: pointer; transition: background-color 0.3s; }
    .submit-btn:hover { background-color: #e68900; }
    .cancel-link { display: block; text-align: center; margin-top: 12px; color: #555; }
</style>
<script>
    function validateForm() {
        let isValid = true;
        const pname = document.querySelector("input[name='pname']");
        const pamount = document.querySelector("input[name='pamount']");
        const pdetails = document.querySelector("input[name='pdetails']");
        document.querySelectorAll(".error-message").forEach(e => e.style.display = "none");
        if (!pname.value.trim()) { document.getElementById("pname-error").innerText = "Policy Name is required."; document.getElementById("pname-error").style.display = "block"; isValid = false; }
        if (!pamount.value.trim()) { document.getElementById("pamount-error").innerText = "Premium Amount is required."; document.getElementById("pamount-error").style.display = "block"; isValid = false; }
        else if (isNaN(pamount.value) || parseFloat(pamount.value) <= 0) { document.getElementById("pamount-error").innerText = "Enter a valid numeric Premium Amount."; document.getElementById("pamount-error").style.display = "block"; isValid = false; }
        if (!pdetails.value.trim()) { document.getElementById("pdetails-error").innerText = "Coverage Details are required."; document.getElementById("pdetails-error").style.display = "block"; isValid = false; }
        return isValid;
    }
</script>
</head>
<body>
<div class="form-container">
    <h2>Edit Policy</h2>
    <form action="AdminServlet?mode=edit" method="post" onsubmit="return validateForm();">
        <input type="hidden" name="pid" value="<%= policy.getPolicyId() %>">
        <label>Policy ID: <%= policy.getPolicyId() %></label>

        <label for="pname">Policy Name:</label>
        <input type="text" id="pname" name="pname" value="<%= esc.apply(pnameVal) %>">
        <div id="pname-error" class="error-message"><%= request.getAttribute("pnameError") != null ? request.getAttribute("pnameError") : "" %></div>

        <label for="pamount">Premium Amount:</label>
        <input type="text" id="pamount" name="pamount" value="<%= esc.apply(pamountVal) %>">
        <div id="pamount-error" class="error-message"><%= request.getAttribute("pamountError") != null ? request.getAttribute("pamountError") : "" %></div>

        <label for="pdetails">Coverage Details:</label>
        <input type="text" id="pdetails" name="pdetails" value="<%= esc.apply(pdetailsVal) %>">
        <div id="pdetails-error" class="error-message"><%= request.getAttribute("pdetailsError") != null ? request.getAttribute("pdetailsError") : "" %></div>

        <input type="submit" value="Update Policy" class="submit-btn">
    </form>
    <a class="cancel-link" href="admin.jsp">Cancel</a>
</div>
</body>
</html>
