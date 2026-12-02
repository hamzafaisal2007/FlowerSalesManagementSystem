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
    <link rel="stylesheet" href="css/adminDashboard.css">
</head>
<body>
<header class="topbar">
    <a class="brand" href="${pageContext.request.contextPath}/index.jsp" aria-label="FloraGo home">
        <img src="images/logo.svg" alt="" width="52" height="52">
        <span class="brand-copy">
            <strong>Flora<span>Go</span></strong>
            <small>ADMIN CONSOLE</small>
        </span>
    </a>
    <div class="topbar-right">
        <span class="welcome">Welcome, <strong>${sessionScope.fullName}</strong></span>
        <span class="admin-badge"><span class="status-dot"></span> Administrator</span>
        <form action="${pageContext.request.contextPath}/logout" method="post">
            <button class="sign-out" type="submit">Sign out</button>
        </form>
    </div>
</header>

<div class="dashboard">
    <aside class="sidebar" aria-label="Admin navigation">
        <p class="nav-label">WORKSPACE</p>
        <nav>
            <a class="nav-item active" href="#overview" aria-current="page">
                <span class="nav-icon">⌂</span><span>Overview</span>
            </a>
            <a class="nav-item" href="#products"><span class="nav-icon">✿</span><span>Products</span></a>
            <a class="nav-item" href="#categories"><span class="nav-icon">▦</span><span>Categories</span></a>
            <a class="nav-item" href="#inventory"><span class="nav-icon">▤</span><span>Inventory</span></a>
            <a class="nav-item" href="#orders"><span class="nav-icon">▣</span><span>Orders</span></a>
            <a class="nav-item" href="#customers"><span class="nav-icon">♙</span><span>Customers</span></a>
            <a class="nav-item" href="#staff"><span class="nav-icon">♧</span><span>Staff accounts</span></a>
            <a class="nav-item" href="#reports"><span class="nav-icon">▥</span><span>Sales reports</span></a>
            <a class="nav-item" href="#settings"><span class="nav-icon">⚙</span><span>Store settings</span></a>
        </nav>
        <div class="sidebar-note">
            <span class="note-flower">✿</span>
            <p><strong>Grow something lovely.</strong><br>Manage your store from one place.</p>
        </div>
    </aside>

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
                <div><p>ORDERS</p><strong>Review incoming orders</strong></div>
            </div>
            <div class="summary-card">
                <span class="summary-icon green">✿</span>
                <div><p>PRODUCTS</p><strong>Keep your catalog fresh</strong></div>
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
                <span class="control-count">8 management areas</span>
            </div>

            <div class="control-grid">
                <article class="control-card" id="products">
                    <span class="card-icon rose">✿</span>
                    <span class="card-arrow" aria-hidden="true">↗</span>
                    <h3>Products</h3>
                    <p>Add bouquets and plants, update prices, and keep product details current.</p>
                    <span class="card-action">Manage products <span aria-hidden="true">→</span></span>
                </article>
                <article class="control-card" id="categories">
                    <span class="card-icon lavender">▦</span>
                    <span class="card-arrow" aria-hidden="true">↗</span>
                    <h3>Categories</h3>
                    <p>Organize your catalog into bouquets, stems, plants, gifts, and add-ons.</p>
                    <span class="card-action">Manage categories <span aria-hidden="true">→</span></span>
                </article>
                <article class="control-card" id="inventory">
                    <span class="card-icon sage">▤</span>
                    <span class="card-arrow" aria-hidden="true">↗</span>
                    <h3>Inventory</h3>
                    <p>Track flower and supply quantities and review items running low.</p>
                    <span class="card-action">View inventory <span aria-hidden="true">→</span></span>
                </article>
                <article class="control-card" id="orders">
                    <span class="card-icon peach">▣</span>
                    <span class="card-arrow" aria-hidden="true">↗</span>
                    <h3>Orders</h3>
                    <p>Review incoming orders, update fulfillment status, and find past sales.</p>
                    <span class="card-action">Manage orders <span aria-hidden="true">→</span></span>
                </article>
                <article class="control-card" id="customers">
                    <span class="card-icon sky">♙</span>
                    <span class="card-arrow" aria-hidden="true">↗</span>
                    <h3>Customers</h3>
                    <p>Look up customer profiles and review their order history.</p>
                    <span class="card-action">View customers <span aria-hidden="true">→</span></span>
                </article>
                <article class="control-card" id="staff">
                    <span class="card-icon butter">♧</span>
                    <span class="card-arrow" aria-hidden="true">↗</span>
                    <h3>Staff accounts</h3>
                    <p>Create staff accounts, update access, and manage your team.</p>
                    <span class="card-action">Manage staff <span aria-hidden="true">→</span></span>
                </article>
                <article class="control-card" id="reports">
                    <span class="card-icon mint">▥</span>
                    <span class="card-arrow" aria-hidden="true">↗</span>
                    <h3>Sales reports</h3>
                    <p>Explore sales performance and see which flowers customers love.</p>
                    <span class="card-action">View reports <span aria-hidden="true">→</span></span>
                </article>
                <article class="control-card" id="settings">
                    <span class="card-icon stone">⚙</span>
                    <span class="card-arrow" aria-hidden="true">↗</span>
                    <h3>Store settings</h3>
                    <p>Maintain store details, opening information, and admin preferences.</p>
                    <span class="card-action">Open settings <span aria-hidden="true">→</span></span>
                </article>
            </div>
        </section>
        <footer class="page-footer">FloraGo Admin <span>·</span> Tap. Pick. Bloom.</footer>
    </main>
</div>
<script>
    window.addEventListener("pageshow", function (event) {
        if (event.persisted) {
            window.location.reload();
        }
    });
</script>
</body>
</html>
