<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Shop | FloraGo</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/basicLayout.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/product-catalog.css">
</head>
<body>
<header class="catalog-header">
    <a class="brand" href="${pageContext.request.contextPath}/" aria-label="FloraGo home">
        <img src="${pageContext.request.contextPath}/images/logo.svg" alt="" width="52" height="52">
        <span class="brand-copy">
            <strong>Flora<span>Go</span></strong>
            <small>Tap. Pick. Bloom.</small>
        </span>
    </a>
    <nav aria-label="Shop navigation">
        <a href="${pageContext.request.contextPath}/">Home</a>
        <a href="${pageContext.request.contextPath}/login">Sign in</a>
    </nav>
</header>

<main class="catalog-main">
    <div class="catalog-heading">
        <p class="catalog-eyebrow">THE FLORA GO SHOP</p>
        <h1>Fresh flowers for every moment</h1>
        <p>Explore our collection and find the perfect bloom.</p>
    </div>

    <section class="catalog-grid" aria-label="Flower catalog">
        <c:choose>
            <c:when test="${not empty products}">
                <c:forEach var="product" items="${products}">
                    <article class="product-card">
                        <div class="product-art">
                            <c:choose>
                                <c:when test="${not empty product.imagePath}">
                                    <img class="product-image"
                                         src="${pageContext.request.contextPath}/${product.imagePath}"
                                         alt="${product.name}">
                                </c:when>
                                <c:otherwise>
                                    <div class="flower-illustration" aria-label="${product.name}"></div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <div class="product-info">
                            <div class="product-copy">
                                <span class="product-category">${product.categoryName}</span>
                                <h2>${product.name}</h2>
                                <p>${product.description}</p>
                            </div>
                            <strong class="product-price">${product.price}</strong>
                        </div>
                    </article>
                </c:forEach>
            </c:when>
            <c:otherwise>
                <p class="catalog-empty">There are no flowers in the shop right now. Please check back soon.</p>
            </c:otherwise>
        </c:choose>
    </section>
</main>
</body>
</html>
