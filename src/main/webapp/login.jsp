<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Admin Login - FloraGo</title>

    <!-- Page stylesheet -->
    <link rel="stylesheet" href="css/login.css">
</head>
<body>
    <!-- Main login layout -->
    <main class="login-page">

        <!-- Left side image area. Replace this with a real image later. -->
        <section class="welcome-panel" aria-label="Welcome section">
            <!-- Change this div to an img element or background image when ready -->
            <div class="image-placeholder" role="img" aria-label="Admin login image placeholder"></div>

            <div class="welcome-content">
                <img src="images/logo.svg" alt="FloraGo logo" class="welcome-logo">
                <h1>Welcome To<br>FloraGo</h1>
                <p>Flower Sales Management System</p>
            </div>
        </section>

        <!-- Right side login card -->
        <section class="form-panel" aria-label="Admin login form">
            <div class="login-card">
                <h2>Sign In</h2>
                <p class="login-subtitle">FloraGo - Admin Portal</p>

                <!-- Show validation or login errors returned by the server -->
                <% if (request.getAttribute("errorMessage") != null) { %>
                    <p class="login-error" role="alert">
                        <%= request.getAttribute("errorMessage") %>
                    </p>
                <% } %>

                <!-- Login form -->
                <form action="${pageContext.request.contextPath}/login" method="post">
                    <!-- Username field -->
                    <div class="form-group">
                        <label for="username">Username</label>
                        <input type="text" id="username" name="username"
                                                             value="${param.username}" placeholder="Enter your username" required>
                    </div>

                    <!-- Password field -->
                    <div class="form-group">
                        <label for="password">Password</label>
                        <input type="password" id="password" name="password"
                               placeholder="Enter your password" required>
                    </div>


                    <!-- Submit button -->
                    <button type="submit" class="login-button">SIGN IN</button>

                </form>
            </div>
        </section>

    </main>
    <script>
        window.addEventListener("pageshow", function (event) {
            if (event.persisted) {
                window.location.reload();
            }
        });
    </script>
</body>
</html>