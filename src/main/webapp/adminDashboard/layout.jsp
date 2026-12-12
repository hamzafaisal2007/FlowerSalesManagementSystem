<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    String activeSection = request.getParameter("active");
%>
<header class="topbar">
    <a class="brand" href="${pageContext.request.contextPath}/home" aria-label="FloraGo home">
        <img src="${pageContext.request.contextPath}/images/logo.svg" alt="" width="52" height="52">
        <span class="brand-copy">
            <strong>Flora<span>Go</span></strong>
            <small>ADMIN CONSOLE</small>
        </span>
    </a>
    <div class="topbar-right">
        <span class="welcome">Welcome, <strong><c:out value="${sessionScope.fullName}"/></strong></span>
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
            <a class="nav-item<%= "overview".equals(activeSection) ? " active" : "" %>" href="${pageContext.request.contextPath}/adminDashboard"<%= "overview".equals(activeSection) ? " aria-current=\"page\"" : "" %>>
                <span class="nav-icon">&#8962;</span><span>Overview</span>
            </a>
            <a class="nav-item<%= "products".equals(activeSection) ? " active" : "" %>" href="${pageContext.request.contextPath}/products"<%= "products".equals(activeSection) ? " aria-current=\"page\"" : "" %>>
                <span class="nav-icon">&#10047;</span><span>Products</span>
            </a>
            <a class="nav-item<%= "categories".equals(activeSection) ? " active" : "" %>" href="${pageContext.request.contextPath}/categories"<%= "categories".equals(activeSection) ? " aria-current=\"page\"" : "" %>>
                <span class="nav-icon">&#9638;</span><span>Categories</span>
            </a>
            <a class="nav-item<%= "inventory".equals(activeSection) ? " active" : "" %>" href="${pageContext.request.contextPath}/inventory"<%= "inventory".equals(activeSection) ? " aria-current=\"page\"" : "" %>>
                <span class="nav-icon">&#9636;</span><span>Inventory</span>
            </a>
            <a class="nav-item<%= "orders".equals(activeSection) ? " active" : "" %>" href="${pageContext.request.contextPath}/adminDashboard/orders.jsp"<%= "orders".equals(activeSection) ? " aria-current=\"page\"" : "" %>>
                <span class="nav-icon">&#9635;</span><span>Orders</span>
            </a>
            <a class="nav-item<%= "accounts".equals(activeSection) ? " active" : "" %>" href="${pageContext.request.contextPath}/adminDashboard/accounts.jsp"<%= "accounts".equals(activeSection) ? " aria-current=\"page\"" : "" %>>
                <span class="nav-icon">&#9827;</span><span>Staff accounts</span>
            </a>
            <a class="nav-item" href="${pageContext.request.contextPath}/adminDashboard#reports">
                <span class="nav-icon">&#9637;</span><span>Sales reports</span>
            </a>
        </nav>
        <div class="sidebar-note">
            <span class="note-flower">&#10047;</span>
            <p><strong>Grow something lovely.</strong><br>Manage your store from one place.</p>
        </div>
    </aside>
