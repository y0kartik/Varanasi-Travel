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
    String status = request.getParameter("status");
    
    if (id == null || id.isEmpty() || status == null || status.isEmpty()) {
        response.sendRedirect("bookings.jsp?error=Invalid request");
        return;
    }
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/varanasi_travel", "root", "");
        
        pstmt = conn.prepareStatement("UPDATE bookings SET status = ? WHERE id = ?");
        pstmt.setString(1, status);
        pstmt.setInt(2, Integer.parseInt(id));
        
        int rowsAffected = pstmt.executeUpdate();
        
        if (rowsAffected > 0) {
            response.sendRedirect("bookings.jsp?message=Booking " + status.toLowerCase() + " successfully");
        } else {
            response.sendRedirect("bookings.jsp?error=Booking not found");
        }
        
    } catch (Exception e) {
        response.sendRedirect("bookings.jsp?error=" + e.getMessage());
    } finally {
        try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        try { if (conn != null) conn.close(); } catch (Exception e) {}
    }
%>
