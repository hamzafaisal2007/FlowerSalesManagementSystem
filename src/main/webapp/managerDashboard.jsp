<%@ page contentType="text/html;charset=UTF-8" %>
<%
    if (!"staff".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/dashboard");
        return;
    }
    response.sendRedirect(request.getContextPath() + "/dashboard");
%>
