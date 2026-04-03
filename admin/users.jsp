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
    String roleFilter = request.getParameter("role");
    String statusFilter = request.getParameter("status");
    
    // Stats
    int totalUsers = 0;
    int adminCount = 0;
    int customerCount = 0;
    int activeCount = 0;
    int inactiveCount = 0;
    int newUsersThisMonth = 0;
    
    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/varanasi_travel", "root", "");
        stmt = conn.createStatement();
        
        // Get counts
        rs = stmt.executeQuery("SELECT COUNT(*) FROM users");
        if (rs.next()) totalUsers = rs.getInt(1);
        rs.close();
        
        rs = stmt.executeQuery("SELECT COUNT(*) FROM users WHERE role = 'admin'");
        if (rs.next()) adminCount = rs.getInt(1);
        rs.close();
        
        rs = stmt.executeQuery("SELECT COUNT(*) FROM users WHERE role = 'customer'");
        if (rs.next()) customerCount = rs.getInt(1);
        rs.close();
        
        rs = stmt.executeQuery("SELECT COUNT(*) FROM users WHERE is_active = true");
        if (rs.next()) activeCount = rs.getInt(1);
        rs.close();
        
        rs = stmt.executeQuery("SELECT COUNT(*) FROM users WHERE is_active = false");
        if (rs.next()) inactiveCount = rs.getInt(1);
        rs.close();
        
        rs = stmt.executeQuery("SELECT COUNT(*) FROM users WHERE MONTH(created_at) = MONTH(CURRENT_DATE()) AND YEAR(created_at) = YEAR(CURRENT_DATE())");
        if (rs.next()) newUsersThisMonth = rs.getInt(1);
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
    <title>Manage Users - Varanasi Travel</title>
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
                    <li>
                        <a href="bookings.jsp">
                            <i class="fas fa-calendar-check"></i>
                            <span>Bookings</span>
                        </a>
                    </li>
                    <li class="active">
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
                    <h1>Manage Users</h1>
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
                        <span>Users</span>
                    </div>
                    <h1 class="page-title">Manage Users</h1>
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
                        <div class="stat-icon users">
                            <i class="fas fa-users"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= totalUsers %></h3>
                            <p>Total Users</p>
                            <span class="stat-trend up"><i class="fas fa-arrow-up"></i> <%= newUsersThisMonth %> New</span>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon" style="background: linear-gradient(135deg, rgba(139,92,246,0.15) 0%, rgba(139,92,246,0.05) 100%); color: var(--purple);">
                            <i class="fas fa-user-shield"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= adminCount %></h3>
                            <p>Admins</p>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon" style="background: linear-gradient(135deg, rgba(6,182,212,0.15) 0%, rgba(6,182,212,0.05) 100%); color: var(--cyan);">
                            <i class="fas fa-user"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= customerCount %></h3>
                            <p>Customers</p>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon" style="background: linear-gradient(135deg, rgba(16,185,129,0.15) 0%, rgba(16,185,129,0.05) 100%); color: var(--success);">
                            <i class="fas fa-user-check"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= activeCount %></h3>
                            <p>Active Users</p>
                            <span class="stat-trend <%= inactiveCount > 0 ? "down" : "up" %>"><i class="fas fa-<%= inactiveCount > 0 ? "exclamation" : "check" %>"></i> <%= inactiveCount %> Inactive</span>
                        </div>
                    </div>
                </div>

                <!-- Filter Tabs -->
                <div class="filter-tabs">
                    <a href="users.jsp" class="tab <%= (roleFilter == null && statusFilter == null) ? "active" : "" %>">
                        <i class="fas fa-th-list"></i> All <span class="badge badge-secondary" style="margin-left: 8px;"><%= totalUsers %></span>
                    </a>
                    <a href="users.jsp?role=admin" class="tab <%= "admin".equals(roleFilter) ? "active" : "" %>">
                        <i class="fas fa-user-shield"></i> Admins <span class="badge badge-admin" style="margin-left: 8px;"><%= adminCount %></span>
                    </a>
                    <a href="users.jsp?role=customer" class="tab <%= "customer".equals(roleFilter) ? "active" : "" %>">
                        <i class="fas fa-user"></i> Customers <span class="badge badge-customer" style="margin-left: 8px;"><%= customerCount %></span>
                    </a>
                    <a href="users.jsp?status=active" class="tab <%= "active".equals(statusFilter) ? "active" : "" %>">
                        <i class="fas fa-check-circle"></i> Active <span class="badge badge-success" style="margin-left: 8px;"><%= activeCount %></span>
                    </a>
                    <a href="users.jsp?status=inactive" class="tab <%= "inactive".equals(statusFilter) ? "active" : "" %>">
                        <i class="fas fa-ban"></i> Inactive <span class="badge badge-danger" style="margin-left: 8px;"><%= inactiveCount %></span>
                    </a>
                </div>

                <!-- Users Table -->
                <div class="table-container">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>User</th>
                                <th>Contact</th>
                                <th>Role</th>
                                <th>Status</th>
                                <th>Joined</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% 
                            PreparedStatement pstmt = null;
                            
                            try {
                                String sql = "SELECT * FROM users WHERE 1=1 ";
                                
                                if (roleFilter != null && !roleFilter.isEmpty()) {
                                    sql += "AND role = ? ";
                                }
                                if ("active".equals(statusFilter)) {
                                    sql += "AND is_active = true ";
                                } else if ("inactive".equals(statusFilter)) {
                                    sql += "AND is_active = false ";
                                }
                                sql += "ORDER BY created_at DESC";
                                
                                pstmt = conn.prepareStatement(sql);
                                int paramIndex = 1;
                                if (roleFilter != null && !roleFilter.isEmpty()) {
                                    pstmt.setString(paramIndex++, roleFilter);
                                }
                                
                                rs = pstmt.executeQuery();
                                
                                boolean hasUsers = false;
                                while (rs.next()) {
                                    hasUsers = true;
                                    int id = rs.getInt("id");
                                    String role = rs.getString("role");
                                    boolean isActive = rs.getBoolean("is_active");
                                    boolean isCurrentUser = (id == userId);
                                    String firstName = rs.getString("first_name");
                                    String lastName = rs.getString("last_name");
                                    String email = rs.getString("email");
                                    String phone = rs.getString("phone");
                                    
                                    String roleBadge = "";
                                    if ("admin".equals(role)) {
                                        roleBadge = "<span class='badge badge-admin'><i class='fas fa-user-shield' style='margin-right: 5px;'></i>Admin</span>";
                                    } else {
                                        roleBadge = "<span class='badge badge-customer'><i class='fas fa-user' style='margin-right: 5px;'></i>Customer</span>";
                                    }
                                    
                                    String statusBadge = isActive ? 
                                        "<span class='badge badge-success'><i class='fas fa-check-circle' style='margin-right: 5px;'></i>Active</span>" : 
                                        "<span class='badge badge-danger'><i class='fas fa-ban' style='margin-right: 5px;'></i>Inactive</span>";
                            %>
                            <tr>
                                <td>
                                    <div class="table-user">
                                        <div class="table-user-avatar">
                                            <%= firstName.charAt(0) %>
                                        </div>
                                        <div class="table-user-info">
                                            <span class="table-user-name"><%= firstName %> <%= lastName %></span>
                                            <span class="table-user-email">#<%= id %></span>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <div style="display: flex; flex-direction: column; gap: 4px;">
                                        <small style="color: var(--gray-dark);"><i class="fas fa-envelope" style="margin-right: 5px; width: 14px;"></i><%= email %></small>
                                        <% if (phone != null && !phone.isEmpty()) { %>
                                        <small style="color: var(--gray-dark);"><i class="fas fa-phone" style="margin-right: 5px; width: 14px;"></i><%= phone %></small>
                                        <% } %>
                                    </div>
                                </td>
                                <td><%= roleBadge %></td>
                                <td><%= statusBadge %></td>
                                <td><small style="color: var(--gray-dark);"><%= rs.getTimestamp("created_at") %></small></td>
                                <td>
                                    <div class="action-btns">
                                        <% if (!isCurrentUser) { %>
                                            <% if ("customer".equals(role)) { %>
                                            <a href="user-promote.jsp?id=<%= id %>" class="btn-icon promote" title="Promote to Admin" onclick="return confirm('Promote this user to admin?');">
                                                <i class="fas fa-arrow-up"></i>
                                            </a>
                                            <% } else { %>
                                            <a href="user-demote.jsp?id=<%= id %>" class="btn-icon demote" title="Demote to Customer" onclick="return confirm('Demote this admin to customer?');">
                                                <i class="fas fa-arrow-down"></i>
                                            </a>
                                            <% } %>
                                            
                                            <% if (isActive) { %>
                                            <a href="user-deactivate.jsp?id=<%= id %>" class="btn-icon deactivate" title="Deactivate User" onclick="return confirm('Deactivate this user?');">
                                                <i class="fas fa-ban"></i>
                                            </a>
                                            <% } else { %>
                                            <a href="user-activate.jsp?id=<%= id %>" class="btn-icon activate" title="Activate User" onclick="return confirm('Activate this user?');">
                                                <i class="fas fa-check"></i>
                                            </a>
                                            <% } %>
                                        <% } else { %>
                                            <span class="badge badge-secondary" style="padding: 8px 12px;"><i class="fas fa-user-check" style="margin-right: 5px;"></i>You</span>
                                        <% } %>
                                    </div>
                                </td>
                            </tr>
                            <% 
                                }
                                if (!hasUsers) {
                            %>
                            <tr>
                                <td colspan="6" style="text-align: center; padding: 60px 20px;">
                                    <div style="color: var(--gray);">
                                        <i class="fas fa-users" style="font-size: 3rem; margin-bottom: 15px; display: block; opacity: 0.5;"></i>
                                        <p style="font-size: 1.1rem; margin-bottom: 5px;">No users found</p>
                                        <small>No users match the current filters.</small>
                                    </div>
                                </td>
                            </tr>
                            <% 
                                }
                            } catch (Exception e) {
                            %>
                            <tr>
                                <td colspan="6" style="text-align: center; padding: 40px; color: var(--danger);">
                                    <i class="fas fa-exclamation-triangle" style="font-size: 2rem; margin-bottom: 10px; display: block;"></i>
                                    Error loading users: <%= e.getMessage() %>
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
