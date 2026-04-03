<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
    // Check if user is logged in
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    boolean isLoggedIn = (userId != null);
%>
<%!
    // Database connection helper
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
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Travel Packages - Varanasi</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@300;400;500;600;700;800&family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/qrcodejs/1.0.0/qrcode.min.js"></script>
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
            --navy: #1e3a5f;
            --glass: rgba(30, 41, 59, 0.7);
            --glass-border: rgba(255, 255, 255, 0.1);
            --radius: 12px;
            --radius-lg: 20px;
            --shadow-sm: 0 2px 4px rgba(0,0,0,0.1);
            --shadow: 0 4px 12px rgba(0,0,0,0.15);
            --shadow-lg: 0 10px 25px rgba(0,0,0,0.2);
            --shadow-xl: 0 20px 40px rgba(0,0,0,0.3);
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
            overflow-x: hidden;
        }

        /* Navbar - Glassmorphism Style */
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

        /* Mobile Menu */
        .menu-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.6);
            backdrop-filter: blur(8px);
            z-index: 999;
            opacity: 0;
            visibility: hidden;
            transition: var(--transition);
        }

        .menu-overlay.active {
            opacity: 1;
            visibility: visible;
        }

        .mobile-menu {
            position: fixed;
            top: 0;
            right: -100%;
            width: 100%;
            max-width: 380px;
            height: 100vh;
            background: linear-gradient(180deg, #0f172a 0%, #1e293b 100%);
            z-index: 1000;
            padding: 100px 40px;
            transition: right 0.5s cubic-bezier(0.4, 0, 0.2, 1);
            overflow-y: auto;
        }

        .mobile-menu.active {
            right: 0;
        }

        .menu-close {
            position: absolute;
            top: 25px;
            right: 25px;
            width: 44px;
            height: 44px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid var(--glass-border);
            border-radius: 50%;
            cursor: pointer;
            transition: var(--transition);
            color: var(--light);
            font-size: 1.2rem;
        }

        .menu-close:hover {
            background: var(--primary);
            border-color: var(--primary);
        }

        .menu-links {
            list-style: none;
        }

        .menu-links li {
            margin-bottom: 25px;
            opacity: 0;
            transform: translateX(30px);
        }

        .mobile-menu.active .menu-links li {
            animation: slideIn 0.4s ease forwards;
        }

        .mobile-menu.active .menu-links li:nth-child(1) { animation-delay: 0.1s; }
        .mobile-menu.active .menu-links li:nth-child(2) { animation-delay: 0.2s; }
        .mobile-menu.active .menu-links li:nth-child(3) { animation-delay: 0.3s; }
        .mobile-menu.active .menu-links li:nth-child(4) { animation-delay: 0.4s; }
        .mobile-menu.active .menu-links li:nth-child(5) { animation-delay: 0.5s; }

        @keyframes slideIn {
            to { opacity: 1; transform: translateX(0); }
        }

        .menu-links a {
            font-size: 1.5rem;
            font-weight: 600;
            color: var(--light);
            text-decoration: none;
            display: flex;
            align-items: center;
            gap: 15px;
            transition: var(--transition);
        }

        .menu-links a:hover {
            color: var(--primary);
            padding-left: 10px;
        }

        .menu-links a i {
            width: 30px;
            text-align: center;
            color: var(--primary);
        }

        /* Page Header */
        .page-header {
            padding: 140px 50px 60px;
            text-align: center;
            background: linear-gradient(135deg, rgba(255, 107, 53, 0.1) 0%, rgba(15, 23, 42, 0.9) 100%);
            border-bottom: 1px solid var(--glass-border);
            position: relative;
            overflow: hidden;
        }

        .page-header::before {
            content: '';
            position: absolute;
            top: -50%;
            left: -50%;
            width: 200%;
            height: 200%;
            background: radial-gradient(circle, rgba(255, 107, 53, 0.03) 0%, transparent 50%);
            animation: rotate 30s linear infinite;
        }

        @keyframes rotate {
            from { transform: rotate(0deg); }
            to { transform: rotate(360deg); }
        }

        .page-header h1 {
            font-family: 'Poppins', sans-serif;
            font-size: 3.5rem;
            font-weight: 700;
            margin-bottom: 15px;
            background: linear-gradient(135deg, #ffffff 0%, var(--primary-light) 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            position: relative;
            z-index: 1;
        }

        .page-header p {
            color: var(--gray);
            font-size: 1.2rem;
            max-width: 600px;
            margin: 0 auto;
            position: relative;
            z-index: 1;
        }

        .header-stats {
            display: flex;
            justify-content: center;
            gap: 50px;
            margin-top: 30px;
            position: relative;
            z-index: 1;
        }

        .stat-item {
            text-align: center;
        }

        .stat-number {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary);
        }

        .stat-label {
            font-size: 0.85rem;
            color: var(--gray);
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        /* Filter Section */
        .filter-section {
            padding: 20px 50px;
            background: rgba(15, 23, 42, 0.95);
            border-bottom: 1px solid var(--glass-border);
            position: sticky;
            top: 70px;
            z-index: 100;
            backdrop-filter: blur(20px);
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
            transition: var(--transition);
        }

        .filter-section.scrolled {
            padding: 15px 50px;
            box-shadow: 0 8px 30px rgba(0, 0, 0, 0.4);
        }

        .filter-container {
            max-width: 1400px;
            margin: 0 auto;
            display: flex;
            flex-wrap: wrap;
            gap: 20px;
            align-items: center;
            justify-content: space-between;
        }

        .search-box {
            position: relative;
            flex: 1;
            min-width: 280px;
            max-width: 450px;
        }

        .search-box input {
            width: 100%;
            padding: 16px 20px 16px 55px;
            background: rgba(15, 23, 42, 0.6);
            border: 2px solid var(--glass-border);
            border-radius: var(--radius-lg);
            color: var(--light);
            font-family: 'Poppins', sans-serif;
            font-size: 1rem;
            transition: var(--transition);
        }

        .search-box input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(255, 107, 53, 0.15);
        }

        .search-box input::placeholder {
            color: var(--gray);
        }

        .search-box i {
            position: absolute;
            left: 20px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--primary);
            font-size: 1.2rem;
        }

        .search-clear {
            position: absolute;
            right: 15px;
            top: 50%;
            transform: translateY(-50%);
            background: none;
            border: none;
            color: var(--gray);
            cursor: pointer;
            font-size: 1rem;
            padding: 5px;
            opacity: 0;
            visibility: hidden;
            transition: var(--transition);
        }

        .search-clear.visible {
            opacity: 1;
            visibility: visible;
        }

        .search-clear:hover {
            color: var(--primary);
        }

        .filter-controls {
            display: flex;
            gap: 15px;
            align-items: center;
            flex-wrap: wrap;
        }

        .filter-dropdown {
            position: relative;
        }

        .filter-trigger {
            padding: 12px 20px;
            background: rgba(255, 255, 255, 0.05);
            border: 2px solid var(--glass-border);
            border-radius: var(--radius);
            color: var(--light);
            font-family: 'Poppins', sans-serif;
            font-size: 0.9rem;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .filter-trigger:hover,
        .filter-trigger.active {
            background: var(--glass);
            border-color: var(--primary);
        }

        .filter-trigger i {
            color: var(--primary);
        }

        .filter-menu {
            position: absolute;
            top: calc(100% + 10px);
            right: 0;
            background: var(--glass);
            backdrop-filter: blur(20px);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius);
            padding: 15px;
            min-width: 200px;
            box-shadow: var(--shadow-xl);
            opacity: 0;
            visibility: hidden;
            transform: translateY(-10px);
            transition: var(--transition);
            z-index: 200;
        }

        .filter-menu.active {
            opacity: 1;
            visibility: visible;
            transform: translateY(0);
        }

        .filter-option {
            padding: 10px 15px;
            cursor: pointer;
            border-radius: 8px;
            transition: var(--transition);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .filter-option:hover,
        .filter-option.active {
            background: rgba(255, 107, 53, 0.15);
            color: var(--primary);
        }

        .filter-option i {
            width: 20px;
            text-align: center;
        }

        .category-pills {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
            align-items: center;
        }

        .pill {
            padding: 10px 20px;
            background: rgba(255, 255, 255, 0.03);
            border: 1px solid var(--glass-border);
            border-radius: 25px;
            color: var(--gray);
            font-family: 'Poppins', sans-serif;
            font-size: 0.85rem;
            font-weight: 500;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            gap: 8px;
            white-space: nowrap;
        }

        .pill:hover {
            background: rgba(255, 255, 255, 0.08);
            border-color: rgba(255, 255, 255, 0.2);
            color: var(--light);
            transform: translateY(-1px);
        }

        .pill.active {
            background: var(--gradient);
            border-color: var(--primary);
            color: var(--light);
            box-shadow: 0 4px 15px rgba(255, 107, 53, 0.4);
        }

        /* Mobile Filter Bottom Sheet */
        .mobile-filter-btn {
            display: none;
            padding: 12px 20px;
            background: rgba(255, 255, 255, 0.05);
            border: 2px solid var(--glass-border);
            border-radius: var(--radius);
            color: var(--light);
            font-family: 'Poppins', sans-serif;
            font-size: 0.9rem;
            cursor: pointer;
            align-items: center;
            gap: 10px;
        }

        .mobile-filter-sheet {
            display: none;
            position: fixed;
            bottom: 0;
            left: 0;
            right: 0;
            background: var(--accent);
            border-radius: var(--radius-lg) var(--radius-lg) 0 0;
            padding: 25px;
            z-index: 1001;
            transform: translateY(100%);
            transition: transform 0.3s ease;
        }

        .mobile-filter-sheet.active {
            transform: translateY(0);
        }

        .sheet-overlay {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.7);
            z-index: 1000;
            opacity: 0;
            visibility: hidden;
            transition: var(--transition);
        }

        .sheet-overlay.active {
            opacity: 1;
            visibility: visible;
        }

        /* Packages Section */
        .packages-section {
            padding: 60px 50px;
        }

        .packages-container {
            max-width: 1400px;
            margin: 0 auto;
        }

        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 40px;
            flex-wrap: wrap;
            gap: 20px;
        }

        .section-title {
            font-family: 'Poppins', sans-serif;
            font-size: 1.8rem;
            font-weight: 600;
            color: var(--light);
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .section-title i {
            color: var(--primary);
            font-size: 1.5rem;
        }

        .results-count {
            color: var(--gray);
            font-size: 0.95rem;
        }

        .results-count span {
            color: var(--primary);
            font-weight: 600;
        }

        /* Package Cards Grid */
        .packages-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(360px, 1fr));
            gap: 30px;
        }

        /* Skeleton Loading */
        .skeleton {
            background: linear-gradient(90deg, rgba(255,255,255,0.05) 25%, rgba(255,255,255,0.1) 50%, rgba(255,255,255,0.05) 75%);
            background-size: 200% 100%;
            animation: shimmer 1.5s infinite;
            border-radius: var(--radius);
        }

        @keyframes shimmer {
            0% { background-position: 200% 0; }
            100% { background-position: -200% 0; }
        }

        .skeleton-card {
            background: var(--glass);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius-lg);
            overflow: hidden;
            height: 480px;
        }

        .skeleton-image {
            height: 220px;
        }

        .skeleton-content {
            padding: 25px;
        }

        .skeleton-title {
            height: 24px;
            margin-bottom: 15px;
        }

        .skeleton-text {
            height: 16px;
            margin-bottom: 10px;
        }

        .skeleton-meta {
            display: flex;
            gap: 20px;
            margin-top: 20px;
        }

        .skeleton-meta-item {
            height: 16px;
            width: 80px;
        }

        /* Package Card */
        .package-card {
            background: var(--glass);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius-lg);
            overflow: hidden;
            transition: var(--transition);
            position: relative;
            display: flex;
            flex-direction: column;
            backdrop-filter: blur(10px);
        }

        .package-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-xl);
            border-color: rgba(255, 107, 53, 0.3);
        }

        .package-card.hidden {
            display: none;
        }

        .wishlist-btn {
            position: absolute;
            top: 15px;
            right: 15px;
            width: 40px;
            height: 40px;
            background: rgba(0, 0, 0, 0.5);
            border: none;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: var(--transition);
            z-index: 10;
            color: var(--light);
            font-size: 1.1rem;
            backdrop-filter: blur(4px);
        }

        .wishlist-btn:hover {
            background: var(--primary);
            transform: scale(1.1);
        }

        .wishlist-btn.active {
            background: var(--danger);
        }

        .wishlist-btn.active i {
            animation: heartBeat 0.3s ease;
        }

        @keyframes heartBeat {
            0%, 100% { transform: scale(1); }
            50% { transform: scale(1.2); }
        }

        .package-badges {
            position: absolute;
            top: 15px;
            left: 15px;
            display: flex;
            flex-direction: column;
            gap: 8px;
            z-index: 10;
        }

        .badge {
            padding: 6px 14px;
            border-radius: 20px;
            font-family: 'Poppins', sans-serif;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 1px;
            backdrop-filter: blur(4px);
        }

        .badge-featured {
            background: linear-gradient(135deg, #8b5cf6 0%, #6366f1 100%);
            color: white;
        }

        .badge-discount {
            background: linear-gradient(135deg, var(--danger) 0%, #f97316 100%);
            color: white;
        }

        .badge-new {
            background: linear-gradient(135deg, var(--success) 0%, #10b981 100%);
            color: white;
        }

        .package-image {
            position: relative;
            height: 240px;
            overflow: hidden;
        }

        .package-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.5s ease;
        }

        .package-card:hover .package-image img {
            transform: scale(1.08);
        }

        .package-overlay {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: linear-gradient(to top, rgba(0,0,0,0.6) 0%, transparent 50%);
            opacity: 0;
            transition: var(--transition);
            display: flex;
            align-items: flex-end;
            justify-content: center;
            padding-bottom: 20px;
        }

        .package-card:hover .package-overlay {
            opacity: 1;
        }

        .quick-view-btn {
            padding: 12px 25px;
            background: var(--light);
            border: none;
            border-radius: 30px;
            color: var(--secondary);
            font-family: 'Poppins', sans-serif;
            font-size: 0.9rem;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            gap: 8px;
            transform: translateY(20px);
            opacity: 0;
        }

        .package-card:hover .quick-view-btn {
            transform: translateY(0);
            opacity: 1;
        }

        .quick-view-btn:hover {
            background: var(--primary);
            color: var(--light);
        }

        .package-rating {
            position: absolute;
            bottom: 15px;
            right: 15px;
            display: flex;
            align-items: center;
            gap: 6px;
            padding: 8px 14px;
            background: rgba(0, 0, 0, 0.7);
            border-radius: 20px;
            font-size: 0.9rem;
            backdrop-filter: blur(4px);
        }

        .package-rating i {
            color: #fbbf24;
        }

        .package-content {
            padding: 25px;
            flex: 1;
            display: flex;
            flex-direction: column;
        }

        .package-category {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 14px;
            background: rgba(255, 107, 53, 0.15);
            border-radius: 15px;
            font-family: 'Poppins', sans-serif;
            font-size: 0.75rem;
            font-weight: 600;
            color: var(--primary);
            text-transform: uppercase;
            letter-spacing: 1px;
            margin-bottom: 12px;
            width: fit-content;
        }

        .package-title {
            font-family: 'Poppins', sans-serif;
            font-size: 1.3rem;
            font-weight: 600;
            color: var(--light);
            margin-bottom: 10px;
            line-height: 1.4;
        }

        .package-desc {
            color: var(--gray);
            font-size: 0.95rem;
            line-height: 1.6;
            margin-bottom: 15px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }

        /* Included Places Section */
        .package-places {
            margin-bottom: 18px;
            padding: 12px 0;
            border-top: 1px solid rgba(255, 107, 53, 0.1);
            border-bottom: 1px solid rgba(255, 107, 53, 0.1);
        }

        .places-label {
            font-size: 0.75rem;
            color: var(--primary);
            text-transform: uppercase;
            letter-spacing: 1px;
            font-weight: 600;
            margin-bottom: 8px;
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .places-label i {
            font-size: 0.85rem;
        }

        .places-list {
            display: flex;
            flex-wrap: wrap;
            gap: 6px;
        }

        .place-tag {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 5px 10px;
            background: rgba(255, 107, 53, 0.1);
            border: 1px solid rgba(255, 107, 53, 0.2);
            border-radius: 15px;
            font-size: 0.75rem;
            color: var(--light);
            transition: var(--transition);
        }

        .place-tag i {
            font-size: 0.7rem;
            color: var(--primary);
        }

        .place-tag:hover {
            background: rgba(255, 107, 53, 0.2);
            border-color: var(--primary);
        }

        .place-tag.more {
            background: rgba(255, 255, 255, 0.05);
            border-color: rgba(255, 255, 255, 0.1);
            color: var(--gray);
        }

        .package-features {
            display: flex;
            gap: 20px;
            margin-bottom: 20px;
            padding-bottom: 20px;
            border-bottom: 1px solid var(--glass-border);
            flex-wrap: wrap;
        }

        .feature {
            display: flex;
            align-items: center;
            gap: 8px;
            color: var(--gray);
            font-size: 0.9rem;
        }

        .feature i {
            color: var(--primary);
            font-size: 1rem;
        }

        .package-footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: auto;
        }

        .package-price {
            display: flex;
            flex-direction: column;
            gap: 4px;
        }

        .price-original {
            text-decoration: line-through;
            color: var(--gray);
            font-size: 0.9rem;
        }

        .price-current {
            font-family: 'Poppins', sans-serif;
            font-size: 1.6rem;
            font-weight: 700;
            color: var(--light);
            display: flex;
            align-items: baseline;
            gap: 4px;
        }

        .price-current span {
            font-size: 0.85rem;
            color: var(--gray);
            font-weight: 400;
        }

        .price-savings {
            font-size: 0.8rem;
            color: var(--success);
            font-weight: 500;
        }

        .btn-book {
            padding: 14px 28px;
            background: var(--gradient);
            border: none;
            border-radius: var(--radius);
            color: var(--light);
            font-family: 'Poppins', sans-serif;
            font-size: 0.95rem;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            box-shadow: 0 4px 15px rgba(255, 107, 53, 0.35);
            display: flex;
            align-items: center;
            gap: 8px;
            white-space: nowrap;
        }

        .btn-book:hover {
            background: var(--gradient-hover);
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(255, 107, 53, 0.45);
        }

        .btn-book:active {
            transform: translateY(0);
        }

        /* No Results State */
        .no-results {
            text-align: center;
            padding: 80px 20px;
            grid-column: 1 / -1;
        }

        .no-results i {
            font-size: 5rem;
            color: var(--gray);
            margin-bottom: 25px;
            opacity: 0.5;
        }

        .no-results h3 {
            font-family: 'Poppins', sans-serif;
            font-size: 1.8rem;
            color: var(--light);
            margin-bottom: 12px;
        }

        .no-results p {
            color: var(--gray);
            font-size: 1.1rem;
            max-width: 400px;
            margin: 0 auto 25px;
        }

        .btn-reset {
            padding: 12px 30px;
            background: transparent;
            border: 2px solid var(--primary);
            border-radius: 30px;
            color: var(--primary);
            font-family: 'Poppins', sans-serif;
            font-size: 0.95rem;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
        }

        .btn-reset:hover {
            background: var(--primary);
            color: var(--light);
        }

        /* Toast Notifications */
        .toast-container {
            position: fixed;
            bottom: 30px;
            right: 30px;
            z-index: 9999;
            display: flex;
            flex-direction: column;
            gap: 10px;
        }

        .toast {
            padding: 16px 24px;
            background: var(--glass);
            backdrop-filter: blur(20px);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius);
            color: var(--light);
            font-family: 'Poppins', sans-serif;
            font-size: 0.95rem;
            display: flex;
            align-items: center;
            gap: 12px;
            box-shadow: var(--shadow-xl);
            transform: translateX(120%);
            transition: transform 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            max-width: 350px;
        }

        .toast.show {
            transform: translateX(0);
        }

        .toast.success {
            border-left: 4px solid var(--success);
        }

        .toast.error {
            border-left: 4px solid var(--danger);
        }

        .toast.info {
            border-left: 4px solid var(--primary);
        }

        .toast i {
            font-size: 1.2rem;
        }

        .toast.success i { color: var(--success); }
        .toast.error i { color: var(--danger); }
        .toast.info i { color: var(--primary); }

        /* Quick View Modal */
        .modal-overlay {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.8);
            backdrop-filter: blur(8px);
            z-index: 2000;
            opacity: 0;
            visibility: hidden;
            transition: var(--transition);
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }

        .modal-overlay.active {
            opacity: 1;
            visibility: visible;
        }

        .modal-content {
            background: var(--accent);
            border: 1px solid var(--glass-border);
            border-radius: var(--radius-lg);
            max-width: 900px;
            width: 100%;
            max-height: 90vh;
            overflow-y: auto;
            transform: scale(0.9);
            transition: transform 0.3s ease;
        }

        .modal-overlay.active .modal-content {
            transform: scale(1);
        }

        .modal-header {
            position: relative;
            height: 300px;
            overflow: hidden;
        }

        .modal-header img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .modal-close {
            position: absolute;
            top: 20px;
            right: 20px;
            width: 44px;
            height: 44px;
            background: rgba(0, 0, 0, 0.5);
            border: none;
            border-radius: 50%;
            color: var(--light);
            font-size: 1.2rem;
            cursor: pointer;
            transition: var(--transition);
            backdrop-filter: blur(4px);
        }

        .modal-close:hover {
            background: var(--danger);
            transform: rotate(90deg);
        }

        .modal-body {
            padding: 35px;
        }

        .modal-title {
            font-family: 'Poppins', sans-serif;
            font-size: 2rem;
            font-weight: 700;
            margin-bottom: 10px;
        }

        .modal-meta {
            display: flex;
            gap: 25px;
            margin-bottom: 25px;
            flex-wrap: wrap;
        }

        .modal-meta-item {
            display: flex;
            align-items: center;
            gap: 8px;
            color: var(--gray);
        }

        .modal-meta-item i {
            color: var(--primary);
        }

        .modal-description {
            color: var(--gray);
            line-height: 1.8;
            margin-bottom: 25px;
        }

        .modal-features {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-bottom: 25px;
        }

        .modal-feature {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 15px;
            background: rgba(255, 255, 255, 0.05);
            border-radius: var(--radius);
        }

        .modal-feature i {
            width: 40px;
            height: 40px;
            background: rgba(255, 107, 53, 0.15);
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
        }

        .modal-footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding-top: 25px;
            border-top: 1px solid var(--glass-border);
        }

        .modal-price {
            display: flex;
            flex-direction: column;
        }

        .modal-price .price-label {
            font-size: 0.9rem;
            color: var(--gray);
        }

        .modal-price .price-value {
            font-family: 'Poppins', sans-serif;
            font-size: 2.5rem;
            font-weight: 700;
            color: var(--primary);
        }

        .modal-actions {
            display: flex;
            gap: 15px;
        }

        /* Responsive */
        @media (max-width: 1200px) {
            .packages-grid {
                grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            }
        }

        @media (max-width: 1024px) {
            .navbar {
                padding: 15px 30px;
            }

            .nav-links {
                display: none;
            }

            .menu-btn {
                display: flex;
            }

            .page-header h1 {
                font-size: 2.5rem;
            }

            .filter-container {
                flex-direction: column;
                align-items: stretch;
            }

            .search-box {
                max-width: 100%;
            }

            .filter-controls {
                justify-content: center;
            }

            .category-pills {
                display: none;
            }

            .mobile-filter-btn {
                display: flex;
                justify-content: center;
            }

            .mobile-filter-sheet,
            .sheet-overlay {
                display: block;
            }
        }

        @media (max-width: 768px) {
            .navbar {
                padding: 15px 20px;
            }

            .nav-logo {
                font-size: 1.3rem;
            }

            .page-header {
                padding: 120px 20px 40px;
            }

            .page-header h1 {
                font-size: 2rem;
            }

            .header-stats {
                gap: 30px;
            }

            .filter-section {
                padding: 15px 20px;
                top: 60px;
            }

            .filter-section.scrolled {
                padding: 12px 20px;
            }

            .packages-section {
                padding: 40px 20px;
            }

            .packages-grid {
                grid-template-columns: 1fr;
            }

            .package-card {
                max-width: 100%;
            }

            .mobile-menu {
                max-width: 100%;
                padding: 80px 30px;
            }

            .menu-links a {
                font-size: 1.3rem;
            }

            .section-header {
                flex-direction: column;
                text-align: center;
            }

            .modal-body {
                padding: 25px;
            }

            .modal-title {
                font-size: 1.5rem;
            }

            .modal-footer {
                flex-direction: column;
                gap: 20px;
                text-align: center;
            }

            .toast-container {
                left: 20px;
                right: 20px;
                bottom: 20px;
            }

            .toast {
                max-width: 100%;
            }
        }

        @media (max-width: 480px) {
            .package-image {
                height: 200px;
            }

            .package-content {
                padding: 20px;
            }

            .package-title {
                font-size: 1.1rem;
            }

            .btn-book {
                padding: 12px 20px;
                font-size: 0.9rem;
            }

            .price-current {
                font-size: 1.3rem;
            }
        }

        /* QR Code Modal Styles */
        .qr-modal-content {
            max-width: 450px;
            text-align: center;
        }

        .qr-modal-body {
            padding: 40px 30px;
        }

        .qr-header {
            margin-bottom: 25px;
        }

        .qr-header i {
            font-size: 3rem;
            color: var(--primary);
            margin-bottom: 15px;
        }

        .qr-header h3 {
            font-family: 'Poppins', sans-serif;
            font-size: 1.5rem;
            color: var(--light);
        }

        .qr-package-info {
            background: var(--glass);
            border-radius: var(--radius);
            padding: 20px;
            margin-bottom: 25px;
            border: 1px solid var(--glass-border);
        }

        .qr-package-info h4 {
            font-family: 'Poppins', sans-serif;
            font-size: 1.2rem;
            color: var(--light);
            margin-bottom: 10px;
        }

        .qr-price {
            font-size: 1.8rem;
            font-weight: 700;
            color: var(--primary);
            margin-bottom: 8px;
        }

        .qr-booking-id {
            font-size: 0.85rem;
            color: var(--gray);
        }

        .qr-booking-id span {
            color: var(--primary);
            font-weight: 600;
            font-family: monospace;
        }

        .qr-code-container {
            display: flex;
            justify-content: center;
            margin: 25px 0;
            padding: 20px;
            background: white;
            border-radius: var(--radius);
            box-shadow: var(--shadow);
        }

        .qr-code-container img,
        .qr-code-container canvas {
            display: block;
            max-width: 200px;
            height: auto;
        }

        .qr-instructions {
            color: var(--gray);
            font-size: 0.9rem;
            margin-bottom: 25px;
            line-height: 1.5;
        }

        .qr-actions {
            display: flex;
            gap: 15px;
            justify-content: center;
        }

        .btn-download {
            padding: 14px 28px;
            background: var(--glass);
            border: 2px solid var(--glass-border);
            border-radius: var(--radius);
            color: var(--light);
            font-family: 'Poppins', sans-serif;
            font-size: 0.95rem;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .btn-download:hover {
            background: rgba(255, 255, 255, 0.1);
            border-color: var(--primary);
        }

        .btn-close {
            padding: 14px 28px;
            background: var(--gradient);
            border: none;
            border-radius: var(--radius);
            color: var(--light);
            font-family: 'Poppins', sans-serif;
            font-size: 0.95rem;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            gap: 8px;
            box-shadow: 0 4px 15px rgba(255, 107, 53, 0.35);
        }

        .btn-close:hover {
            background: var(--gradient-hover);
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(255, 107, 53, 0.45);
        }
    </style>
</head>
<body>
    <nav class="navbar" id="navbar">
        <a href="../index.jsp" class="nav-logo">
            <i class="fas fa-om"></i>
            VARANASI.
        </a>
        <div class="nav-links">
            <a href="../home.jsp" class="nav-link">Home</a>
            <a href="packages.jsp" class="nav-link active">Packages</a>
            <a href="gallery.jsp" class="nav-link">Gallery</a>
            <a href="../about.html" class="nav-link">About</a>
        </div>
        <% if (isLoggedIn) { %>
        <div class="user-menu">
            <button class="user-btn" onclick="toggleDropdown('userDropdown')">
                <i class="fas fa-user-circle" style="font-size: 1.3rem;"></i>
                <span><%= userName %></span>
                <i class="fas fa-chevron-down" style="font-size: 0.8rem;"></i>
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
            LOGIN
        </a>
        <% } %>
        <button class="menu-btn" onclick="toggleMenu()">
            <i class="fas fa-bars"></i>
        </button>
    </nav>

    <!-- Menu Overlay -->
    <div class="menu-overlay" id="menuOverlay" onclick="toggleMenu()"></div>

    <!-- Mobile Menu -->
    <div class="mobile-menu" id="mobileMenu">
        <button class="menu-close" onclick="toggleMenu()">
            <i class="fas fa-times"></i>
        </button>
        <ul class="menu-links">
            <li><a href="../home.jsp" onclick="toggleMenu()"><i class="fas fa-home"></i> Home</a></li>
            <li><a href="packages.jsp" onclick="toggleMenu()"><i class="fas fa-suitcase"></i> Packages</a></li>
            <li><a href="gallery.jsp" onclick="toggleMenu()"><i class="fas fa-images"></i> Gallery</a></li>
            <li><a href="../about.html" onclick="toggleMenu()"><i class="fas fa-info-circle"></i> About</a></li>
            <% if (isLoggedIn) { %>
            <li><a href="profile.jsp" onclick="toggleMenu()"><i class="fas fa-user-circle"></i> <%= userName %></a></li>
            <li><a href="../auth/logout.jsp" onclick="toggleMenu()"><i class="fas fa-sign-out-alt"></i> Logout</a></li>
            <% } else { %>
            <li><a href="../auth/login.jsp" onclick="toggleMenu()"><i class="fas fa-sign-in-alt"></i> Login</a></li>
            <li><a href="../auth/register.jsp" onclick="toggleMenu()"><i class="fas fa-user-plus"></i> Register</a></li>
            <% } %>
        </ul>
    </div>

    <!-- Page Header -->
    <section class="page-header">
        <h1>Explore Our Packages</h1>
        <p>Discover authentic Varanasi experiences with our carefully curated travel packages</p>
        <div class="header-stats">
            <div class="stat-item">
                <div class="stat-number">25+</div>
                <div class="stat-label">Packages</div>
            </div>
            <div class="stat-item">
                <div class="stat-number">10k+</div>
                <div class="stat-label">Happy Travelers</div>
            </div>
            <div class="stat-item">
                <div class="stat-number">4.8</div>
                <div class="stat-label">Average Rating</div>
            </div>
        </div>
    </section>

    <!-- Filter Section -->
    <section class="filter-section">
        <div class="filter-container">
            <div class="search-box">
                <i class="fas fa-search"></i>
                <input type="text" id="searchInput" placeholder="Search packages (ghat, temple, food...)">
                <button class="search-clear" id="searchClear" onclick="clearSearch()">
                    <i class="fas fa-times-circle"></i>
                </button>
            </div>
            <div class="filter-controls">
                <div class="filter-dropdown">
                    <button class="filter-trigger" onclick="toggleFilterMenu('sortMenu')">
                        <i class="fas fa-sort"></i>
                        <span id="sortLabel">Sort by: Popular</span>
                    </button>
                    <div class="filter-menu" id="sortMenu">
                        <div class="filter-option active" data-sort="popular" onclick="sortPackages('popular')">
                            <i class="fas fa-fire"></i> Most Popular
                        </div>
                        <div class="filter-option" data-sort="price-low" onclick="sortPackages('price-low')">
                            <i class="fas fa-arrow-down"></i> Price: Low to High
                        </div>
                        <div class="filter-option" data-sort="price-high" onclick="sortPackages('price-high')">
                            <i class="fas fa-arrow-up"></i> Price: High to Low
                        </div>
                        <div class="filter-option" data-sort="rating" onclick="sortPackages('rating')">
                            <i class="fas fa-star"></i> Highest Rated
                        </div>
                        <div class="filter-option" data-sort="duration" onclick="sortPackages('duration')">
                            <i class="fas fa-clock"></i> Duration
                        </div>
                    </div>
                </div>
                <button class="mobile-filter-btn" onclick="openMobileFilters()">
                    <i class="fas fa-filter"></i>
                    Filters
                </button>
            </div>
            <div class="category-pills">
                <button class="pill active" data-category="all">
                    <i class="fas fa-th"></i> All
                </button>
                <button class="pill" data-category="Spiritual">
                    <i class="fas fa-pray"></i> Spiritual
                </button>
                <button class="pill" data-category="Cultural">
                    <i class="fas fa-landmark"></i> Cultural
                </button>
                <button class="pill" data-category="Food">
                    <i class="fas fa-utensils"></i> Food
                </button>
                <button class="pill" data-category="Premium">
                    <i class="fas fa-crown"></i> Premium
                </button>
                <button class="pill" data-duration="1">
                    <i class="fas fa-sun"></i> 1 Day
                </button>
                <button class="pill" data-duration="2">
                    <i class="fas fa-calendar-day"></i> 2 Day
                </button>
            </div>
        </div>
    </section>

    <!-- Mobile Filter Sheet -->
    <div class="sheet-overlay" id="sheetOverlay" onclick="closeMobileFilters()"></div>
    <div class="mobile-filter-sheet" id="mobileFilterSheet">
        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px;">
            <h3 style="font-family: 'Poppins', sans-serif; font-size: 1.3rem;">Filters</h3>
            <button class="menu-close" onclick="closeMobileFilters()" style="position: static;">
                <i class="fas fa-times"></i>
            </button>
        </div>
        <div style="margin-bottom: 25px;">
            <p style="color: var(--gray); margin-bottom: 15px; font-size: 0.9rem; text-transform: uppercase; letter-spacing: 1px;">Categories</p>
            <div style="display: flex; flex-wrap: wrap; gap: 10px;">
                <button class="pill active" data-category="all" onclick="selectMobileCategory('all')">All</button>
                <button class="pill" data-category="Spiritual" onclick="selectMobileCategory('Spiritual')">Spiritual</button>
                <button class="pill" data-category="Cultural" onclick="selectMobileCategory('Cultural')">Cultural</button>
                <button class="pill" data-category="Food" onclick="selectMobileCategory('Food')">Food</button>
                <button class="pill" data-category="Premium" onclick="selectMobileCategory('Premium')">Premium</button>
            </div>
        </div>
        <div style="margin-bottom: 25px;">
            <p style="color: var(--gray); margin-bottom: 15px; font-size: 0.9rem; text-transform: uppercase; letter-spacing: 1px;">Duration</p>
            <div style="display: flex; flex-wrap: wrap; gap: 10px;">
                <button class="pill" data-duration="1" onclick="selectMobileDuration('1')">1 Day</button>
                <button class="pill" data-duration="2" onclick="selectMobileDuration('2')">2 Day</button>
            </div>
        </div>
        <div style="margin-bottom: 25px;">
            <p style="color: var(--gray); margin-bottom: 15px; font-size: 0.9rem; text-transform: uppercase; letter-spacing: 1px;">Sort By</p>
            <div class="filter-option active" onclick="selectMobileSort('popular')">
                <i class="fas fa-fire"></i> Most Popular
            </div>
            <div class="filter-option" onclick="selectMobileSort('price-low')">
                <i class="fas fa-arrow-down"></i> Price: Low to High
            </div>
            <div class="filter-option" onclick="selectMobileSort('price-high')">
                <i class="fas fa-arrow-up"></i> Price: High to Low
            </div>
            <div class="filter-option" onclick="selectMobileSort('rating')">
                <i class="fas fa-star"></i> Highest Rated
            </div>
        </div>
        <button class="btn-book" onclick="applyMobileFilters()" style="width: 100%; justify-content: center;">
            Apply Filters
        </button>
    </div>

    <!-- Packages Section -->
    <section class="packages-section">
        <div class="packages-container">
            <div class="section-header">
                <h2 class="section-title">
                    <i class="fas fa-fire"></i>
                    Available Packages
                </h2>
                <p class="results-count">Showing <span id="resultsCount">0</span> packages</p>
            </div>
            
            <div class="packages-grid" id="packagesGrid">
                <!-- Skeleton Loading (shown initially) -->
                <div class="skeleton-card">
                    <div class="skeleton skeleton-image"></div>
                    <div class="skeleton-content">
                        <div class="skeleton skeleton-title"></div>
                        <div class="skeleton skeleton-text"></div>
                        <div class="skeleton skeleton-text"></div>
                        <div class="skeleton-meta">
                            <div class="skeleton skeleton-meta-item"></div>
                            <div class="skeleton skeleton-meta-item"></div>
                        </div>
                    </div>
                </div>
                <div class="skeleton-card">
                    <div class="skeleton skeleton-image"></div>
                    <div class="skeleton-content">
                        <div class="skeleton skeleton-title"></div>
                        <div class="skeleton skeleton-text"></div>
                        <div class="skeleton skeleton-text"></div>
                        <div class="skeleton-meta">
                            <div class="skeleton skeleton-meta-item"></div>
                            <div class="skeleton skeleton-meta-item"></div>
                        </div>
                    </div>
                </div>
                <div class="skeleton-card">
                    <div class="skeleton skeleton-image"></div>
                    <div class="skeleton-content">
                        <div class="skeleton skeleton-title"></div>
                        <div class="skeleton skeleton-text"></div>
                        <div class="skeleton skeleton-text"></div>
                        <div class="skeleton-meta">
                            <div class="skeleton skeleton-meta-item"></div>
                            <div class="skeleton skeleton-meta-item"></div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Quick View Modal -->
    <div class="modal-overlay" id="quickViewModal" onclick="closeModal(event)">
        <div class="modal-content" onclick="event.stopPropagation()">
            <div class="modal-header">
                <img src="" alt="" id="modalImage">
                <button class="modal-close" onclick="closeModal()">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <div class="modal-body">
                <span class="package-category" id="modalCategory"></span>
                <h2 class="modal-title" id="modalTitle"></h2>
                <div class="modal-meta">
                    <div class="modal-meta-item">
                        <i class="fas fa-star"></i>
                        <span id="modalRating"></span>
                    </div>
                    <div class="modal-meta-item">
                        <i class="fas fa-clock"></i>
                        <span id="modalDuration"></span>
                    </div>
                    <div class="modal-meta-item">
                        <i class="fas fa-users"></i>
                        <span id="modalGuests"></span>
                    </div>
                </div>
                <p class="modal-description" id="modalDescription"></p>
                <div class="modal-features">
                    <div class="modal-feature">
                        <i class="fas fa-check"></i>
                        <div>
                            <strong>Expert Guide</strong>
                            <p style="font-size: 0.85rem; color: var(--gray);">Local knowledgeable guide</p>
                        </div>
                    </div>
                    <div class="modal-feature">
                        <i class="fas fa-check"></i>
                        <div>
                            <strong>Transport</strong>
                            <p style="font-size: 0.85rem; color: var(--gray);">All transfers included</p>
                        </div>
                    </div>
                    <div class="modal-feature">
                        <i class="fas fa-check"></i>
                        <div>
                            <strong>Meals</strong>
                            <p style="font-size: 0.85rem; color: var(--gray);">Traditional cuisine</p>
                        </div>
                    </div>
                    <div class="modal-feature">
                        <i class="fas fa-check"></i>
                        <div>
                            <strong>Support</strong>
                            <p style="font-size: 0.85rem; color: var(--gray);">24/7 assistance</p>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <div class="modal-price">
                        <span class="price-label">Starting from</span>
                        <span class="price-value" id="modalPrice"></span>
                    </div>
                    <div class="modal-actions">
                        <button class="btn-book" id="modalBookBtn">
                            <i class="fas fa-calendar-check"></i> Book Now
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Toast Container -->
    <div class="toast-container" id="toastContainer"></div>

    <!-- App Data for JS -->
    <div id="appData" data-logged-in="<%= isLoggedIn %>" style="display:none;"></div>

    <script>
        // Server-side variables from data attribute
        const isUserLoggedIn = document.getElementById('appData').dataset.loggedIn === 'true';
        
        // Package data storage
        let packagesData = [];
        let currentCategory = 'all';
        let currentDuration = 'all';
        let currentSort = 'popular';
        let wishlist = JSON.parse(localStorage.getItem('wishlist') || '[]');

        // Navbar and Filter scroll effect
        window.addEventListener('scroll', () => {
            const navbar = document.getElementById('navbar');
            const filterSection = document.querySelector('.filter-section');
            
            if (window.scrollY > 50) {
                navbar.classList.add('scrolled');
                filterSection.classList.add('scrolled');
            } else {
                navbar.classList.remove('scrolled');
                filterSection.classList.remove('scrolled');
            }
        });

        // Initialize
        document.addEventListener('DOMContentLoaded', function() {
            loadPackages();
            setupEventListeners();
        });

        // Load packages from server (simulated for now)
        function loadPackages() {
            // In production, this would fetch from an API
            // For now, we'll wait for the server-rendered content
            setTimeout(() => {
                const cards = document.querySelectorAll('.package-card');
                packagesData = Array.from(cards).map(card => ({
                    id: card.dataset.id,
                    name: card.querySelector('.package-title')?.textContent || '',
                    category: card.dataset.category || '',
                    price: parseFloat(card.dataset.price) || 0,
                    rating: parseFloat(card.dataset.rating) || 0,
                    duration: card.dataset.duration || '',
                    element: card
                }));
                updateResultsCount();
            }, 100);
        }

        // Render packages from JSON data
        function renderPackages(data) {
            const grid = document.getElementById('packagesGrid');
            grid.innerHTML = data.map(pkg => {
                const hasDiscount = pkg.discount > 0;
                const hasOriginalPrice = pkg.originalPrice > pkg.price;
                const savings = pkg.originalPrice - pkg.price;
                
                // Parse included places from the includes string
                const allIncludes = pkg.includes ? pkg.includes.split(',') : [];
                const placeKeywords = ['Temple', 'Ghat', 'Stupa', 'Museum', 'Gali', 'Shop', 'Session', 'Therapy', 'Ride', 'Walk', 'Yoga', 'Meditation'];
                const places = allIncludes.filter(item => 
                    placeKeywords.some(keyword => item.toLowerCase().includes(keyword.toLowerCase()))
                );
                const otherIncludes = allIncludes.filter(item => 
                    !placeKeywords.some(keyword => item.toLowerCase().includes(keyword.toLowerCase()))
                );
                
                // Show max 4 places, then "+X more"
                const displayPlaces = places.slice(0, 4);
                const morePlacesCount = places.length - 4;
                
                return `
                    <div class="package-card" data-id="${pkg.id}" data-category="${pkg.category}" data-price="${pkg.price}" data-rating="${pkg.rating}" data-duration="${pkg.duration}" data-duration-days="${pkg.durationDays}" data-featured="${pkg.isFeatured}" data-includes="${pkg.includes ? pkg.includes.toLowerCase() : ''}">
                        <button class="wishlist-btn" onclick="toggleWishlist(this, ${pkg.id}, '${pkg.name.replace(/'/g, "\\'")}')" title="Add to wishlist">
                            <i class="far fa-heart"></i>
                        </button>
                        <div class="package-badges">
                            ${hasDiscount ? `<span class="badge badge-discount">-${pkg.discount}% OFF</span>` : ''}
                            ${pkg.isFeatured && !hasDiscount ? '<span class="badge badge-featured">Popular</span>' : ''}
                            ${pkg.isNew ? '<span class="badge badge-new">New</span>' : ''}
                        </div>
                        <div class="package-image">
                            <img src="${pkg.imageUrl}" alt="${pkg.name}" loading="lazy">
                            <div class="package-overlay">
                                <button class="quick-view-btn" onclick="openQuickView(this.closest('.package-card'))">
                                    <i class="fas fa-eye"></i> Quick View
                                </button>
                            </div>
                            <div class="package-rating">
                                <i class="fas fa-star"></i>
                                <span>${pkg.rating} (${pkg.reviewCount})</span>
                            </div>
                        </div>
                        <div class="package-content">
                            <span class="package-category">${pkg.category}</span>
                            <h3 class="package-title">${pkg.name}</h3>
                            <p class="package-desc">${pkg.description}</p>
                            ${places.length > 0 ? `
                            <div class="package-places">
                                <div class="places-label">
                                    <i class="fas fa-map-marker-alt"></i> Included Places
                                </div>
                                <div class="places-list">
                                    ${displayPlaces.map(place => `<span class="place-tag"><i class="fas fa-check"></i> ${place.trim()}</span>`).join('')}
                                    ${morePlacesCount > 0 ? `<span class="place-tag more">+${morePlacesCount} more</span>` : ''}
                                </div>
                            </div>
                            ` : ''}
                            <div class="package-features">
                                <div class="feature">
                                    <i class="fas fa-clock"></i>
                                    <span>${pkg.duration}</span>
                                </div>
                                <div class="feature">
                                    <i class="fas fa-users"></i>
                                    <span>Max ${pkg.maxGuests} guests</span>
                                </div>
                            </div>
                            <div class="package-footer">
                                <div class="package-price">
                                    ${hasOriginalPrice ? `<span class="price-original">₹${Math.round(pkg.originalPrice)}</span>` : ''}
                                    <span class="price-current">₹${Math.round(pkg.price)} <span>per person</span></span>
                                    ${hasDiscount ? `<span class="price-savings"><i class="fas fa-tag"></i> Save ₹${Math.round(savings)}</span>` : ''}
                                </div>
                                <button class="btn-book" onclick="bookPackage(${pkg.id}, '${pkg.name.replace(/'/g, "\\'")}')">
                                    <i class="fas fa-calendar-check"></i> Book Now
                                </button>
                            </div>
                        </div>
                    </div>
                `;
            }).join('');
            
            packagesData = Array.from(grid.querySelectorAll('.package-card')).map(card => ({
                id: card.dataset.id,
                name: card.querySelector('.package-title')?.textContent || '',
                category: card.dataset.category || '',
                price: parseFloat(card.dataset.price) || 0,
                rating: parseFloat(card.dataset.rating) || 0,
                duration: card.dataset.duration || '',
                element: card
            }));
        }

        function setupEventListeners() {
            // Search with debounce
            const searchInput = document.getElementById('searchInput');
            let searchTimeout;
            searchInput.addEventListener('input', function() {
                clearTimeout(searchTimeout);
                const clearBtn = document.getElementById('searchClear');
                clearBtn.classList.toggle('visible', this.value.length > 0);
                searchTimeout = setTimeout(() => filterPackages(), 300);
            });

            // Category pills
            document.querySelectorAll('.category-pills .pill[data-category]').forEach(pill => {
                pill.addEventListener('click', function() {
                    document.querySelectorAll('.category-pills .pill[data-category]').forEach(p => p.classList.remove('active'));
                    document.querySelectorAll('.category-pills .pill[data-duration]').forEach(p => p.classList.remove('active'));
                    this.classList.add('active');
                    currentCategory = this.dataset.category;
                    currentDuration = 'all';
                    filterPackages();
                });
            });

            // Duration pills
            document.querySelectorAll('.category-pills .pill[data-duration]').forEach(pill => {
                pill.addEventListener('click', function() {
                    document.querySelectorAll('.category-pills .pill[data-duration]').forEach(p => p.classList.remove('active'));
                    document.querySelectorAll('.category-pills .pill[data-category]').forEach(p => p.classList.remove('active'));
                    this.classList.add('active');
                    document.querySelector('.category-pills .pill[data-category="all"]').classList.add('active');
                    currentDuration = this.dataset.duration;
                    currentCategory = 'all';
                    filterPackages();
                });
            });

            // Close dropdowns on outside click
            document.addEventListener('click', function(e) {
                if (!e.target.closest('.filter-dropdown')) {
                    document.querySelectorAll('.filter-menu').forEach(m => m.classList.remove('active'));
                }
                if (!e.target.closest('.user-menu')) {
                    document.querySelectorAll('.user-dropdown').forEach(d => d.classList.remove('active'));
                }
            });

            // Keyboard shortcuts
            document.addEventListener('keydown', function(e) {
                if (e.key === 'Escape') {
                    closeModal();
                    closeMobileFilters();
                    if (document.getElementById('mobileMenu').classList.contains('active')) {
                        toggleMenu();
                    }
                }
                if (e.key === '/' && document.activeElement !== searchInput) {
                    e.preventDefault();
                    searchInput.focus();
                }
            });
        }

        // Filter and search packages
        function filterPackages() {
            const searchTerm = document.getElementById('searchInput').value.toLowerCase();
            const cards = document.querySelectorAll('.package-card');
            let visibleCount = 0;

            cards.forEach(card => {
                const title = card.querySelector('.package-title')?.textContent.toLowerCase() || '';
                const desc = card.querySelector('.package-desc')?.textContent.toLowerCase() || '';
                const category = card.dataset.category?.toLowerCase() || '';
                const includes = card.dataset.includes || '';
                const duration = card.dataset.duration?.toLowerCase() || '';
                
                // Search in title, description, category, and includes (places)
                const matchesSearch = !searchTerm || 
                    title.includes(searchTerm) || 
                    desc.includes(searchTerm) || 
                    category.includes(searchTerm) ||
                    includes.includes(searchTerm);
                
                // Category filter
                const matchesCategory = currentCategory === 'all' || card.dataset.category === currentCategory;
                
                // Duration filter - check if duration contains the day count
                let matchesDuration = currentDuration === 'all';
                if (currentDuration === '1') {
                    matchesDuration = duration.includes('1 day') || duration.includes('1 day') || 
                                     (duration.includes('day') && !duration.includes('2') && 
                                      (duration.includes('1') || duration.includes('half') || 
                                       duration.includes('3 hours') || duration.includes('4 hours') ||
                                       duration.includes('5 hours') || duration.includes('6 hours')));
                } else if (currentDuration === '2') {
                    matchesDuration = duration.includes('2 day') || duration.includes('2-day');
                }

                if (matchesSearch && matchesCategory && matchesDuration) {
                    card.classList.remove('hidden');
                    card.style.animation = 'fadeIn 0.4s ease';
                    visibleCount++;
                } else {
                    card.classList.add('hidden');
                }
            });

            document.getElementById('resultsCount').textContent = visibleCount;
            updateNoResults(visibleCount);
        }

        function updateNoResults(count) {
            const grid = document.getElementById('packagesGrid');
            const existingNoResults = grid.querySelector('.no-results');
            if (existingNoResults) existingNoResults.remove();

            if (count === 0) {
                grid.innerHTML += `
                    <div class="no-results">
                        <i class="fas fa-search"></i>
                        <h3>No packages found</h3>
                        <p>Try adjusting your search or filters</p>
                        <button class="btn-reset" onclick="resetAllFilters()">
                            <i class="fas fa-undo"></i> Reset Filters
                        </button>
                    </div>
                `;
            }
        }

        function clearSearch() {
            document.getElementById('searchInput').value = '';
            document.getElementById('searchClear').classList.remove('visible');
            filterPackages();
            showToast('Search cleared', 'info');
        }

        function resetAllFilters() {
            document.getElementById('searchInput').value = '';
            document.getElementById('searchClear').classList.remove('visible');
            document.querySelectorAll('.category-pills .pill[data-category]').forEach(p => p.classList.remove('active'));
            document.querySelectorAll('.category-pills .pill[data-duration]').forEach(p => p.classList.remove('active'));
            document.querySelector('.category-pills .pill[data-category="all"]').classList.add('active');
            currentCategory = 'all';
            currentDuration = 'all';
            sortPackages('popular');
            filterPackages();
            showToast('All filters reset', 'info');
        }

        // Sort packages
        function sortPackages(sortType) {
            currentSort = sortType;
            const grid = document.getElementById('packagesGrid');
            const cards = Array.from(grid.querySelectorAll('.package-card'));
            
            const sortLabels = {
                'popular': 'Most Popular',
                'price-low': 'Price: Low to High',
                'price-high': 'Price: High to Low',
                'rating': 'Highest Rated',
                'duration': 'Duration'
            };
            document.getElementById('sortLabel').textContent = 'Sort by: ' + sortLabels[sortType];

            // Update active state in dropdown
            document.querySelectorAll('#sortMenu .filter-option').forEach(opt => {
                opt.classList.toggle('active', opt.dataset.sort === sortType);
            });

            cards.sort((a, b) => {
                switch(sortType) {
                    case 'price-low':
                        return parseFloat(a.dataset.price) - parseFloat(b.dataset.price);
                    case 'price-high':
                        return parseFloat(b.dataset.price) - parseFloat(a.dataset.price);
                    case 'rating':
                        return parseFloat(b.dataset.rating) - parseFloat(a.dataset.rating);
                    case 'duration':
                        return parseInt(a.dataset.durationDays) - parseInt(b.dataset.durationDays);
                    default:
                        return (b.dataset.featured === 'true' ? 1 : 0) - (a.dataset.featured === 'true' ? 1 : 0);
                }
            });

            cards.forEach(card => grid.appendChild(card));
            
            // Close sort menu
            document.getElementById('sortMenu').classList.remove('active');
        }

        function toggleFilterMenu(menuId) {
            const menu = document.getElementById(menuId);
            const isActive = menu.classList.contains('active');
            document.querySelectorAll('.filter-menu').forEach(m => m.classList.remove('active'));
            if (!isActive) menu.classList.add('active');
        }

        // Quick View Modal
        function openQuickView(card) {
            const modal = document.getElementById('quickViewModal');
            
            document.getElementById('modalImage').src = card.querySelector('.package-image img').src;
            document.getElementById('modalCategory').textContent = card.querySelector('.package-category').textContent;
            document.getElementById('modalTitle').textContent = card.querySelector('.package-title').textContent;
            document.getElementById('modalDescription').textContent = card.querySelector('.package-desc').textContent;
            
            const rating = card.querySelector('.package-rating span').textContent;
            document.getElementById('modalRating').textContent = rating;
            
            const duration = card.querySelector('.feature i.fa-clock').parentElement.textContent.trim();
            document.getElementById('modalDuration').textContent = duration;
            
            const guests = card.querySelector('.feature i.fa-users').parentElement.textContent.trim();
            document.getElementById('modalGuests').textContent = guests;
            
            const price = card.querySelector('.price-current').textContent;
            document.getElementById('modalPrice').textContent = price.split(' ')[0];
            
            const bookBtn = document.getElementById('modalBookBtn');
            const packageId = card.dataset.id;
            const packageName = card.querySelector('.package-title').textContent;
            bookBtn.onclick = () => bookPackage(packageId, packageName);
            
            modal.classList.add('active');
            document.body.style.overflow = 'hidden';
        }

        function closeModal(e) {
            if (e && e.target !== e.currentTarget) return;
            document.getElementById('quickViewModal').classList.remove('active');
            document.body.style.overflow = '';
        }

        // Wishlist functionality - Save to database
        function toggleWishlist(btn, packageId, packageName) {
            btn.classList.toggle('active');
            const isActive = btn.classList.contains('active');
            
            // Update local wishlist array for UI
            if (isActive) {
                if (!wishlist.includes(packageId)) wishlist.push(packageId);
            } else {
                wishlist = wishlist.filter(id => id !== packageId);
            }
            localStorage.setItem('wishlist', JSON.stringify(wishlist));
            
            // Save to database via AJAX
            fetch('../process/toggle_favorite.jsp?package_id=' + packageId + '&action=toggle')
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        if (data.favorited) {
                            showToast('"' + packageName + '" added to favorites', 'success');
                        } else {
                            showToast('"' + packageName + '" removed from favorites', 'info');
                        }
                    } else {
                        // Revert UI if failed
                        btn.classList.toggle('active');
                        if (isActive) {
                            wishlist = wishlist.filter(id => id !== packageId);
                        } else {
                            wishlist.push(packageId);
                        }
                        localStorage.setItem('wishlist', JSON.stringify(wishlist));
                        showToast(data.message || 'Failed to update favorites', 'error');
                    }
                })
                .catch(error => {
                    // Revert UI if network error
                    btn.classList.toggle('active');
                    if (isActive) {
                        wishlist = wishlist.filter(id => id !== packageId);
                    } else {
                        wishlist.push(packageId);
                    }
                    localStorage.setItem('wishlist', JSON.stringify(wishlist));
                    showToast('Network error. Please try again.', 'error');
                });
        }

        // Book package - Redirect to booking page
        function bookPackage(packageId, packageName) {
            window.location.href = 'booking.jsp?package_id=' + packageId;
        }

        // Toast notifications
        function showToast(message, type = 'info') {
            const container = document.getElementById('toastContainer');
            const toast = document.createElement('div');
            toast.className = `toast ${type}`;
            
            const icons = {
                success: 'fa-check-circle',
                error: 'fa-exclamation-circle',
                info: 'fa-info-circle'
            };
            
            toast.innerHTML = `
                <i class="fas ${icons[type]}"></i>
                <span>${message}</span>
            `;
            
            container.appendChild(toast);
            
            // Trigger animation
            setTimeout(() => toast.classList.add('show'), 10);
            
            // Remove after delay
            setTimeout(() => {
                toast.classList.remove('show');
                setTimeout(() => toast.remove(), 400);
            }, 3000);
        }

        // Mobile menu
        function toggleMenu() {
            const mobileMenu = document.getElementById('mobileMenu');
            const menuOverlay = document.getElementById('menuOverlay');
            
            mobileMenu.classList.toggle('active');
            menuOverlay.classList.toggle('active');
            document.body.style.overflow = mobileMenu.classList.contains('active') ? 'hidden' : '';
        }

        // User dropdown
        function toggleDropdown(dropdownId) {
            const dropdown = document.getElementById(dropdownId);
            dropdown.classList.toggle('active');
        }

        // Mobile filters
        function openMobileFilters() {
            document.getElementById('sheetOverlay').classList.add('active');
            document.getElementById('mobileFilterSheet').classList.add('active');
        }

        function closeMobileFilters() {
            document.getElementById('sheetOverlay').classList.remove('active');
            document.getElementById('mobileFilterSheet').classList.remove('active');
        }

        function selectMobileCategory(category) {
            currentCategory = category;
            document.querySelectorAll('#mobileFilterSheet .pill[data-category]').forEach(p => p.classList.remove('active'));
            document.querySelector(`#mobileFilterSheet .pill[data-category="${category}"]`).classList.add('active');
        }

        function selectMobileDuration(duration) {
            currentDuration = duration;
            document.querySelectorAll('#mobileFilterSheet .pill[data-duration]').forEach(p => p.classList.remove('active'));
            document.querySelector(`#mobileFilterSheet .pill[data-duration="${duration}"]`).classList.add('active');
        }

        function selectMobileSort(sort) {
            currentSort = sort;
            document.querySelectorAll('#mobileFilterSheet .filter-option').forEach(f => f.classList.remove('active'));
            event.target.closest('.filter-option').classList.add('active');
        }

        function applyMobileFilters() {
            document.querySelectorAll('.category-pills .pill[data-category]').forEach(p => {
                p.classList.toggle('active', p.dataset.category === currentCategory);
            });
            document.querySelectorAll('.category-pills .pill[data-duration]').forEach(p => {
                p.classList.toggle('active', p.dataset.duration === currentDuration);
            });
            sortPackages(currentSort);
            filterPackages();
            closeMobileFilters();
            showToast('Filters applied', 'success');
        }

        // Update results count
        function updateResultsCount() {
            const visible = document.querySelectorAll('.package-card:not(.hidden)').length;
            document.getElementById('resultsCount').textContent = visible;
        }

        // Add fade animation
        const style = document.createElement('style');
        style.textContent = `
            @keyframes fadeIn {
                from { opacity: 0; transform: translateY(20px); }
                to { opacity: 1; transform: translateY(0); }
            }
        `;
        document.head.appendChild(style);
    </script>

    <% 
        // Database query and rendering
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = getConnection();
            String sql = "SELECT * FROM packages WHERE is_active = TRUE ORDER BY is_featured DESC, rating DESC";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            // Build JSON data array instead of HTML strings
            StringBuilder jsonData = new StringBuilder("[");
            int packageCount = 0;
            
            while (rs.next()) {
                packageCount++;
                int id = rs.getInt("id");
                String name = rs.getString("name");
                String description = rs.getString("description");
                String duration = rs.getString("duration");
                double price = rs.getDouble("price");
                double originalPrice = rs.getDouble("original_price");
                int discount = rs.getInt("discount_percent");
                String imageUrl = rs.getString("image_url");
                double rating = rs.getDouble("rating");
                int reviewCount = rs.getInt("review_count");
                int maxGuests = rs.getInt("max_guests");
                String category = rs.getString("category");
                String includes = rs.getString("includes");
                boolean isFeatured = rs.getBoolean("is_featured");
                
                // Calculate duration days from duration string
                int durationDays = 1;
                try {
                    String durationNum = duration.replaceAll("[^0-9]", "");
                    if (!durationNum.isEmpty()) {
                        durationDays = Integer.parseInt(durationNum);
                    }
                } catch (Exception ex) {
                    durationDays = 1;
                }
                
                // Check if package is new (created within last 30 days)
                boolean isNew = false;
                try {
                    java.sql.Timestamp createdAt = rs.getTimestamp("created_at");
                    if (createdAt != null) {
                        long diffInMillis = System.currentTimeMillis() - createdAt.getTime();
                        long diffInDays = diffInMillis / (24 * 60 * 60 * 1000);
                        isNew = diffInDays <= 30;
                    }
                } catch (Exception ex) {
                    isNew = false;
                }
                
                // Escape JSON values
                String safeName = name.replace("\\", "\\\\").replace("\"", "\\\"").replace("'", "\\'");
                String safeDesc = description.replace("\\", "\\\\").replace("\"", "\\\"").replace("'", "\\'");
                String safeCat = category.replace("\\", "\\\\").replace("\"", "\\\"");
                String safeIncludes = (includes != null ? includes : "").replace("\\", "\\\\").replace("\"", "\\\"").replace("'", "\\'");
                String safeImage = (imageUrl != null ? imageUrl : "images/package-default.jpg").replace("\\", "\\\\").replace("\"", "\\\"");
                
                if (packageCount > 1) jsonData.append(",");
                jsonData.append("{");
                jsonData.append("\"id\":" + id + ",");
                jsonData.append("\"name\":\"" + safeName + "\",");
                jsonData.append("\"description\":\"" + safeDesc + "\",");
                jsonData.append("\"duration\":\"" + duration + "\",");
                jsonData.append("\"durationDays\":" + durationDays + ",");
                jsonData.append("\"price\":" + price + ",");
                jsonData.append("\"originalPrice\":" + originalPrice + ",");
                jsonData.append("\"discount\":" + discount + ",");
                jsonData.append("\"imageUrl\":\"" + safeImage + "\",");
                jsonData.append("\"rating\":" + rating + ",");
                jsonData.append("\"reviewCount\":" + reviewCount + ",");
                jsonData.append("\"maxGuests\":" + maxGuests + ",");
                jsonData.append("\"category\":\"" + safeCat + "\",");
                jsonData.append("\"includes\":\"" + safeIncludes + "\",");
                jsonData.append("\"isFeatured\":" + isFeatured + ",");
                jsonData.append("\"isNew\":" + isNew);
                jsonData.append("}");
            }
            jsonData.append("]");
            
            if (packageCount > 0) {
    %>
    <div id="serverData" data-packages="<% out.print(jsonData.toString().replace("\"", "&quot;")); %>" data-count="<% out.print(packageCount); %>" style="display:none;"></div>
    <script>
        const serverData = document.getElementById('serverData');
        window.packagesData = JSON.parse(serverData.dataset.packages.replace(/&quot;/g, '"'));
        document.getElementById('resultsCount').textContent = serverData.dataset.count;
        renderPackages(window.packagesData);
        loadPackages();
    </script>
    <%
            } else {
    %>
                <div class="no-results">
                    <i class="fas fa-box-open"></i>
                    <h3>No Packages Available</h3>
                    <p>Please check back later for exciting new packages!</p>
                </div>
    <%
            }
        } catch (Exception e) {
            out.println("<script>showToast('Error loading packages: " + e.getMessage().replace("'", "\\'") + "', 'error');</script>");
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
            closeConnection(conn);
        }
    %>
</body>
</html>
