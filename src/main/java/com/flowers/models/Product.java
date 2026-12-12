package com.flowers.models;

import java.math.BigDecimal;

public class Product {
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

    public int getId() {
        return id;
    }

    public int getCategoryId() {
        return categoryId;
    }

    public String getName() {
        return name;
    }

    public String getDescription() {
        return description;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public int getStock() {
        return stock;
    }

    public String getImagePath() {
        return imagePath;
    }

    public String getCategoryName() {
        return categoryName;
    }
}
