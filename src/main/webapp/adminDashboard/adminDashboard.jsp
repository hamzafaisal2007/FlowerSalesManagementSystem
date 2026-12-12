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
    <title>Admin Dashboard | FloraGo</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/adminDashboard/css/layout.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/adminDashboard/css/adminDashboard.css">
</head>
<body>
<jsp:include page="/adminDashboard/layout.jsp">
    <jsp:param name="active" value="overview"/>
</jsp:include>
    <main class="main-content" id="overview">
        <div class="page-heading">
            <div>
                <p class="eyebrow">FLORAGO STORE MANAGEMENT</p>
                <h1>Admin dashboard</h1>
                <p class="intro">Everything you need to keep your flower shop blooming.</p>
            </div>
            <span class="today"><span class="status-dot"></span> Store is open</span>
        </div>

        <section class="summary" aria-label="Store summary">
            <div class="summary-card">
                <span class="summary-icon pink">♡</span>
                <div><p>ORDERS</p><strong>Order tools coming soon</strong></div>
            </div>
            <div class="summary-card">
                <span class="summary-icon amber">!</span>
                <div><p>INVENTORY</p><strong>Check restock needs</strong></div>
            </div>
        </section>

        <section class="controls-section" aria-labelledby="controls-title">
            <div class="section-heading">
                <div>
                    <h2 id="controls-title">Manage your store</h2>
                    <p>Choose an area to view and manage.</p>
                </div>
                <span class="control-count">6 management areas</span>
            </div>

            <div class="control-grid">
                <article class="control-card" id="categories">
                    <span class="card-icon lavender">▦</span>
                    <span class="card-arrow" aria-hidden="true">↗</span>
                    <h3>Categories</h3>
                    <p>Organize your catalog and manage the categories shown throughout the store.</p>
                    <a class="card-action" href="${pageContext.request.contextPath}/categories">Manage categories <span aria-hidden="true">→</span></a>
                </article>
                <article class="control-card" id="products">
                    <span class="card-icon lavender">❀</span>
                    <span class="card-arrow" aria-hidden="true">↗</span>
                    <h3>Products</h3>
                    <p>Update product details, pricing, and the items available in your collection.</p>
                    <a class="card-action" href="${pageContext.request.contextPath}/products">Manage products <span aria-hidden="true">→</span></a>
                </article>
                <article class="control-card" id="inventory">
                    <span class="card-icon sage">▤</span>
                    <span class="card-arrow" aria-hidden="true">↗</span>
                    <h3>Inventory</h3>
                    <p>Track flower and supply quantities and review items running low.</p>
                    <a class="card-action" href="${pageContext.request.contextPath}/inventory">View inventory <span aria-hidden="true">→</span></a>
                </article>
                <article class="control-card" id="orders">
                    <span class="card-icon peach">📦</span>
                    <span class="card-arrow" aria-hidden="true">↗</span>
                    <h3>Orders</h3>
                    <p>Order storage and fulfillment tools are not connected yet.</p>
                    <a class="card-action" href="${pageContext.request.contextPath}/adminDashboard/orders.jsp">Manage orders <span aria-hidden="true">→</span></a>
                </article>
                <article class="control-card" id="staff">
                    <span class="card-icon butter">♧</span>
                    <span class="card-arrow" aria-hidden="true">↗</span>
                    <h3>Staff accounts</h3>
                    <p>Staff sign-in works; account administration is not connected yet.</p>
                    <a class="card-action" href="${pageContext.request.contextPath}/adminDashboard/accounts.jsp">Manage staff <span aria-hidden="true">→</span></a>
                </article>
                <article class="control-card" id="reports">
                    <span class="card-icon mint">▥</span>
                    <span class="card-arrow" aria-hidden="true">↗</span>
                    <h3>Sales reports</h3>
                    <p>Sales reporting is not connected to a data source yet.</p>
                    <span class="card-action">Coming soon</span>
                </article>
            </div>

        </section>
        <footer class="page-footer">FloraGo Admin <span>·</span> Tap. Pick. Bloom.</footer>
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
