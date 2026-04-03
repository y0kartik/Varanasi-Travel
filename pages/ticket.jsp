<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
    // Check if user is logged in
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect("../auth/login.jsp");
        return;
    }
    
    // Get booking ID from request
    String bookingIdStr = request.getParameter("booking_id");
    if (bookingIdStr == null || bookingIdStr.isEmpty()) {
        response.sendRedirect("my-bookings.jsp");
        return;
    }
    
    int bookingId = Integer.parseInt(bookingIdStr);
    
    // Booking details
    String packageName = "";
    String packageImage = "";
    String bookingRef = "";
    String bookingDate = "";
    String createdAt = "";
    int numGuests = 0;
    double totalAmount = 0;
    String status = "";
    String userName = (String) session.getAttribute("userName");
    String userEmail = (String) session.getAttribute("userEmail");
    
    // Database connection
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        String url = "jdbc:mysql://localhost:3306/varanasi_travel?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
        conn = DriverManager.getConnection(url, "root", "");
        
        String sql = "SELECT b.*, p.name as package_name, p.image_url as package_image " +
                     "FROM bookings b JOIN packages p ON b.package_id = p.id " +
                     "WHERE b.id = ? AND b.user_id = ?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, bookingId);
        pstmt.setInt(2, userId);
        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            packageName = rs.getString("package_name");
            packageImage = rs.getString("package_image");
            if (packageImage == null || packageImage.isEmpty()) {
                packageImage = "https://images.unsplash.com/photo-1561361058-c24cecae35ca?w=400&h=300&fit=crop";
            }
            bookingRef = rs.getString("booking_ref");
            bookingDate = rs.getString("booking_date");
            numGuests = rs.getInt("num_guests");
            totalAmount = rs.getDouble("total_amount");
            status = rs.getString("status");
            createdAt = rs.getString("created_at");
        } else {
            response.sendRedirect("my-bookings.jsp");
            return;
        }
    } catch (Exception e) {
        response.sendRedirect("my-bookings.jsp");
        return;
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        if (conn != null) {
            try { conn.close(); } catch (Exception e) {}
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Ticket - <%= bookingRef %></title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: #f0f2f5;
            padding: 20px;
            min-height: 100vh;
        }
        
        .ticket-container {
            max-width: 800px;
            margin: 0 auto;
            background: white;
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 10px 40px rgba(0,0,0,0.15);
        }
        
        .ticket-header {
            background: linear-gradient(135deg, #ff6b35 0%, #e55a2b 100%);
            color: white;
            padding: 30px;
            text-align: center;
        }
        
        .ticket-header h1 {
            font-size: 2rem;
            margin-bottom: 10px;
        }
        
        .ticket-header p {
            opacity: 0.9;
        }
        
        .ticket-body {
            padding: 40px;
        }
        
        .ticket-image {
            width: 100%;
            height: 250px;
            object-fit: cover;
            border-radius: 12px;
            margin-bottom: 30px;
        }
        
        .ticket-info {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
            margin-bottom: 30px;
        }
        
        .info-item {
            background: #f8f9fa;
            padding: 20px;
            border-radius: 12px;
            border-left: 4px solid #ff6b35;
        }
        
        .info-label {
            font-size: 0.85rem;
            color: #6b7280;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 8px;
        }
        
        .info-value {
            font-size: 1.2rem;
            font-weight: 700;
            color: #1f2937;
        }
        
        .status-<%= status.toLowerCase() %> {
            display: inline-block;
            padding: 6px 16px;
            border-radius: 20px;
            font-size: 0.85rem;
            font-weight: 600;
            text-transform: uppercase;
        }
        
        .status-confirmed {
            background: #d1fae5;
            color: #065f46;
        }
        
        .status-pending {
            background: #fef3c7;
            color: #92400e;
        }
        
        .ticket-footer {
            background: #f8f9fa;
            padding: 30px;
            text-align: center;
            border-top: 2px dashed #e5e7eb;
        }
        
        .barcode {
            font-family: monospace;
            font-size: 1.5rem;
            letter-spacing: 4px;
            margin: 20px 0;
            padding: 15px;
            background: white;
            border: 2px solid #e5e7eb;
            border-radius: 8px;
        }
        
        .total-section {
            background: linear-gradient(135deg, #ff6b35 0%, #e55a2b 100%);
            color: white;
            padding: 25px;
            border-radius: 12px;
            margin-top: 30px;
            text-align: center;
        }
        
        .total-label {
            font-size: 1rem;
            opacity: 0.9;
            margin-bottom: 10px;
        }
        
        .total-value {
            font-size: 2.5rem;
            font-weight: 700;
        }
        
        .print-btn {
            position: fixed;
            bottom: 30px;
            right: 30px;
            padding: 15px 30px;
            background: #ff6b35;
            color: white;
            border: none;
            border-radius: 50px;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            box-shadow: 0 4px 15px rgba(255, 107, 53, 0.4);
            transition: all 0.3s ease;
        }
        
        .print-btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 25px rgba(255, 107, 53, 0.5);
        }
        
        @media print {
            body {
                background: white;
                padding: 0;
            }
            
            .ticket-container {
                box-shadow: none;
                max-width: 100%;
            }
            
            .print-btn {
                display: none;
            }
        }
        
        @media (max-width: 600px) {
            .ticket-info {
                grid-template-columns: 1fr;
            }
            
            .ticket-body {
                padding: 20px;
            }
        }
    </style>
</head>
<body>
    <div class="ticket-container">
        <div class="ticket-header">
            <h1><i class="fas fa-ticket-alt"></i> Travel Ticket</h1>
            <p>Varanasi Travel & Tourism</p>
        </div>
        
        <div class="ticket-body">
            <img src="<%= packageImage %>" alt="<%= packageName %>" class="ticket-image">
            
            <div class="ticket-info">
                <div class="info-item">
                    <div class="info-label">Package Name</div>
                    <div class="info-value"><%= packageName %></div>
                </div>
                <div class="info-item">
                    <div class="info-label">Booking Reference</div>
                    <div class="info-value"><%= bookingRef %></div>
                </div>
                <div class="info-item">
                    <div class="info-label">Travel Date</div>
                    <div class="info-value"><%= bookingDate %></div>
                </div>
                <div class="info-item">
                    <div class="info-label">Number of Guests</div>
                    <div class="info-value"><%= numGuests %> Guest<%= numGuests > 1 ? "s" : "" %></div>
                </div>
                <div class="info-item">
                    <div class="info-label">Status</div>
                    <div class="info-value">
                        <span class="status-<%= status.toLowerCase() %>"><%= status %></span>
                    </div>
                </div>
                <div class="info-item">
                    <div class="info-label">Booked On</div>
                    <div class="info-value"><%= createdAt.substring(0, 10) %></div>
                </div>
            </div>
            
            <div class="total-section">
                <div class="total-label">Total Amount Paid</div>
                <div class="total-value">₹<%= String.format("%,.0f", totalAmount) %></div>
            </div>
        </div>
        
        <div class="ticket-footer">
            <div class="barcode">||| <%= bookingRef %> |||</div>
            <p><i class="fas fa-user"></i> <%= userName %> | <i class="fas fa-envelope"></i> <%= userEmail %></p>
            <p style="margin-top: 15px; color: #6b7280;">Please present this ticket at the time of travel. Have a wonderful trip!</p>
        </div>
    </div>
    
    <button class="print-btn" onclick="window.print()">
        <i class="fas fa-print"></i> Print / Save Ticket
    </button>
</body>
</html>
