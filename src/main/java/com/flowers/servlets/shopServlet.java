package com.flowers.servlets;

import com.flowers.DBConn.DBConnector;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

public class shopServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String PRODUCT_QUERY =
            "SELECT p.id, p.name, p.description, p.price, p.image_path, c.name AS category_name "
                    + "FROM product p LEFT JOIN category c ON c.id = p.category_id "
                    + "WHERE c.is_active = 1 AND c.is_deleted = 0 "
                    + "ORDER BY p.id DESC";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        List<ShopProduct> products = new ArrayList<>();
        try (Connection connection = DBConnector.getConnection();
             PreparedStatement statement = connection.prepareStatement(PRODUCT_QUERY);
             ResultSet result = statement.executeQuery()) {
            while (result.next()) {
                products.add(new ShopProduct(
                        result.getInt("id"),
                        result.getString("name"),
                        result.getString("description"),
                        result.getBigDecimal("price"),
                        result.getString("image_path"),
                        result.getString("category_name")));
            }
        } catch (SQLException e) {
            getServletContext().log("Unable to load the shop catalog.", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "The shop catalog could not be loaded.");
            return;
        }

        request.setAttribute("products", products);
        request.getRequestDispatcher("/shop.jsp").forward(request, response);
    }

    private static String toWebImagePath(String storedPath) {
        if (storedPath == null || storedPath.isBlank()) {
            return "";
        }

        String path = storedPath.trim().replace('\\', '/');
        String lowerPath = path.toLowerCase(Locale.ROOT);
        if (lowerPath.startsWith("https://") || lowerPath.startsWith("http://")) {
            return path;
        }

        int webappMarker = lowerPath.lastIndexOf("/src/main/webapp/");
        if (webappMarker >= 0) {
            path = path.substring(webappMarker + "/src/main/webapp".length());
        } else if (lowerPath.startsWith("src/main/webapp/")) {
            path = path.substring("src/main/webapp".length());
        }

        while (path.startsWith("/")) {
            path = path.substring(1);
        }
        if (path.isBlank() || path.contains("../") || path.equals("..")) {
            return "";
        }
        return "/" + path;
    }

    public static class ShopProduct {
        private final int id;
        private final String name;
        private final String description;
        private final BigDecimal price;
        private final String imagePath;
        private final String categoryName;

        private ShopProduct(int id, String name, String description, BigDecimal price,
                            String imagePath, String categoryName) {
            this.id = id;
            this.name = name;
            this.description = description;
            this.price = price;
            this.imagePath = toWebImagePath(imagePath);
            this.categoryName = categoryName;
        }

        public int getId() { return id; }
        public String getName() { return name; }
        public String getDescription() { return description; }
        public BigDecimal getPrice() { return price; }
        public String getImagePath() { return imagePath; }
        public String getCategoryName() { return categoryName; }
    }
}
