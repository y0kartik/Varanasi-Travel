<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    String userEmail = (String) session.getAttribute("userEmail");
    String userPhone = (String) session.getAttribute("userPhone");
    boolean isLoggedIn = (userId != null);
    
    String packageIdParam = request.getParameter("package_id");
    int packageId = 0;
    try {
        packageId = Integer.parseInt(packageIdParam);
    } catch (Exception e) {
        response.sendRedirect("packages.jsp");
        return;
    }
    
    String pkgName = "";
    String pkgDescription = "";
    String pkgDuration = "";
    double pkgPrice = 0;
    double pkgOriginalPrice = 0;
    int pkgDiscount = 0;
    String pkgImageUrl = "";
    double pkgRating = 0;
    int pkgMaxGuests = 10;
    String pkgCategory = "";
    String pkgIncludes = "";
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        String url = "jdbc:mysql://localhost:3306/varanasi_travel?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
        conn = DriverManager.getConnection(url, "root", "");
        
        String sql = "SELECT * FROM packages WHERE id = ? AND is_active = TRUE";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, packageId);
        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            pkgName = rs.getString("name");
            pkgDescription = rs.getString("description");
            pkgDuration = rs.getString("duration");
            pkgPrice = rs.getDouble("price");
            pkgOriginalPrice = rs.getDouble("original_price");
            pkgDiscount = rs.getInt("discount_percent");
            pkgImageUrl = rs.getString("image_url");
            if (pkgImageUrl == null || pkgImageUrl.isEmpty()) {
                pkgImageUrl = "images/package-default.jpg";
            }
            pkgRating = rs.getDouble("rating");
            pkgMaxGuests = rs.getInt("max_guests");
            pkgCategory = rs.getString("category");
            pkgIncludes = rs.getString("includes");
        } else {
            response.sendRedirect("packages.jsp");
            return;
        }
    } catch (Exception e) {
        response.sendRedirect("packages.jsp");
        return;
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        if (conn != null) {
            try { conn.close(); } catch (Exception e) {}
        }
    }
    
    String bookingMessage = "";
    String bookingStatus = "";
    String bookingRef = "";
    
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String bookingDate = request.getParameter("booking_date");
        int numGuests = Integer.parseInt(request.getParameter("num_guests"));
        String contactName = request.getParameter("contact_name");
        String contactEmail = request.getParameter("contact_email");
        String contactPhone = request.getParameter("contact_phone");
        String specialRequests = request.getParameter("special_requests");
        
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            String url = "jdbc:mysql://localhost:3306/varanasi_travel?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
            conn = DriverManager.getConnection(url, "root", "");
            
            double totalAmount = pkgPrice * numGuests;
            
            String insertSql = "INSERT INTO bookings (booking_ref, user_id, package_id, booking_date, num_guests, total_amount, contact_name, contact_email, contact_phone, special_requests, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'PENDING', NOW())";
            pstmt = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS);
            pstmt.setString(1, "TEMP");
            if (isLoggedIn) {
                pstmt.setInt(2, userId);
            } else {
                pstmt.setNull(2, java.sql.Types.INTEGER);
            }
            pstmt.setInt(3, packageId);
            pstmt.setString(4, bookingDate);
            pstmt.setInt(5, numGuests);
            pstmt.setDouble(6, totalAmount);
            pstmt.setString(7, contactName);
            pstmt.setString(8, contactEmail);
            pstmt.setString(9, contactPhone);
            pstmt.setString(10, specialRequests);
            
            int rowsInserted = pstmt.executeUpdate();
            
            if (rowsInserted > 0) {
                ResultSet generatedKeys = pstmt.getGeneratedKeys();
                int bookingId = 0;
                if (generatedKeys.next()) {
                    bookingId = generatedKeys.getInt(1);
                }
                generatedKeys.close();
                
                bookingRef = String.format("VAR-%04d", bookingId);
                
                String updateSql = "UPDATE bookings SET booking_ref = ? WHERE id = ?";
                PreparedStatement updateStmt = conn.prepareStatement(updateSql);
                updateStmt.setString(1, bookingRef);
                updateStmt.setInt(2, bookingId);
                updateStmt.executeUpdate();
                updateStmt.close();
                
                bookingStatus = "success";
                bookingMessage = "Booking confirmed! Your reference: " + bookingRef;
            } else {
                bookingStatus = "error";
                bookingMessage = "Failed to create booking. Please try again.";
            }
        } catch (Exception e) {
            bookingStatus = "error";
            bookingMessage = "Error: " + e.getMessage();
        } finally {
            try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
            if (conn != null) {
                try { conn.close(); } catch (Exception e) {}
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Book <%= pkgName %> - Varanasi</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/qrcodejs/1.0.0/qrcode.min.js"></script>
    <style>
        :root {
            --primary: #ff6b35;
            --primary-dark: #e55a2b;
            --primary-light: #ff8c42;
            --primary-glow: rgba(255, 107, 53, 0.25);
            --secondary: #0f172a;
            --accent: #1e293b;
            --accent-light: #334155;
            --dark: #020617;
            --light: #ffffff;
            --gray: #94a3b8;
            --gray-light: #cbd5e1;
            --gray-dark: #64748b;
            --success: #22c55e;
            --warning: #f59e0b;
            --danger: #ef4444;
            --info: #3b82f6;
            --gradient: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            --gradient-hover: linear-gradient(135deg, var(--primary-dark) 0%, #d44920 100%);
            --glass: rgba(30, 41, 59, 0.7);
            --glass-light: rgba(51, 65, 85, 0.5);
            --glass-border: rgba(255, 255, 255, 0.1);
            --radius-sm: 10px;
            --radius: 16px;
            --radius-lg: 24px;
            --shadow-sm: 0 2px 8px rgba(0,0,0,0.15);
            --shadow: 0 8px 32px rgba(0,0,0,0.2);
            --shadow-lg: 0 16px 48px rgba(0,0,0,0.3);
            --shadow-xl: 0 24px 80px rgba(0,0,0,0.4);
            --shadow-glow: 0 0 40px rgba(255, 107, 53, 0.25);
            --transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            --transition-slow: all 0.5s cubic-bezier(0.4, 0, 0.2, 1);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', sans-serif;
            background: linear-gradient(160deg, #0a0f1c 0%, #0f172a 30%, #1a1f35 70%, #0f172a 100%);
            min-height: 100vh;
            color: var(--light);
            line-height: 1.6;
        }

        /* Navbar - Glassmorphism Style */
        .navbar {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            padding: 18px 50px;
            display: grid;
            grid-template-columns: 1fr auto 1fr;
            align-items: center;
            z-index: 1000;
            background: rgba(15, 23, 42, 0.85);
            backdrop-filter: blur(20px);
            border-bottom: 1px solid var(--glass-border);
            transition: var(--transition);
        }

        .navbar.scrolled {
            padding: 12px 50px;
            background: rgba(15, 23, 42, 0.95);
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
            justify-self: start;
        }

        .nav-logo i {
            color: var(--primary);
            font-size: 1.3rem;
        }

        .nav-logo:hover {
            color: var(--primary);
        }

        .nav-links {
            display: flex;
            gap: 40px;
            align-items: center;
            justify-self: center;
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
            position: relative;
            padding: 5px 0;
        }

        .nav-link:hover {
            color: var(--primary);
        }

        .nav-link::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 0;
            width: 0;
            height: 2px;
            background: var(--gradient);
            transition: width 0.3s ease;
        }

        .nav-link:hover::after,
        .nav-link.active::after {
            width: 100%;
        }

        .nav-link.active {
            color: var(--primary);
        }

        .nav-right {
            display: flex;
            align-items: center;
            gap: 20px;
            justify-self: end;
        }

        .nav-login {
            font-family: 'Poppins', sans-serif;
            font-size: 0.85rem;
            font-weight: 600;
            color: var(--light);
            text-decoration: none;
            letter-spacing: 1px;
            text-transform: uppercase;
            padding: 12px 28px;
            background: var(--gradient);
            border-radius: 30px;
            transition: var(--transition);
            box-shadow: 0 4px 15px rgba(255, 107, 53, 0.35);
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .nav-login:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(255, 107, 53, 0.45);
        }

        .menu-btn {
            display: none;
            width: 44px;
            height: 44px;
            align-items: center;
            justify-content: center;
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid var(--glass-border);
            border-radius: 50%;
            cursor: pointer;
            transition: var(--transition);
            color: var(--light);
            font-size: 1.1rem;
        }

        .menu-btn:hover {
            background: var(--primary);
            border-color: var(--primary);
            transform: scale(1.05);
        }

        /* User Menu */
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

        .user-dropdown {
            position: absolute;
            top: calc(100% + 10px);
            right: 0;
            background: var(--glass);
            backdrop-filter: blur(20px);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius);
            padding: 10px 0;
            min-width: 220px;
            box-shadow: var(--shadow-xl);
            opacity: 0;
            visibility: hidden;
            transform: translateY(-10px);
            transition: var(--transition);
            z-index: 1000;
        }

        .user-dropdown.active {
            opacity: 1;
            visibility: visible;
            transform: translateY(0);
        }

        .user-dropdown a {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px 20px;
            color: var(--light);
            text-decoration: none;
            font-size: 0.95rem;
            transition: var(--transition);
        }

        .user-dropdown a:hover {
            background: rgba(255, 107, 53, 0.15);
            color: var(--primary);
            padding-left: 25px;
        }

        .user-dropdown a i {
            width: 20px;
            text-align: center;
        }

        .user-dropdown .divider {
            height: 1px;
            background: var(--glass-border);
            margin: 8px 0;
        }

        /* Progress Steps */
        .progress-container {
            position: fixed;
            top: 70px;
            left: 0;
            right: 0;
            background: rgba(15, 23, 42, 0.95);
            backdrop-filter: blur(20px);
            border-bottom: 1px solid var(--glass-border);
            padding: 20px 40px;
            z-index: 999;
        }

        .progress-steps {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 0;
            max-width: 800px;
            margin: 0 auto;
        }

        .step {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .step-indicator {
            width: 44px;
            height: 44px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: 'Poppins', sans-serif;
            font-weight: 700;
            font-size: 1rem;
            transition: var(--transition);
            position: relative;
        }

        .step.active .step-indicator {
            background: var(--gradient);
            color: white;
            box-shadow: 0 4px 20px rgba(255, 107, 53, 0.4);
        }

        .step.completed .step-indicator {
            background: var(--success);
            color: white;
        }

        .step.pending .step-indicator {
            background: var(--glass);
            border: 2px solid var(--glass-border);
            color: var(--gray);
        }

        .step-content {
            display: flex;
            flex-direction: column;
        }

        .step-title {
            font-family: 'Poppins', sans-serif;
            font-size: 0.9rem;
            font-weight: 600;
            color: var(--light);
        }

        .step-desc {
            font-size: 0.75rem;
            color: var(--gray);
        }

        .step-connector {
            width: 80px;
            height: 2px;
            background: var(--glass-border);
            margin: 0 20px;
            position: relative;
            overflow: hidden;
        }

        .step-connector.completed {
            background: var(--success);
        }

        .step-connector::after {
            content: '';
            position: absolute;
            top: 0;
            left: -100%;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255,255,255,0.3), transparent);
            animation: shimmer 2s infinite;
        }

        @keyframes shimmer {
            0% { left: -100%; }
            100% { left: 100%; }
        }

        /* Main Container */
        .booking-wrapper {
            padding: 180px 40px 60px;
            max-width: 1400px;
            margin: 0 auto;
        }

        .booking-layout {
            display: grid;
            grid-template-columns: 1fr 420px;
            gap: 40px;
            align-items: start;
        }

        /* Package Hero Card */
        .package-hero {
            background: var(--glass);
            backdrop-filter: blur(24px);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius-lg);
            overflow: hidden;
            margin-bottom: 30px;
            transition: var(--transition);
        }

        .package-hero:hover {
            box-shadow: var(--shadow-lg);
            border-color: rgba(255, 107, 53, 0.2);
        }

        .hero-image-container {
            position: relative;
            width: 100%;
            height: 280px;
            overflow: hidden;
        }

        .hero-image {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.8s ease;
        }

        .package-hero:hover .hero-image {
            transform: scale(1.08);
        }

        .hero-overlay {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: linear-gradient(to bottom, transparent 30%, rgba(15, 23, 42, 0.95) 100%);
        }

        .hero-badges {
            position: absolute;
            top: 20px;
            left: 20px;
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .badge {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 10px 18px;
            background: rgba(255, 107, 53, 0.95);
            backdrop-filter: blur(10px);
            border-radius: 30px;
            font-family: 'Poppins', sans-serif;
            font-size: 0.8rem;
            font-weight: 600;
            color: var(--light);
            text-transform: uppercase;
            letter-spacing: 1px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.3);
        }

        .badge-secondary {
            background: rgba(30, 41, 59, 0.95);
            border: 1px solid var(--glass-border);
        }

        .hero-content {
            padding: 30px;
        }

        .back-nav {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            color: var(--gray);
            text-decoration: none;
            font-size: 0.9rem;
            font-weight: 500;
            margin-bottom: 20px;
            transition: var(--transition);
        }

        .back-nav:hover {
            color: var(--primary);
            gap: 14px;
        }

        .hero-title {
            font-family: 'Poppins', sans-serif;
            font-size: 2.2rem;
            font-weight: 800;
            color: var(--light);
            margin-bottom: 16px;
            line-height: 1.2;
        }

        .hero-meta {
            display: flex;
            gap: 30px;
            margin-bottom: 20px;
            flex-wrap: wrap;
        }

        .meta-badge {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 10px 16px;
            background: var(--glass-light);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius-sm);
            color: var(--gray-light);
            font-size: 0.95rem;
            font-weight: 500;
        }

        .meta-badge i {
            color: var(--primary);
            font-size: 1.1rem;
        }

        .hero-description {
            color: var(--gray);
            font-size: 1.05rem;
            line-height: 1.7;
        }

        /* Booking Form */
        .form-section {
            background: var(--glass);
            backdrop-filter: blur(24px);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius-lg);
            padding: 35px;
            transition: var(--transition);
        }

        .form-section:hover {
            border-color: rgba(255, 107, 53, 0.15);
        }

        .section-header {
            display: flex;
            align-items: center;
            gap: 15px;
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 1px solid var(--glass-border);
        }

        .section-icon {
            width: 50px;
            height: 50px;
            background: var(--gradient);
            border-radius: var(--radius);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.3rem;
            color: white;
            box-shadow: 0 8px 25px rgba(255, 107, 53, 0.3);
        }

        .section-title-group h3 {
            font-family: 'Poppins', sans-serif;
            font-size: 1.4rem;
            font-weight: 700;
            color: var(--light);
            margin-bottom: 4px;
        }

        .section-title-group p {
            color: var(--gray);
            font-size: 0.95rem;
        }

        .form-grid {
            display: grid;
            gap: 24px;
        }

        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
        }

        .form-group {
            display: flex;
            flex-direction: column;
            gap: 10px;
        }

        .form-group.full-width {
            grid-column: 1 / -1;
        }

        .form-label {
            font-family: 'Poppins', sans-serif;
            font-size: 0.9rem;
            font-weight: 500;
            color: var(--gray-light);
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .required {
            color: var(--primary);
            font-weight: 600;
        }

        .input-wrapper {
            position: relative;
        }

        .input-icon {
            position: absolute;
            left: 18px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--gray-dark);
            font-size: 1.1rem;
            transition: var(--transition);
            pointer-events: none;
        }

        .input-icon.textarea-icon {
            top: 18px;
            transform: none;
        }

        .form-input,
        .form-select,
        .form-textarea {
            width: 100%;
            padding: 16px 18px 16px 52px;
            background: rgba(15, 23, 42, 0.6);
            border: 2px solid var(--glass-border);
            border-radius: var(--radius);
            color: var(--light);
            font-family: 'Inter', sans-serif;
            font-size: 1rem;
            transition: var(--transition);
        }

        .form-input:focus,
        .form-select:focus,
        .form-textarea:focus {
            outline: none;
            border-color: var(--primary);
            background: rgba(15, 23, 42, 0.8);
            box-shadow: 0 0 0 4px var(--primary-glow), 0 0 25px rgba(255, 107, 53, 0.1);
        }

        .form-input:focus ~ .input-icon,
        .form-select:focus ~ .input-icon,
        .form-textarea:focus ~ .input-icon {
            color: var(--primary);
        }

        .form-input::placeholder,
        .form-textarea::placeholder {
            color: var(--gray-dark);
        }

        .form-textarea {
            min-height: 120px;
            resize: vertical;
            padding: 16px 18px 16px 52px;
        }

        .form-select {
            cursor: pointer;
            appearance: none;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='14' height='14' fill='%2394a3b8' viewBox='0 0 16 16'%3E%3Cpath d='M8 11L3 6h10l-5 5z'/%3E%3C/svg%3E");
            background-repeat: no-repeat;
            background-position: right 18px center;
            padding-right: 45px;
        }

        .form-select option {
            background: var(--accent);
            color: var(--light);
        }

        /* Guest Counter */
        .guest-counter {
            display: flex;
            align-items: center;
            gap: 0;
            background: rgba(15, 23, 42, 0.6);
            border: 2px solid var(--glass-border);
            border-radius: var(--radius);
            overflow: hidden;
        }

        .guest-counter:focus-within {
            border-color: var(--primary);
            box-shadow: 0 0 0 4px var(--primary-glow);
        }

        .guest-btn {
            width: 50px;
            height: 52px;
            background: transparent;
            border: none;
            color: var(--gray-light);
            font-size: 1.2rem;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .guest-btn:hover {
            background: var(--glass-light);
            color: var(--primary);
        }

        .guest-input {
            flex: 1;
            text-align: center;
            border: none;
            background: transparent;
            color: var(--light);
            font-family: 'Poppins', sans-serif;
            font-size: 1.1rem;
            font-weight: 600;
            padding: 14px;
            min-width: 60px;
        }

        .guest-input:focus {
            outline: none;
        }

        /* Sidebar */
        .sidebar {
            position: sticky;
            top: 160px;
        }

        .price-card {
            background: var(--glass);
            backdrop-filter: blur(24px);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius-lg);
            padding: 30px;
            margin-bottom: 20px;
        }

        .price-header {
            text-align: center;
            padding-bottom: 25px;
            border-bottom: 1px solid var(--glass-border);
            margin-bottom: 25px;
        }

        .price-label {
            font-family: 'Poppins', sans-serif;
            font-size: 0.9rem;
            color: var(--gray);
            text-transform: uppercase;
            letter-spacing: 2px;
            margin-bottom: 10px;
        }

        .price-value {
            font-family: 'Poppins', sans-serif;
            font-size: 3rem;
            font-weight: 800;
            color: var(--primary);
            text-shadow: 0 0 30px rgba(255, 107, 53, 0.3);
            line-height: 1;
        }

        .price-value span {
            font-size: 1.2rem;
            color: var(--gray);
            font-weight: 500;
        }

        .price-breakdown {
            margin-bottom: 25px;
        }

        .breakdown-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 12px 0;
            border-bottom: 1px dashed var(--glass-border);
        }

        .breakdown-row:last-child {
            border-bottom: none;
        }

        .breakdown-label {
            color: var(--gray);
            font-size: 0.95rem;
        }

        .breakdown-value {
            color: var(--gray-light);
            font-weight: 500;
            font-size: 0.95rem;
        }

        .breakdown-value.discount {
            color: var(--success);
        }

        .breakdown-value.strikethrough {
            text-decoration: line-through;
            color: var(--gray-dark);
        }

        .total-section {
            background: linear-gradient(135deg, rgba(255, 107, 53, 0.15) 0%, rgba(229, 90, 43, 0.1) 100%);
            border: 1px solid rgba(255, 107, 53, 0.2);
            border-radius: var(--radius);
            padding: 20px;
            margin-bottom: 25px;
        }

        .total-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .total-label {
            font-family: 'Poppins', sans-serif;
            font-size: 1.1rem;
            font-weight: 600;
            color: var(--light);
        }

        .total-amount {
            font-family: 'Poppins', sans-serif;
            font-size: 1.8rem;
            font-weight: 800;
            color: var(--primary);
        }

        .submit-btn {
            width: 100%;
            padding: 20px 32px;
            background: var(--gradient);
            border: none;
            border-radius: var(--radius);
            color: var(--light);
            font-family: 'Poppins', sans-serif;
            font-size: 1.1rem;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            box-shadow: 0 8px 30px rgba(255, 107, 53, 0.4);
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 12px;
            position: relative;
            overflow: hidden;
        }

        .submit-btn::before {
            content: '';
            position: absolute;
            top: 0;
            left: -100%;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255,255,255,0.25), transparent);
            transition: left 0.6s ease;
        }

        .submit-btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 12px 40px rgba(255, 107, 53, 0.5), var(--shadow-glow);
        }

        .submit-btn:hover::before {
            left: 100%;
        }

        .submit-btn:active {
            transform: translateY(-1px);
        }

        .secure-note {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            margin-top: 15px;
            color: var(--gray);
            font-size: 0.85rem;
        }

        .secure-note i {
            color: var(--success);
        }

        /* Trust Badges */
        .trust-card {
            background: var(--glass);
            backdrop-filter: blur(24px);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius-lg);
            padding: 25px;
        }

        .trust-title {
            font-family: 'Poppins', sans-serif;
            font-size: 1rem;
            font-weight: 600;
            color: var(--gray-light);
            text-align: center;
            margin-bottom: 20px;
        }

        .trust-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 15px;
        }

        .trust-item {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 8px;
            text-align: center;
        }

        .trust-icon {
            width: 45px;
            height: 45px;
            background: var(--glass-light);
            border: 1px solid var(--glass-border);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
            font-size: 1.1rem;
        }

        .trust-text {
            font-size: 0.8rem;
            color: var(--gray);
            font-weight: 500;
        }

        /* Payment Modal */
        .modal-overlay {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(2, 6, 23, 0.95);
            backdrop-filter: blur(15px);
            z-index: 2000;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transition: opacity 0.3s ease;
        }

        .modal-overlay.active {
            display: flex;
            opacity: 1;
        }

        .modal-container {
            background: linear-gradient(180deg, var(--accent) 0%, var(--secondary) 100%);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius-lg);
            max-width: 450px;
            width: 90%;
            max-height: 90vh;
            overflow-y: auto;
            position: relative;
            transform: scale(0.9) translateY(30px);
            transition: transform 0.4s cubic-bezier(0.34, 1.56, 0.64, 1);
            box-shadow: var(--shadow-xl);
        }

        .modal-overlay.active .modal-container {
            transform: scale(1) translateY(0);
        }

        .modal-close {
            position: absolute;
            top: 20px;
            right: 20px;
            width: 42px;
            height: 42px;
            background: var(--glass-light);
            border: 1px solid var(--glass-border);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--light);
            cursor: pointer;
            transition: var(--transition);
            font-size: 1rem;
            z-index: 10;
        }

        .modal-close:hover {
            background: var(--primary);
            border-color: var(--primary);
            transform: rotate(90deg);
        }

        .modal-body {
            padding: 40px 35px;
            text-align: center;
        }

        .payment-illustration {
            width: 80px;
            height: 80px;
            margin: 0 auto 25px;
            background: var(--gradient);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            color: white;
            box-shadow: 0 12px 35px rgba(255, 107, 53, 0.4);
            animation: pulse 2s infinite;
        }

        @keyframes pulse {
            0%, 100% { transform: scale(1); box-shadow: 0 12px 35px rgba(255, 107, 53, 0.4); }
            50% { transform: scale(1.05); box-shadow: 0 15px 45px rgba(255, 107, 53, 0.5); }
        }

        .modal-title {
            font-family: 'Poppins', sans-serif;
            font-size: 1.6rem;
            font-weight: 700;
            color: var(--light);
            margin-bottom: 8px;
        }

        .modal-subtitle {
            color: var(--gray);
            font-size: 1rem;
            margin-bottom: 30px;
        }

        .payment-details {
            background: rgba(15, 23, 42, 0.6);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius);
            padding: 25px;
            margin-bottom: 25px;
        }

        .payment-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 10px 0;
            border-bottom: 1px dashed var(--glass-border);
        }

        .payment-row:last-child {
            border-bottom: none;
            padding-top: 15px;
            margin-top: 5px;
        }

        .payment-row.final {
            border-top: 2px solid var(--primary);
            border-bottom: none;
            padding-top: 15px;
        }

        .payment-label {
            color: var(--gray);
            font-size: 0.95rem;
        }

        .payment-value {
            color: var(--light);
            font-weight: 600;
        }

        .payment-value.total {
            font-family: 'Poppins', sans-serif;
            font-size: 1.5rem;
            font-weight: 800;
            color: var(--primary);
        }

        .qr-container {
            background: white;
            padding: 15px;
            border-radius: var(--radius);
            display: inline-block;
            margin-bottom: 20px;
            box-shadow: 0 8px 30px rgba(0,0,0,0.2);
        }

        .qr-container canvas,
        .qr-container img {
            display: block;
            max-width: 180px;
            height: auto;
        }

        .payment-apps {
            display: flex;
            justify-content: center;
            gap: 15px;
            margin-bottom: 25px;
        }

        .app-badge {
            display: flex;
            align-items: center;
            gap: 6px;
            padding: 8px 14px;
            background: var(--glass-light);
            border: 1px solid var(--glass-border);
            border-radius: 20px;
            font-size: 0.8rem;
            color: var(--gray-light);
        }

        .app-badge i {
            color: var(--success);
        }

        .payment-actions {
            display: flex;
            flex-direction: column;
            gap: 12px;
        }

        .btn-confirm {
            padding: 16px 28px;
            background: var(--gradient);
            border: none;
            border-radius: var(--radius);
            color: var(--light);
            font-family: 'Poppins', sans-serif;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            box-shadow: 0 8px 30px rgba(255, 107, 53, 0.4);
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }

        .btn-confirm:hover {
            transform: translateY(-2px);
            box-shadow: 0 12px 40px rgba(255, 107, 53, 0.5);
        }

        .btn-cancel {
            padding: 14px 28px;
            background: transparent;
            border: 2px solid var(--glass-border);
            border-radius: var(--radius);
            color: var(--gray);
            font-family: 'Poppins', sans-serif;
            font-size: 1rem;
            font-weight: 500;
            cursor: pointer;
            transition: var(--transition);
        }

        .btn-cancel:hover {
            border-color: var(--danger);
            color: var(--danger);
            background: rgba(239, 68, 68, 0.1);
        }

        /* Success State */
        .success-container {
            display: none;
            text-align: center;
            padding: 50px 40px;
        }

        .success-container.active {
            display: block;
            animation: fadeInScale 0.6s ease;
        }

        @keyframes fadeInScale {
            from { opacity: 0; transform: scale(0.9) translateY(30px); }
            to { opacity: 1; transform: scale(1) translateY(0); }
        }

        .success-animation {
            width: 120px;
            height: 120px;
            margin: 0 auto 35px;
            background: var(--success);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 4rem;
            color: white;
            box-shadow: 0 15px 50px rgba(34, 197, 94, 0.4);
            animation: successPop 0.6s cubic-bezier(0.34, 1.56, 0.64, 1);
        }

        @keyframes successPop {
            0% { transform: scale(0) rotate(-180deg); }
            70% { transform: scale(1.1) rotate(10deg); }
            100% { transform: scale(1) rotate(0deg); }
        }

        .success-title {
            font-family: 'Poppins', sans-serif;
            font-size: 2.2rem;
            font-weight: 800;
            color: var(--light);
            margin-bottom: 12px;
        }

        .success-message {
            color: var(--gray);
            font-size: 1.15rem;
            margin-bottom: 35px;
            max-width: 400px;
            margin-left: auto;
            margin-right: auto;
        }

        .ref-box {
            background: linear-gradient(135deg, rgba(255, 107, 53, 0.15) 0%, rgba(229, 90, 43, 0.1) 100%);
            border: 2px dashed rgba(255, 107, 53, 0.4);
            border-radius: var(--radius);
            padding: 25px 35px;
            margin-bottom: 30px;
            display: inline-block;
        }

        .ref-label {
            color: var(--gray);
            font-size: 0.85rem;
            text-transform: uppercase;
            letter-spacing: 2px;
            margin-bottom: 10px;
        }

        .ref-code {
            font-family: 'Poppins', sans-serif;
            font-size: 2rem;
            font-weight: 800;
            color: var(--primary);
            letter-spacing: 3px;
        }

        .success-actions {
            display: flex;
            gap: 15px;
            justify-content: center;
            flex-wrap: wrap;
        }

        .btn-primary {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            padding: 16px 32px;
            background: var(--gradient);
            border: none;
            border-radius: var(--radius);
            color: var(--light);
            font-family: 'Poppins', sans-serif;
            font-size: 1rem;
            font-weight: 600;
            text-decoration: none;
            transition: var(--transition);
            box-shadow: 0 8px 30px rgba(255, 107, 53, 0.4);
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 12px 40px rgba(255, 107, 53, 0.5);
        }

        .btn-secondary {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            padding: 16px 32px;
            background: transparent;
            border: 2px solid var(--glass-border);
            border-radius: var(--radius);
            color: var(--gray-light);
            font-family: 'Poppins', sans-serif;
            font-size: 1rem;
            font-weight: 600;
            text-decoration: none;
            transition: var(--transition);
        }

        .btn-secondary:hover {
            border-color: var(--primary);
            color: var(--primary);
            background: rgba(255, 107, 53, 0.1);
        }

        /* Alert */
        .alert {
            padding: 18px 22px;
            border-radius: var(--radius);
            margin-bottom: 25px;
            font-size: 0.95rem;
            display: flex;
            align-items: center;
            gap: 14px;
            animation: slideDown 0.4s ease;
        }

        @keyframes slideDown {
            from { opacity: 0; transform: translateY(-15px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .alert-error {
            background: rgba(239, 68, 68, 0.15);
            border: 1px solid rgba(239, 68, 68, 0.3);
            color: var(--danger);
        }

        /* Loading State */
        .submit-btn.loading {
            pointer-events: none;
            opacity: 0.8;
        }

        .submit-btn.loading i {
            animation: spin 1s linear infinite;
        }

        @keyframes spin {
            from { transform: rotate(0deg); }
            to { transform: rotate(360deg); }
        }

        /* Responsive */
        @media (max-width: 1200px) {
            .booking-layout {
                grid-template-columns: 1fr 380px;
            }
        }

        @media (max-width: 992px) {
            .booking-layout {
                grid-template-columns: 1fr;
            }

            .sidebar {
                position: static;
                order: 2;
            }

            .progress-container {
                display: none;
            }

            .booking-wrapper {
                padding: 100px 25px 40px;
            }

            .hero-title {
                font-size: 1.8rem;
            }

            .hero-image-container {
                height: 220px;
            }
        }

        @media (max-width: 768px) {
            .navbar {
                padding: 15px 20px;
            }

            .nav-links {
                display: none;
            }

            .booking-wrapper {
                padding: 90px 20px 30px;
            }

            .form-section {
                padding: 25px;
            }

            .form-row {
                grid-template-columns: 1fr;
            }

            .hero-content {
                padding: 20px;
            }

            .hero-title {
                font-size: 1.5rem;
            }

            .hero-meta {
                gap: 15px;
            }

            .meta-badge {
                padding: 8px 12px;
                font-size: 0.85rem;
            }

            .price-value {
                font-size: 2.2rem;
            }

            .modal-body {
                padding: 30px 25px;
            }

            .success-actions {
                flex-direction: column;
            }

            .btn-primary, .btn-secondary {
                width: 100%;
                justify-content: center;
            }
        }

        @media (max-width: 480px) {
            .section-header {
                flex-direction: column;
                text-align: center;
            }

            .trust-grid {
                grid-template-columns: 1fr;
                gap: 10px;
            }

            .trust-item {
                flex-direction: row;
                justify-content: flex-start;
                text-align: left;
            }
        }
    </style>
</head>
<body>
    <!-- Navbar -->
    <nav class="navbar" id="navbar">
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
        <div class="nav-right">
            <% if (isLoggedIn) { %>
            <div class="user-menu">
                <button class="user-btn" onclick="toggleUserMenu()">
                    <i class="fas fa-user-circle"></i>
                    <span><%= userName %></span>
                    <i class="fas fa-chevron-down"></i>
                </button>
                <div class="user-dropdown" id="userDropdown">
                    <a href="profile.jsp"><i class="fas fa-user"></i> My Profile</a>
                    <a href="my-bookings.jsp"><i class="fas fa-calendar-check"></i> My Bookings</a>
                    <a href="profile.jsp?tab=favorites"><i class="fas fa-heart"></i> Wishlist</a>
                    <div class="divider"></div>
                    <a href="../auth/logout.jsp"><i class="fas fa-sign-out-alt"></i> Logout</a>
                </div>
            </div>
            <% } else { %>
            <a href="../auth/login.jsp" class="nav-login">
                <i class="fas fa-user"></i>
                Login
            </a>
            <% } %>
            <button class="menu-btn" onclick="toggleMobileMenu()">
                <i class="fas fa-bars"></i>
            </button>
        </div>
    </nav>

    <!-- Progress Steps -->
    <div class="progress-container">
        <div class="progress-steps">
            <div class="step active" id="step1">
                <div class="step-indicator">1</div>
                <div class="step-content">
                    <span class="step-title">Booking</span>
                    <span class="step-desc">Enter details</span>
                </div>
            </div>
            <div class="step-connector" id="connector1"></div>
            <div class="step pending" id="step2">
                <div class="step-indicator"><i class="fas fa-credit-card"></i></div>
                <div class="step-content">
                    <span class="step-title">Payment</span>
                    <span class="step-desc">Secure checkout</span>
                </div>
            </div>
            <div class="step-connector" id="connector2"></div>
            <div class="step pending" id="step3">
                <div class="step-indicator"><i class="fas fa-check"></i></div>
                <div class="step-content">
                    <span class="step-title">Confirmation</span>
                    <span class="step-desc">Booking complete</span>
                </div>
            </div>
        </div>
    </div>

    <!-- Main Content -->
    <div class="booking-wrapper">
        <% if ("success".equals(bookingStatus)) { %>
        <div class="success-container active">
            <div class="success-animation">
                <i class="fas fa-check"></i>
            </div>
            <h2 class="success-title">Booking Confirmed!</h2>
            <p class="success-message">Thank you for choosing Varanasi. We've sent a confirmation email with your booking details.</p>
            <div class="ref-box">
                <div class="ref-label">Booking Reference</div>
                <div class="ref-code"><%= bookingRef %></div>
            </div>
            <div class="success-actions">
                <a href="my-bookings.jsp" class="btn-primary">
                    <i class="fas fa-list"></i>
                    View My Bookings
                </a>
                <a href="packages.jsp" class="btn-secondary">
                    <i class="fas fa-arrow-left"></i>
                    More Packages
                </a>
            </div>
        </div>
        <% } else { %>
        <div class="booking-layout">
            <!-- Left Column -->
            <div class="main-content">
                <% if (!bookingMessage.isEmpty() && !"success".equals(bookingStatus)) { %>
                <div class="alert alert-error">
                    <i class="fas fa-exclamation-circle"></i>
                    <%= bookingMessage %>
                </div>
                <% } %>

                <!-- Package Hero -->
                <div class="package-hero">
                    <div class="hero-image-container">
                        <img src="<%= pkgImageUrl %>" alt="<%= pkgName %>" class="hero-image">
                        <div class="hero-overlay"></div>
                        <div class="hero-badges">
                            <span class="badge">
                                <i class="fas fa-tag"></i>
                                <%= pkgCategory %>
                            </span>
                            <% if (pkgDiscount > 0) { %>
                            <span class="badge badge-secondary">
                                <i class="fas fa-percent"></i>
                                <%= pkgDiscount %>% OFF
                            </span>
                            <% } %>
                        </div>
                    </div>
                    <div class="hero-content">
                        <a href="packages.jsp" class="back-nav">
                            <i class="fas fa-arrow-left"></i>
                            Back to Packages
                        </a>
                        <h1 class="hero-title"><%= pkgName %></h1>
                        <div class="hero-meta">
                            <div class="meta-badge">
                                <i class="fas fa-clock"></i>
                                <%= pkgDuration %>
                            </div>
                            <div class="meta-badge">
                                <i class="fas fa-star"></i>
                                <%= pkgRating %> Rating
                            </div>
                            <div class="meta-badge">
                                <i class="fas fa-users"></i>
                                Max <%= pkgMaxGuests %> guests
                            </div>
                        </div>
                        <p class="hero-description"><%= pkgDescription %></p>
                    </div>
                </div>

                <!-- Booking Form -->
                <div class="form-section">
                    <div class="section-header">
                        <div class="section-icon">
                            <i class="fas fa-user-edit"></i>
                        </div>
                        <div class="section-title-group">
                            <h3>Traveler Details</h3>
                            <p>Fill in your information for the booking</p>
                        </div>
                    </div>

                    <form id="bookingForm" method="POST" action="booking.jsp?package_id=<%= packageId %>">
                        <div class="form-grid">
                            <!-- Travel Details -->
                            <div class="form-row">
                                <div class="form-group">
                                    <label class="form-label">
                                        Travel Date <span class="required">*</span>
                                    </label>
                                    <div class="input-wrapper">
                                        <input type="date" name="booking_date" id="bookingDate" class="form-input" required>
                                        <i class="fas fa-calendar-alt input-icon"></i>
                                    </div>
                                </div>
                                <div class="form-group">
                                    <label class="form-label">
                                        Number of Guests <span class="required">*</span>
                                    </label>
                                    <div class="guest-counter">
                                        <button type="button" class="guest-btn" onclick="updateGuests(-1)">
                                            <i class="fas fa-minus"></i>
                                        </button>
                                        <input type="number" name="num_guests" id="numGuests" class="guest-input" 
                                               value="1" min="1" max="<%= pkgMaxGuests %>" readonly>
                                        <button type="button" class="guest-btn" onclick="updateGuests(1)">
                                            <i class="fas fa-plus"></i>
                                        </button>
                                    </div>
                                </div>
                            </div>

                            <!-- Contact Info -->
                            <div class="form-group full-width">
                                <label class="form-label">
                                    Full Name <span class="required">*</span>
                                </label>
                                <div class="input-wrapper">
                                    <input type="text" name="contact_name" id="contactName" class="form-input" 
                                           placeholder="Enter your full name" required 
                                           value="<%= isLoggedIn ? userName : "" %>">
                                    <i class="fas fa-user input-icon"></i>
                                </div>
                            </div>

                            <div class="form-row">
                                <div class="form-group">
                                    <label class="form-label">
                                        Email Address <span class="required">*</span>
                                    </label>
                                    <div class="input-wrapper">
                                        <input type="email" name="contact_email" id="contactEmail" class="form-input" 
                                               placeholder="your@email.com" required 
                                               value="<%= isLoggedIn ? userEmail : "" %>">
                                        <i class="fas fa-envelope input-icon"></i>
                                    </div>
                                </div>
                                <div class="form-group">
                                    <label class="form-label">
                                        Phone Number <span class="required">*</span>
                                    </label>
                                    <div class="input-wrapper">
                                        <input type="tel" name="contact_phone" id="contactPhone" class="form-input" 
                                               placeholder="+91 98765 43210" required 
                                               value="<%= isLoggedIn ? userPhone : "" %>">
                                        <i class="fas fa-phone input-icon"></i>
                                    </div>
                                </div>
                            </div>

                            <!-- Special Requests -->
                            <div class="form-group full-width">
                                <label class="form-label">
                                    Special Requests <span style="color: var(--gray-dark); font-weight: 400;">(Optional)</span>
                                </label>
                                <div class="input-wrapper">
                                    <textarea name="special_requests" id="specialRequests" class="form-textarea" 
                                              placeholder="Any dietary preferences, accessibility needs, or special occasions..."></textarea>
                                    <i class="fas fa-comment-alt input-icon textarea-icon"></i>
                                </div>
                            </div>
                        </div>
                    </form>
                </div>
            </div>

            <!-- Right Sidebar -->
            <div class="sidebar">
                <!-- Price Card -->
                <div class="price-card">
                    <div class="price-header">
                        <div class="price-label">Price per Person</div>
                        <div class="price-value">
                            <span>₹</span><%= String.format("%.0f", pkgPrice) %>
                        </div>
                    </div>

                    <div class="price-breakdown">
                        <% if (pkgOriginalPrice > pkgPrice) { %>
                        <div class="breakdown-row">
                            <span class="breakdown-label">Original Price</span>
                            <span class="breakdown-value strikethrough">₹<%= String.format("%.0f", pkgOriginalPrice) %></span>
                        </div>
                        <div class="breakdown-row">
                            <span class="breakdown-label">Discount</span>
                            <span class="breakdown-value discount">-<%= pkgDiscount %>%</span>
                        </div>
                        <% } %>
                        <div class="breakdown-row">
                            <span class="breakdown-label">Price per Person</span>
                            <span class="breakdown-value">₹<%= String.format("%.0f", pkgPrice) %></span>
                        </div>
                        <div class="breakdown-row">
                            <span class="breakdown-label">Guests</span>
                            <span class="breakdown-value" id="summaryGuests">1 person</span>
                        </div>
                    </div>

                    <div class="total-section">
                        <div class="total-row">
                            <span class="total-label">Total Amount</span>
                            <span class="total-amount" id="summaryTotal">₹<%= String.format("%.0f", pkgPrice) %></span>
                        </div>
                    </div>

                    <button type="button" class="submit-btn" id="submitBtn" onclick="showPaymentModal()">
                        <i class="fas fa-lock"></i>
                        Proceed to Payment
                    </button>

                    <div class="secure-note">
                        <i class="fas fa-shield-alt"></i>
                        <span>Secure SSL Encrypted Payment</span>
                    </div>
                </div>

                <!-- Trust Badges -->
                <div class="trust-card">
                    <div class="trust-title">Why Book With Us</div>
                    <div class="trust-grid">
                        <div class="trust-item">
                            <div class="trust-icon">
                                <i class="fas fa-check-circle"></i>
                            </div>
                            <span class="trust-text">Instant Confirmation</span>
                        </div>
                        <div class="trust-item">
                            <div class="trust-icon">
                                <i class="fas fa-undo"></i>
                            </div>
                            <span class="trust-text">Free Cancellation</span>
                        </div>
                        <div class="trust-item">
                            <div class="trust-icon">
                                <i class="fas fa-headset"></i>
                            </div>
                            <span class="trust-text">24/7 Support</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <% } %>
    </div>

    <!-- Payment Modal -->
    <div class="modal-overlay" id="paymentModal" onclick="closePaymentModal(event)">
        <div class="modal-container" onclick="event.stopPropagation()">
            <button class="modal-close" onclick="closePaymentModal()">
                <i class="fas fa-times"></i>
            </button>
            <div class="modal-body">
                <div class="payment-illustration">
                    <i class="fas fa-qrcode"></i>
                </div>
                <h3 class="modal-title">Complete Payment</h3>
                <p class="modal-subtitle">Scan the QR code with your UPI app</p>

                <div class="payment-details">
                    <div class="payment-row">
                        <span class="payment-label">Package</span>
                        <span class="payment-value"><%= pkgName %></span>
                    </div>
                    <div class="payment-row">
                        <span class="payment-label">Guests</span>
                        <span class="payment-value" id="modalGuests">1 person</span>
                    </div>
                    <div class="payment-row final">
                        <span class="payment-label">Total Amount</span>
                        <span class="payment-value total" id="modalTotal">₹<%= String.format("%.0f", pkgPrice) %></span>
                    </div>
                </div>

                <div class="qr-container" id="paymentQRCode"></div>

                <div class="payment-apps">
                    <span class="app-badge"><i class="fas fa-mobile-alt"></i> PhonePe</span>
                    <span class="app-badge"><i class="fas fa-google"></i> GPay</span>
                    <span class="app-badge"><i class="fas fa-wallet"></i> Paytm</span>
                </div>

                <div class="payment-actions">
                    <button class="btn-confirm" onclick="submitBooking()">
                        <i class="fas fa-check-circle"></i>
                        I've Completed the Payment
                    </button>
                    <button class="btn-cancel" onclick="closePaymentModal()">
                        Cancel Payment
                    </button>
                </div>
            </div>
        </div>
    </div>

    <div id="bookingData" 
         data-price="<%= (int)pkgPrice %>" 
         data-package="<%= pkgName.replace("\"", "&quot;") %>"
         style="display:none;"></div>

    <script>
        const bookingData = document.getElementById('bookingData');
        const pricePerPerson = parseInt(bookingData.dataset.price);
        const packageName = bookingData.dataset.package;
        const maxGuests = <%= pkgMaxGuests %>;

        function updateGuests(change) {
            const input = document.getElementById('numGuests');
            let value = parseInt(input.value) + change;
            if (value >= 1 && value <= maxGuests) {
                input.value = value;
                updateSummary();
            }
        }

        function updateSummary() {
            const numGuests = parseInt(document.getElementById('numGuests').value);
            const total = pricePerPerson * numGuests;
            
            document.getElementById('summaryGuests').textContent = numGuests + ' guest' + (numGuests > 1 ? 's' : '');
            document.getElementById('summaryTotal').textContent = '₹' + total.toLocaleString('en-IN');
        }

        function showPaymentModal() {
            const form = document.getElementById('bookingForm');
            if (!form.checkValidity()) {
                form.reportValidity();
                return;
            }

            const numGuests = parseInt(document.getElementById('numGuests').value);
            const totalAmount = pricePerPerson * numGuests;
            
            document.getElementById('modalGuests').textContent = numGuests + ' guest' + (numGuests > 1 ? 's' : '');
            document.getElementById('modalTotal').textContent = '₹' + totalAmount.toLocaleString('en-IN');

            const paymentData = {
                package: packageName,
                amount: totalAmount,
                guests: numGuests,
                timestamp: new Date().toISOString()
            };

            const qrContainer = document.getElementById('paymentQRCode');
            qrContainer.innerHTML = '';
            
            new QRCode(qrContainer, {
                text: JSON.stringify(paymentData),
                width: 180,
                height: 180,
                colorDark: '#0f172a',
                colorLight: '#ffffff',
                correctLevel: QRCode.CorrectLevel.H
            });

            document.getElementById('paymentModal').classList.add('active');
            document.body.style.overflow = 'hidden';
            
            // Update progress
            document.getElementById('step1').classList.remove('active');
            document.getElementById('step1').classList.add('completed');
            document.getElementById('connector1').classList.add('completed');
            document.getElementById('step2').classList.remove('pending');
            document.getElementById('step2').classList.add('active');
        }

        function closePaymentModal(e) {
            if (e && e.target !== e.currentTarget && e.target.closest('.modal-container')) return;
            
            document.getElementById('paymentModal').classList.remove('active');
            document.body.style.overflow = '';
            
            // Reset progress if not submitting
            if (!document.getElementById('submitBtn').classList.contains('loading')) {
                document.getElementById('step1').classList.add('active');
                document.getElementById('step1').classList.remove('completed');
                document.getElementById('connector1').classList.remove('completed');
                document.getElementById('step2').classList.add('pending');
                document.getElementById('step2').classList.remove('active');
            }
        }

        function submitBooking() {
            const btn = document.getElementById('submitBtn');
            btn.classList.add('loading');
            btn.innerHTML = '<i class="fas fa-spinner"></i> Processing...';
            
            // Update progress
            document.getElementById('step2').classList.remove('active');
            document.getElementById('step2').classList.add('completed');
            document.getElementById('connector2').classList.add('completed');
            document.getElementById('step3').classList.remove('pending');
            document.getElementById('step3').classList.add('active');
            
            setTimeout(() => {
                document.getElementById('bookingForm').submit();
            }, 500);
        }

        document.addEventListener('keydown', function(e) {
            if (e.key === 'Escape') {
                closePaymentModal();
            }
        });

        document.addEventListener('DOMContentLoaded', function() {
            updateSummary();
            
            const tomorrow = new Date();
            tomorrow.setDate(tomorrow.getDate() + 1);
            document.getElementById('bookingDate').min = tomorrow.toISOString().split('T')[0];
            
            // Navbar scroll effect
            const navbar = document.getElementById('navbar');
            window.addEventListener('scroll', () => {
                if (window.scrollY > 50) {
                    navbar.classList.add('scrolled');
                } else {
                    navbar.classList.remove('scrolled');
                }
            });
        });

        // User menu toggle
        function toggleUserMenu() {
            const dropdown = document.getElementById('userDropdown');
            dropdown.classList.toggle('active');
        }

        // Close dropdown when clicking outside
        document.addEventListener('click', function(e) {
            const userMenu = document.querySelector('.user-menu');
            if (userMenu && !userMenu.contains(e.target)) {
                const dropdown = document.getElementById('userDropdown');
                if (dropdown) dropdown.classList.remove('active');
            }
        });
    </script>
</body>
</html>
