<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
    // Check if user is logged in
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    boolean isLoggedIn = (userId != null);
    
    if (!isLoggedIn) {
        response.sendRedirect("../auth/login.jsp?redirect=pages/my-bookings.jsp");
        return;
    }
    
    // List to store bookings
    class Booking {
        int id;
        String bookingRef;
        String packageName;
        String packageImage;
        String bookingDate;
        int numGuests;
        double totalAmount;
        String status;
        String createdAt;
    }
    
    List<Booking> bookings = new ArrayList<>();
    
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
                     "WHERE b.user_id = ? ORDER BY b.created_at DESC";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, userId);
        rs = pstmt.executeQuery();
        
        while (rs.next()) {
            Booking booking = new Booking();
            booking.id = rs.getInt("id");
            booking.bookingRef = rs.getString("booking_ref");
            booking.packageName = rs.getString("package_name");
            booking.packageImage = rs.getString("package_image");
            if (booking.packageImage == null || booking.packageImage.isEmpty()) {
                booking.packageImage = "../images/package-default.jpg";
            }
            booking.bookingDate = rs.getString("booking_date");
            booking.numGuests = rs.getInt("num_guests");
            booking.totalAmount = rs.getDouble("total_amount");
            booking.status = rs.getString("status");
            booking.createdAt = rs.getString("created_at");
            bookings.add(booking);
        }
    } catch (Exception e) {
        out.println("<script>console.error('Error loading bookings: " + e.getMessage().replace("'", "\\'") + "');</script>");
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
    <title>My Bookings - Varanasi</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@300;400;500;600;700;800&family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #ff6b35;
            --primary-dark: #e55a2b;
            --primary-light: #ff8c42;
            --secondary: #0f172a;
            --accent: #1e293b;
            --light: #ffffff;
            --gray: #94a3b8;
            --gray-light: #cbd5e1;
            --success: #22c55e;
            --warning: #f59e0b;
            --danger: #ef4444;
            --gradient: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            --gradient-hover: linear-gradient(135deg, var(--primary-dark) 0%, #d44920 100%);
            --dark: #020617;
            --glass: rgba(30, 41, 59, 0.7);
            --glass-border: rgba(255, 255, 255, 0.1);
            --radius: 12px;
            --radius-lg: 20px;
            --shadow: 0 4px 12px rgba(0,0,0,0.15);
            --shadow-lg: 0 10px 25px rgba(0,0,0,0.2);
            --transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Montserrat', sans-serif;
            background: linear-gradient(135deg, #0f172a 0%, #1e293b 50%, #0f172a 100%);
            min-height: 100vh;
            color: var(--light);
        }

        /* Navbar */
        .navbar {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            padding: 18px 50px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            z-index: 1000;
            background: rgba(15, 23, 42, 0.85);
            backdrop-filter: blur(20px);
            border-bottom: 1px solid var(--glass-border);
        }

        .nav-logo {
            font-family: 'Poppins', sans-serif;
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--light);
            text-decoration: none;
            letter-spacing: 3px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .nav-logo i {
            color: var(--primary);
        }

        .nav-links {
            display: flex;
            gap: 40px;
            align-items: center;
        }

        .nav-link {
            font-family: 'Poppins', sans-serif;
            font-size: 0.85rem;
            font-weight: 500;
            color: var(--light);
            text-decoration: none;
            letter-spacing: 1px;
            text-transform: uppercase;
            transition: var(--transition);
        }

        .nav-link:hover {
            color: var(--primary);
        }

        .user-menu {
            position: relative;
        }

        .user-btn {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 10px 20px;
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid var(--glass-border);
            border-radius: 30px;
            color: var(--light);
            font-family: 'Poppins', sans-serif;
            font-size: 0.9rem;
            font-weight: 500;
            cursor: pointer;
            transition: var(--transition);
        }

        .user-btn:hover {
            background: var(--glass);
            border-color: var(--primary);
        }

        /* Main Container */
        .container {
            padding: 120px 50px 60px;
            max-width: 1200px;
            margin: 0 auto;
        }

        .page-header {
            text-align: center;
            margin-bottom: 50px;
        }

        .page-header h1 {
            font-family: 'Poppins', sans-serif;
            font-size: 2.5rem;
            font-weight: 700;
            margin-bottom: 15px;
            background: linear-gradient(135deg, #ffffff 0%, var(--primary-light) 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .page-header p {
            color: var(--gray);
            font-size: 1.1rem;
        }

        /* Stats Cards */
        .stats-row {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
            margin-bottom: 40px;
        }

        .stat-card {
            background: var(--glass);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius);
            padding: 25px;
            text-align: center;
            transition: var(--transition);
        }

        .stat-card:hover {
            transform: translateY(-5px);
            border-color: rgba(255, 107, 53, 0.3);
        }

        .stat-icon {
            width: 50px;
            height: 50px;
            background: var(--gradient);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 15px;
            font-size: 1.3rem;
            color: var(--light);
        }

        .stat-value {
            font-family: 'Poppins', sans-serif;
            font-size: 1.8rem;
            font-weight: 700;
            color: var(--light);
            margin-bottom: 5px;
        }

        .stat-label {
            color: var(--gray);
            font-size: 0.9rem;
        }

        /* Bookings List */
        .bookings-section {
            background: var(--glass);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius-lg);
            padding: 30px;
        }

        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 1px solid var(--glass-border);
        }

        .section-title {
            font-family: 'Poppins', sans-serif;
            font-size: 1.4rem;
            font-weight: 600;
            color: var(--light);
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .section-title i {
            color: var(--primary);
        }

        .btn-explore {
            padding: 12px 24px;
            background: var(--gradient);
            border: none;
            border-radius: var(--radius);
            color: var(--light);
            font-family: 'Poppins', sans-serif;
            font-size: 0.9rem;
            font-weight: 600;
            text-decoration: none;
            display: flex;
            align-items: center;
            gap: 8px;
            transition: var(--transition);
            box-shadow: 0 4px 15px rgba(255, 107, 53, 0.35);
        }

        .btn-explore:hover {
            background: var(--gradient-hover);
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(255, 107, 53, 0.45);
        }

        /* Bookings Card Grid */
        .bookings-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 25px;
        }

        .booking-card {
            background: rgba(15, 23, 42, 0.6);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius-lg);
            overflow: hidden;
            transition: var(--transition);
        }

        .booking-card:hover {
            transform: translateY(-8px);
            border-color: rgba(255, 107, 53, 0.4);
            box-shadow: 0 15px 30px rgba(0,0,0,0.3);
        }

        .booking-image {
            position: relative;
            height: 200px;
            overflow: hidden;
        }

        .booking-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s ease;
        }

        .booking-card:hover .booking-image img {
            transform: scale(1.05);
        }

        .booking-status-badge {
            position: absolute;
            top: 12px;
            left: 12px;
            padding: 6px 14px;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        .booking-status-badge.status-pending {
            background: rgba(245, 158, 11, 0.9);
            color: #fff;
        }

        .booking-status-badge.status-confirmed {
            background: rgba(34, 197, 94, 0.9);
            color: #fff;
        }

        .booking-status-badge.status-cancelled {
            background: rgba(239, 68, 68, 0.9);
            color: #fff;
        }

        .booking-content {
            padding: 20px;
        }

        .booking-details h3 {
            font-family: 'Poppins', sans-serif;
            font-size: 1.2rem;
            font-weight: 600;
            color: var(--light);
            margin-bottom: 12px;
        }

        .booking-meta {
            display: flex;
            flex-direction: column;
            gap: 8px;
            margin-bottom: 15px;
        }

        .booking-meta span {
            display: flex;
            align-items: center;
            gap: 8px;
            color: var(--gray);
            font-size: 0.9rem;
        }

        .booking-meta i {
            color: var(--primary);
            width: 18px;
        }

        .booking-ref {
            font-family: monospace;
            color: var(--primary);
            font-weight: 600;
        }

        .booking-footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding-top: 15px;
            border-top: 1px solid var(--glass-border);
        }

        .booking-amount {
            font-family: 'Poppins', sans-serif;
            font-size: 1.3rem;
            font-weight: 700;
            color: var(--primary);
        }

        .btn-view {
            padding: 8px 16px;
            background: var(--gradient);
            border: none;
            border-radius: var(--radius);
            color: var(--light);
            font-family: 'Poppins', sans-serif;
            font-size: 0.85rem;
            font-weight: 600;
            text-decoration: none;
            display: flex;
            align-items: center;
            gap: 6px;
            transition: var(--transition);
        }

        .btn-view:hover {
            background: var(--gradient-hover);
            transform: scale(1.05);
        }

        /* Booking Details Modal */
        .modal-overlay {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.8);
            backdrop-filter: blur(5px);
            z-index: 2000;
            justify-content: center;
            align-items: center;
            padding: 20px;
        }

        .modal-overlay.active {
            display: flex;
        }

        .modal-content {
            background: linear-gradient(135deg, #1e293b 0%, #0f172a 100%);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius-lg);
            max-width: 600px;
            width: 100%;
            max-height: 90vh;
            overflow-y: auto;
            position: relative;
            animation: modalSlideIn 0.3s ease;
        }

        @keyframes modalSlideIn {
            from {
                opacity: 0;
                transform: translateY(-30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .modal-header {
            position: relative;
            height: 250px;
            overflow: hidden;
            border-radius: var(--radius-lg) var(--radius-lg) 0 0;
        }

        .modal-header img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .modal-header-overlay {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: linear-gradient(to bottom, rgba(0,0,0,0.3) 0%, rgba(15,23,42,0.9) 100%);
        }

        .modal-close {
            position: absolute;
            top: 20px;
            right: 20px;
            width: 40px;
            height: 40px;
            background: rgba(255, 255, 255, 0.2);
            border: none;
            border-radius: 50%;
            color: white;
            font-size: 1.2rem;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: var(--transition);
            z-index: 10;
        }

        .modal-close:hover {
            background: var(--primary);
            transform: rotate(90deg);
        }

        .modal-status {
            position: absolute;
            top: 20px;
            left: 20px;
            padding: 8px 16px;
            border-radius: 20px;
            font-size: 0.85rem;
            font-weight: 600;
            text-transform: uppercase;
            z-index: 10;
        }

        .modal-status.pending {
            background: rgba(245, 158, 11, 0.9);
            color: #fff;
        }

        .modal-status.confirmed {
            background: rgba(34, 197, 94, 0.9);
            color: #fff;
        }

        .modal-status.cancelled {
            background: rgba(239, 68, 68, 0.9);
            color: #fff;
        }

        .modal-body {
            padding: 30px;
        }

        .modal-title {
            font-family: 'Poppins', sans-serif;
            font-size: 1.8rem;
            font-weight: 700;
            color: var(--light);
            margin-bottom: 20px;
        }

        .modal-details {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
            margin-bottom: 25px;
        }

        .modal-detail-item {
            display: flex;
            align-items: flex-start;
            gap: 12px;
        }

        .modal-detail-icon {
            width: 40px;
            height: 40px;
            background: var(--gradient);
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 1rem;
            flex-shrink: 0;
        }

        .modal-detail-content {
            flex: 1;
        }

        .modal-detail-label {
            font-size: 0.8rem;
            color: var(--gray);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 4px;
        }

        .modal-detail-value {
            font-size: 1rem;
            font-weight: 600;
            color: var(--light);
        }

        .modal-amount-section {
            background: var(--glass);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius);
            padding: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 25px;
        }

        .modal-amount-label {
            font-size: 0.9rem;
            color: var(--gray);
        }

        .modal-amount-value {
            font-family: 'Poppins', sans-serif;
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary);
        }

        .modal-actions {
            display: flex;
            gap: 15px;
        }

        .modal-actions .btn-explore {
            flex: 1;
            justify-content: center;
        }

        .btn-secondary-modal {
            flex: 1;
            padding: 12px 24px;
            background: transparent;
            border: 2px solid var(--glass-border);
            border-radius: var(--radius);
            color: var(--light);
            font-family: 'Poppins', sans-serif;
            font-size: 0.9rem;
            font-weight: 600;
            text-decoration: none;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            transition: var(--transition);
            cursor: pointer;
        }

        .btn-secondary-modal:hover {
            border-color: var(--primary);
            color: var(--primary);
        }

        @media (max-width: 576px) {
            .modal-details {
                grid-template-columns: 1fr;
            }
            
            .modal-actions {
                flex-direction: column;
            }
        }

        /* Old styles - kept for compatibility */
        .status-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 8px 16px;
            border-radius: 20px;
            font-size: 0.85rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        .status-pending {
            background: rgba(245, 158, 11, 0.15);
            color: var(--warning);
            border: 1px solid var(--warning);
        }

        .status-confirmed {
            background: rgba(34, 197, 94, 0.15);
            color: var(--success);
            border: 1px solid var(--success);
        }

        .status-cancelled {
            background: rgba(239, 68, 68, 0.15);
            color: var(--danger);
            border: 1px solid var(--danger);
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 60px 20px;
        }

        .empty-state i {
            font-size: 4rem;
            color: var(--gray);
            margin-bottom: 20px;
        }

        .empty-state h3 {
            font-family: 'Poppins', sans-serif;
            font-size: 1.5rem;
            color: var(--light);
            margin-bottom: 10px;
        }

        .empty-state p {
            color: var(--gray);
            margin-bottom: 25px;
        }

        /* Responsive */
        @media (max-width: 992px) {
            .stats-row {
                grid-template-columns: repeat(2, 1fr);
            }

            .booking-card {
                grid-template-columns: 100px 1fr;
                gap: 20px;
            }

            .booking-status {
                grid-column: 1 / -1;
                text-align: left;
                display: flex;
                justify-content: space-between;
                align-items: center;
                padding-top: 15px;
                border-top: 1px solid var(--glass-border);
            }
        }

        @media (max-width: 576px) {
            .navbar {
                padding: 15px 20px;
            }

            .nav-links {
                display: none;
            }

            .container {
                padding: 90px 20px 30px;
            }

            .page-header h1 {
                font-size: 1.8rem;
            }

            .stats-row {
                grid-template-columns: 1fr;
            }

            .booking-card {
                grid-template-columns: 1fr;
            }

            .booking-image {
                width: 100%;
                height: 180px;
            }
        }
    </style>
</head>
<body>
    <!-- Navbar -->
    <nav class="navbar">
        <a href="../index.jsp" class="nav-logo">
            <i class="fas fa-om"></i>
            VARANASI
        </a>
        <div class="nav-links">
            <a href="../home.jsp" class="nav-link">Home</a>
            <a href="packages.jsp" class="nav-link">Packages</a>
            <a href="gallery.jsp" class="nav-link">Gallery</a>
            <a href="../about.html" class="nav-link">About</a>
        </div>
        <div class="user-menu">
            <button class="user-btn" onclick="window.location.href='profile.jsp'">
                <i class="fas fa-user-circle"></i>
                <span><%= userName %></span>
            </button>
        </div>
    </nav>

    <!-- Main Container -->
    <div class="container">
        <!-- Page Header -->
        <div class="page-header">
            <h1>My Bookings</h1>
            <p>View and manage all your travel reservations</p>
        </div>

        <% 
        int totalBookings = bookings.size();
        int pendingBookings = 0;
        int confirmedBookings = 0;
        double totalSpent = 0;
        
        for (Booking b : bookings) {
            if ("PENDING".equals(b.status)) pendingBookings++;
            if ("CONFIRMED".equals(b.status)) confirmedBookings++;
            totalSpent += b.totalAmount;
        }
        %>

        <!-- Stats Row -->
        <div class="stats-row">
            <div class="stat-card">
                <div class="stat-icon">
                    <i class="fas fa-calendar-check"></i>
                </div>
                <div class="stat-value"><%= totalBookings %></div>
                <div class="stat-label">Total Bookings</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">
                    <i class="fas fa-clock"></i>
                </div>
                <div class="stat-value"><%= pendingBookings %></div>
                <div class="stat-label">Pending</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">
                    <i class="fas fa-check-circle"></i>
                </div>
                <div class="stat-value"><%= confirmedBookings %></div>
                <div class="stat-label">Confirmed</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">
                    <i class="fas fa-wallet"></i>
                </div>
                <div class="stat-value">₹<%= String.format("%.0f", totalSpent) %></div>
                <div class="stat-label">Total Spent</div>
            </div>
        </div>

        <!-- Bookings Section -->
        <div class="bookings-section">
            <div class="section-header">
                <h2 class="section-title">
                    <i class="fas fa-list"></i>
                    Booking History
                </h2>
                <a href="packages.jsp" class="btn-explore">
                    <i class="fas fa-plus"></i> Book New Package
                </a>
            </div>

            <% if (bookings.isEmpty()) { %>
            <!-- Empty State -->
            <div class="empty-state">
                <i class="fas fa-suitcase-rolling"></i>
                <h3>No Bookings Yet</h3>
                <p>You haven't made any bookings. Start exploring our amazing packages!</p>
                <a href="packages.jsp" class="btn-explore">
                    <i class="fas fa-search"></i> Explore Packages
                </a>
            </div>
            <% } else { %>
            <!-- Bookings Grid -->
            <div class="bookings-grid">
            <% for (Booking b : bookings) { %>
            <div class="booking-card">
                <div class="booking-image">
                    <img src="<%= b.packageImage %>" alt="<%= b.packageName %>">
                    <span class="booking-status-badge status-<%= b.status.toLowerCase() %>">
                        <%= b.status %>
                    </span>
                </div>
                <div class="booking-content">
                    <div class="booking-details">
                        <h3><%= b.packageName %></h3>
                        <div class="booking-meta">
                            <span class="booking-ref"><i class="fas fa-hashtag"></i> <%= b.bookingRef %></span>
                            <span><i class="fas fa-calendar"></i> <%= b.bookingDate %></span>
                            <span><i class="fas fa-users"></i> <%= b.numGuests %> Guest<%= b.numGuests > 1 ? "s" : "" %></span>
                            <span><i class="fas fa-clock"></i> Booked on <%= b.createdAt.substring(0, 10) %></span>
                        </div>
                    </div>
                    <div class="booking-footer">
                        <div class="booking-amount">₹<%= String.format("%.0f", b.totalAmount) %></div>
                        <button class="btn-view" onclick="openModal({
                            id: <%= b.id %>,
                            image: '<%= b.packageImage.replace("'", "\\'") %>',
                            packageName: '<%= (b.packageName != null ? b.packageName.replace("'", "\\'") : "Package").replace("\\", "\\\\") %>',
                            ref: '<%= b.bookingRef %>',
                            date: '<%= b.bookingDate %>',
                            guests: <%= b.numGuests %>,
                            bookedOn: '<%= b.createdAt.substring(0, 10) %>',
                            amount: '<%= String.format("%.0f", b.totalAmount) %>',
                            status: '<%= b.status %>'
                        })">
                            <i class="fas fa-eye"></i> View
                        </button>
                    </div>
                </div>
            </div>
            <% } %>
            </div>
            <% } %>
        </div>
    </div>

    <!-- Booking Details Modal -->
    <div class="modal-overlay" id="bookingModal" onclick="closeModal(event)">
        <div class="modal-content" onclick="event.stopPropagation()">
            <div class="modal-header">
                <img id="modalImage" src="" alt="Package">
                <div class="modal-header-overlay"></div>
                <button class="modal-close" onclick="closeModal()"><i class="fas fa-times"></i></button>
                <span class="modal-status" id="modalStatus"></span>
            </div>
            <div class="modal-body">
                <h2 class="modal-title" id="modalTitle"></h2>
                <div class="modal-details">
                    <div class="modal-detail-item">
                        <div class="modal-detail-icon"><i class="fas fa-hashtag"></i></div>
                        <div class="modal-detail-content">
                            <div class="modal-detail-label">Booking Reference</div>
                            <div class="modal-detail-value" id="modalRef"></div>
                        </div>
                    </div>
                    <div class="modal-detail-item">
                        <div class="modal-detail-icon"><i class="fas fa-calendar"></i></div>
                        <div class="modal-detail-content">
                            <div class="modal-detail-label">Travel Date</div>
                            <div class="modal-detail-value" id="modalDate"></div>
                        </div>
                    </div>
                    <div class="modal-detail-item">
                        <div class="modal-detail-icon"><i class="fas fa-users"></i></div>
                        <div class="modal-detail-content">
                            <div class="modal-detail-label">Guests</div>
                            <div class="modal-detail-value" id="modalGuests"></div>
                        </div>
                    </div>
                    <div class="modal-detail-item">
                        <div class="modal-detail-icon"><i class="fas fa-clock"></i></div>
                        <div class="modal-detail-content">
                            <div class="modal-detail-label">Booked On</div>
                            <div class="modal-detail-value" id="modalBookedOn"></div>
                        </div>
                    </div>
                </div>
                <div class="modal-amount-section">
                    <span class="modal-amount-label">Total Amount Paid</span>
                    <span class="modal-amount-value" id="modalAmount"></span>
                </div>
                <div class="modal-actions">
                    <button class="btn-secondary-modal" onclick="closeModal()">
                        <i class="fas fa-times"></i> Close
                    </button>
                    <a href="#" class="btn-explore" id="modalDownloadBtn" target="_blank">
                        <i class="fas fa-download"></i> Download Ticket
                    </a>
                </div>
            </div>
        </div>
    </div>

    <script>
        function openModal(bookingData) {
            const modal = document.getElementById('bookingModal');
            
            // Populate modal data
            document.getElementById('modalImage').src = bookingData.image;
            document.getElementById('modalTitle').textContent = bookingData.packageName;
            document.getElementById('modalRef').textContent = bookingData.ref;
            document.getElementById('modalDate').textContent = bookingData.date;
            document.getElementById('modalGuests').textContent = bookingData.guests + ' Guest' + (bookingData.guests > 1 ? 's' : '');
            document.getElementById('modalBookedOn').textContent = bookingData.bookedOn;
            document.getElementById('modalAmount').textContent = '₹' + bookingData.amount;
            
            // Set status
            const statusEl = document.getElementById('modalStatus');
            statusEl.textContent = bookingData.status;
            statusEl.className = 'modal-status ' + bookingData.status.toLowerCase();
            
            // Set download link
            document.getElementById('modalDownloadBtn').href = 'ticket.jsp?booking_id=' + bookingData.id;
            
            // Show modal
            modal.classList.add('active');
            document.body.style.overflow = 'hidden';
        }

        function closeModal(event) {
            if (event && event.target !== event.currentTarget) return;
            
            const modal = document.getElementById('bookingModal');
            modal.classList.remove('active');
            document.body.style.overflow = '';
        }

        // Close on Escape key
        document.addEventListener('keydown', function(e) {
            if (e.key === 'Escape') closeModal();
        });
    </script>
</body>
</html>
