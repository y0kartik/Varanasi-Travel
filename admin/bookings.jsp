<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%
    // Check if user is logged in and is admin
    Integer userId = (Integer) session.getAttribute("userId");
    String userRole = (String) session.getAttribute("userRole");
    String userName = (String) session.getAttribute("userName");
    
    if (userId == null || !"admin".equals(userRole)) {
        response.sendRedirect("../login.jsp?error=unauthorized");
        return;
    }
    
    String statusFilter = request.getParameter("status");
    String message = request.getParameter("message");
    String error = request.getParameter("error");
    
    // Stats
    int totalBookings = 0;
    int pendingCount = 0;
    int confirmedCount = 0;
    int cancelledCount = 0;
    double totalRevenue = 0;
    
    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/varanasi_travel", "root", "");
        stmt = conn.createStatement();
        
        // Get counts
        rs = stmt.executeQuery("SELECT COUNT(*) FROM bookings");
        if (rs.next()) totalBookings = rs.getInt(1);
        rs.close();
        
        rs = stmt.executeQuery("SELECT COUNT(*) FROM bookings WHERE status = 'PENDING'");
        if (rs.next()) pendingCount = rs.getInt(1);
        rs.close();
        
        rs = stmt.executeQuery("SELECT COUNT(*) FROM bookings WHERE status = 'CONFIRMED'");
        if (rs.next()) confirmedCount = rs.getInt(1);
        rs.close();
        
        rs = stmt.executeQuery("SELECT COUNT(*) FROM bookings WHERE status = 'CANCELLED'");
        if (rs.next()) cancelledCount = rs.getInt(1);
        rs.close();
        
        rs = stmt.executeQuery("SELECT SUM(total_amount) FROM bookings WHERE status = 'CONFIRMED'");
        if (rs.next()) totalRevenue = rs.getDouble(1);
        rs.close();
        
    } catch (Exception e) {
        // Silently handle
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Bookings - Varanasi Travel</title>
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
                    <h1>Manage Bookings</h1>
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
                        <span>Bookings</span>
                    </div>
                    <h1 class="page-title">Manage Bookings</h1>
                </div>

                <!-- Alerts -->
                <% if (message != null) { %>
                <div class="alert alert-success">
                    <i class="fas fa-check-circle"></i>
                    <span><%= message %></span>
                    <button class="alert-close" onclick="this.parentElement.remove()">
                        <i class="fas fa-times"></i>
                    </button>
                </div>
                <% } %>
                <% if (error != null) { %>
                <div class="alert alert-danger">
                    <i class="fas fa-exclamation-circle"></i>
                    <span><%= error %></span>
                    <button class="alert-close" onclick="this.parentElement.remove()">
                        <i class="fas fa-times"></i>
                    </button>
                </div>
                <% } %>

                <!-- Stats Overview -->
                <div class="stats-grid" style="grid-template-columns: repeat(4, 1fr);">
                    <div class="stat-card">
                        <div class="stat-icon bookings">
                            <i class="fas fa-calendar-check"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= totalBookings %></h3>
                            <p>Total Bookings</p>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon pending" style="background: linear-gradient(135deg, rgba(245,158,11,0.15) 0%, rgba(245,158,11,0.05) 100%); color: var(--warning);">
                            <i class="fas fa-clock"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= pendingCount %></h3>
                            <p>Pending</p>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon" style="background: linear-gradient(135deg, rgba(16,185,129,0.15) 0%, rgba(16,185,129,0.05) 100%); color: var(--success);">
                            <i class="fas fa-check-circle"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= confirmedCount %></h3>
                            <p>Confirmed</p>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon revenue">
                            <i class="fas fa-rupee-sign"></i>
                        </div>
                        <div class="stat-info">
                            <h3>Rs. <%= String.format("%,.0f", totalRevenue) %></h3>
                            <p>Revenue</p>
                        </div>
                    </div>
                </div>

                <!-- Filter Tabs -->
                <div class="filter-tabs">
                    <a href="bookings.jsp" class="tab <%= statusFilter == null ? "active" : "" %>">
                        <i class="fas fa-th-list"></i> All <span class="badge badge-secondary" style="margin-left: 8px;"><%= totalBookings %></span>
                    </a>
                    <a href="bookings.jsp?status=PENDING" class="tab <%= "PENDING".equals(statusFilter) ? "active" : "" %>">
                        <i class="fas fa-clock"></i> Pending <span class="badge badge-pending" style="margin-left: 8px;"><%= pendingCount %></span>
                    </a>
                    <a href="bookings.jsp?status=CONFIRMED" class="tab <%= "CONFIRMED".equals(statusFilter) ? "active" : "" %>">
                        <i class="fas fa-check"></i> Confirmed <span class="badge badge-confirmed" style="margin-left: 8px;"><%= confirmedCount %></span>
                    </a>
                    <a href="bookings.jsp?status=CANCELLED" class="tab <%= "CANCELLED".equals(statusFilter) ? "active" : "" %>">
                        <i class="fas fa-times"></i> Cancelled <span class="badge badge-cancelled" style="margin-left: 8px;"><%= cancelledCount %></span>
                    </a>
                </div>

                <!-- Bookings Table -->
                <div class="table-container">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Booking Ref</th>
                                <th>Package</th>
                                <th>Customer</th>
                                <th>Contact</th>
                                <th>Date</th>
                                <th>Guests</th>
                                <th>Amount</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% 
                            PreparedStatement pstmt = null;
                            
                            try {
                                String sql = "SELECT b.*, p.name as package_name, u.first_name, u.last_name, u.email as user_email, p.image_url " +
                                           "FROM bookings b " +
                                           "JOIN packages p ON b.package_id = p.id " +
                                           "LEFT JOIN users u ON b.user_id = u.id ";
                                
                                if (statusFilter != null && !statusFilter.isEmpty()) {
                                    sql += "WHERE b.status = ? ";
                                }
                                sql += "ORDER BY b.created_at DESC";
                                
                                pstmt = conn.prepareStatement(sql);
                                if (statusFilter != null && !statusFilter.isEmpty()) {
                                    pstmt.setString(1, statusFilter);
                                }
                                
                                rs = pstmt.executeQuery();
                                
                                boolean hasBookings = false;
                                while (rs.next()) {
                                    hasBookings = true;
                                    String status = rs.getString("status");
                                    String statusBadge = "";
                                    if ("CONFIRMED".equals(status)) {
                                        statusBadge = "<span class='badge badge-confirmed'><i class='fas fa-check'></i> Confirmed</span>";
                                    } else if ("PENDING".equals(status)) {
                                        statusBadge = "<span class='badge badge-pending'><i class='fas fa-clock'></i> Pending</span>";
                                    } else if ("CANCELLED".equals(status)) {
                                        statusBadge = "<span class='badge badge-cancelled'><i class='fas fa-times'></i> Cancelled</span>";
                                    } else {
                                        statusBadge = "<span class='badge badge-secondary'>" + status + "</span>";
                                    }
                                    
                                    String customerName = rs.getString("contact_name") != null ? rs.getString("contact_name") : 
                                        (rs.getString("first_name") != null ? rs.getString("first_name") + " " + rs.getString("last_name") : "Guest");
                                    String email = rs.getString("contact_email") != null ? rs.getString("contact_email") : rs.getString("user_email");
                                    String phone = rs.getString("contact_phone");
                            %>
                            <tr>
                                <td><strong style="color: var(--primary);">#<%= rs.getString("booking_ref") %></strong></td>
                                <td>
                                    <div class="table-user">
                                        <% if (rs.getString("image_url") != null && !rs.getString("image_url").isEmpty()) { %>
                                        <img src="<%= rs.getString("image_url") %>" alt="" class="table-img" style="width: 50px; height: 40px; border-radius: var(--radius-sm);">
                                        <% } else { %>
                                        <div class="table-user-avatar" style="width: 40px; height: 40px; font-size: 0.9rem;">
                                            <i class="fas fa-image"></i>
                                        </div>
                                        <% } %>
                                        <span style="font-weight: 500;"><%= rs.getString("package_name") %></span>
                                    </div>
                                </td>
                                <td>
                                    <div class="table-user">
                                        <div class="table-user-avatar" style="width: 36px; height: 36px; font-size: 0.85rem;">
                                            <%= customerName.charAt(0) %>
                                        </div>
                                        <span style="font-weight: 500;"><%= customerName %></span>
                                    </div>
                                </td>
                                <td>
                                    <small style="color: var(--gray-dark);"><i class="fas fa-envelope" style="margin-right: 5px;"></i><%= email != null ? email : "-" %></small><br>
                                    <% if (phone != null && !phone.isEmpty()) { %>
                                    <small style="color: var(--gray-dark);"><i class="fas fa-phone" style="margin-right: 5px;"></i><%= phone %></small>
                                    <% } %>
                                </td>
                                <td><%= rs.getDate("booking_date") %></td>
                                <td><span class="badge badge-secondary"><i class="fas fa-users" style="margin-right: 5px;"></i><%= rs.getInt("num_guests") %></span></td>
                                <td style="font-weight: 600; color: var(--primary);">Rs. <%= String.format("%,.0f", rs.getDouble("total_amount")) %></td>
                                <td><%= statusBadge %></td>
                                <td>
                                    <div class="action-btns">
                                        <a href="booking-view.jsp?id=<%= rs.getInt("id") %>" class="btn-icon view" title="View Details">
                                            <i class="fas fa-eye"></i>
                                        </a>
                                        <% if ("PENDING".equals(status)) { %>
                                        <a href="booking-update.jsp?id=<%= rs.getInt("id") %>&status=CONFIRMED" 
                                           class="btn-icon confirm" title="Confirm Booking" onclick="return confirm('Confirm this booking?');">
                                            <i class="fas fa-check"></i>
                                        </a>
                                        <a href="booking-update.jsp?id=<%= rs.getInt("id") %>&status=CANCELLED" 
                                           class="btn-icon cancel" title="Cancel Booking" onclick="return confirm('Cancel this booking?');">
                                            <i class="fas fa-times"></i>
                                        </a>
                                        <% } %>
                                    </div>
                                </td>
                            </tr>
                            <% 
                                }
                                if (!hasBookings) {
                            %>
                            <tr>
                                <td colspan="9" style="text-align: center; padding: 60px 20px;">
                                    <div style="color: var(--gray);">
                                        <i class="fas fa-inbox" style="font-size: 3rem; margin-bottom: 15px; display: block; opacity: 0.5;"></i>
                                        <p style="font-size: 1.1rem; margin-bottom: 5px;">No bookings found</p>
                                        <small><%= statusFilter != null ? "No " + statusFilter.toLowerCase() + " bookings available." : "Start by adding a new booking from the site." %></small>
                                    </div>
                                </td>
                            </tr>
                            <% 
                                }
                            } catch (Exception e) {
                            %>
                            <tr>
                                <td colspan="9" style="text-align: center; padding: 40px; color: var(--danger);">
                                    <i class="fas fa-exclamation-triangle" style="font-size: 2rem; margin-bottom: 10px; display: block;"></i>
                                    Error loading bookings: <%= e.getMessage() %>
                                </td>
                            </tr>
                            <% 
                            } finally {
                                try { if (rs != null) rs.close(); } catch (Exception e) {}
                                try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
                                try { if (stmt != null) stmt.close(); } catch (Exception e) {}
                                try { if (conn != null) conn.close(); } catch (Exception e) {}
                            }
                            %>
                        </tbody>
                    </table>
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
