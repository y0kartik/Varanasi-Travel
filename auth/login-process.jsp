<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.security.MessageDigest, java.security.NoSuchAlgorithmException" %>
<%!
    // Database connection helper
    private Connection getConnection() throws SQLException, ClassNotFoundException {
        Class.forName("com.mysql.cj.jdbc.Driver");
        String url = "jdbc:mysql://localhost:3306/varanasi_travel?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
        return DriverManager.getConnection(url, "root", "");
    }
    
    private void closeConnection(Connection conn) {
        if (conn != null) {
            try { conn.close(); } catch (SQLException e) {}
        }
    }
%>
<%
    // Get form parameters
    String email = request.getParameter("email");
    String password = request.getParameter("password");
    String remember = request.getParameter("remember");
    
    // Validation
    String errorMessage = null;
    
    if (email == null || email.trim().isEmpty()) {
        errorMessage = "Email is required";
    } else if (password == null || password.isEmpty()) {
        errorMessage = "Password is required";
    }
    
    if (errorMessage != null) {
        session.setAttribute("error", errorMessage);
        response.sendRedirect("login.jsp");
        return;
    }
    
    // Database connection
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    String redirect = null;
    String packageId = null;
    
    try {
        conn = getConnection();
        
        // Get redirect parameter early so it's available in error handling
        redirect = request.getParameter("redirect");
        packageId = request.getParameter("package_id");
        
        // Query user by email
        String sql = "SELECT id, first_name, last_name, email, password_hash, role, is_active FROM users WHERE email = ?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setString(1, email.trim().toLowerCase());
        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            // User found, verify password
            String storedHash = rs.getString("password_hash");
            String inputHash = hashPassword(password);
            
            // For demo: also check plain text (remove in production)
            boolean passwordMatch = storedHash.equals(inputHash) || storedHash.equals(password);
            
            if (passwordMatch) {
                // Password correct - check if account is active
                boolean isActive = rs.getBoolean("is_active");
                
                if (!isActive) {
                    session.setAttribute("error", "Your account has been deactivated. Please contact support.");
                    response.sendRedirect("login.jsp");
                    return;
                }
                
                // Create session
                int userId = rs.getInt("id");
                String firstName = rs.getString("first_name");
                String lastName = rs.getString("last_name");
                String userEmail = rs.getString("email");
                String role = rs.getString("role");
                
                session.setAttribute("userId", userId);
                session.setAttribute("userName", firstName + " " + lastName);
                session.setAttribute("userEmail", userEmail);
                session.setAttribute("userRole", role);
                
                // Update last login time
                String updateSql = "UPDATE users SET last_login = NOW() WHERE id = ?";
                pstmt.close();
                pstmt = conn.prepareStatement(updateSql);
                pstmt.setInt(1, userId);
                pstmt.executeUpdate();
                
                // Handle remember me (set cookie)
                if (remember != null) {
                    Cookie emailCookie = new Cookie("userEmail", userEmail);
                    emailCookie.setMaxAge(30 * 24 * 60 * 60); // 30 days
                    emailCookie.setPath("/");
                    response.addCookie(emailCookie);
                }
                
                // Redirect after successful login
                if (redirect != null && !redirect.isEmpty()) {
                    if (packageId != null && !packageId.isEmpty()) {
                        response.sendRedirect(redirect + "?package_id=" + packageId);
                    } else {
                        response.sendRedirect(redirect);
                    }
                } else {
                    // Default redirect - admin goes to dashboard, everyone else goes to home
                    if ("admin".equals(role)) {
                        response.sendRedirect("../admin/dashboard.jsp");
                    } else {
                        response.sendRedirect("../home.jsp");
                    }
                }
                
            } else {
                // Password incorrect
                session.setAttribute("error", "Invalid email or password");
                String redirectPage = (redirect != null && redirect.contains("admin")) ? "admin-login.jsp" : "login.jsp";
                response.sendRedirect(redirectPage);
            }
        } else {
            // User not found
            session.setAttribute("error", "Invalid email or password");
            String redirectPage = (redirect != null && redirect.contains("admin")) ? "admin-login.jsp" : "login.jsp";
            response.sendRedirect(redirectPage);
        }
        
    } catch (Exception e) {
        e.printStackTrace();
        session.setAttribute("error", "An error occurred: " + e.getMessage());
        String redirectPage = (redirect != null && redirect.contains("admin")) ? "admin-login.jsp" : "login.jsp";
        response.sendRedirect(redirectPage);
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        closeConnection(conn);
    }
%>

<%!
    // Helper method to hash password using SHA-256
    private String hashPassword(String password) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(password.getBytes());
            StringBuilder sb = new StringBuilder();
            for (byte b : hash) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException(e);
        }
    }
%>
