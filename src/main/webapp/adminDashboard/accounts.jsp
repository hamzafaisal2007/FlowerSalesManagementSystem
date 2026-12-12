<%@ page contentType="text/html;charset=UTF-8" %>
<%
    response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    if (!"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Staff Accounts | FloraGo Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/adminDashboard/css/layout.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/adminDashboard/css/management.css">
</head>
<body>
<jsp:include page="/adminDashboard/layout.jsp">
    <jsp:param name="active" value="accounts"/>
</jsp:include>
<main class="main-content">
    <section class="page-heading">
        <div>
            <p class="eyebrow">TEAM ACCESS</p>
            <h1>Staff accounts</h1>
            <p class="intro">Manage the people who help keep your flower shop running.</p>
        </div>
    </section>
    <section class="empty-state-panel" aria-labelledby="accounts-empty-title">
        <span class="empty-state-icon" aria-hidden="true">&#9827;</span>
        <p class="eyebrow">TEAM MANAGEMENT</p>
        <h2 id="accounts-empty-title">Staff account management is not connected yet</h2>
        <p>Staff sign-in is available, but this project does not currently provide an admin workflow for listing, creating, or updating staff accounts.</p>
        <a class="button button-secondary" href="${pageContext.request.contextPath}/adminDashboard">Back to overview</a>
    </section>
</main>
</div>
</body>
</html>
