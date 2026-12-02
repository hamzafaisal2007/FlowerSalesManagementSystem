package com.flowers.servlets;

import com.flowers.DBConn.DBConnector;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

@WebServlet(urlPatterns = {"/login", "/logout"})
public class loginServlet extends HttpServlet {

    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();

    // Opening /login in the browser just shows the form
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        preventCaching(resp);
        if ("/logout".equals(req.getServletPath())) {
            endSession(req);
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        HttpSession session = req.getSession(false);
        String role = session == null ? null : (String) session.getAttribute("role");
        if ("admin".equals(role)) {
            resp.sendRedirect(req.getContextPath() + "/adminDashboard.jsp");
            return;
        }
        if ("staff".equals(role)) {
            resp.sendRedirect(req.getContextPath() + "/staffDashboard.jsp");
            return;
        }
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    // The form is submitted here
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        preventCaching(resp);
        if ("/logout".equals(req.getServletPath())) {
            endSession(req);
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        req.setCharacterEncoding("UTF-8");

        String username = req.getParameter("username");
        String password = req.getParameter("password");

        // 1. empty fields
        if (username == null || username.isBlank() || password == null || password.isBlank()) {
            req.setAttribute("errorMessage", "Enter both your username and password.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }

        // 2. look the user up in the staff table
        String sql = "SELECT id, full_name, password_hash, role FROM staff WHERE username = ?";

        try (Connection conn = DBConnector.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, username);

            try (ResultSet rs = ps.executeQuery()) {

                // 3. user exists AND the typed password matches the stored hash
                if (rs.next() && encoder.matches(password, rs.getString("password_hash"))) {

                    int staffId = rs.getInt("id");
                    String fullName = rs.getString("full_name");
                    String role = rs.getString("role");

                    // 4. add a new row to login_log for this login
                    String logSql = "INSERT INTO login_log (staff_id, username, full_name, role, login_time) "
                            + "VALUES (?, ?, ?, ?, NOW())";
                    try (PreparedStatement lg = conn.prepareStatement(logSql)) {
                        lg.setInt(1, staffId);
                        lg.setString(2, username);
                        lg.setString(3, fullName);
                        lg.setString(4, role);
                        lg.executeUpdate();
                    }

                    // 5. remember the user in the session
                    HttpSession session = req.getSession();
                    req.changeSessionId();
                    session.setAttribute("staffId", staffId);
                    session.setAttribute("fullName", fullName);
                    session.setAttribute("role", role);

                    // 6. redirect by role
                    if ("admin".equals(role)) {
                        resp.sendRedirect(req.getContextPath() + "/adminDashboard.jsp");
                    } else if ("staff".equals(role)) {
                        resp.sendRedirect(req.getContextPath() + "/staffDashboard.jsp");
                    } else {
                        req.setAttribute("errorMessage", "Your account does not have access to this system.");
                        req.getRequestDispatcher("/login.jsp").forward(req, resp);
                    }
                    return;
                }
            }

            // reached only when the username is unknown or the password is wrong
            req.setAttribute("errorMessage", "Invalid username or password.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();   // full error in the IntelliJ Run console
            // TEMPORARY: shows the real cause on the page. Remove ": " + e.getMessage() when it works.
            req.setAttribute("errorMessage", "An error occurred: " + e.getMessage());
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        }
    }

    private void preventCaching(HttpServletResponse resp) {
        resp.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        resp.setHeader("Pragma", "no-cache");
        resp.setDateHeader("Expires", 0);
    }

    private void endSession(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session != null) {
            session.invalidate();
        }
    }
}