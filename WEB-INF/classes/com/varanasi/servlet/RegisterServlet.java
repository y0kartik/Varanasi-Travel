package com.varanasi.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

public class RegisterServlet extends HttpServlet {
    
    private static final String DB_URL = "jdbc:mysql://localhost:3306/varanasi_travel?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    private static final String DB_USER = "root";
    private static final String DB_PASSWORD = "";
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Get form parameters
        String firstName = request.getParameter("firstname");
        String lastName = request.getParameter("lastname");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirm_password");
        String terms = request.getParameter("terms");
        
        // Validation
        String errorMessage = null;
        
        if (firstName == null || firstName.trim().isEmpty()) {
            errorMessage = "First name is required";
        } else if (lastName == null || lastName.trim().isEmpty()) {
            errorMessage = "Last name is required";
        } else if (email == null || email.trim().isEmpty()) {
            errorMessage = "Email is required";
        } else if (!email.matches("^[A-Za-z0-9+_.-]+@(.+)$")) {
            errorMessage = "Please enter a valid email address";
        } else if (password == null || password.length() < 6) {
            errorMessage = "Password must be at least 6 characters";
        } else if (!password.equals(confirmPassword)) {
            errorMessage = "Passwords do not match";
        } else if (terms == null) {
            errorMessage = "Please accept the terms and conditions";
        }
        
        if (errorMessage != null) {
            HttpSession session = request.getSession();
            session.setAttribute("error", errorMessage);
            response.sendRedirect("register.jsp");
            return;
        }
        
        // Check if email already exists
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            
            // Check for existing email
            String checkSql = "SELECT id FROM users WHERE email = ?";
            pstmt = conn.prepareStatement(checkSql);
            pstmt.setString(1, email);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                HttpSession session = request.getSession();
                session.setAttribute("error", "Email address already registered. Please login or use a different email.");
                response.sendRedirect("register.jsp");
                return;
            }
            
            rs.close();
            pstmt.close();
            
            // Hash password (simple SHA-256 for demo - use BCrypt in production)
            String passwordHash = hashPassword(password);
            
            // Insert new user
            String insertSql = "INSERT INTO users (first_name, last_name, email, phone, password_hash, role) VALUES (?, ?, ?, ?, ?, 'customer')";
            pstmt = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS);
            pstmt.setString(1, firstName.trim());
            pstmt.setString(2, lastName.trim());
            pstmt.setString(3, email.trim().toLowerCase());
            pstmt.setString(4, phone != null ? phone.trim() : null);
            pstmt.setString(5, passwordHash);
            
            int rowsAffected = pstmt.executeUpdate();
            
            if (rowsAffected > 0) {
                // Get the generated user ID
                rs = pstmt.getGeneratedKeys();
                int userId = 0;
                if (rs.next()) {
                    userId = rs.getInt(1);
                }
                
                // Create session and auto-login the user
                HttpSession session = request.getSession();
                session.setAttribute("userId", userId);
                session.setAttribute("userName", firstName + " " + lastName);
                session.setAttribute("userEmail", email);
                session.setAttribute("userRole", "customer");
                session.setAttribute("success", "Welcome! Your account has been created successfully.");
                
                // Redirect to profile page
                response.sendRedirect("pages/profile.jsp");
            } else {
                HttpSession session = request.getSession();
                session.setAttribute("error", "Registration failed. Please try again.");
                response.sendRedirect("register.jsp");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            HttpSession session = request.getSession();
            session.setAttribute("error", "An error occurred: " + e.getMessage());
            response.sendRedirect("register.jsp");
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
