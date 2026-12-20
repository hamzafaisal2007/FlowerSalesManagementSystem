package com.flowers.servlets;

import com.flowers.DBConn.DBConnector;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;

public class categoryServlet extends HttpServlet {

    // true only when the logged-in user's role is "admin"
    private boolean isAdmin(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        return session != null && "admin".equals(session.getAttribute("role"));
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // 1. only admins may use this page
        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // 2. read the search text; empty means "show all"
        String keyword = req.getParameter("q");
        if (keyword == null) {
            keyword = "";
        }
        keyword = keyword.trim();

        // 3. load the matching categories
        String sql = "SELECT id, name, sort_order, is_add_on, is_active "
                + "FROM category WHERE is_deleted = 0 AND name LIKE ? "
                + "ORDER BY sort_order, id";

        List<Map<String, Object>> list = new ArrayList<>();

        try (Connection conn = DBConnector.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, "%" + keyword + "%");

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("id", rs.getInt("id"));
                    row.put("name", rs.getString("name"));
                    row.put("sortOrder", rs.getInt("sort_order"));
                    row.put("addOn", rs.getBoolean("is_add_on"));
                    row.put("active", rs.getBoolean("is_active"));
                    list.add(row);
                }
            }
        } catch (Exception e) {
            throw new ServletException("Could not load categories", e);
        }

        // 4. security token for the forms on the page
        HttpSession session = req.getSession();
        String token = (String) session.getAttribute("csrfToken");
        if (token == null) {
            token = UUID.randomUUID().toString();
            session.setAttribute("csrfToken", token);
        }

        // 5. send everything to the page
        req.setAttribute("categories", list);
        req.setAttribute("keyword", keyword);
        req.setAttribute("csrfToken", token);

        // show a one-time message left by doPost, then clear it
        String message = (String) session.getAttribute("message");
        if (message != null) {
            req.setAttribute("message", message);
            req.setAttribute("messageType", session.getAttribute("messageType"));
            session.removeAttribute("message");
            session.removeAttribute("messageType");
        }
        req.getRequestDispatcher("/adminDashboard/categories.jsp").forward(req, resp);
    }


    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        // 1. only admins
        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // 2. security token must match the one stored in the session
        HttpSession session = req.getSession();
        String sent = req.getParameter("csrfToken");
        String saved = (String) session.getAttribute("csrfToken");
        if (saved == null || !saved.equals(sent)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid security token");
            return;
        }

        // 3. decide what to do
        String action = req.getParameter("action");
        try {
            if ("add".equals(action)) {
                addCategory(req, session);
            } else if ("toggleStatus".equals(action)) {
                toggleCategoryStatus(req, session);
            } else if ("delete".equals(action)) {
                deleteCategory(req, session);
            } else {
                session.setAttribute("message", "Unknown category action.");
                session.setAttribute("messageType", "error");
            }
        } catch (IllegalArgumentException e) {
            session.setAttribute("message", e.getMessage());
            session.setAttribute("messageType", "error");
        } catch (SQLException e) {
            getServletContext().log("Could not update category.", e);
            session.setAttribute("message", "The category could not be updated. Please try again.");
            session.setAttribute("messageType", "error");
        }

        // 4. always go back to the list (Post, Redirect, Get)
        String keyword = req.getParameter("q");
        String redirect = req.getContextPath() + "/categories";
        if (keyword != null && !keyword.isBlank()) {
            redirect += "?q=" + URLEncoder.encode(keyword, StandardCharsets.UTF_8);
        }
        resp.sendRedirect(redirect);
    }

    private void addCategory(HttpServletRequest req, HttpSession session)
            throws ServletException, SQLException {
        String name = req.getParameter("name");

        // empty name
        if (name == null || name.isBlank()) {
            session.setAttribute("message", "Category name is required.");
            session.setAttribute("messageType", "error");
            return;
        }
        name = name.trim();

        // sort order: a number, or 0 if it can't be read
        int sortOrder = 0;
        try {
            sortOrder = Integer.parseInt(req.getParameter("sortOrder"));
        } catch (NumberFormatException e) {
            sortOrder = 0;
        }

        // an unticked checkbox is not sent at all, so "not null" means ticked
        boolean addOn = req.getParameter("addOn") != null;

        String sql = "INSERT INTO category (name, sort_order, is_add_on, is_active) "
                + "VALUES (?, ?, ?, 1)";

        try (Connection conn = DBConnector.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, name);
            ps.setInt(2, sortOrder);
            ps.setBoolean(3, addOn);
            ps.executeUpdate();

            session.setAttribute("message", "Category \"" + name + "\" was added.");
            session.setAttribute("messageType", "success");

        } catch (SQLIntegrityConstraintViolationException e) {
            session.setAttribute("message", "A category named \"" + name + "\" already exists.");
            session.setAttribute("messageType", "error");
        }
    }

    private void toggleCategoryStatus(HttpServletRequest req, HttpSession session) throws SQLException {
        int id = categoryId(req.getParameter("categoryId"));
        String sql = "UPDATE category SET is_active = CASE WHEN is_active = 1 THEN 0 ELSE 1 END "
                + "WHERE id = ? AND is_deleted = 0";
        try (Connection conn = DBConnector.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            if (ps.executeUpdate() == 0) {
                session.setAttribute("message", "That category no longer exists.");
                session.setAttribute("messageType", "error");
                return;
            }
        }
        session.setAttribute("message", "Category status updated.");
        session.setAttribute("messageType", "success");
    }

    private void deleteCategory(HttpServletRequest req, HttpSession session) throws SQLException {
        int id = categoryId(req.getParameter("categoryId"));
        try (Connection conn = DBConnector.getConnection()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement find = conn.prepareStatement(
                        "SELECT id FROM category WHERE id = ? AND is_deleted = 0 FOR UPDATE")) {
                    find.setInt(1, id);
                    try (ResultSet result = find.executeQuery()) {
                        if (!result.next()) {
                            throw new IllegalArgumentException("That category no longer exists.");
                        }
                    }
                }

                int deletedProducts;
                try (PreparedStatement deleteProducts =
                             conn.prepareStatement("DELETE FROM product WHERE category_id = ?")) {
                    deleteProducts.setInt(1, id);
                    deletedProducts = deleteProducts.executeUpdate();
                }

                try (PreparedStatement deleteCategory =
                             conn.prepareStatement("DELETE FROM category WHERE id = ?")) {
                    deleteCategory.setInt(1, id);
                    if (deleteCategory.executeUpdate() == 0) {
                        throw new IllegalArgumentException("That category no longer exists.");
                    }
                }
                conn.commit();
                session.setAttribute("message",
                        "Category deleted along with " + deletedProducts + " associated product(s).");
                session.setAttribute("messageType", "success");
            } catch (SQLException | IllegalArgumentException e) {
                try {
                    conn.rollback();
                } catch (SQLException rollbackError) {
                    e.addSuppressed(rollbackError);
                }
                throw e;
            }
        }
    }

    private int categoryId(String value) {
        try {
            int id = Integer.parseInt(value);
            if (id > 0) {
                return id;
            }
        } catch (NumberFormatException ignored) {
            // Return one validation message for missing, invalid, and non-positive ids.
        }
        throw new IllegalArgumentException("Choose a valid category.");
    }

}
