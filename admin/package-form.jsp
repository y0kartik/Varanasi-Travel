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
    boolean isEdit = (id != null && !id.isEmpty());
    
    // Form values
    String name = "";
    String description = "";
    String duration = "";
    String price = "";
    String originalPrice = "";
    String discount = "0";
    String imageUrl = "";
    String rating = "4.5";
    String reviewCount = "0";
    String maxGuests = "10";
    String includes = "";
    String excludes = "";
    String category = "Standard";
    boolean isFeatured = false;
    boolean isActive = true;
    
    // Load data if editing
    if (isEdit) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/varanasi_travel", "root", "");
            pstmt = conn.prepareStatement("SELECT * FROM packages WHERE id = ?");
            pstmt.setString(1, id);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                name = rs.getString("name");
                description = rs.getString("description");
                duration = rs.getString("duration");
                price = rs.getString("price");
                originalPrice = rs.getString("original_price");
                discount = rs.getString("discount_percent");
                imageUrl = rs.getString("image_url");
                rating = rs.getString("rating");
                reviewCount = rs.getString("review_count");
                maxGuests = rs.getString("max_guests");
                includes = rs.getString("includes");
                excludes = rs.getString("excludes");
                category = rs.getString("category");
                isFeatured = rs.getBoolean("is_featured");
                isActive = rs.getBoolean("is_active");
            } else {
                response.sendRedirect("packages.jsp?error=Package not found");
                return;
            }
        } catch (Exception e) {
            response.sendRedirect("packages.jsp?error=" + e.getMessage());
            return;
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= isEdit ? "Edit" : "Add" %> Package - Varanasi Travel</title>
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
                    <h1><%= isEdit ? "Edit" : "Add" %> Package</h1>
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
                        <a href="packages.jsp">Packages</a>
                        <i class="fas fa-chevron-right"></i>
                        <span><%= isEdit ? "Edit Package" : "Add Package" %></span>
                    </div>
                    <h1 class="page-title"><%= isEdit ? "Edit Package" : "Add New Package" %></h1>
                </div>

                <!-- Form -->
                <div class="form-container">
                    <form action="package-save.jsp" method="post">
                        <% if (isEdit) { %>
                        <input type="hidden" name="id" value="<%= id %>">
                        <% } %>
                        
                        <!-- Basic Information Section -->
                        <div class="form-section">
                            <h3 class="form-section-title"><i class="fas fa-info-circle"></i> Basic Information</h3>
                            
                            <div class="form-group">
                                <label for="name">Package Name <span class="required">*</span></label>
                                <input type="text" id="name" name="name" class="form-control" value="<%= name %>" placeholder="Enter package name" required>
                            </div>
                            
                            <div class="form-group">
                                <label for="description">Description</label>
                                <textarea id="description" name="description" class="form-control" rows="4" placeholder="Describe the package, what it includes, and what customers can expect..."><%= description != null ? description : "" %></textarea>
                                <small style="color: var(--gray-dark);">Provide a detailed description to help customers understand the package</small>
                            </div>
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="duration">Duration <span class="required">*</span></label>
                                    <input type="text" id="duration" name="duration" class="form-control" value="<%= duration %>" placeholder="e.g., 1 Day, 2 Hours" required>
                                </div>
                                
                                <div class="form-group">
                                    <label for="category">Category</label>
                                    <select id="category" name="category" class="form-control">
                                        <option value="Standard" <%= "Standard".equals(category) ? "selected" : "" %>>Standard</option>
                                        <option value="Spiritual" <%= "Spiritual".equals(category) ? "selected" : "" %>>Spiritual</option>
                                        <option value="Cultural" <%= "Cultural".equals(category) ? "selected" : "" %>>Cultural</option>
                                        <option value="Premium" <%= "Premium".equals(category) ? "selected" : "" %>>Premium</option>
                                        <option value="Food" <%= "Food".equals(category) ? "selected" : "" %>>Food</option>
                                    </select>
                                </div>
                            </div>
                        </div>
                        
                        <!-- Pricing Section -->
                        <div class="form-section">
                            <h3 class="form-section-title"><i class="fas fa-tag"></i> Pricing Details</h3>
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="price">Price (Rs.) <span class="required">*</span></label>
                                    <input type="number" id="price" name="price" class="form-control" value="<%= price %>" step="0.01" min="0" placeholder="0.00" required>
                                    <small style="color: var(--gray-dark);">Current selling price</small>
                                </div>
                                
                                <div class="form-group">
                                    <label for="original_price">Original Price (Rs.)</label>
                                    <input type="number" id="original_price" name="original_price" class="form-control" value="<%= originalPrice != null ? originalPrice : "" %>" step="0.01" min="0" placeholder="0.00">
                                    <small style="color: var(--gray-dark);">Original price before discount (if any)</small>
                                </div>
                            </div>
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="discount_percent">Discount (%)</label>
                                    <input type="number" id="discount_percent" name="discount_percent" class="form-control" value="<%= discount %>" min="0" max="100" placeholder="0">
                                    <small style="color: var(--gray-dark);">Percentage discount from original price</small>
                                </div>
                                
                                <div class="form-group">
                                    <label for="max_guests">Max Guests</label>
                                    <input type="number" id="max_guests" name="max_guests" class="form-control" value="<%= maxGuests %>" min="1" placeholder="10">
                                    <small style="color: var(--gray-dark);">Maximum number of guests allowed</small>
                                </div>
                            </div>
                        </div>
                        
                        <!-- Media Section -->
                        <div class="form-section">
                            <h3 class="form-section-title"><i class="fas fa-image"></i> Media</h3>
                            
                            <!-- Image Source Tabs -->
                            <div style="display: flex; gap: 0; margin-bottom: 20px; border-bottom: 2px solid #e2e8f0;">
                                <button type="button" id="urlTab" onclick="switchImageTab('url')" style="padding: 12px 24px; background: var(--primary); color: white; border: none; border-radius: 8px 8px 0 0; cursor: pointer; font-weight: 500;">
                                    <i class="fas fa-link"></i> External URL
                                </button>
                                <button type="button" id="localTab" onclick="switchImageTab('local')" style="padding: 12px 24px; background: transparent; color: var(--gray-dark); border: none; border-radius: 8px 8px 0 0; cursor: pointer; font-weight: 500;">
                                    <i class="fas fa-folder-open"></i> Local Path
                                </button>
                            </div>
                            
                            <!-- URL Input -->
                            <div id="urlInput" class="tab-content" style="display: block;">
                                <div class="form-group">
                                    <label for="image_url">External Image URL</label>
                                    <input type="url" id="image_url" name="image_url" class="form-control" value="<%= imageUrl != null ? imageUrl : "" %>" placeholder="https://example.com/image.jpg">
                                    <small style="color: var(--gray-dark);">Enter a full URL starting with http:// or https://</small>
                                </div>
                            </div>
                            
                            <!-- Local Path Input -->
                            <div id="localInput" class="tab-content" style="display: none;">
                                <div class="form-group">
                                    <label for="local_image_path">Local Image Path</label>
                                    <input type="text" id="local_image_path" name="local_image_path" class="form-control" placeholder="images/packages/your-image.jpg">
                                    <small style="color: var(--gray-dark);">Enter the path to an image on the server (e.g., images/packages/photo.jpg)</small>
                                </div>
                            </div>
                        </div>
                        
                        <!-- Package Details Section -->
                        <div class="form-section">
                            <h3 class="form-section-title"><i class="fas fa-list-check"></i> Package Details</h3>
                            
                            <div class="form-group">
                                <label for="includes">Includes (comma-separated)</label>
                                <textarea id="includes" name="includes" class="form-control" rows="3" placeholder="e.g., Professional Guide, Transport, Lunch, Entry Fees"><%= includes != null ? includes : "" %></textarea>
                                <small style="color: var(--gray-dark);">List what's included in the package, separated by commas</small>
                            </div>
                            
                            <div class="form-group">
                                <label for="excludes">Excludes (comma-separated)</label>
                                <textarea id="excludes" name="excludes" class="form-control" rows="3" placeholder="e.g., Personal expenses, Tips, Additional meals"><%= excludes != null ? excludes : "" %></textarea>
                                <small style="color: var(--gray-dark);">List what's not included in the package, separated by commas</small>
                            </div>
                        </div>
                        
                        <!-- Settings Section -->
                        <div class="form-section" style="border-bottom: none; margin-bottom: 0; padding-bottom: 0;">
                            <h3 class="form-section-title"><i class="fas fa-cog"></i> Package Settings</h3>
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label style="display: flex; align-items: center; gap: 12px; cursor: pointer; padding: 15px; background: rgba(245,158,11,0.08); border-radius: var(--radius); border: 2px solid rgba(245,158,11,0.2); transition: var(--transition);">
                                        <input type="checkbox" id="is_featured" name="is_featured" value="true" <%= isFeatured ? "checked" : "" %> style="width: 22px; height: 22px; cursor: pointer; accent-color: var(--warning);">
                                        <div>
                                            <span style="font-weight: 600; color: var(--secondary); display: block;">Featured Package</span>
                                            <small style="color: var(--gray-dark);">Show this package in featured sections</small>
                                        </div>
                                    </label>
                                </div>
                                
                                <div class="form-group">
                                    <label style="display: flex; align-items: center; gap: 12px; cursor: pointer; padding: 15px; background: rgba(16,185,129,0.08); border-radius: var(--radius); border: 2px solid rgba(16,185,129,0.2); transition: var(--transition);">
                                        <input type="checkbox" id="is_active" name="is_active" value="true" <%= isActive ? "checked" : "" %> style="width: 22px; height: 22px; cursor: pointer; accent-color: var(--success);">
                                        <div>
                                            <span style="font-weight: 600; color: var(--secondary); display: block;">Active</span>
                                            <small style="color: var(--gray-dark);">Make this package available for booking</small>
                                        </div>
                                    </label>
                                </div>
                            </div>
                        </div>
                        
                        <!-- Form Actions -->
                        <div style="display: flex; gap: 15px; margin-top: 35px; padding-top: 30px; border-top: 1px solid #e2e8f0;">
                            <a href="packages.jsp" class="btn btn-secondary">
                                <i class="fas fa-times"></i> Cancel
                            </a>
                            <button type="submit" class="btn btn-primary" style="margin-left: auto;">
                                <i class="fas fa-save"></i> <%= isEdit ? "Update Package" : "Save Package" %>
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </main>
    </div>

    <script>
        // Mobile menu toggle
        document.getElementById('menuToggle').addEventListener('click', function() {
            document.querySelector('.sidebar').classList.toggle('active');
        });
        
        // Image Tab Switching
        function switchImageTab(tab) {
            const urlTab = document.getElementById('urlTab');
            const localTab = document.getElementById('localTab');
            const urlInput = document.getElementById('urlInput');
            const localInput = document.getElementById('localInput');
            const urlField = document.getElementById('image_url');
            const localField = document.getElementById('local_image_path');
            
            if (tab === 'url') {
                urlTab.style.background = 'var(--primary)';
                urlTab.style.color = 'white';
                localTab.style.background = 'transparent';
                localTab.style.color = 'var(--gray-dark)';
                urlInput.style.display = 'block';
                localInput.style.display = 'none';
                localField.value = '';
            } else {
                localTab.style.background = 'var(--primary)';
                localTab.style.color = 'white';
                urlTab.style.background = 'transparent';
                urlTab.style.color = 'var(--gray-dark)';
                localInput.style.display = 'block';
                urlInput.style.display = 'none';
                urlField.value = '';
            }
        }
    </script>
</body>
</html>
