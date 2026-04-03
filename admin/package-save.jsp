<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    // Check if user is logged in and is admin
    Integer userId = (Integer) session.getAttribute("userId");
    String userRole = (String) session.getAttribute("userRole");
    
    if (userId == null || !"admin".equals(userRole)) {
        response.sendRedirect("../login.jsp?error=unauthorized");
        return;
    }
    
    String id = request.getParameter("id");
    String name = request.getParameter("name");
    String description = request.getParameter("description");
    String duration = request.getParameter("duration");
    String price = request.getParameter("price");
    String originalPrice = request.getParameter("original_price");
    String discountPercent = request.getParameter("discount_percent");
    String imageUrl = request.getParameter("image_url");
    String localImagePath = request.getParameter("local_image_path");
    String maxGuests = request.getParameter("max_guests");
    String includes = request.getParameter("includes");
    String excludes = request.getParameter("excludes");
    String category = request.getParameter("category");
    String isFeatured = request.getParameter("is_featured");
    String isActive = request.getParameter("is_active");
    
    // Use local path if provided, otherwise use URL
    String finalImageUrl = imageUrl;
    if (localImagePath != null && !localImagePath.trim().isEmpty()) {
        finalImageUrl = localImagePath.trim();
    }
    
    boolean editMode = (id != null && !id.isEmpty());
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/varanasi_travel", "root", "");
        
        String sql;
        if (editMode) {
            sql = "UPDATE packages SET name=?, description=?, duration=?, price=?, original_price=?, " +
                  "discount_percent=?, image_url=?, max_guests=?, includes=?, excludes=?, category=?, " +
                  "is_featured=?, is_active=? WHERE id=?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, name);
            pstmt.setString(2, description);
            pstmt.setString(3, duration);
            pstmt.setDouble(4, price != null && !price.isEmpty() ? Double.parseDouble(price) : 0.0);
            pstmt.setString(5, originalPrice != null && !originalPrice.isEmpty() ? originalPrice : null);
            pstmt.setInt(6, discountPercent != null && !discountPercent.isEmpty() ? Integer.parseInt(discountPercent) : 0);
            pstmt.setString(7, finalImageUrl);
            pstmt.setInt(8, maxGuests != null && !maxGuests.isEmpty() ? Integer.parseInt(maxGuests) : 10);
            pstmt.setString(9, includes);
            pstmt.setString(10, excludes);
            pstmt.setString(11, category);
            pstmt.setBoolean(12, "true".equals(isFeatured));
            pstmt.setBoolean(13, "true".equals(isActive));
            pstmt.setInt(14, Integer.parseInt(id));
        } else {
            sql = "INSERT INTO packages (name, description, duration, price, original_price, discount_percent, " +
                  "image_url, max_guests, includes, excludes, category, is_featured, is_active) " +
                  "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, name);
            pstmt.setString(2, description);
            pstmt.setString(3, duration);
            pstmt.setDouble(4, price != null && !price.isEmpty() ? Double.parseDouble(price) : 0.0);
            pstmt.setString(5, originalPrice != null && !originalPrice.isEmpty() ? originalPrice : null);
            pstmt.setInt(6, discountPercent != null && !discountPercent.isEmpty() ? Integer.parseInt(discountPercent) : 0);
            pstmt.setString(7, finalImageUrl);
            pstmt.setInt(8, maxGuests != null && !maxGuests.isEmpty() ? Integer.parseInt(maxGuests) : 10);
            pstmt.setString(9, includes);
            pstmt.setString(10, excludes);
            pstmt.setString(11, category);
            pstmt.setBoolean(12, "true".equals(isFeatured));
            pstmt.setBoolean(13, "true".equals(isActive));
        }
        
        pstmt.executeUpdate();
        
        response.sendRedirect("packages.jsp?message=" + (editMode ? "Package updated successfully" : "Package added successfully"));
        
    } catch (Exception e) {
        response.sendRedirect("packages.jsp?error=" + e.getMessage());
    } finally {
        try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        try { if (conn != null) conn.close(); } catch (Exception e) {}
    }
%>
