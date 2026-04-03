<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    // Check if user is logged in
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        out.print("{\"success\":false,\"message\":\"Please login to add favorites\"}");
        return;
    }
    
    // Get package ID from request
    String packageIdStr = request.getParameter("package_id");
    if (packageIdStr == null || packageIdStr.isEmpty()) {
        out.print("{\"success\":false,\"message\":\"Package ID is required\"}");
        return;
    }
    
    int packageId = Integer.parseInt(packageIdStr);
    String action = request.getParameter("action");
    if (action == null) action = "toggle";
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        String url = "jdbc:mysql://localhost:3306/varanasi_travel?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
        conn = DriverManager.getConnection(url, "root", "");
        
        // Check if already favorited
        String checkSql = "SELECT id FROM user_favorites WHERE user_id = ? AND package_id = ?";
        pstmt = conn.prepareStatement(checkSql);
        pstmt.setInt(1, userId);
        pstmt.setInt(2, packageId);
        rs = pstmt.executeQuery();
        
        boolean isFavorited = rs.next();
        boolean result = false;
        String message = "";
        
        if ("toggle".equals(action)) {
            if (isFavorited) {
                // Remove from favorites
                int favId = rs.getInt("id");
                rs.close();
                pstmt.close();
                
                String deleteSql = "DELETE FROM user_favorites WHERE id = ?";
                pstmt = conn.prepareStatement(deleteSql);
                pstmt.setInt(1, favId);
                pstmt.executeUpdate();
                result = false;
                message = "Removed from favorites";
            } else {
                // Add to favorites
                rs.close();
                pstmt.close();
                
                String insertSql = "INSERT INTO user_favorites (user_id, package_id, created_at) VALUES (?, ?, NOW())";
                pstmt = conn.prepareStatement(insertSql);
                pstmt.setInt(1, userId);
                pstmt.setInt(2, packageId);
                pstmt.executeUpdate();
                result = true;
                message = "Added to favorites";
            }
        } else if ("add".equals(action)) {
            if (!isFavorited) {
                rs.close();
                pstmt.close();
                
                String insertSql = "INSERT INTO user_favorites (user_id, package_id, created_at) VALUES (?, ?, NOW())";
                pstmt = conn.prepareStatement(insertSql);
                pstmt.setInt(1, userId);
                pstmt.setInt(2, packageId);
                pstmt.executeUpdate();
            }
            result = true;
            message = "Added to favorites";
        } else if ("remove".equals(action)) {
            if (isFavorited) {
                int favId = rs.getInt("id");
                rs.close();
                pstmt.close();
                
                String deleteSql = "DELETE FROM user_favorites WHERE id = ?";
                pstmt = conn.prepareStatement(deleteSql);
                pstmt.setInt(1, favId);
                pstmt.executeUpdate();
            }
            result = false;
            message = "Removed from favorites";
        }
        
        // Manual JSON construction
        String jsonResponse = "{\"success\":true,\"favorited\":" + result + ",\"message\":\"" + message + "\",\"packageId\":" + packageId + "}";
        out.print(jsonResponse);
        
    } catch (Exception e) {
        String errorJson = "{\"success\":false,\"message\":\"Error: " + e.getMessage().replace("\"", "'") + "\"}";
        out.print(errorJson);
        System.out.println("DEBUG toggle_favorite ERROR: " + e.getMessage());
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        if (conn != null) {
            try { conn.close(); } catch (Exception e) {}
        }
    }
%>
