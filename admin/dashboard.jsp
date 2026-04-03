<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.*" %>
<%
    // Check if user is logged in and is admin
    Integer userId = (Integer) session.getAttribute("userId");
    String userRole = (String) session.getAttribute("userRole");
    String userName = (String) session.getAttribute("userName");
    
    if (userId == null || !"admin".equals(userRole)) {
        response.sendRedirect("../login.jsp?error=unauthorized");
        return;
    }
    
    // Database connection
    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;
    
    int totalPackages = 0;
    int totalBookings = 0;
    int totalUsers = 0;
    int pendingBookings = 0;
    int confirmedBookings = 0;
    int cancelledBookings = 0;
    double totalRevenue = 0;
    double thisMonthRevenue = 0;
    int newUsersThisMonth = 0;
    int bookingsThisMonth = 0;
    
    // Chart data
    List<Integer> monthlyBookings = new ArrayList<>();
    List<Double> monthlyRevenue = new ArrayList<>();
    List<String> monthLabels = Arrays.asList("Jan", "Feb", "Mar", "Apr", "May", "Jun");
    
    String errorMessage = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/varanasi_travel", "root", "");
        
        stmt = conn.createStatement();
        
        // Count packages
        rs = stmt.executeQuery("SELECT COUNT(*) FROM packages");
        if (rs.next()) totalPackages = rs.getInt(1);
        rs.close();
        
        // Count bookings
        rs = stmt.executeQuery("SELECT COUNT(*) FROM bookings");
        if (rs.next()) totalBookings = rs.getInt(1);
        rs.close();
        
        // Count users
        rs = stmt.executeQuery("SELECT COUNT(*) FROM users");
        if (rs.next()) totalUsers = rs.getInt(1);
        rs.close();
        
        // Count pending bookings
        rs = stmt.executeQuery("SELECT COUNT(*) FROM bookings WHERE status = 'PENDING'");
        if (rs.next()) pendingBookings = rs.getInt(1);
        rs.close();
        
        // Count confirmed bookings
        rs = stmt.executeQuery("SELECT COUNT(*) FROM bookings WHERE status = 'CONFIRMED'");
        if (rs.next()) confirmedBookings = rs.getInt(1);
        rs.close();
        
        // Count cancelled bookings
        rs = stmt.executeQuery("SELECT COUNT(*) FROM bookings WHERE status = 'CANCELLED'");
        if (rs.next()) cancelledBookings = rs.getInt(1);
        rs.close();
        
        // Calculate total revenue
        rs = stmt.executeQuery("SELECT SUM(total_amount) FROM bookings WHERE status = 'CONFIRMED'");
        if (rs.next()) totalRevenue = rs.getDouble(1);
        rs.close();
        
        // Calculate this month's revenue
        rs = stmt.executeQuery("SELECT SUM(total_amount) FROM bookings WHERE status = 'CONFIRMED' AND MONTH(created_at) = MONTH(CURRENT_DATE()) AND YEAR(created_at) = YEAR(CURRENT_DATE())");
        if (rs.next()) thisMonthRevenue = rs.getDouble(1);
        rs.close();
        
        // New users this month
        rs = stmt.executeQuery("SELECT COUNT(*) FROM users WHERE MONTH(created_at) = MONTH(CURRENT_DATE()) AND YEAR(created_at) = YEAR(CURRENT_DATE())");
        if (rs.next()) newUsersThisMonth = rs.getInt(1);
        rs.close();
        
        // Bookings this month
        rs = stmt.executeQuery("SELECT COUNT(*) FROM bookings WHERE MONTH(created_at) = MONTH(CURRENT_DATE()) AND YEAR(created_at) = YEAR(CURRENT_DATE())");
        if (rs.next()) bookingsThisMonth = rs.getInt(1);
        rs.close();
        
    } catch (Exception e) {
        // Capture error for display
        errorMessage = e.getMessage();
        System.out.println("Dashboard Error: " + e.getMessage());
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (stmt != null) stmt.close(); } catch (Exception e) {}
        try { if (conn != null) conn.close(); } catch (Exception e) {}
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - Varanasi Travel</title>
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
                    <li class="active">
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
                    <li>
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
                    <h1>Dashboard</h1>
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

            <!-- Dashboard Content -->
            <div class="dashboard-content">
                <!-- Page Header with Breadcrumb -->
                <div class="page-header">
                    <div class="breadcrumb">
                        <a href="dashboard.jsp">Home</a>
                        <i class="fas fa-chevron-right"></i>
                        <span>Dashboard</span>
                    </div>
                    <h1 class="page-title">Dashboard Overview</h1>
                </div>

                <!-- Error Display -->
                <% if (errorMessage != null) { %>
                <div class="alert alert-danger">
                    <i class="fas fa-exclamation-circle"></i>
                    <span><strong>Database Error:</strong> <%= errorMessage %></span>
                </div>
                <% } %>

                <!-- Stats Cards - 4 Column Grid -->
                <div class="stats-grid" style="grid-template-columns: repeat(4, 1fr); gap: 20px; margin-bottom: 30px;">
                    <div class="stat-card" style="padding: 25px;">
                        <div class="stat-icon packages" style="width: 55px; height: 55px; font-size: 1.4rem;">
                            <i class="fas fa-box"></i>
                        </div>
                        <div class="stat-info">
                            <h3 style="font-size: 1.8rem;"><%= totalPackages %></h3>
                            <p style="font-size: 0.9rem;">Total Packages</p>
                        </div>
                    </div>
                    
                    <div class="stat-card" style="padding: 25px;">
                        <div class="stat-icon bookings" style="width: 55px; height: 55px; font-size: 1.4rem;">
                            <i class="fas fa-calendar-check"></i>
                        </div>
                        <div class="stat-info">
                            <h3 style="font-size: 1.8rem;"><%= totalBookings %></h3>
                            <p style="font-size: 0.9rem;">Total Bookings</p>
                        </div>
                    </div>
                    
                    <div class="stat-card" style="padding: 25px;">
                        <div class="stat-icon users" style="width: 55px; height: 55px; font-size: 1.4rem;">
                            <i class="fas fa-users"></i>
                        </div>
                        <div class="stat-info">
                            <h3 style="font-size: 1.8rem;"><%= totalUsers %></h3>
                            <p style="font-size: 0.9rem;">Registered Users</p>
                        </div>
                    </div>
                    
                    <div class="stat-card" style="padding: 25px;">
                        <div class="stat-icon revenue" style="width: 55px; height: 55px; font-size: 1.4rem;">
                            <i class="fas fa-rupee-sign"></i>
                        </div>
                        <div class="stat-info">
                            <h3 style="font-size: 1.8rem;">Rs. <%= String.format("%,.0f", totalRevenue) %></h3>
                            <p style="font-size: 0.9rem;">Total Revenue</p>
                        </div>
                    </div>
                </div>

                <!-- Pending Bookings Alert -->
                <% if (pendingBookings > 0) { %>
                <div class="alert alert-warning" style="margin-bottom: 30px;">
                    <i class="fas fa-exclamation-circle"></i>
                    <span>You have <strong><%= pendingBookings %></strong> pending booking<%= pendingBookings > 1 ? "s" : "" %> waiting for approval. 
                    <a href="bookings.jsp?status=PENDING">View now <i class="fas fa-arrow-right"></i></a></span>
                </div>
                <% } %>

                <!-- Two Column Layout -->
                <div class="content-grid" style="grid-template-columns: 2fr 1fr; gap: 25px; margin-bottom: 30px;">
                    <!-- Left Column - Revenue & Stats -->
                    <div class="content-card">
                        <div class="card-header">
                            <h3><i class="fas fa-chart-line" style="color: var(--primary); margin-right: 10px;"></i>Revenue Overview</h3>
                        </div>
                        <div class="card-body">
                            <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 30px; padding: 20px; background: linear-gradient(135deg, rgba(255,107,53,0.1) 0%, rgba(255,107,53,0.02) 100%); border-radius: var(--radius); border-left: 4px solid var(--primary);">
                                <div>
                                    <p style="font-size: 0.9rem; color: var(--gray-dark); margin-bottom: 5px;">Total Revenue</p>
                                    <p style="font-size: 2rem; font-weight: 700; color: var(--primary);">Rs. <%= String.format("%,.0f", totalRevenue) %></p>
                                </div>
                                <div style="text-align: right;">
                                    <p style="font-size: 0.9rem; color: var(--gray-dark); margin-bottom: 5px;">This Month</p>
                                    <p style="font-size: 1.2rem; font-weight: 600; color: var(--secondary);">Rs. <%= String.format("%,.0f", thisMonthRevenue) %></p>
                                </div>
                            </div>
                            
                            <!-- Booking Status Summary -->
                            <h4 style="font-size: 1rem; margin-bottom: 20px; color: var(--secondary);"><i class="fas fa-chart-pie" style="margin-right: 8px; color: var(--info);"></i>Booking Status</h4>
                            <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 15px;">
                                <div style="text-align: center; padding: 20px; background: rgba(16,185,129,0.08); border-radius: var(--radius);">
                                    <div style="width: 50px; height: 50px; background: rgba(16,185,129,0.15); border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 10px; color: var(--success); font-size: 1.2rem;">
                                        <i class="fas fa-check"></i>
                                    </div>
                                    <p style="font-size: 1.5rem; font-weight: 700; color: var(--success);"><%= confirmedBookings %></p>
                                    <p style="font-size: 0.85rem; color: var(--gray-dark);">Confirmed</p>
                                </div>
                                <div style="text-align: center; padding: 20px; background: rgba(245,158,11,0.08); border-radius: var(--radius);">
                                    <div style="width: 50px; height: 50px; background: rgba(245,158,11,0.15); border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 10px; color: var(--warning); font-size: 1.2rem;">
                                        <i class="fas fa-clock"></i>
                                    </div>
                                    <p style="font-size: 1.5rem; font-weight: 700; color: var(--warning);"><%= pendingBookings %></p>
                                    <p style="font-size: 0.85rem; color: var(--gray-dark);">Pending</p>
                                </div>
                                <div style="text-align: center; padding: 20px; background: rgba(239,68,68,0.08); border-radius: var(--radius);">
                                    <div style="width: 50px; height: 50px; background: rgba(239,68,68,0.15); border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 10px; color: var(--danger); font-size: 1.2rem;">
                                        <i class="fas fa-times"></i>
                                    </div>
                                    <p style="font-size: 1.5rem; font-weight: 700; color: var(--danger);"><%= cancelledBookings %></p>
                                    <p style="font-size: 0.85rem; color: var(--gray-dark);">Cancelled</p>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Right Column - Quick Actions -->
                    <div class="content-card">
                        <div class="card-header">
                            <h3><i class="fas fa-bolt" style="color: var(--primary); margin-right: 10px;"></i>Quick Actions</h3>
                        </div>
                        <div class="card-body" style="padding: 20px;">
                            <div style="display: flex; flex-direction: column; gap: 12px;">
                                <a href="package-form.jsp" class="btn btn-primary" style="justify-content: flex-start; padding: 12px 20px;">
                                    <i class="fas fa-plus-circle"></i> Add Package
                                </a>
                                <a href="bookings.jsp" class="btn btn-secondary" style="justify-content: flex-start; padding: 12px 20px;">
                                    <i class="fas fa-list"></i> View Bookings
                                </a>
                                <a href="users.jsp" class="btn btn-secondary" style="justify-content: flex-start; padding: 12px 20px;">
                                    <i class="fas fa-user-plus"></i> Manage Users
                                </a>
                                <!-- <a href="../packages.jsp" target="_blank" class="btn btn-outline" style="justify-content: flex-start; padding: 12px 20px;">
                                    <i class="fas fa-eye"></i> Preview Site
                                </a> -->
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Recent Bookings Table -->
                <div class="content-card" style="margin-bottom: 30px;">
                    <div class="card-header">
                        <h3><i class="fas fa-calendar-alt" style="color: var(--primary); margin-right: 10px;"></i>Recent Bookings</h3>
                        <a href="bookings.jsp" class="btn btn-sm btn-outline">View All</a>
                    </div>
                    <div class="card-body" style="padding: 0;">
                        <div class="table-container" style="border: none; box-shadow: none; border-radius: 0;">
                            <table class="data-table">
                                <thead>
                                    <tr>
                                        <th>Booking Ref</th>
                                        <th>Package</th>
                                        <th>Customer</th>
                                        <th>Amount</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% 
                                    try {
                                        Class.forName("com.mysql.cj.jdbc.Driver");
                                        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/varanasi_travel", "root", "");
                                        stmt = conn.createStatement();
                                        rs = stmt.executeQuery(
                                            "SELECT b.booking_ref, p.name as package_name, u.first_name, u.last_name, " +
                                            "b.booking_date, b.total_amount, b.status " +
                                            "FROM bookings b " +
                                            "JOIN packages p ON b.package_id = p.id " +
                                            "LEFT JOIN users u ON b.user_id = u.id " +
                                            "ORDER BY b.created_at DESC LIMIT 5"
                                        );
                                        
                                        boolean hasBookings = false;
                                        while (rs.next()) {
                                            hasBookings = true;
                                            String status = rs.getString("status");
                                            String statusClass = "";
                                            String statusBadge = "";
                                            if ("CONFIRMED".equals(status)) {
                                                statusClass = "badge-confirmed";
                                                statusBadge = "<span class=\"badge badge-confirmed\"><i class=\"fas fa-check\"></i> Confirmed</span>";
                                            } else if ("PENDING".equals(status)) {
                                                statusClass = "badge-pending";
                                                statusBadge = "<span class=\"badge badge-pending\"><i class=\"fas fa-clock\"></i> Pending</span>";
                                            } else if ("CANCELLED".equals(status)) {
                                                statusClass = "badge-cancelled";
                                                statusBadge = "<span class=\"badge badge-cancelled\"><i class=\"fas fa-times\"></i> Cancelled</span>";
                                            } else {
                                                statusBadge = "<span class=\"badge badge-secondary\">" + status + "</span>";
                                            }
                                    %>
                                    <tr>
                                        <td><strong style="color: var(--primary);">#<%= rs.getString("booking_ref") %></strong></td>
                                        <td><%= rs.getString("package_name") %></td>
                                        <td>
                                            <div class="table-user">
                                                <div class="table-user-avatar" style="width: 32px; height: 32px; font-size: 0.8rem;">
                                                    <%= rs.getString("first_name") != null ? rs.getString("first_name").substring(0,1) : "G" %>
                                                </div>
                                                <span style="font-weight: 500;"><%= rs.getString("first_name") != null ? rs.getString("first_name") + " " + rs.getString("last_name") : "Guest" %></span>
                                            </div>
                                        </td>
                                        <td style="font-weight: 600; color: var(--primary);">Rs. <%= String.format("%,.0f", rs.getDouble("total_amount")) %></td>
                                        <td><%= statusBadge %></td>
                                    </tr>
                                    <% 
                                        }
                                        if (!hasBookings) {
                                    %>
                                    <tr>
                                        <td colspan="5" style="text-align: center; padding: 40px; color: var(--gray);">
                                            <i class="fas fa-inbox" style="font-size: 2rem; margin-bottom: 10px; display: block;"></i>
                                            No bookings found
                                        </td>
                                    </tr>
                                    <% 
                                        }
                                    } catch (Exception e) {
                                    %>
                                    <tr>
                                        <td colspan="5" style="text-align: center; padding: 40px; color: var(--gray);">
                                            <i class="fas fa-exclamation-triangle" style="font-size: 2rem; margin-bottom: 10px; display: block;"></i>
                                            Error loading bookings
                                        </td>
                                    </tr>
                                    <% 
                                    } finally {
                                        try { if (rs != null) rs.close(); } catch (Exception e) {}
                                        try { if (stmt != null) stmt.close(); } catch (Exception e) {}
                                        try { if (conn != null) conn.close(); } catch (Exception e) {}
                                    }
                                    %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
        </main>
    </div>

    <script>
        // Mobile menu toggle
        document.getElementById('menuToggle').addEventListener('click', function() {
            document.querySelector('.sidebar').classList.toggle('active');
        });
    </script>
</body>
</html>
