<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    // Check if user is logged in and is admin
    Integer userId = (Integer) session.getAttribute("userId");
    String userRole = (String) session.getAttribute("userRole");
    String userName = (String) session.getAttribute("userName");
    
    if (userId == null || !"admin".equals(userRole)) {
        response.sendRedirect("../login.jsp?error=unauthorized");
        return;
    }
    
    String id = request.getParameter("id");
    
    if (id == null || id.isEmpty()) {
        response.sendRedirect("bookings.jsp?error=Booking ID required");
        return;
    }
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    String bookingRef = "";
    String packageName = "";
    String customerName = "";
    String customerEmail = "";
    String customerPhone = "";
    String bookingDate = "";
    int numGuests = 0;
    double totalAmount = 0;
    String status = "";
    String specialRequests = "";
    String createdAt = "";
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/varanasi_travel", "root", "");
        
        pstmt = conn.prepareStatement(
            "SELECT b.*, p.name as package_name, u.first_name, u.last_name, u.email as user_email " +
            "FROM bookings b " +
            "JOIN packages p ON b.package_id = p.id " +
            "LEFT JOIN users u ON b.user_id = u.id " +
            "WHERE b.id = ?"
        );
        pstmt.setInt(1, Integer.parseInt(id));
        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            bookingRef = rs.getString("booking_ref");
            packageName = rs.getString("package_name");
            customerName = rs.getString("contact_name") != null ? 
                rs.getString("contact_name") : 
                (rs.getString("first_name") != null ? rs.getString("first_name") + " " + rs.getString("last_name") : "Guest");
            customerEmail = rs.getString("contact_email") != null ? 
                rs.getString("contact_email") : rs.getString("user_email");
            customerPhone = rs.getString("contact_phone");
            bookingDate = rs.getString("booking_date");
            numGuests = rs.getInt("num_guests");
            totalAmount = rs.getDouble("total_amount");
            status = rs.getString("status");
            specialRequests = rs.getString("special_requests");
            createdAt = rs.getString("created_at");
        } else {
            response.sendRedirect("bookings.jsp?error=Booking not found");
            return;
        }
        
    } catch (Exception e) {
        response.sendRedirect("bookings.jsp?error=" + e.getMessage());
        return;
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        try { if (conn != null) conn.close(); } catch (Exception e) {}
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>View Booking - Varanasi Travel</title>
    <link rel="stylesheet" href="css/admin.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>
    <div class="admin-wrapper">
        <!-- Sidebar -->
        <aside class="sidebar">
            <div class="sidebar-header">
                <div class="logo">
                    <i class="fas fa-om"></i>
                    <span>Admin Panel</span>
                </div>
            </div>
            
            <nav class="sidebar-nav">
                <ul>
                    <li>
                        <a href="dashboard.jsp">
                            <i class="fas fa-tachometer-alt"></i>
                            <span>Dashboard</span>
                        </a>
                    </li>
                    <li>
                        <a href="packages.jsp">
                            <i class="fas fa-box"></i>
                            <span>Packages</span>
                        </a>
                    </li>
                    <li class="active">
                        <a href="bookings.jsp">
                            <i class="fas fa-calendar-check"></i>
                            <span>Bookings</span>
                        </a>
                    </li>
                    <li>
                        <a href="users.jsp">
                            <i class="fas fa-users"></i>
                            <span>Users</span>
                        </a>
                    </li>
                    <li>
                        <a href="../home.jsp" target="_blank">
                            <i class="fas fa-external-link-alt"></i>
                            <span>View Site</span>
                        </a>
                    </li>
                </ul>
            </nav>
            
            <div class="sidebar-footer">
                <a href="../auth/logout.jsp" class="logout-btn">
                    <i class="fas fa-sign-out-alt"></i>
                    <span>Logout</span>
                </a>
            </div>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <!-- Header -->
            <header class="admin-header">
                <div class="header-left">
                    <button class="menu-toggle" id="menuToggle">
                        <i class="fas fa-bars"></i>
                    </button>
                    <h1>Booking Details</h1>
                </div>
                <div class="header-right">
                    <div class="admin-user">
                        <span>Welcome, <%= userName != null ? userName : "Admin" %></span>
                        <div class="user-avatar">
                            <i class="fas fa-user-shield"></i>
                        </div>
                    </div>
                </div>
            </header>

            <!-- Content -->
            <div class="dashboard-content">
                <!-- Page Header -->
                <div class="page-header">
                    <div class="breadcrumb">
                        <a href="dashboard.jsp">Home</a>
                        <i class="fas fa-chevron-right"></i>
                        <a href="bookings.jsp">Bookings</a>
                        <i class="fas fa-chevron-right"></i>
                        <span>View Booking</span>
                    </div>
                    <div style="display: flex; align-items: center; justify-content: space-between; gap: 20px;">
                        <h1 class="page-title">Booking Details</h1>
                        <div>
                            <% if ("PENDING".equals(status)) { %>
                            <span class="badge badge-pending" style="font-size: 1rem; padding: 10px 20px;"><i class="fas fa-clock"></i> Pending Approval</span>
                            <% } else if ("CONFIRMED".equals(status)) { %>
                            <span class="badge badge-confirmed" style="font-size: 1rem; padding: 10px 20px;"><i class="fas fa-check-circle"></i> Confirmed</span>
                            <% } else if ("CANCELLED".equals(status)) { %>
                            <span class="badge badge-cancelled" style="font-size: 1rem; padding: 10px 20px;"><i class="fas fa-times-circle"></i> Cancelled</span>
                            <% } %>
                        </div>
                    </div>
                </div>

                <!-- Booking Overview Card -->
                <div class="content-card" style="margin-bottom: 25px;">
                    <div class="card-header" style="background: linear-gradient(135deg, rgba(255,107,53,0.08) 0%, rgba(255,107,53,0.02) 100%); border-bottom: 1px solid rgba(255,107,53,0.15);">
                        <div>
                            <h3 style="font-size: 1.3rem; color: var(--secondary);"><i class="fas fa-ticket-alt" style="color: var(--primary); margin-right: 10px;"></i>Booking #<%= bookingRef %></h3>
                            <small style="color: var(--gray-dark);"><i class="fas fa-calendar" style="margin-right: 5px;"></i>Created on <%= createdAt %></small>
                        </div>
                        <div style="text-align: right;">
                            <p style="font-size: 1.8rem; font-weight: 700; color: var(--primary);">Rs. <%= String.format("%,.2f", totalAmount) %></p>
                            <small style="color: var(--gray-dark);">Total Amount</small>
                        </div>
                    </div>
                </div>

                <!-- Two Column Layout -->
                <div class="content-grid">
                    <!-- Left Column - Package & Booking Info -->
                    <div>
                        <div class="content-card" style="margin-bottom: 25px;">
                            <div class="card-header">
                                <h3><i class="fas fa-box" style="color: var(--primary); margin-right: 10px;"></i>Package Information</h3>
                            </div>
                            <div class="card-body">
                                <div class="form-group" style="margin-bottom: 20px;">
                                    <label style="font-size: 0.9rem; color: var(--gray-dark); margin-bottom: 8px; display: block;">Package Name</label>
                                    <p style="font-size: 1.2rem; font-weight: 600; color: var(--secondary);"><%= packageName %></p>
                                </div>
                                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
                                    <div class="form-group" style="margin-bottom: 0;">
                                        <label style="font-size: 0.9rem; color: var(--gray-dark); margin-bottom: 8px; display: block;">Booking Date</label>
                                        <p style="font-weight: 500; color: var(--secondary);"><i class="fas fa-calendar-day" style="color: var(--primary); margin-right: 8px;"></i><%= bookingDate %></p>
                                    </div>
                                    <div class="form-group" style="margin-bottom: 0;">
                                        <label style="font-size: 0.9rem; color: var(--gray-dark); margin-bottom: 8px; display: block;">Number of Guests</label>
                                        <p style="font-weight: 500; color: var(--secondary);"><i class="fas fa-users" style="color: var(--primary); margin-right: 8px;"></i><%= numGuests %> person<%= numGuests > 1 ? "s" : "" %></p>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <% if (specialRequests != null && !specialRequests.isEmpty()) { %>
                        <div class="content-card">
                            <div class="card-header" style="background: linear-gradient(135deg, rgba(59,130,246,0.08) 0%, rgba(59,130,246,0.02) 100%); border-bottom: 1px solid rgba(59,130,246,0.15);">
                                <h3><i class="fas fa-comment-alt" style="color: var(--info); margin-right: 10px;"></i>Special Requests</h3>
                            </div>
                            <div class="card-body">
                                <div style="background: #f8fafc; padding: 20px; border-radius: var(--radius); border-left: 4px solid var(--info);">
                                    <p style="color: var(--secondary); line-height: 1.6; margin: 0;"><%= specialRequests %></p>
                                </div>
                            </div>
                        </div>
                        <% } %>
                    </div>

                    <!-- Right Column - Customer Info -->
                    <div>
                        <div class="content-card">
                            <div class="card-header" style="background: linear-gradient(135deg, rgba(139,92,246,0.08) 0%, rgba(139,92,246,0.02) 100%); border-bottom: 1px solid rgba(139,92,246,0.15);">
                                <h3><i class="fas fa-user" style="color: var(--purple); margin-right: 10px;"></i>Customer Information</h3>
                            </div>
                            <div class="card-body">
                                <div style="display: flex; align-items: center; gap: 20px; margin-bottom: 25px; padding-bottom: 25px; border-bottom: 1px solid #e2e8f0;">
                                    <div class="table-user-avatar" style="width: 70px; height: 70px; font-size: 1.8rem; background: var(--gradient-purple);">
                                        <%= customerName.charAt(0) %>
                                    </div>
                                    <div>
                                        <p style="font-size: 1.3rem; font-weight: 600; color: var(--secondary); margin-bottom: 5px;"><%= customerName %></p>
                                        <span class="badge badge-customer"><i class="fas fa-user" style="margin-right: 5px;"></i>Customer</span>
                                    </div>
                                </div>
                                
                                <div class="form-group" style="margin-bottom: 20px;">
                                    <label style="font-size: 0.9rem; color: var(--gray-dark); margin-bottom: 8px; display: block;"><i class="fas fa-envelope" style="margin-right: 8px; width: 16px;"></i>Email Address</label>
                                    <p style="font-weight: 500; color: var(--secondary);"><%= customerEmail != null ? customerEmail : "-" %></p>
                                </div>
                                
                                <div class="form-group" style="margin-bottom: 0;">
                                    <label style="font-size: 0.9rem; color: var(--gray-dark); margin-bottom: 8px; display: block;"><i class="fas fa-phone" style="margin-right: 8px; width: 16px;"></i>Phone Number</label>
                                    <p style="font-weight: 500; color: var(--secondary);"><%= customerPhone != null && !customerPhone.isEmpty() ? customerPhone : "-" %></p>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Action Buttons -->
                <div style="display: flex; gap: 15px; margin-top: 25px; padding-top: 25px; border-top: 1px solid #e2e8f0;">
                    <a href="bookings.jsp" class="btn btn-secondary">
                        <i class="fas fa-arrow-left"></i> Back to Bookings
                    </a>
                    
                    <% if ("PENDING".equals(status)) { %>
                    <div style="display: flex; gap: 15px; margin-left: auto;">
                        <a href="booking-update.jsp?id=<%= id %>&status=CANCELLED" class="btn btn-danger" onclick="return confirm('Are you sure you want to cancel this booking?');">
                            <i class="fas fa-times"></i> Cancel Booking
                        </a>
                        <a href="booking-update.jsp?id=<%= id %>&status=CONFIRMED" class="btn btn-success" onclick="return confirm('Confirm this booking?');">
                            <i class="fas fa-check"></i> Confirm Booking
                        </a>
                    </div>
                    <% } else if ("CONFIRMED".equals(status)) { %>
                    <div style="margin-left: auto;">
                        <span class="badge badge-success" style="font-size: 1rem; padding: 12px 20px;"><i class="fas fa-check-circle" style="margin-right: 8px;"></i>This booking has been confirmed</span>
                    </div>
                    <% } else if ("CANCELLED".equals(status)) { %>
                    <div style="margin-left: auto;">
                        <span class="badge badge-danger" style="font-size: 1rem; padding: 12px 20px;"><i class="fas fa-times-circle" style="margin-right: 8px;"></i>This booking has been cancelled</span>
                    </div>
                    <% } %>
                </div>
            </div>
        </main>
    </div>

    <script>
        document.getElementById('menuToggle').addEventListener('click', function() {
            document.querySelector('.sidebar').classList.toggle('active');
        });
    </script>
</body>
</html>
