<style>
/* Sticky Footer Styles */
html, body {
    height: 100%;
    margin: 0;
}

body {
    display: flex;
    flex-direction: column;
}

.main-content {
    flex: 1; /* This pushes the footer down if content is short */
}

.footer {
    background: linear-gradient(to bottom, #b2fab4, #66bb6a); /* Light green gradient */
    color: black; /* Black text color */
    padding: 10px;
    text-align: center;
}
</style>

<footer class="footer text-center py-3" id="contact">
    <div class="container">
        <p>InsuRisk — an open-source B.Tech major project by Ankit Cheripally</p>
        <p>Contact: please open an issue on the GitHub repository</p>
    </div>
</footer>
