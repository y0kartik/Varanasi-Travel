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
    
    String message = request.getParameter("message");
    String error = request.getParameter("error");
    String categoryFilter = request.getParameter("category");
    String statusFilter = request.getParameter("status");
    String featuredFilter = request.getParameter("featured");
    
    // Stats
    int totalPackages = 0;
    int activeCount = 0;
    int inactiveCount = 0;
    int featuredCount = 0;
    Map<String, Integer> categoryCounts = new HashMap<>();
    
    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/varanasi_travel", "root", "");
        stmt = conn.createStatement();
        
        // Get counts
        rs = stmt.executeQuery("SELECT COUNT(*) FROM packages");
        if (rs.next()) totalPackages = rs.getInt(1);
        rs.close();
        
        rs = stmt.executeQuery("SELECT COUNT(*) FROM packages WHERE is_active = true");
        if (rs.next()) activeCount = rs.getInt(1);
        rs.close();
        
        rs = stmt.executeQuery("SELECT COUNT(*) FROM packages WHERE is_active = false");
        if (rs.next()) inactiveCount = rs.getInt(1);
        rs.close();
        
        rs = stmt.executeQuery("SELECT COUNT(*) FROM packages WHERE is_featured = true");
        if (rs.next()) featuredCount = rs.getInt(1);
        rs.close();
        
        // Get category counts
        rs = stmt.executeQuery("SELECT category, COUNT(*) as count FROM packages GROUP BY category");
        while (rs.next()) {
            categoryCounts.put(rs.getString("category"), rs.getInt("count"));
        }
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
    <title>Manage Packages - Varanasi Travel</title>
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
                    <li class="active">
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
                    <h1>Manage Packages</h1>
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
                        <span>Packages</span>
                    </div>
                    <div style="display: flex; align-items: center; justify-content: space-between; gap: 20px;">
                        <h1 class="page-title">Manage Packages</h1>
                        <a href="package-form.jsp" class="btn btn-primary">
                            <i class="fas fa-plus"></i> Add Package
                        </a>
                    </div>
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
                        <div class="stat-icon packages">
                            <i class="fas fa-box"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= totalPackages %></h3>
                            <p>Total Packages</p>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon" style="background: linear-gradient(135deg, rgba(16,185,129,0.15) 0%, rgba(16,185,129,0.05) 100%); color: var(--success);">
                            <i class="fas fa-check-circle"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= activeCount %></h3>
                            <p>Active</p>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon" style="background: linear-gradient(135deg, rgba(245,158,11,0.15) 0%, rgba(245,158,11,0.05) 100%); color: var(--warning);">
                            <i class="fas fa-star"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= featuredCount %></h3>
                            <p>Featured</p>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon" style="background: linear-gradient(135deg, rgba(239,68,68,0.15) 0%, rgba(239,68,68,0.05) 100%); color: var(--danger);">
                            <i class="fas fa-ban"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= inactiveCount %></h3>
                            <p>Inactive</p>
                        </div>
                    </div>
                </div>

                <!-- Filter Tabs -->
                <div class="filter-tabs">
                    <a href="packages.jsp" class="tab <%= (categoryFilter == null && statusFilter == null && featuredFilter == null) ? "active" : "" %>">
                        <i class="fas fa-th-list"></i> All <span class="badge badge-secondary" style="margin-left: 8px;"><%= totalPackages %></span>
                    </a>
                    <a href="packages.jsp?status=active" class="tab <%= "active".equals(statusFilter) ? "active" : "" %>">
                        <i class="fas fa-check-circle"></i> Active <span class="badge badge-success" style="margin-left: 8px;"><%= activeCount %></span>
                    </a>
                    <a href="packages.jsp?status=inactive" class="tab <%= "inactive".equals(statusFilter) ? "active" : "" %>">
                        <i class="fas fa-ban"></i> Inactive <span class="badge badge-danger" style="margin-left: 8px;"><%= inactiveCount %></span>
                    </a>
                    <a href="packages.jsp?featured=true" class="tab <%= "true".equals(featuredFilter) ? "active" : "" %>">
                        <i class="fas fa-star"></i> Featured <span class="badge badge-featured" style="margin-left: 8px;"><%= featuredCount %></span>
                    </a>
                </div>

                <!-- Packages Table -->
                <div class="table-container">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th style="width: 80px;">Image</th>
                                <th>Package Details</th>
                                <th>Category</th>
                                <th>Duration</th>
                                <th>Price</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% 
                            PreparedStatement pstmt = null;
                            
                            try {
                                String sql = "SELECT * FROM packages WHERE 1=1 ";
                                
                                if (categoryFilter != null && !categoryFilter.isEmpty()) {
                                    sql += "AND category = ? ";
                                }
                                if ("active".equals(statusFilter)) {
                                    sql += "AND is_active = true ";
                                } else if ("inactive".equals(statusFilter)) {
                                    sql += "AND is_active = false ";
                                }
                                if ("true".equals(featuredFilter)) {
                                    sql += "AND is_featured = true ";
                                }
                                sql += "ORDER BY id DESC";
                                
                                pstmt = conn.prepareStatement(sql);
                                int paramIndex = 1;
                                if (categoryFilter != null && !categoryFilter.isEmpty()) {
                                    pstmt.setString(paramIndex++, categoryFilter);
                                }
                                
                                rs = pstmt.executeQuery();
                                
                                boolean hasPackages = false;
                                while (rs.next()) {
                                    hasPackages = true;
                                    int id = rs.getInt("id");
                                    String name = rs.getString("name");
                                    String category = rs.getString("category");
                                    String duration = rs.getString("duration");
                                    double price = rs.getDouble("price");
                                    double originalPrice = rs.getDouble("original_price");
                                    String imageUrl = rs.getString("image_url");
                                    int maxGuests = rs.getInt("max_guests");
                                    boolean isFeatured = rs.getBoolean("is_featured");
                                    boolean isActive = rs.getBoolean("is_active");
                                    
                                    // Calculate discount
                                    int discount = 0;
                                    if (originalPrice > price) {
                                        discount = (int) ((originalPrice - price) / originalPrice * 100);
                                    }
                                    
                                    String statusBadge = isActive ? 
                                        "<span class='badge badge-success'><i class='fas fa-check-circle' style='margin-right: 5px;'></i>Active</span>" : 
                                        "<span class='badge badge-danger'><i class='fas fa-ban' style='margin-right: 5px;'></i>Inactive</span>";
                                    
                                    String featuredBadge = isFeatured ? 
                                        "<span class='badge badge-featured' style='margin-left: 8px;'><i class='fas fa-star' style='margin-right: 5px;'></i>Featured</span>" : "";
                            %>
                            <tr>
                                <td>
                                    <img src="<%= imageUrl != null && !imageUrl.isEmpty() ? imageUrl : "../images/packages/default.jpg" %>" 
                                         alt="<%= name %>" 
                                         class="table-img"
                                         style="width: 70px; height: 50px; object-fit: cover; border-radius: var(--radius-sm);"
                                         onerror="this.src='../images/packages/default.jpg'">
                                </td>
                                <td>
                                    <div style="display: flex; flex-direction: column; gap: 4px;">
                                        <span style="font-weight: 600; color: var(--secondary);"><%= name %></span>
                                        <small style="color: var(--gray-dark);">
                                            <i class="fas fa-users" style="margin-right: 5px;"></i>Max <%= maxGuests %> guests
                                            <% if (discount > 0) { %>
                                            <span style="color: var(--success); margin-left: 10px;">
                                                <i class="fas fa-tag" style="margin-right: 3px;"></i><%= discount %>% OFF
                                            </span>
                                            <% } %>
                                        </small>
                                    </div>
                                </td>
                                <td><span class="badge badge-category"><i class="fas fa-folder" style="margin-right: 5px;"></i><%= category %></span></td>
                                <td><span class="badge badge-secondary"><i class="fas fa-clock" style="margin-right: 5px;"></i><%= duration %></span></td>
                                <td>
                                    <div style="display: flex; flex-direction: column;">
                                        <span style="font-weight: 600; color: var(--primary);">Rs. <%= String.format("%,.0f", price) %></span>
                                        <% if (originalPrice > price) { %>
                                        <small style="text-decoration: line-through; color: var(--gray);">Rs. <%= String.format("%,.0f", originalPrice) %></small>
                                        <% } %>
                                    </div>
                                </td>
                                <td>
                                    <%= statusBadge %>
                                    <%= featuredBadge %>
                                </td>
                                <td>
                                    <div class="action-btns">
                                        <a href="package-form.jsp?id=<%= id %>" class="btn-icon edit" title="Edit Package">
                                            <i class="fas fa-edit"></i>
                                        </a>
                                        <a href="package-delete.jsp?id=<%= id %>" 
                                           class="btn-icon delete" 
                                           title="Delete Package"
                                           onclick="return confirm('Are you sure you want to delete this package? This action cannot be undone.')">
                                            <i class="fas fa-trash"></i>
                                        </a>
                                    </div>
                                </td>
                            </tr>
                            <% 
                                }
                                if (!hasPackages) {
                            %>
                            <tr>
                                <td colspan="7" style="text-align: center; padding: 60px 20px;">
                                    <div style="color: var(--gray);">
                                        <i class="fas fa-box-open" style="font-size: 3rem; margin-bottom: 15px; display: block; opacity: 0.5;"></i>
                                        <p style="font-size: 1.1rem; margin-bottom: 5px;">No packages found</p>
                                        <small>No packages match the current filters. <a href="package-form.jsp" style="color: var(--primary);">Add your first package</a></small>
                                    </div>
                                </td>
                            </tr>
                            <% 
                                }
                            } catch (Exception e) {
                            %>
                            <tr>
                                <td colspan="7" style="text-align: center; padding: 40px; color: var(--danger);">
                                    <i class="fas fa-exclamation-triangle" style="font-size: 2rem; margin-bottom: 10px; display: block;"></i>
                                    Error loading packages: <%= e.getMessage() %>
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
