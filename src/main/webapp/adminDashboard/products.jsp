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
    if (request.getAttribute("products") == null || request.getAttribute("categories") == null
            || request.getAttribute("csrfToken") == null) {
        response.sendRedirect(request.getContextPath() + "/products");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Products | FloraGo Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/adminDashboard/css/layout.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/adminDashboard/css/management.css">
</head>
<body>
<jsp:include page="/adminDashboard/layout.jsp">
    <jsp:param name="active" value="products"/>
</jsp:include>
<main class="main-content">
    <section class="page-heading">
        <div>
            <p class="eyebrow">CATALOG MANAGEMENT</p>
            <h1>Products</h1>
            <p class="intro">Maintain the products, prices, and stock shown in your flower collection.</p>
        </div>
        <a class="button button-primary" href="${pageContext.request.contextPath}/products?add=1#product-form">Add product</a>
    </section>

    <c:if test="${not empty productNotice}">
        <div class="notice notice-success" role="status"><c:out value="${productNotice}"/></div>
    </c:if>
    <c:if test="${not empty productError}">
        <div class="notice notice-error" role="alert"><c:out value="${productError}"/></div>
    </c:if>

    <c:if test="${showProductForm or not empty editProduct or (not empty productError and param.action ne 'delete')}">
        <section class="management-panel product-form-panel" id="product-form" aria-labelledby="product-form-title">
            <div class="panel-heading">
                <div>
                    <h2 id="product-form-title"><c:choose><c:when test="${not empty editProduct or param.action eq 'update'}">Edit product</c:when><c:otherwise>Add a product</c:otherwise></c:choose></h2>
                    <p>Product name, description, price, category, and stock are required.</p>
                </div>
                <a class="text-link" href="${pageContext.request.contextPath}/products">Cancel</a>
            </div>
            <form class="product-form" method="post" action="${pageContext.request.contextPath}/products">
                <input type="hidden" name="csrfToken" value="${csrfToken}">
                <c:choose>
                    <c:when test="${not empty editProduct or param.action eq 'update'}">
                        <input type="hidden" name="action" value="update">
                        <input type="hidden" name="id" value="${not empty productError ? param.id : editProduct.id}">
                    </c:when>
                    <c:otherwise><input type="hidden" name="action" value="add"></c:otherwise>
                </c:choose>
                <div class="field">
                    <label for="product-name">Product name</label>
                    <input id="product-name" name="name" maxlength="160" required value="<c:out value='${not empty productError ? param.name : editProduct.name}'/>">
                </div>
                <div class="field">
                    <label for="product-category">Category</label>
                    <select id="product-category" name="category_id" required>
                        <option value="">Choose a category</option>
                        <c:forEach var="category" items="${categories}">
                            <option value="${category.id}" <c:if test="${not empty productError ? category.id eq param.category_id : category.id eq editProduct.categoryId}">selected</c:if>><c:out value="${category.name}"/></option>
                        </c:forEach>
                    </select>
                </div>
                <div class="field field-wide">
                    <label for="product-description">Description</label>
                    <textarea id="product-description" name="description" rows="3" maxlength="1000" required><c:out value="${not empty productError ? param.description : editProduct.description}"/></textarea>
                </div>
                <div class="field">
                    <label for="product-price">Price</label>
                    <input id="product-price" name="price" type="number" min="0" step="0.01" required value="<c:out value='${not empty productError ? param.price : editProduct.price}'/>">
                </div>
                <div class="field">
                    <label for="product-stock">Stock quantity</label>
                    <input id="product-stock" name="stock" type="number" min="0" step="1" required value="<c:out value='${not empty productError ? param.stock : editProduct.stock}'/>">
                </div>
                <div class="field field-wide">
                    <label for="product-image">Image path <span class="field-hint">Optional</span></label>
                    <input id="product-image" name="image_path" maxlength="500" value="<c:out value='${not empty productError ? param.image_path : editProduct.imagePath}'/>" placeholder="images/products/flower.jpg">
                </div>
                <div class="form-actions">
                    <button class="button button-primary" type="submit"><c:choose><c:when test="${not empty editProduct or param.action eq 'update'}">Save changes</c:when><c:otherwise>Create product</c:otherwise></c:choose></button>
                    <a class="button button-secondary" href="${pageContext.request.contextPath}/products">Cancel</a>
                </div>
            </form>
        </section>
    </c:if>

    <section class="management-panel" aria-labelledby="products-table-title">
        <div class="panel-heading">
            <div>
                <h2 id="products-table-title">Product catalog</h2>
                <p>${products.size()} products</p>
            </div>
        </div>
        <div class="table-wrap">
            <table class="management-table">
                <thead><tr><th>Product</th><th>Category</th><th>Price</th><th>Stock</th><th>Actions</th></tr></thead>
                <tbody>
                <c:forEach var="product" items="${products}">
                    <tr>
                        <td><strong><c:out value="${product.name}"/></strong><small class="table-subtext"><c:out value="${product.description}"/></small></td>
                        <td><c:out value="${product.categoryName}" default="Uncategorized"/></td>
                        <td><c:out value="${product.price}"/></td>
                        <td>${product.stock}</td>
                        <td>
                            <div class="row-actions">
                                <a class="table-action" href="${pageContext.request.contextPath}/products?edit=${product.id}#product-form">Edit</a>
                                <form method="post" action="${pageContext.request.contextPath}/products">
                                    <input type="hidden" name="csrfToken" value="${csrfToken}">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="id" value="${product.id}">
                                    <button class="table-action table-action-danger" type="submit">Remove</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty products}">
                    <tr><td class="table-empty" colspan="5">Your catalog is empty. Add a product to get started.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </section>
</main>
</div>
</body>
</html>
