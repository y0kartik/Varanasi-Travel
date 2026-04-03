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
    
    if (id == null || id.isEmpty()) {
        response.sendRedirect("packages.jsp?error=Package ID required");
        return;
    }
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/varanasi_travel", "root", "");
        
        pstmt = conn.prepareStatement("DELETE FROM packages WHERE id = ?");
        pstmt.setInt(1, Integer.parseInt(id));
        
        int rowsAffected = pstmt.executeUpdate();
        
        if (rowsAffected > 0) {
            response.sendRedirect("packages.jsp?message=Package deleted successfully");
        } else {
            response.sendRedirect("packages.jsp?error=Package not found");
        }
        
    } catch (Exception e) {
        response.sendRedirect("packages.jsp?error=" + e.getMessage());
    } finally {
        try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        try { if (conn != null) conn.close(); } catch (Exception e) {}
    }
%>
