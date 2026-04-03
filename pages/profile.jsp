<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%!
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
    // Check if user is logged in
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect("../auth/login.jsp?redirect=pages/profile.jsp");
        return;
    }
    
    // Block admins from accessing profile - redirect to admin dashboard
    String userRole = (String) session.getAttribute("userRole");
    if ("admin".equals(userRole)) {
        response.sendRedirect("../admin/dashboard.jsp");
        return;
    }
    
    String userName = (String) session.getAttribute("userName");
    String userEmail = (String) session.getAttribute("userEmail");
    
    // Get active tab from parameter
    String activeTab = request.getParameter("tab");
    if (activeTab == null) activeTab = "profile";
    
    // Fetch full user details from database
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    String firstName = "";
    String lastName = "";
    String phone = "";
    String createdAt = "";
    String location = "Varanasi, India";
    int totalBookings = 0;
    int rewardPoints = 2840;
    
    // Booking list
    java.util.List<java.util.Map<String, Object>> bookingList = new java.util.ArrayList<>();
    
    // Favorites list
    java.util.List<java.util.Map<String, Object>> favoriteList = new java.util.ArrayList<>();
    int totalFavorites = 0;
    StringBuilder debugInfo = new StringBuilder();
    
    try {
        conn = getConnection();
        String sql = "SELECT first_name, last_name, email, phone, created_at FROM users WHERE id = ?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, userId);
        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            firstName = rs.getString("first_name");
            lastName = rs.getString("last_name");
            userEmail = rs.getString("email");
            phone = rs.getString("phone");
            createdAt = rs.getString("created_at");
        }
        
        rs.close();
        pstmt.close();
        
        // Fetch actual bookings with package details
        String bookingsSql = "SELECT b.*, p.name as package_name, p.image_url " +
                            "FROM bookings b " +
                            "LEFT JOIN packages p ON b.package_id = p.id " +
                            "WHERE b.user_id = ? " +
                            "ORDER BY b.created_at DESC";
        pstmt = conn.prepareStatement(bookingsSql);
        pstmt.setInt(1, userId);
        rs = pstmt.executeQuery();
        
        while (rs.next()) {
            java.util.Map<String, Object> booking = new java.util.HashMap<>();
            booking.put("id", rs.getInt("id"));
            booking.put("bookingRef", rs.getString("booking_ref"));
            booking.put("packageName", rs.getString("package_name"));
            booking.put("bookingDate", rs.getDate("booking_date"));
            booking.put("numGuests", rs.getInt("num_guests"));
            booking.put("totalAmount", rs.getDouble("total_amount"));
            booking.put("status", rs.getString("status"));
            booking.put("imageUrl", rs.getString("image_url"));
            booking.put("createdAt", rs.getTimestamp("created_at"));
            bookingList.add(booking);
        }
        
        totalBookings = bookingList.size();
        
        rs.close();
        pstmt.close();
        
        // Fetch user's favorite packages
        String favoritesSql = "SELECT f.*, p.name as package_name, p.category, p.price, p.rating, p.image_url " +
                             "FROM user_favorites f " +
                             "LEFT JOIN packages p ON f.package_id = p.id " +
                             "WHERE f.user_id = ? " +
                             "ORDER BY f.created_at DESC";
        pstmt = conn.prepareStatement(favoritesSql);
        pstmt.setInt(1, userId);
        rs = pstmt.executeQuery();
        
        // Debug output visible in HTML
        debugInfo.append("UserID: ").append(userId).append(" | ");
        
        int rowCount = 0;
        while (rs.next()) {
            rowCount++;
            int favId = rs.getInt("id");
            int pkgId = rs.getInt("package_id");
            debugInfo.append("Row").append(rowCount).append("(fav:").append(favId).append(",pkg:").append(pkgId).append(") ");
            
            java.util.Map<String, Object> favorite = new java.util.HashMap<>();
            favorite.put("id", favId);
            if (rs.wasNull()) pkgId = 0;
            favorite.put("packageId", pkgId);
            
            // Get package data with fallbacks for missing packages
            String pkgName = rs.getString("package_name");
            if (pkgName == null) pkgName = "Package " + pkgId;
            favorite.put("packageName", pkgName);
            
            String category = rs.getString("category");
            if (category == null) category = "Tour";
            favorite.put("category", category);
            
            Double price = rs.getDouble("price");
            if (rs.wasNull()) price = 0.0;
            favorite.put("price", price);
            
            Double rating = rs.getDouble("rating");
            if (rs.wasNull()) rating = 4.5;
            favorite.put("rating", rating);
            
            String pkgLocation = "Varanasi, India";
            favorite.put("location", pkgLocation);
            
            String imageUrl = rs.getString("image_url");
            if (imageUrl == null) imageUrl = "https://images.unsplash.com/photo-1561361058-c24cecae35ca?w=400&h=300&fit=crop";
            favorite.put("imageUrl", imageUrl);
            
            favorite.put("createdAt", rs.getTimestamp("created_at"));
            
            // Add ALL favorites to list (removed pkgId > 0 filter)
            favoriteList.add(favorite);
        }
        
        // DEBUG output
        System.out.println("DEBUG Profile JSP - Favorites in list: " + favoriteList.size());
        
        totalFavorites = favoriteList.size();
        
    } catch (Exception e) {
        debugInfo.append("ERROR: ").append(e.getMessage());
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        closeConnection(conn);
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile - Varanasi Travel</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #ff6b35;
            --primary-dark: #e55a2b;
            --secondary: #1a1a2e;
            --accent: #16213e;
            --light: #ffffff;
            --gray: #6b7280;
            --gray-light: #e5e7eb;
            --gray-dark: #374151;
            --success: #10b981;
            --warning: #f59e0b;
            --shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -1px rgba(0, 0, 0, 0.06);
            --shadow-lg: 0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', sans-serif;
            background: #f8fafc;
            min-height: 100vh;
            color: var(--secondary);
        }

        /* Navbar - Matching Home Page Style */
        .navbar {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            height: 70px;
            background: rgba(15, 23, 42, 0.95);
            backdrop-filter: blur(10px);
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 0 50px;
            z-index: 1000;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }

        .nav-logo {
            font-family: 'Poppins', sans-serif;
            font-size: 1.4rem;
            font-weight: 700;
            color: #ffffff;
            text-decoration: none;
            letter-spacing: 3px;
            transition: color 0.3s ease;
        }

        .nav-logo:hover {
            color: var(--primary);
        }

        .nav-links {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 35px;
            flex: 1;
        }

        .nav-link {
            font-family: 'Poppins', sans-serif;
            font-size: 0.85rem;
            font-weight: 500;
            color: #ffffff;
            text-decoration: none;
            letter-spacing: 1px;
            text-transform: uppercase;
            transition: color 0.3s ease;
            position: relative;
        }

        .nav-link:hover {
            color: var(--primary);
        }

        .nav-link::after {
            content: '';
            position: absolute;
            bottom: -5px;
            left: 0;
            width: 0;
            height: 2px;
            background: var(--primary);
            transition: width 0.3s ease;
        }

        .nav-link:hover::after {
            width: 100%;
        }

        .nav-link.active {
            color: var(--primary);
        }

        .nav-link.active::after {
            width: 100%;
        }

        .user-menu {
            position: relative;
        }

        .user-btn {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 8px 16px;
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.2);
            border-radius: 30px;
            cursor: pointer;
            font-family: inherit;
            font-size: 0.9rem;
            font-weight: 500;
            color: #ffffff;
            transition: all 0.3s ease;
        }

        .user-btn:hover {
            background: var(--primary);
            border-color: var(--primary);
        }

        .user-btn i {
            font-size: 1.1rem;
        }

        .user-dropdown {
            position: absolute;
            top: 100%;
            right: 0;
            margin-top: 10px;
            background: rgba(30, 41, 59, 0.98);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 12px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.4);
            padding: 10px 0;
            min-width: 200px;
            display: none;
        }

        .user-dropdown.active {
            display: block;
        }

        .user-dropdown a {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px 20px;
            color: #ffffff;
            text-decoration: none;
            font-size: 0.9rem;
            transition: all 0.3s ease;
        }

        .user-dropdown a:hover {
            background: rgba(255, 107, 53, 0.15);
            color: var(--primary);
        }

        .user-dropdown a i {
            width: 20px;
            text-align: center;
        }

        .nav-right {
            display: flex;
            align-items: center;
        }

        .menu-btn {
            display: none;
            width: 44px;
            height: 44px;
            align-items: center;
            justify-content: center;
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.2);
            border-radius: 50%;
            cursor: pointer;
            transition: all 0.3s ease;
            color: #ffffff;
            font-size: 1.1rem;
        }

        .menu-btn:hover {
            background: var(--primary);
            border-color: var(--primary);
        }

        .main-content {
            padding-top: 70px;
        }

        .cover-section {
            position: relative;
            height: 320px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 50%, #f093fb 100%);
            overflow: hidden;
        }

        .cover-section::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1440 320"><path fill="rgba(255,255,255,0.1)" d="M0,96L48,112C96,128,192,160,288,160C384,160,480,128,576,122.7C672,117,768,139,864,154.7C960,171,1056,181,1152,165.3C1248,149,1344,107,1392,85.3L1440,64L1440,320L1392,320C1344,320,1248,320,1152,320C1056,320,960,320,864,320C768,320,672,320,576,320C480,320,384,320,288,320C192,320,96,320,48,320L0,320Z"></path></svg>') no-repeat bottom;
            background-size: cover;
            opacity: 0.5;
        }

        .cover-overlay {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: linear-gradient(to bottom, rgba(0,0,0,0.2) 0%, rgba(0,0,0,0.4) 100%);
        }

        .upload-cover-btn {
            position: absolute;
            bottom: 20px;
            right: 30px;
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 10px 20px;
            background: rgba(255, 255, 255, 0.9);
            border: none;
            border-radius: 25px;
            font-family: inherit;
            font-size: 0.85rem;
            font-weight: 500;
            color: var(--secondary);
            cursor: pointer;
            transition: all 0.2s ease;
            backdrop-filter: blur(10px);
        }

        .upload-cover-btn:hover {
            background: white;
            transform: translateY(-2px);
            box-shadow: var(--shadow);
        }

        .profile-header {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 30px;
            position: relative;
        }

.profile-header-content {
    display: flex;
    align-items: flex-end;
    gap: 25px;
    margin-top: -75px;
    position: relative;
    z-index: 10;
    flex-wrap: wrap;
    padding-bottom: 10px;
}

.profile-avatar-wrapper {
    position: relative;
    flex-shrink: 0;
}

.profile-info {
    flex: 1;
    padding-bottom: 0;
    min-width: 200px;
    padding-top: 75px;
}

.profile-name-row {
    display: flex;
    align-items: center;
    gap: 10px;
    margin-bottom: 6px;
    flex-wrap: wrap;
}

.profile-avatar {
    width: 140px;
    height: 140px;
    border-radius: 50%;
    background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 3.5rem;
    color: white;
    border: 5px solid white;
    box-shadow: var(--shadow-lg);
    position: relative;
    overflow: hidden;
}

        .edit-avatar-btn {
            position: absolute;
            bottom: 5px;
            right: 5px;
            width: 36px;
            height: 36px;
            background: white;
            border: 2px solid var(--gray-light);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            color: var(--gray-dark);
            font-size: 0.9rem;
            transition: all 0.2s ease;
        }

        .edit-avatar-btn:hover {
            background: var(--primary);
            border-color: var(--primary);
            color: white;
        }

        .profile-info {
            flex: 1;
            padding-bottom: 15px;
        }

        .profile-name-row {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 8px;
        }

        .profile-name {
            font-family: 'Poppins', sans-serif;
            font-size: 1.8rem;
            font-weight: 700;
            color: var(--secondary);
            max-width: 100%;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .verified-badge {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 24px;
            height: 24px;
            background: var(--primary);
            border-radius: 50%;
            color: white;
            font-size: 0.75rem;
        }

        .edit-profile-btn {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 28px;
            height: 28px;
            background: var(--gray-light);
            border: none;
            border-radius: 6px;
            color: var(--gray-dark);
            cursor: pointer;
            font-size: 0.8rem;
            transition: all 0.2s ease;
        }

        .edit-profile-btn:hover {
            background: var(--primary);
            color: white;
        }

        .profile-location {
            display: flex;
            align-items: center;
            gap: 6px;
            color: var(--gray);
            font-size: 0.95rem;
            margin-bottom: 12px;
        }

        .profile-location i {
            color: var(--primary);
        }

        .profile-stats {
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .stat-item {
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .stat-icon {
            width: 32px;
            height: 32px;
            background: linear-gradient(135deg, #fbbf24 0%, #f59e0b 100%);
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 0.9rem;
        }

        .stat-content {
            display: flex;
            flex-direction: column;
        }

        .stat-value {
            font-weight: 700;
            font-size: 1rem;
            color: var(--secondary);
        }

        .stat-label {
            font-size: 0.75rem;
            color: var(--gray);
        }

        .profile-actions {
            display: flex;
            gap: 10px;
            padding-bottom: 15px;
        }

        .btn-primary {
            padding: 10px 24px;
            background: var(--primary);
            border: none;
            border-radius: 8px;
            color: white;
            font-family: inherit;
            font-size: 0.9rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s ease;
            display: flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
        }

        .btn-primary:hover {
            background: var(--primary-dark);
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(255, 107, 53, 0.3);
        }

        .btn-secondary {
            padding: 10px 24px;
            background: white;
            border: 2px solid var(--gray-light);
            border-radius: 8px;
            color: var(--gray-dark);
            font-family: inherit;
            font-size: 0.9rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s ease;
            display: flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
        }

        .btn-secondary:hover {
            border-color: var(--primary);
            color: var(--primary);
        }

        .tabs-section {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 30px;
        }

        .tabs-nav {
            display: flex;
            gap: 5px;
            padding: 20px 0;
            border-bottom: 2px solid var(--gray-light);
            margin-bottom: 30px;
        }

        .tab-link {
            padding: 12px 24px;
            background: transparent;
            border: none;
            border-radius: 8px 8px 0 0;
            font-family: inherit;
            font-size: 0.9rem;
            font-weight: 500;
            color: var(--gray);
            cursor: pointer;
            transition: all 0.2s ease;
            text-decoration: none;
            display: flex;
            align-items: center;
            gap: 8px;
            position: relative;
        }

        .tab-link:hover {
            color: var(--primary);
            background: rgba(255, 107, 53, 0.05);
        }

        .tab-link.active {
            color: var(--primary);
            background: rgba(255, 107, 53, 0.1);
        }

        .tab-link.active::after {
            content: '';
            position: absolute;
            bottom: -2px;
            left: 0;
            right: 0;
            height: 2px;
            background: var(--primary);
        }

        .tab-badge {
            padding: 2px 8px;
            background: var(--primary);
            border-radius: 10px;
            font-size: 0.7rem;
            font-weight: 600;
            color: white;
        }

        .content-section {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 30px 50px;
        }

        .tab-content {
            display: none;
        }

        .tab-content.active {
            display: block;
            animation: fadeIn 0.3s ease;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .info-section-title {
            font-family: 'Poppins', sans-serif;
            font-size: 1.3rem;
            font-weight: 600;
            color: var(--secondary);
            margin-bottom: 25px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .info-section-title i {
            color: var(--primary);
        }

        .info-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
            margin-bottom: 30px;
        }

        .info-card {
            background: white;
            border-radius: 12px;
            padding: 24px;
            box-shadow: var(--shadow);
            border: 1px solid var(--gray-light);
            transition: all 0.2s ease;
        }

        .info-card:hover {
            box-shadow: var(--shadow-lg);
            transform: translateY(-2px);
        }

        .info-label {
            font-size: 0.8rem;
            font-weight: 600;
            color: var(--gray);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 8px;
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .info-label i {
            color: var(--primary);
        }

        .info-value {
            font-size: 1.1rem;
            font-weight: 500;
            color: var(--secondary);
        }

        .favorites-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 25px;
        }

        .favorite-card {
            background: white;
            border-radius: 16px;
            overflow: hidden;
            box-shadow: var(--shadow);
            transition: all 0.3s ease;
            border: 1px solid var(--gray-light);
        }

        .favorite-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-lg);
        }

        .favorite-image {
            position: relative;
            height: 180px;
            overflow: hidden;
        }

        .favorite-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s ease;
        }

        .favorite-card:hover .favorite-image img {
            transform: scale(1.05);
        }

        .favorite-badge {
            position: absolute;
            top: 12px;
            left: 12px;
            padding: 6px 12px;
            background: var(--primary);
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            color: white;
        }

        .favorite-heart {
            position: absolute;
            top: 12px;
            right: 12px;
            width: 36px;
            height: 36px;
            background: white;
            border: none;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            color: var(--primary);
            font-size: 1rem;
            box-shadow: var(--shadow);
            transition: all 0.2s ease;
        }

        .favorite-heart:hover {
            transform: scale(1.1);
        }

        .favorite-content {
            padding: 20px;
        }

        .favorite-title {
            font-family: 'Poppins', sans-serif;
            font-size: 1.1rem;
            font-weight: 600;
            color: var(--secondary);
            margin-bottom: 8px;
        }

        .favorite-meta {
            display: flex;
            align-items: center;
            gap: 15px;
            margin-bottom: 15px;
        }

        .favorite-rating {
            display: flex;
            align-items: center;
            gap: 4px;
            font-size: 0.85rem;
            color: var(--gray);
        }

        .favorite-rating i {
            color: #fbbf24;
        }

        .favorite-location {
            display: flex;
            align-items: center;
            gap: 4px;
            font-size: 0.85rem;
            color: var(--gray);
        }

        .favorite-location i {
            color: var(--primary);
        }

        /* Bookings Grid Card Layout */
        .bookings-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 25px;
        }

        .booking-card-grid {
            background: white;
            border-radius: 16px;
            overflow: hidden;
            box-shadow: var(--shadow);
            transition: all 0.3s ease;
            border: 1px solid var(--gray-light);
        }

        .booking-card-grid:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-lg);
        }

        .booking-image-grid {
            position: relative;
            height: 180px;
            overflow: hidden;
        }

        .booking-image-grid img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s ease;
        }

        .booking-card-grid:hover .booking-image-grid img {
            transform: scale(1.05);
        }

        .booking-badge {
            position: absolute;
            top: 12px;
            left: 12px;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
        }

        .booking-badge.status-confirmed {
            background: #d1fae5;
            color: #065f46;
        }

        .booking-badge.status-pending {
            background: #fef3c7;
            color: #92400e;
        }

        .booking-content {
            padding: 20px;
        }

        .booking-meta-grid {
            display: flex;
            flex-direction: column;
            gap: 8px;
            margin-top: 10px;
        }

        .booking-meta-grid span {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 0.85rem;
            color: var(--gray);
        }

        .booking-meta-grid i {
            color: var(--primary);
            width: 16px;
        }

        /* Old booking list styles - keeping for reference */
        .booking-list {
            display: flex;
            flex-direction: column;
            gap: 20px;
        }

        .booking-card {
            background: white;
            border-radius: 16px;
            padding: 25px;
            box-shadow: var(--shadow);
            border: 1px solid var(--gray-light);
            display: flex;
            align-items: center;
            gap: 25px;
            transition: all 0.2s ease;
        }

        .booking-card:hover {
            box-shadow: var(--shadow-lg);
        }

        .booking-image {
            width: 100px;
            height: 100px;
            border-radius: 12px;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 2rem;
        }

        .booking-details {
            flex: 1;
        }

        .booking-title {
            font-family: 'Poppins', sans-serif;
            font-size: 1.2rem;
            font-weight: 600;
            color: var(--secondary);
            margin-bottom: 8px;
        }

        .booking-meta {
            display: flex;
            flex-wrap: wrap;
            gap: 15px;
            font-size: 0.9rem;
            color: var(--gray);
        }

        .booking-meta span {
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .booking-meta i {
            color: var(--primary);
        }

        .booking-status {
            padding: 8px 16px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
        }

        .status-confirmed {
            background: #d1fae5;
            color: #065f46;
        }

        .status-pending {
            background: #fef3c7;
            color: #92400e;
        }

        .empty-state {
            text-align: center;
            padding: 60px 20px;
            background: white;
            border-radius: 16px;
            box-shadow: var(--shadow);
        }

        .empty-icon {
            width: 80px;
            height: 80px;
            background: var(--gray-light);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 20px;
            color: var(--gray);
            font-size: 2rem;
        }

        .empty-title {
            font-family: 'Poppins', sans-serif;
            font-size: 1.3rem;
            font-weight: 600;
            color: var(--secondary);
            margin-bottom: 8px;
        }

        .empty-text {
            color: var(--gray);
            margin-bottom: 20px;
        }

        .alert {
            padding: 16px 20px;
            border-radius: 12px;
            margin-bottom: 25px;
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 0.95rem;
        }

        .alert-success {
            background: #d1fae5;
            border: 1px solid #a7f3d0;
            color: #065f46;
        }

        .alert i {
            font-size: 1.2rem;
        }

        @media (max-width: 768px) {
            .navbar {
                padding: 0 20px;
            }

            .nav-links {
                display: none;
            }

            .menu-btn {
                display: flex;
            }

            .cover-section {
                height: 200px;
            }

            .profile-header-content {
                flex-direction: column;
                align-items: center;
                text-align: center;
                margin-top: -50px;
            }

            .profile-info {
                width: 100%;
                display: flex;
                flex-direction: column;
                align-items: center;
            }

            .profile-name-row {
                justify-content: center;
                width: 100%;
            }

            .profile-location {
                justify-content: center;
            }

            .profile-avatar {
                width: 120px;
                height: 120px;
            }

            .profile-stats {
                justify-content: center;
            }

            .profile-actions {
                width: 100%;
                justify-content: center;
            }

            .tabs-nav {
                overflow-x: auto;
                padding-bottom: 10px;
            }

            .tab-link {
                white-space: nowrap;
            }

            .info-grid {
                grid-template-columns: 1fr;
            }

            .booking-card {
                flex-direction: column;
                text-align: center;
            }

            .bookings-grid {
                grid-template-columns: 1fr;
            }

            .favorites-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <nav class="navbar">
        <a href="../index.jsp" class="nav-logo">VARANASI</a>
        <div class="nav-links">
            <a href="../home.jsp" class="nav-link">HOME</a>
            <a href="packages.jsp" class="nav-link">PACKAGES</a>
            <a href="gallery.jsp" class="nav-link">GALLERY</a>
            <a href="../about.html" class="nav-link">ABOUT</a>
        </div>
        
        <div class="nav-right">
            <div class="user-menu">
                <button class="user-btn" onclick="toggleDropdown('userDropdown')">
                    <i class="fas fa-user-circle"></i>
                    <span><%= userName %></span>
                    <i class="fas fa-chevron-down"></i>
                </button>
                <div class="user-dropdown" id="userDropdown">
                    <a href="profile.jsp">
                        <i class="fas fa-user"></i> My Profile
                    </a>
                    <a href="my-bookings.jsp">
                        <i class="fas fa-calendar-check"></i> My Bookings
                    </a>
                    <a href="profile.jsp?tab=favorites">
                        <i class="fas fa-heart"></i> Favorites
                    </a>
                    <a href="../auth/logout.jsp">
                        <i class="fas fa-sign-out-alt"></i> Logout
                    </a>
                </div>
            </div>
        </div>
        
        <button class="menu-btn" onclick="toggleMobileMenu()">
            <i class="fas fa-bars"></i>
        </button>
    </nav>

    <div class="main-content">
        <div class="cover-section">
            <div class="cover-overlay"></div>
            <button class="upload-cover-btn">
                <i class="fas fa-camera"></i>
                Upload Cover Photo
            </button>
        </div>

        <div class="profile-header">
            <div class="profile-header-content">
                <div class="profile-avatar-wrapper">
                    <div class="profile-avatar">
                        <i class="fas fa-user"></i>
                    </div>
                    <button class="edit-avatar-btn">
                        <i class="fas fa-camera"></i>
                    </button>
                </div>
                
                <div class="profile-info">
                    <div class="profile-name-row">
                        <h1 class="profile-name"><%= firstName %> <%= lastName %></h1>
                        <button class="edit-profile-btn">
                            <i class="fas fa-pencil-alt"></i>
                        </button>
                    </div>
                    <div class="profile-location">
                        <i class="fas fa-map-marker-alt"></i>
                        <span><%= location %></span>
                    </div>
                    <div class="profile-stats">
                        <div class="stat-item">
                            <div class="stat-icon" style="background: linear-gradient(135deg, #3b82f6 0%, #1d4ed8 100%);">
                                <i class="fas fa-suitcase"></i>
                            </div>
                            <div class="stat-content">
                                <span class="stat-value"><%= totalBookings %></span>
                                <span class="stat-label">Total Trips</span>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="profile-actions">
                    <a href="packages.jsp" class="btn-primary">
                        <i class="fas fa-compass"></i>
                        Explore
                    </a>
                    <button class="btn-secondary">
                        <i class="fas fa-share-alt"></i>
                        Share
                    </button>
                </div>
            </div>
        </div>

        <div class="tabs-section">
            <div class="tabs-nav">
                <a href="profile.jsp?tab=profile" class="tab-link <%= activeTab.equals("profile") ? "active" : "" %>">
                    <i class="fas fa-user"></i>
                    Timeline
                </a>
                <a href="profile.jsp?tab=bookings" class="tab-link <%= activeTab.equals("bookings") ? "active" : "" %>">
                    <i class="fas fa-calendar-check"></i>
                    Booking History
                    <span class="tab-badge"><%= totalBookings %></span>
                </a>
                <a href="profile.jsp?tab=favorites" class="tab-link <%= activeTab.equals("favorites") ? "active" : "" %>">
                    <i class="fas fa-heart"></i>
                    My Favourites
                    <span class="tab-badge"><%= totalFavorites %></span>
                </a>
                <a href="profile.jsp?tab=settings" class="tab-link <%= activeTab.equals("settings") ? "active" : "" %>">
                    <i class="fas fa-cog"></i>
                    Account Settings
                </a>
            </div>
        </div>

        <div class="content-section">
            <% String success = (String) session.getAttribute("success");
               if (success != null) {
                   session.removeAttribute("success");
            %>
                <div class="alert alert-success">
                    <i class="fas fa-check-circle"></i>
                    <%= success %>
                </div>
            <% } %>

            <div class="tab-content <%= activeTab.equals("profile") ? "active" : "" %>" id="profile-tab">
                <h2 class="info-section-title">
                    <i class="fas fa-id-card"></i>
                    Profile Information
                </h2>
                <div class="info-grid">
                    <div class="info-card">
                        <div class="info-label">
                            <i class="fas fa-user"></i>
                            Full Name
                        </div>
                        <div class="info-value"><%= firstName %> <%= lastName %></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">
                            <i class="fas fa-envelope"></i>
                            Email Address
                        </div>
                        <div class="info-value"><%= userEmail %></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">
                            <i class="fas fa-phone"></i>
                            Phone Number
                        </div>
                        <div class="info-value"><%= phone != null && !phone.isEmpty() ? phone : "Not provided" %></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">
                            <i class="fas fa-shield-alt"></i>
                            Account Type
                        </div>
                        <div class="info-value" style="text-transform: capitalize;"><%= userRole %></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">
                            <i class="fas fa-calendar"></i>
                            Member Since
                        </div>
                        <div class="info-value"><%= createdAt != null ? createdAt.substring(0, 10) : "N/A" %></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">
                            <i class="fas fa-map-pin"></i>
                            Location
                        </div>
                        <div class="info-value"><%= location %></div>
                    </div>
                </div>
            </div>

            <div class="tab-content <%= activeTab.equals("bookings") ? "active" : "" %>" id="bookings-tab">
                <h2 class="info-section-title">
                    <i class="fas fa-calendar-check"></i>
                    My Bookings (<%= totalBookings %>)
                </h2>
                <% if (totalBookings > 0) { %>
                    <div class="bookings-grid">
                        <% for (java.util.Map<String, Object> booking : bookingList) { 
                            String status = (String) booking.get("status");
                            String statusClass = "CONFIRMED".equals(status) ? "status-confirmed" : "status-pending";
                            java.text.SimpleDateFormat dateFormat = new java.text.SimpleDateFormat("MMM dd, yyyy");
                            String bookingDate = dateFormat.format((java.util.Date) booking.get("bookingDate"));
                            String packageName = (String) booking.get("packageName");
                            if (packageName == null) packageName = "Unknown Package";
                            String bkImage = (String) booking.get("imageUrl");
                            if (bkImage == null) bkImage = "https://images.unsplash.com/photo-1561361058-c24cecae35ca?w=400&h=300&fit=crop";
                            Integer bkId = (Integer) booking.get("id");
                        %>
                        <div class="booking-card-grid" data-booking-id="<%= bkId %>">
                            <div class="booking-image-grid">
                                <img src="<%= bkImage %>" alt="<%= packageName %>">
                                <span class="booking-badge <%= statusClass %>"><%= status %></span>
                            </div>
                            <div class="booking-content">
                                <h3 class="booking-title"><%= packageName %></h3>
                                <div class="booking-meta-grid">
                                    <span><i class="fas fa-hashtag"></i> <%= booking.get("bookingRef") %></span>
                                    <span><i class="fas fa-calendar"></i> <%= bookingDate %></span>
                                    <span><i class="fas fa-users"></i> <%= booking.get("numGuests") %> Travelers</span>
                                    <span style="font-weight: 700; color: var(--primary);"><i class="fas fa-rupee-sign"></i> <%= String.format("%,.0f", booking.get("totalAmount")) %></span>
                                </div>
                                <div style="margin-top: 15px;">
                                    <a href="my-bookings.jsp" class="btn-primary" style="padding: 8px 16px; font-size: 0.85rem; width: 100%; justify-content: center;">
                                        <i class="fas fa-eye"></i> View Details
                                    </a>
                                </div>
                            </div>
                        </div>
                        <% } %>
                    </div>
                <% } else { %>
                    <div class="empty-state">
                        <div class="empty-icon">
                            <i class="fas fa-calendar"></i>
                        </div>
                        <h3 class="empty-title">No Bookings Yet</h3>
                        <p class="empty-text">Start exploring amazing packages and plan your next adventure!</p>
                        <a href="packages.jsp" class="btn-primary">
                            <i class="fas fa-compass"></i>
                            Explore Packages
                        </a>
                    </div>
                <% } %>
            </div>

            <div class="tab-content <%= activeTab.equals("favorites") ? "active" : "" %>" id="favorites-tab">
                <h2 class="info-section-title">
                    <i class="fas fa-heart"></i>
                    My Favourites (<%= totalFavorites %>)
                </h2>
                <% if (totalFavorites > 0) { %>
                    <div class="favorites-grid">
                        <% for (java.util.Map<String, Object> favorite : favoriteList) { 
                            String pkgName = (String) favorite.get("packageName");
                            if (pkgName == null) pkgName = "Unknown Package";
                            String pkgLocation = (String) favorite.get("location");
                            if (pkgLocation == null) pkgLocation = "Varanasi, India";
                            String pkgImage = (String) favorite.get("imageUrl");
                            if (pkgImage == null) pkgImage = "https://images.unsplash.com/photo-1561361058-c24cecae35ca?w=400&h=300&fit=crop";
                            Double pkgRating = (Double) favorite.get("rating");
                            if (pkgRating == null) pkgRating = 4.5;
                            Double pkgPrice = (Double) favorite.get("price");
                            if (pkgPrice == null) pkgPrice = 0.0;
                            Integer pkgId = (Integer) favorite.get("packageId");
                            if (pkgId == null) pkgId = 0;
                        %>
                        <%-- Always show favorite, even if pkgId is 0 (orphaned favorite) --%>
                        <div class="favorite-card" data-pkg-id="<%= pkgId %>">
                            <div class="favorite-image">
                                <img src="<%= pkgImage %>" alt="<%= pkgName %>">
                                <span class="favorite-badge">Featured</span>
                                <button class="favorite-heart active" onclick="removeFavorite(this, <%= pkgId %>)" data-package-id="<%= pkgId %>">
                                    <i class="fas fa-heart"></i>
                                </button>
                            </div>
                            <div class="favorite-content">
                                <h3 class="favorite-title"><%= pkgName %></h3>
                                <div class="favorite-meta">
                                    <span class="favorite-rating">
                                        <i class="fas fa-star"></i>
                                        <%= String.format("%.1f", pkgRating) %> Ratings
                                    </span>
                                    <span class="favorite-location">
                                        <i class="fas fa-map-marker-alt"></i>
                                        <%= pkgLocation %>
                                    </span>
                                </div>
                                <div style="margin-top: 15px; display: flex; justify-content: space-between; align-items: center;">
                                    <span style="font-weight: 700; color: var(--primary); font-size: 1.1rem;">
                                        <i class="fas fa-rupee-sign" style="font-size: 0.9rem;"></i> <%= String.format("%,.0f", pkgPrice) %>
                                    </span>
                                    <a href="booking.jsp?package_id=<%= pkgId > 0 ? pkgId : 0 %>" class="btn-primary" style="padding: 8px 16px; font-size: 0.85rem;">
                                        <i class="fas fa-calendar-check"></i> Book Now
                                    </a>
                                </div>
                            </div>
                        </div>
                        <% } %>
                    </div>
                <% } else { %>
                    <div class="empty-state">
                        <div class="empty-icon">
                            <i class="fas fa-heart"></i>
                        </div>
                        <h3 class="empty-title">No Favorites Yet</h3>
                        <p class="empty-text">Browse our amazing packages and save your favorites!</p>
                        <a href="packages.jsp" class="btn-primary">
                            <i class="fas fa-compass"></i>
                            Explore Packages
                        </a>
                    </div>
                <% } %>
            </div>

            <div class="tab-content <%= activeTab.equals("settings") ? "active" : "" %>" id="settings-tab">
                <h2 class="info-section-title">
                    <i class="fas fa-cog"></i>
                    Account Settings
                </h2>
                <div class="info-grid">
                    <div class="info-card">
                        <div class="info-label">
                            <i class="fas fa-lock"></i>
                            Password
                        </div>
                        <div class="info-value">Last changed 30 days ago</div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">
                            <i class="fas fa-bell"></i>
                            Notifications
                        </div>
                        <div class="info-value">Email & Push enabled</div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">
                            <i class="fas fa-language"></i>
                            Language
                        </div>
                        <div class="info-value">English (US)</div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">
                            <i class="fas fa-moon"></i>
                            Theme
                        </div>
                        <div class="info-value">Light Mode</div>
                    </div>
                </div>
                <div style="text-align: center; margin-top: 30px;">
                    <a href="../auth/logout.jsp" style="display: inline-flex; align-items: center; gap: 8px; padding: 12px 30px; background: #fef2f2; border: 2px solid #fecaca; border-radius: 8px; color: #dc2626; font-weight: 600; text-decoration: none; transition: all 0.2s ease;">
                        <i class="fas fa-sign-out-alt"></i>
                        Logout
                    </a>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Toggle user dropdown
        function toggleDropdown(dropdownId) {
            const dropdown = document.getElementById(dropdownId);
            dropdown.classList.toggle('active');
        }

        // Toggle mobile menu
        function toggleMobileMenu() {
            const navLinks = document.querySelector('.nav-links');
            navLinks.classList.toggle('mobile-active');
        }

        // Remove favorite from profile page
        function removeFavorite(btn, packageId) {
            const card = btn.closest('.favorite-card');
            
            fetch('../process/toggle_favorite.jsp?package_id=' + packageId + '&action=remove')
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        // Animate removal
                        card.style.transition = 'all 0.3s ease';
                        card.style.opacity = '0';
                        card.style.transform = 'scale(0.9)';
                        
                        setTimeout(() => {
                            card.remove();
                            
                            // Check if no more favorites
                            const grid = document.querySelector('.favorites-grid');
                            if (grid && grid.children.length === 0) {
                                location.reload(); // Reload to show empty state
                            }
                        }, 300);
                    } else {
                        alert('Failed to remove favorite: ' + data.message);
                    }
                })
                .catch(error => {
                    alert('Network error. Please try again.');
                });
        }

        // Close dropdown when clicking outside
        document.addEventListener('click', function(e) {
            const userMenus = document.querySelectorAll('.user-menu');
            const dropdowns = document.querySelectorAll('.user-dropdown');
            
            let clickedInsideMenu = false;
            userMenus.forEach(menu => {
                if (menu.contains(e.target)) {
                    clickedInsideMenu = true;
                }
            });
            
            if (!clickedInsideMenu) {
                dropdowns.forEach(d => d.classList.remove('active'));
            }
        });
    </script>
</body>
</html>
