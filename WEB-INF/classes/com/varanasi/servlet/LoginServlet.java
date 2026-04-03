package com.varanasi.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

public class LoginServlet extends HttpServlet {
    
    private static final String DB_URL = "jdbc:mysql://localhost:3306/varanasi_travel?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    private static final String DB_USER = "root";
    private static final String DB_PASSWORD = "";
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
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
            HttpSession session = request.getSession();
            session.setAttribute("error", errorMessage);
            response.sendRedirect("login.jsp");
            return;
        }
        
        // Database connection
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            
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
                        HttpSession session = request.getSession();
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
                    
                    HttpSession session = request.getSession();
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
                    
                    // Check for redirect parameter
                    String redirect = request.getParameter("redirect");
                    String packageId = request.getParameter("package_id");
                    
                    if (redirect != null && !redirect.isEmpty()) {
                        if (packageId != null && !packageId.isEmpty()) {
                            response.sendRedirect(redirect + "?package_id=" + packageId);
                        } else {
                            response.sendRedirect(redirect);
                        }
                    } else {
                        // Default redirect based on role
                        if ("admin".equals(role)) {
                            response.sendRedirect("admin/dashboard.jsp");
                        } else {
                            response.sendRedirect("pages/profile.jsp");
                        }
                    }
                    
                } else {
                    // Password incorrect
                    HttpSession session = request.getSession();
                    session.setAttribute("error", "Invalid email or password");
                    response.sendRedirect("login.jsp");
                }
            } else {
                // User not found
                HttpSession session = request.getSession();
                session.setAttribute("error", "Invalid email or password");
                response.sendRedirect("login.jsp");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            HttpSession session = request.getSession();
            session.setAttribute("error", "An error occurred: " + e.getMessage());
            response.sendRedirect("login.jsp");
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
    }
    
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
}
