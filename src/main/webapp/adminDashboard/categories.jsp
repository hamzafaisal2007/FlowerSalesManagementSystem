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
    if (request.getAttribute("categories") == null || request.getAttribute("csrfToken") == null) {
        response.sendRedirect(request.getContextPath() + "/categories");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Categories | FloraGo Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/adminDashboard/css/layout.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/adminDashboard/css/management.css">
</head>
<body>
<jsp:include page="/adminDashboard/layout.jsp">
    <jsp:param name="active" value="categories"/>
</jsp:include>
<main class="main-content">
    <section class="page-heading">
        <div>
            <p class="eyebrow">CATALOG ORGANIZATION</p>
            <h1>Categories</h1>
            <p class="intro">Keep your flower collection easy to browse and well organized.</p>
        </div>
        <span class="page-count"><strong>${categories.size()}</strong> categories</span>
    </section>

    <c:if test="${not empty message}">
        <div class="notice notice-${messageType}" role="status"><c:out value="${message}"/></div>
    </c:if>

    <section class="management-panel" aria-labelledby="category-tools">
        <div class="panel-heading">
            <div>
                <h2 id="category-tools">Your categories</h2>
                <p>Search existing categories or add a new one.</p>
            </div>
            <form class="search-form" method="get" action="${pageContext.request.contextPath}/categories">
                <label class="sr-only" for="category-search">Search categories</label>
                <input id="category-search" type="search" name="q" value="<c:out value='${keyword}'/>" placeholder="Search categories">
                <button class="button button-secondary" type="submit">Search</button>
            </form>
        </div>

        <form class="inline-create-form" method="post" action="${pageContext.request.contextPath}/categories">
            <input type="hidden" name="csrfToken" value="${csrfToken}">
            <input type="hidden" name="action" value="add">
            <input type="hidden" name="q" value="<c:out value='${keyword}'/>">
            <div class="field">
                <label for="category-name">Category name</label>
                <input id="category-name" name="name" maxlength="100" required placeholder="e.g. Seasonal bouquets">
            </div>
            <div class="field field-sort">
                <label for="category-order">Sort order</label>
                <input id="category-order" name="sortOrder" type="number" min="0" value="0">
            </div>
            <label class="check-field"><input type="checkbox" name="addOn" value="true"> Add-on category</label>
            <button class="button button-primary" type="submit">Add category</button>
        </form>

        <div class="table-wrap">
            <table class="management-table">
                <thead>
                <tr><th>Category</th><th>Type</th><th>Sort order</th><th>Status</th><th>Actions</th></tr>
                </thead>
                <tbody>
                <c:forEach var="category" items="${categories}">
                    <tr>
                        <td><strong><c:out value="${category.name}"/></strong></td>
                        <td><c:choose><c:when test="${category.addOn}">Add-on</c:when><c:otherwise>Standard</c:otherwise></c:choose></td>
                        <td>${category.sortOrder}</td>
                        <td><span class="status-pill ${category.active ? 'status-active' : 'status-inactive'}"><c:choose><c:when test="${category.active}">Active</c:when><c:otherwise>Inactive</c:otherwise></c:choose></span></td>
                        <td>
                            <div class="row-actions">
                                <form method="post" action="${pageContext.request.contextPath}/categories">
                                    <input type="hidden" name="csrfToken" value="${csrfToken}">
                                    <input type="hidden" name="action" value="toggleStatus">
                                    <input type="hidden" name="categoryId" value="${category.id}">
                                    <input type="hidden" name="q" value="<c:out value='${keyword}'/>">
                                    <button class="table-action" type="submit"><c:choose><c:when test="${category.active}">Disable</c:when><c:otherwise>Enable</c:otherwise></c:choose></button>
                                </form>
                                <form method="post" action="${pageContext.request.contextPath}/categories"
                                      onsubmit="return confirm('Delete this category? Products in this category will keep their existing category assignment.');">
                                    <input type="hidden" name="csrfToken" value="${csrfToken}">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="categoryId" value="${category.id}">
                                    <input type="hidden" name="q" value="<c:out value='${keyword}'/>">
                                    <button class="table-action table-action-danger" type="submit">Delete</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty categories}">
                    <tr><td class="table-empty" colspan="5">No categories match your search yet. Add one above to get started.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </section>
</main>
</div>
</body>
</html>
