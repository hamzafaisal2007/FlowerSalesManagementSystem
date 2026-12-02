<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <title>FloraGo</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
   <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="css/home.css">
</head>
<body>
<div class="fg-header">
    <img src="images/logo.svg" alt="FloraGo" width="64" height="64">
    <div class="fg-brand">
        <a href="${pageContext.request.contextPath}/index.jsp" class="fg-home-link">
            <h1>Flora<span>Go</span></h1>
        </a>
        <p class="fg-tagline">PICK · TAP · GO</p>
    </div>
</div>
<div class="container py-4">
    <button class="btn btn-fg btn-lg">Start order</button>
</div>
</body>
</html>