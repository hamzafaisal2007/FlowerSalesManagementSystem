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
    if (request.getAttribute("stockProduct") == null) {
        response.sendRedirect(request.getContextPath() + "/inventory");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Update Stock | FloraGo Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/adminDashboard/css/layout.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/adminDashboard/css/management.css">
</head>
<body>
<jsp:include page="/adminDashboard/layout.jsp">
    <jsp:param name="active" value="inventory"/>
</jsp:include>
<main class="main-content">
    <section class="page-heading">
        <div>
            <p class="eyebrow">STOCK CONTROL</p>
            <h1>Update stock</h1>
            <p class="intro">Change only the available quantity for this product.</p>
        </div>
        <a class="button button-secondary" href="${pageContext.request.contextPath}/inventory">Back to inventory</a>
    </section>

    <c:if test="${not empty stockError}">
        <div class="notice notice-error" role="alert"><c:out value="${stockError}"/></div>
    </c:if>

    <section class="management-panel" aria-labelledby="stock-form-title">
        <div class="panel-heading">
            <div>
                <h2 id="stock-form-title"><c:out value="${stockProduct.name}"/></h2>
                <p>
                    <c:out value="${stockProduct.categoryName}" default="Uncategorized"/>
                    &nbsp;&middot;&nbsp; Current stock: ${stockProduct.stock}
                </p>
            </div>
        </div>
        <form class="stock-form" method="post" action="${pageContext.request.contextPath}/products">
            <input type="hidden" name="csrfToken" value="${csrfToken}">
            <input type="hidden" name="action" value="updateStock">
            <input type="hidden" name="id" value="${stockProduct.id}">
            <div class="field">
                <label for="stock-quantity">Stock quantity</label>
                <input id="stock-quantity"
                       name="stock"
                       type="number"
                       min="0"
                       step="1"
                       required
                       value="<c:out value='${not empty submittedStock ? submittedStock : stockProduct.stock}'/>">
            </div>
            <div class="form-actions">
                <button class="button button-primary" type="submit">Save stock</button>
                <a class="button button-secondary" href="${pageContext.request.contextPath}/inventory">Cancel</a>
            </div>
        </form>
    </section>
</main>
</div>
</body>
</html>
