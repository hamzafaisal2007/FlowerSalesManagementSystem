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
import java.util.UUID;

public class productServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        preventCaching(response);
        String role = (String) request.getSession().getAttribute("role");
        request.setAttribute("role", role);
        request.setAttribute("csrfToken", csrfToken(request));
        String servletPath = request.getServletPath();
        if ("/products".equals(servletPath) && !"admin".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/shop");
            return;
        }

        try {
            request.setAttribute("categories", findCategories());
            if ("/dashboard".equals(servletPath)
                    || "/adminDashboard".equals(servletPath)
                    || "/managerDashboard".equals(servletPath)) {
                boolean adminRoute = "/adminDashboard".equals(servletPath);
                boolean staffRoute = "/managerDashboard".equals(servletPath);
                if (!"admin".equals(role) && !"staff".equals(role)) {
                    response.sendRedirect(request.getContextPath() + "/login");
                    return;
                }
                if ((adminRoute && !"admin".equals(role)) || (staffRoute && !"staff".equals(role))) {
                    response.sendRedirect(request.getContextPath() + "/dashboard");
                    return;
                }
                request.setAttribute("products", findProducts());
                String notice = (String) request.getSession().getAttribute("productNotice");
                if (notice != null) {
                    request.setAttribute("productNotice", notice);
                    request.getSession().removeAttribute("productNotice");
                }
                String dashboard = "admin".equals(role)
                        ? "/adminDashboard/adminDashboard.jsp"
                        : "/staffDashboard.jsp";
                request.getRequestDispatcher(dashboard).forward(request, response);
                return;
            }
            if ("/inventory".equals(servletPath)) {
                if (!"admin".equals(role)) {
                    response.sendRedirect(request.getContextPath() + "/login");
                    return;
                }
                request.setAttribute("products", findProducts());
                String notice = (String) request.getSession().getAttribute("productNotice");
                if (notice != null) {
                    request.setAttribute("productNotice", notice);
                    request.getSession().removeAttribute("productNotice");
                }
                request.getRequestDispatcher("/adminDashboard/inventory.jsp").forward(request, response);
                return;
            }
            if ("/stock".equals(servletPath)) {
                if (!"admin".equals(role)) {
                    response.sendRedirect(request.getContextPath() + "/login");
                    return;
                }
                String updateId = request.getParameter("update");
                if (updateId == null) {
                    response.sendRedirect(request.getContextPath() + "/inventory");
                    return;
                }
                Product stockProduct = findProduct(parseId(updateId));
                if (stockProduct == null) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND, "Product not found.");
                    return;
                }
                request.setAttribute("stockProduct", stockProduct);
                request.getRequestDispatcher("/adminDashboard/updateStock.jsp").forward(request, response);
                return;
            }
            if (isHomeRequest(request)) {
                request.setAttribute("featuredProducts", findFeaturedProducts());
                request.getRequestDispatcher("/index.jsp").forward(request, response);
                return;
            }

            request.setAttribute("products", findProducts());
            String editId = request.getParameter("edit");
            if (editId != null && isAdmin(role)) {
                Product editProduct = findProduct(parseId(editId));
                if (editProduct == null) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND, "Product not found.");
                    return;
                }
                request.setAttribute("editProduct", editProduct);
            } else if ("1".equals(request.getParameter("add"))
                    && ("admin".equals(role) || "staff".equals(role))) {
                request.setAttribute("showProductForm", true);
            }
            String notice = (String) request.getSession().getAttribute("productNotice");
            if (notice != null) {
                request.setAttribute("productNotice", notice);
                request.getSession().removeAttribute("productNotice");
            }
            request.getRequestDispatcher("/adminDashboard/products.jsp").forward(request, response);
        } catch (IllegalArgumentException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid product id.");
        } catch (SQLException e) {
            getServletContext().log("Unable to load the product catalog.", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "The product catalog could not be loaded.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        preventCaching(response);
        request.setCharacterEncoding("UTF-8");
        String role = (String) request.getSession().getAttribute("role");
        String action = request.getParameter("action");

        if (!validCsrfToken(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Your session has expired. Reload and try again.");
            return;
        }
        if (!"admin".equals(role) && !"staff".equals(role)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        try (Connection connection = DBConnector.getConnection()) {
            connection.setAutoCommit(false);
            String successNotice;
            try {
                if ("add".equals(action)) {
                    insertProduct(connection, request);
                    successNotice = "Product added to the catalog.";
                } else if ("updateStock".equals(action) && isAdmin(role)) {
                    updateStock(connection, request);
                    successNotice = "Stock quantity updated.";
                } else if ("update".equals(action) && isAdmin(role)) {
                    updateProduct(connection, request);
                    successNotice = "Product changes saved.";
                } else if ("delete".equals(action) && isAdmin(role)) {
                    deleteProduct(connection, request);
                    successNotice = "Product removed from the catalog.";
                } else {
                    response.sendError(HttpServletResponse.SC_FORBIDDEN);
                    connection.rollback();
                    return;
                }
                connection.commit();
            } catch (IllegalArgumentException | SQLException e) {
                connection.rollback();
                throw e;
            }
            request.getSession().setAttribute("productNotice", successNotice);
            String destination = "updateStock".equals(action)
                    ? "/inventory"
                    : ("dashboard".equals(request.getParameter("redirectTo"))
                            ? "/dashboard#products" : "/products");
            response.sendRedirect(request.getContextPath() + destination);
        } catch (IllegalArgumentException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            if ("updateStock".equals(action)) {
                forwardStockWithError(request, response, e.getMessage());
            } else {
                forwardWithError(request, response, e.getMessage());
            }
        } catch (SQLException e) {
            getServletContext().log("Unable to " + action + " product.", e);
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            if ("updateStock".equals(action)) {
                forwardStockWithError(request, response, "The stock could not be updated. Please try again.");
            } else {
                forwardWithError(request, response, "The product could not be saved. Please try again.");
            }
        }
    }

    private void insertProduct(Connection connection, HttpServletRequest request) throws SQLException {
        Product product = readProduct(connection, request, false);
        String sql = "INSERT INTO product (category_id, name, description, price, stock, image_path) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            bindProduct(statement, product, 1);
            statement.executeUpdate();
        }
    }

    private void updateProduct(Connection connection, HttpServletRequest request) throws SQLException {
        Product product = readProduct(connection, request, true);
        String sql = "UPDATE product SET category_id = ?, name = ?, description = ?, price = ?, "
                + "stock = ?, image_path = ? WHERE id = ?";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            bindProduct(statement, product, 1);
            statement.setInt(7, product.getId());
            if (statement.executeUpdate() == 0) {
                throw new IllegalArgumentException("That product no longer exists.");
            }
        }
    }

    private void updateStock(Connection connection, HttpServletRequest request) throws SQLException {
        int id = parseId(request.getParameter("id"));
        String stockText = required(request.getParameter("stock"), "Enter the stock quantity.");
        int stock;
        try {
            stock = Integer.parseInt(stockText);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Enter a valid stock quantity.");
        }
        if (stock < 0) {
            throw new IllegalArgumentException("Stock cannot be negative.");
        }
        try (PreparedStatement statement =
                     connection.prepareStatement("UPDATE product SET stock = ? WHERE id = ?")) {
            statement.setInt(1, stock);
            statement.setInt(2, id);
            if (statement.executeUpdate() == 0) {
                throw new IllegalArgumentException("That product no longer exists.");
            }
        }
    }

    private void deleteProduct(Connection connection, HttpServletRequest request) throws SQLException {
        int id = parseId(request.getParameter("id"));
        try (PreparedStatement statement = connection.prepareStatement("DELETE FROM product WHERE id = ?")) {
            statement.setInt(1, id);
            if (statement.executeUpdate() == 0) {
                throw new IllegalArgumentException("That product no longer exists.");
            }
        }
    }

    private Product readProduct(Connection connection, HttpServletRequest request, boolean editing)
            throws SQLException {
        int id = editing ? parseId(request.getParameter("id")) : 0;
        int categoryId = parseId(request.getParameter("category_id"));
        String name = required(request.getParameter("name"), "Enter a product name.");
        String description = required(request.getParameter("description"), "Enter a product description.");
        String priceText = required(request.getParameter("price"), "Enter a price.");
        String stockText = required(request.getParameter("stock"), "Enter the stock quantity.");
        String imagePath = request.getParameter("image_path");
        BigDecimal price;
        int stock;
        try {
            price = new BigDecimal(priceText);
            stock = Integer.parseInt(stockText);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Enter a valid price and stock quantity.");
        }
        if (price.signum() < 0 || stock < 0) {
            throw new IllegalArgumentException("Price and stock cannot be negative.");
        }
        if (name.length() > 160 || description.length() > 1000
                || (imagePath != null && imagePath.length() > 500)) {
            throw new IllegalArgumentException("Product details exceed the allowed length.");
        }
        try (PreparedStatement statement = connection.prepareStatement(
                "SELECT id FROM category WHERE id = ? AND is_active = 1 AND is_deleted = 0 FOR UPDATE")) {
            statement.setInt(1, categoryId);
            try (ResultSet result = statement.executeQuery()) {
                if (!result.next()) {
                    throw new IllegalArgumentException("Choose an active product category.");
                }
            }
        }
        return new Product(id, categoryId, name, description, price, stock,
                imagePath == null ? "" : imagePath.trim(), null);
    }

    private void bindProduct(PreparedStatement statement, Product product, int start) throws SQLException {
        statement.setInt(start, product.getCategoryId());
        statement.setString(start + 1, product.getName());
        statement.setString(start + 2, product.getDescription());
        statement.setBigDecimal(start + 3, product.getPrice());
        statement.setInt(start + 4, product.getStock());
        statement.setString(start + 5, product.getImagePath());
    }

    private List<Category> findCategories() throws SQLException {
        List<Category> categories = new ArrayList<>();
        String sql = "SELECT id, name FROM category WHERE is_active = 1 AND is_deleted = 0 ORDER BY id";
        try (Connection connection = DBConnector.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet result = statement.executeQuery()) {
            while (result.next()) {
                categories.add(new Category(result.getInt("id"), result.getString("name")));
            }
        }
        return categories;
    }

    private List<Product> findProducts() throws SQLException {
        List<Product> products = new ArrayList<>();
        String sql = "SELECT p.id, p.category_id, p.name, p.description, p.price, p.stock, p.image_path, "
                + "c.name AS category_name FROM product p LEFT JOIN category c ON c.id = p.category_id "
                + "ORDER BY p.id DESC";
        try (Connection connection = DBConnector.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet result = statement.executeQuery()) {
            while (result.next()) {
                products.add(readProduct(result));
            }
        }
        return products;
    }

    private List<Product> findFeaturedProducts() throws SQLException {
        List<Product> products = new ArrayList<>();
        String sql = "SELECT p.id, p.category_id, p.name, p.description, p.price, p.stock, p.image_path, "
                + "c.name AS category_name FROM product p LEFT JOIN category c ON c.id = p.category_id "
                + "ORDER BY p.id DESC LIMIT 3";
        try (Connection connection = DBConnector.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet result = statement.executeQuery()) {
            while (result.next()) {
                products.add(readProduct(result));
            }
        }
        return products;
    }

    private Product findProduct(int id) throws SQLException {
        String sql = "SELECT p.id, p.category_id, p.name, p.description, p.price, p.stock, p.image_path, "
                + "c.name AS category_name FROM product p LEFT JOIN category c ON c.id = p.category_id "
                + "WHERE p.id = ?";
        try (Connection connection = DBConnector.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, id);
            try (ResultSet result = statement.executeQuery()) {
                if (!result.next()) {
                    return null;
                }
                return readProduct(result);
            }
        }
    }

    private Product readProduct(ResultSet result) throws SQLException {
        return new Product(result.getInt("id"), result.getInt("category_id"),
                result.getString("name"), result.getString("description"),
                result.getBigDecimal("price"), result.getInt("stock"),
                result.getString("image_path"), result.getString("category_name"));
    }

    private void forwardWithError(HttpServletRequest request, HttpServletResponse response, String message)
            throws ServletException, IOException {
        try {
            request.setAttribute("role", request.getSession().getAttribute("role"));
            request.setAttribute("csrfToken", csrfToken(request));
            request.setAttribute("productError", message);
            request.setAttribute("categories", findCategories());
            request.setAttribute("products", findProducts());
            request.setAttribute("showProductForm", true);
            String destination = "admin".equals(request.getSession().getAttribute("role"))
                    ? "/adminDashboard/products.jsp"
                    : "/shop.jsp";
            request.getRequestDispatcher(destination).forward(request, response);
        } catch (SQLException e) {
            getServletContext().log("Unable to reload the product catalog after a save error.", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "The product catalog could not be loaded.");
        }
    }

    private void forwardStockWithError(HttpServletRequest request, HttpServletResponse response, String message)
            throws ServletException, IOException {
        try {
            int id = parseId(request.getParameter("id"));
            request.setAttribute("csrfToken", csrfToken(request));
            request.setAttribute("stockProduct", findProduct(id));
            request.setAttribute("stockError", message);
            request.setAttribute("submittedStock", request.getParameter("stock"));
            request.getRequestDispatcher("/adminDashboard/updateStock.jsp").forward(request, response);
        } catch (IllegalArgumentException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, e.getMessage());
        } catch (SQLException e) {
            getServletContext().log("Unable to reload the stock editor.", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "The stock editor could not be loaded.");
        }
    }

    private boolean validCsrfToken(HttpServletRequest request) {
        Object expected = request.getSession().getAttribute("productCsrfToken");
        return expected instanceof String && expected.equals(request.getParameter("csrfToken"));
    }

    private String csrfToken(HttpServletRequest request) {
        Object existing = request.getSession().getAttribute("productCsrfToken");
        if (existing instanceof String) {
            return (String) existing;
        }
        String token = UUID.randomUUID().toString();
        request.getSession().setAttribute("productCsrfToken", token);
        return token;
    }

    private String required(String value, String message) {
        if (value == null || value.isBlank()) {
            throw new IllegalArgumentException(message);
        }
        return value.trim();
    }

    private int parseId(String value) {
        try {
            int id = Integer.parseInt(value);
            if (id > 0) {
                return id;
            }
        } catch (NumberFormatException ignored) {
            // Report the same validation message for missing, malformed, and non-positive ids.
        }
        throw new IllegalArgumentException("Choose a valid product and category.");
    }

    private boolean isHomeRequest(HttpServletRequest request) {
        String requestUri = request.getRequestURI();
        return requestUri.equals(request.getContextPath() + "/home");
    }

    private boolean isAdmin(String role) {
        return "admin".equals(role);
    }

    private void preventCaching(HttpServletResponse response) {
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);
    }

    public static class Product {
        private final int id;
        private final int categoryId;
        private final String name;
        private final String description;
        private final BigDecimal price;
        private final int stock;
        private final String imagePath;
        private final String categoryName;

        public Product(int id, int categoryId, String name, String description, BigDecimal price,
                       int stock, String imagePath, String categoryName) {
            this.id = id;
            this.categoryId = categoryId;
            this.name = name;
            this.description = description;
            this.price = price;
            this.stock = stock;
            this.imagePath = imagePath;
            this.categoryName = categoryName;
        }

        public int getId() { return id; }
        public int getCategoryId() { return categoryId; }
        public String getName() { return name; }
        public String getDescription() { return description; }
        public BigDecimal getPrice() { return price; }
        public int getStock() { return stock; }
        public String getImagePath() { return imagePath; }
        public String getCategoryName() { return categoryName; }
    }

    public static class Category {
        private final int id;
        private final String name;

        public Category(int id, String name) {
            this.id = id;
            this.name = name;
        }

        public int getId() { return id; }
        public String getName() { return name; }
    }
}
