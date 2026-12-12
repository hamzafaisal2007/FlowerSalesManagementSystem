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
    <title>Orders | FloraGo Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/adminDashboard/css/layout.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/adminDashboard/css/management.css">
</head>
<body>
<jsp:include page="/adminDashboard/layout.jsp">
    <jsp:param name="active" value="orders"/>
</jsp:include>
<main class="main-content">
    <section class="page-heading">
        <div>
            <p class="eyebrow">CUSTOMER FULFILLMENT</p>
            <h1>Orders</h1>
            <p class="intro">Order activity and fulfillment updates will appear here.</p>
        </div>
    </section>
    <section class="empty-state-panel" aria-labelledby="orders-empty-title">
        <span class="empty-state-icon" aria-hidden="true">&#9635;</span>
        <p class="eyebrow">ORDER MANAGEMENT</p>
        <h2 id="orders-empty-title">Order management is not connected yet</h2>
        <p>This project does not currently have an order data source or fulfillment workflow. Once those are added, this page can show incoming orders and their status.</p>
        <a class="button button-secondary" href="${pageContext.request.contextPath}/adminDashboard">Back to overview</a>
    </section>
</main>
</div>
</body>
</html>
