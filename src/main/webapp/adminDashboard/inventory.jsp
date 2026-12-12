<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    if (!"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    if (request.getAttribute("products") == null) {
        response.sendRedirect(request.getContextPath() + "/inventory");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Inventory | FloraGo Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/adminDashboard/css/layout.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/adminDashboard/css/management.css">
</head>
<body>
<jsp:include page="/adminDashboard/layout.jsp">
    <jsp:param name="active" value="inventory"/>
</jsp:include>
<main class="main-content">
    <c:if test="${not empty productNotice}">
        <div class="notice notice-success" role="status"><c:out value="${productNotice}"/></div>
    </c:if>
    <section class="page-heading">
        <div>
            <p class="eyebrow">STOCK CONTROL</p>
            <h1>Inventory</h1>
            <p class="intro">Review current product quantities and update stock without changing product details.</p>
        </div>
        <a class="button button-primary" href="${pageContext.request.contextPath}/products">Manage products</a>
    </section>

    <section class="management-panel" aria-labelledby="inventory-title">
        <div class="panel-heading">
            <div>
                <h2 id="inventory-title">Stock overview</h2>
                <p>${products.size()} products in the catalog. Items at 5 or fewer units are flagged for review.</p>
            </div>
        </div>
        <div class="table-wrap">
            <table class="management-table">
                <thead><tr><th>Product</th><th>Category</th><th>Price</th><th>Quantity</th><th>Stock status</th><th></th></tr></thead>
                <tbody>
                <c:forEach var="product" items="${products}">
                    <tr>
                        <td><strong>${product.name}</strong></td>
                        <td><c:out value="${product.categoryName}" default="Uncategorized"/></td>
                        <td>${product.price}</td>
                        <td>${product.stock}</td>
                        <td>
                            <c:choose>
                                <c:when test="${product.stock le 0}"><span class="status-pill status-inactive">Out of stock</span></c:when>
                                <c:when test="${product.stock le 5}"><span class="status-pill status-low">Low stock</span></c:when>
                                <c:otherwise><span class="status-pill status-active">In stock</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td><a class="table-action" href="${pageContext.request.contextPath}/stock?update=${product.id}">Update stock</a></td>
                    </tr>
                </c:forEach>
                <c:if test="${empty products}">
                    <tr><td class="table-empty" colspan="6">There are no products to track yet. Add products to start managing stock.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </section>
</main>
</div>
</body>
</html>
