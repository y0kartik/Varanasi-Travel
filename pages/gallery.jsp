<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%
    // Check if user is logged in
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    boolean isLoggedIn = (userId != null);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gallery - Varanasi Travel</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&family=Montserrat:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        /* ========================================
           CSS Variables
           ======================================== */
        :root {
            --primary: #ff6b35;
            --primary-dark: #e55a2b;
            --secondary: #0f172a;
            --accent: #1e293b;
            --dark: #020617;
            --navy: #1e3a5f;
            --navy-dark: #0f1f33;
            --navy-light: #2d4a6f;
            --light: #ffffff;
            --gray: #94a3b8;
            --gray-light: #cbd5e1;
            --gray-dark: #64748b;
            --gradient: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            --shadow-sm: 0 1px 2px rgba(0,0,0,0.05);
            --shadow: 0 4px 6px -1px rgba(0,0,0,0.1);
            --shadow-lg: 0 10px 15px -3px rgba(0,0,0,0.1);
            --shadow-xl: 0 20px 25px -5px rgba(0,0,0,0.1);
            --radius: 8px;
            --radius-lg: 16px;
            --transition: all 0.3s ease;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        html {
            scroll-behavior: smooth;
        }

        body {
            font-family: 'Montserrat', sans-serif;
            line-height: 1.6;
            color: var(--dark);
            background: var(--light);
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
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
            transition: all 0.3s ease;
        }

        .navbar.scrolled {
            padding: 12px 50px;
            background: rgba(15, 23, 42, 0.95);
        }

        .nav-logo {
            font-family: 'Poppins', sans-serif;
            font-size: 1.6rem;
            font-weight: 700;
            color: var(--light);
            text-decoration: none;
            letter-spacing: 2px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .nav-logo i {
            color: var(--primary);
            font-size: 1.4rem;
        }

        .nav-links {
            display: flex;
            gap: 35px;
            align-items: center;
        }

        .nav-link {
            font-family: 'Poppins', sans-serif;
            font-size: 0.9rem;
            font-weight: 500;
            color: rgba(255,255,255,0.9);
            text-decoration: none;
            letter-spacing: 1px;
            text-transform: uppercase;
            transition: all 0.3s ease;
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
            border: 1px solid rgba(255, 255, 255, 0.2);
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
            border: 1px solid rgba(255, 255, 255, 0.2);
            border-radius: 30px;
            color: var(--light);
            font-family: 'Poppins', sans-serif;
            font-size: 0.9rem;
            font-weight: 500;
            cursor: pointer;
            transition: var(--transition);
        }

        .user-btn:hover {
            background: rgba(255, 255, 255, 0.15);
            border-color: var(--primary);
        }

        .user-dropdown {
            position: absolute;
            top: calc(100% + 10px);
            right: 0;
            background: rgba(30, 41, 59, 0.95);
            backdrop-filter: blur(20px);
            border: 1px solid rgba(255, 255, 255, 0.1);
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
            color: rgba(255,255,255,0.9);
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
            background: rgba(255, 255, 255, 0.1);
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
            border: 1px solid rgba(255, 255, 255, 0.2);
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
            margin-bottom: 5px;
        }

        .menu-links a {
            font-family: 'Poppins', sans-serif;
            font-size: 1.1rem;
            font-weight: 500;
            color: rgba(255,255,255,0.9);
            text-decoration: none;
            display: flex;
            align-items: center;
            gap: 15px;
            padding: 15px 0;
            border-bottom: 1px solid rgba(255,255,255,0.1);
            transition: var(--transition);
        }

        .menu-links a:hover,
        .menu-links a.active {
            color: var(--primary);
            padding-left: 10px;
        }

        .menu-links a i {
            font-size: 1.2rem;
            width: 25px;
            text-align: center;
        }

        /* ========================================
           PAGE HEADER
           ======================================== */
        .page-header {
            position: relative;
            height: 50vh;
            min-height: 350px;
            background: linear-gradient(135deg, var(--secondary) 0%, var(--accent) 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            text-align: center;
            padding-top: 80px;
            overflow: hidden;
        }

        .page-header::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: url('../images/img/Ganga Aarti.jpg') center/cover;
            opacity: 0.3;
        }

        .page-header-content {
            position: relative;
            z-index: 2;
        }

        .page-tag {
            font-family: 'Poppins', sans-serif;
            font-size: 0.85rem;
            font-weight: 600;
            letter-spacing: 4px;
            color: var(--primary);
            text-transform: uppercase;
            margin-bottom: 15px;
            display: block;
        }

        .page-title {
            font-family: 'Poppins', sans-serif;
            font-size: clamp(2.5rem, 5vw, 4rem);
            font-weight: 800;
            color: var(--light);
            letter-spacing: -1px;
            margin-bottom: 15px;
        }

        .page-desc {
            color: rgba(255,255,255,0.8);
            font-size: 1.1rem;
            max-width: 600px;
            margin: 0 auto;
        }

        /* ========================================
           HERO CAROUSEL - Center Focus + Detail Sync
           ======================================== */
        .hero-carousel-section {
            padding: 80px 0 60px;
            background: linear-gradient(180deg, #f8fafc 0%, #f1f5f9 50%, #e2e8f0 100%);
            overflow: hidden;
        }

        .carousel-container {
            max-width: 1600px;
            margin: 0 auto;
            padding: 0 20px;
        }

        .carousel-wrapper {
            position: relative;
            height: 500px;
            perspective: 1200px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .carousel-track {
            position: relative;
            width: 100%;
            height: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .carousel-card {
            position: absolute;
            width: 160px;
            height: 240px;
            border-radius: var(--radius-lg);
            overflow: hidden;
            cursor: pointer;
            transition: all 0.6s cubic-bezier(0.4, 0, 0.2, 1);
            box-shadow: 0 10px 40px rgba(15, 23, 42, 0.2);
            border: 2px solid transparent;
            background: linear-gradient(135deg, #e2e8f0 0%, #cbd5e1 100%);
            will-change: transform, opacity;
        }

        .carousel-card img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.6s ease;
            display: block;
        }

        /* Active Card - Center */
        .carousel-card.active {
            width: 280px;
            height: 380px;
            z-index: 100 !important;
            transform: translateX(0) scale(1) !important;
            box-shadow: 
                0 30px 80px rgba(255, 107, 53, 0.3),
                0 0 0 4px rgba(255, 107, 53, 0.2);
            border-color: var(--primary);
            opacity: 1 !important;
            filter: none !important;
        }

        .carousel-card.active img {
            transform: scale(1.05);
        }

        /* Side Cards - Near Center */
        .carousel-card.side-1 {
            width: 180px;
            height: 270px;
            z-index: 8;
            transform: scale(0.9);
            filter: brightness(0.7) blur(1px);
            opacity: 0.9;
        }

        .carousel-card.side-2 {
            width: 140px;
            height: 200px;
            z-index: 6;
            transform: scale(0.85);
            filter: brightness(0.5) blur(2px);
            opacity: 0.7;
        }

        .carousel-card.side-3 {
            width: 110px;
            height: 160px;
            z-index: 4;
            transform: scale(0.8);
            filter: brightness(0.3) blur(3px);
            opacity: 0.5;
        }

        /* Position Classes */
        .carousel-card.pos-0 { transform: translateX(-450px) scale(0.8); }
        .carousel-card.pos-1 { transform: translateX(-320px) scale(0.85); }
        .carousel-card.pos-2 { transform: translateX(-200px) scale(0.9); }
        .carousel-card.pos-3 { transform: translateX(0) scale(1); } /* Center - Active */
        .carousel-card.pos-4 { transform: translateX(200px) scale(0.9); }
        .carousel-card.pos-5 { transform: translateX(320px) scale(0.85); }
        .carousel-card.pos-6 { transform: translateX(450px) scale(0.8); }

        /* Dynamic Content Section */
        .carousel-content {
            text-align: center;
            margin-top: 40px;
            max-width: 600px;
            margin-left: auto;
            margin-right: auto;
        }

        .carousel-title {
            font-family: 'Poppins', sans-serif;
            font-size: 2.2rem;
            font-weight: 700;
            color: var(--secondary);
            margin-bottom: 15px;
            opacity: 0;
            transform: translateY(20px);
            transition: all 0.5s cubic-bezier(0.4, 0, 0.2, 1);
        }

        .carousel-title.show {
            opacity: 1;
            transform: translateY(0);
        }

        .carousel-description {
            font-size: 1.1rem;
            color: var(--gray-dark);
            line-height: 1.7;
            margin-bottom: 30px;
            opacity: 0;
            transform: translateY(20px);
            transition: all 0.5s cubic-bezier(0.4, 0, 0.2, 1) 0.1s;
            min-height: 60px;
        }

        .carousel-description.show {
            opacity: 1;
            transform: translateY(0);
        }

        /* Carousel Controls */
        .carousel-controls {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 30px;
        }

        .carousel-nav-btn {
            width: 50px;
            height: 50px;
            background: var(--light);
            border: 2px solid var(--secondary);
            border-radius: 50%;
            color: var(--secondary);
            font-size: 1.2rem;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .carousel-nav-btn:hover {
            background: var(--gradient);
            border-color: var(--primary);
            color: var(--light);
            transform: scale(1.1);
        }

        .carousel-dots {
            display: flex;
            gap: 12px;
        }

        .carousel-dot {
            width: 12px;
            height: 12px;
            border-radius: 50%;
            background: var(--gray-light);
            cursor: pointer;
            transition: var(--transition);
            border: 2px solid transparent;
        }

        .carousel-dot:hover {
            background: var(--primary);
            transform: scale(1.2);
        }

        .carousel-dot.active {
            background: var(--primary);
            border-color: var(--secondary);
            transform: scale(1.3);
        }

        /* Responsive Carousel */
        @media (max-width: 1200px) {
            .carousel-card.active {
                width: 240px;
                height: 340px;
            }
            .carousel-card.side-1 {
                width: 160px;
                height: 240px;
            }
            .carousel-card.side-2 {
                width: 120px;
                height: 170px;
            }
            .carousel-card.side-3 {
                opacity: 0;
                pointer-events: none;
            }
            .carousel-card.pos-0, .carousel-card.pos-6 { opacity: 0; pointer-events: none; }
            .carousel-card.pos-1 { transform: translateX(-220px) scale(0.85); }
            .carousel-card.pos-2 { transform: translateX(-140px) scale(0.9); }
            .carousel-card.pos-3 { transform: translateX(0) scale(1); }
            .carousel-card.pos-4 { transform: translateX(140px) scale(0.9); }
            .carousel-card.pos-5 { transform: translateX(220px) scale(0.85); }
        }

        @media (max-width: 768px) {
            .hero-carousel-section {
                padding: 60px 0 40px;
            }
            .carousel-wrapper {
                height: 350px;
            }
            .carousel-card.active {
                width: 200px;
                height: 280px;
            }
            .carousel-card.side-1 {
                width: 130px;
                height: 190px;
            }
            .carousel-card.side-2, .carousel-card.side-3 {
                opacity: 0;
                pointer-events: none;
            }
            .carousel-card.pos-0, .carousel-card.pos-1, .carousel-card.pos-5, .carousel-card.pos-6 { opacity: 0; pointer-events: none; }
            .carousel-card.pos-2 { transform: translateX(-120px) scale(0.9); }
            .carousel-card.pos-3 { transform: translateX(0) scale(1); }
            .carousel-card.pos-4 { transform: translateX(120px) scale(0.9); }
            .carousel-title {
                font-size: 1.4rem;
            }
            .carousel-description {
                font-size: 0.9rem;
            }
        }

        @media (max-width: 480px) {
            .carousel-card.active {
                width: 170px;
                height: 240px;
            }
            .carousel-card.side-1 {
                width: 110px;
                height: 160px;
            }
            .carousel-card.pos-2 { transform: translateX(-100px) scale(0.9); }
            .carousel-card.pos-4 { transform: translateX(100px) scale(0.9); }
        }

        /* ========================================
           GALLERY SECTION
           ======================================== */
        .gallery-section {
            padding: 80px 0;
            background: linear-gradient(180deg, #f8fafc 0%, #f1f5f9 100%);
        }

        .container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 0 30px;
        }

        /* Filter Buttons */
        .gallery-filters {
            display: flex;
            justify-content: center;
            gap: 15px;
            margin-bottom: 50px;
            flex-wrap: wrap;
        }

        .filter-btn {
            font-family: 'Poppins', sans-serif;
            font-size: 0.85rem;
            font-weight: 500;
            padding: 12px 28px;
            background: transparent;
            border: 2px solid var(--secondary);
            color: var(--secondary);
            border-radius: 50px;
            cursor: pointer;
            transition: var(--transition);
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        .filter-btn:hover,
        .filter-btn.active {
            background: var(--gradient);
            border-color: var(--primary);
            color: var(--light);
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(255, 107, 53, 0.3);
        }

        /* Gallery Grid */
        .gallery-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
        }

        .gallery-item {
            position: relative;
            border-radius: var(--radius-lg);
            overflow: hidden;
            cursor: pointer;
            box-shadow: var(--shadow);
            transition: var(--transition);
            aspect-ratio: 4/3;
        }

        .gallery-item:hover {
            transform: translateY(-8px);
            box-shadow: 0 20px 40px rgba(15, 23, 42, 0.2);
        }

        .gallery-item.tall {
            grid-row: span 2;
            aspect-ratio: auto;
        }

        .gallery-item.wide {
            grid-column: span 2;
            aspect-ratio: 16/9;
        }

        .gallery-item img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.5s ease;
        }

        .gallery-item:hover img {
            transform: scale(1.1);
        }

        .gallery-overlay {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: linear-gradient(to top, rgba(15, 23, 42, 0.9) 0%, transparent 60%);
            opacity: 0;
            transition: var(--transition);
            display: flex;
            flex-direction: column;
            justify-content: flex-end;
            padding: 25px;
        }

        .gallery-item:hover .gallery-overlay {
            opacity: 1;
        }

        .gallery-icon {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%) scale(0);
            width: 60px;
            height: 60px;
            background: var(--gradient);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--light);
            font-size: 1.5rem;
            transition: transform 0.3s ease 0.1s;
            box-shadow: 0 10px 30px rgba(255, 107, 53, 0.4);
        }

        .gallery-item:hover .gallery-icon {
            transform: translate(-50%, -50%) scale(1);
        }

        .gallery-title {
            font-family: 'Poppins', sans-serif;
            font-size: 1.1rem;
            font-weight: 600;
            color: var(--light);
            margin-bottom: 5px;
        }

        .gallery-category {
            font-size: 0.85rem;
            color: var(--primary);
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        /* ========================================
           LIGHTBOX
           ======================================== */
        .lightbox {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(2, 6, 23, 0.98);
            z-index: 3000;
            display: none;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transition: opacity 0.3s ease;
        }

        .lightbox.active {
            display: flex;
            opacity: 1;
        }

        .lightbox-content {
            position: relative;
            max-width: 90vw;
            max-height: 90vh;
        }

        .lightbox-img {
            max-width: 100%;
            max-height: 85vh;
            border-radius: var(--radius);
            box-shadow: 0 20px 60px rgba(0,0,0,0.5);
        }

        .lightbox-caption {
            position: absolute;
            bottom: -60px;
            left: 0;
            right: 0;
            text-align: center;
            color: var(--light);
            font-family: 'Poppins', sans-serif;
        }

        .lightbox-caption h3 {
            font-size: 1.5rem;
            font-weight: 600;
            margin-bottom: 5px;
        }

        .lightbox-caption p {
            color: var(--gray);
            font-size: 0.95rem;
        }

        .lightbox-close {
            position: absolute;
            top: 30px;
            right: 30px;
            width: 50px;
            height: 50px;
            background: rgba(255,255,255,0.1);
            border: 1px solid rgba(255,255,255,0.2);
            border-radius: 50%;
            color: var(--light);
            font-size: 1.5rem;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .lightbox-close:hover {
            background: var(--primary);
            border-color: var(--primary);
            transform: rotate(90deg);
        }

        .lightbox-nav {
            position: absolute;
            top: 50%;
            transform: translateY(-50%);
            width: 60px;
            height: 60px;
            background: rgba(255,255,255,0.1);
            border: 1px solid rgba(255,255,255,0.2);
            border-radius: 50%;
            color: var(--light);
            font-size: 1.3rem;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .lightbox-nav:hover {
            background: var(--gradient);
            border-color: var(--primary);
        }

        .lightbox-prev {
            left: 30px;
        }

        .lightbox-next {
            right: 30px;
        }

        .lightbox-counter {
            position: absolute;
            top: 30px;
            left: 50%;
            transform: translateX(-50%);
            color: var(--gray);
            font-family: 'Poppins', sans-serif;
            font-size: 0.9rem;
            letter-spacing: 2px;
        }

        .lightbox-counter span {
            color: var(--light);
            font-weight: 600;
        }

        /* ========================================
           FOOTER
           ======================================== */
        .footer {
            background: var(--secondary);
            padding: 60px 0 30px;
        }

        .footer-content {
            max-width: 1400px;
            margin: 0 auto;
            padding: 0 30px;
            text-align: center;
        }

        .footer-logo {
            font-family: 'Poppins', sans-serif;
            font-size: 1.8rem;
            font-weight: 800;
            color: var(--light);
            margin-bottom: 20px;
        }

        .footer-logo span {
            color: var(--primary);
        }

        .footer-links {
            display: flex;
            justify-content: center;
            gap: 30px;
            margin-bottom: 30px;
        }

        .footer-links a {
            color: var(--gray);
            text-decoration: none;
            font-size: 0.9rem;
            transition: var(--transition);
        }

        .footer-links a:hover {
            color: var(--primary);
        }

        .footer-social {
            display: flex;
            justify-content: center;
            gap: 20px;
            margin-bottom: 30px;
        }

        .footer-social a {
            width: 45px;
            height: 45px;
            background: rgba(255,255,255,0.1);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--light);
            font-size: 1.1rem;
            transition: var(--transition);
        }

        .footer-social a:hover {
            background: var(--gradient);
            transform: translateY(-3px);
        }

        .footer-copy {
            color: var(--gray-dark);
            font-size: 0.9rem;
            padding-top: 30px;
            border-top: 1px solid rgba(255,255,255,0.1);
        }

        /* ========================================
           RESPONSIVE
           ======================================== */
        @media (max-width: 1200px) {
            .gallery-grid {
                grid-template-columns: repeat(3, 1fr);
            }
        }

        @media (max-width: 1024px) {
            .navbar {
                padding: 20px 30px;
            }
            
            .nav-links {
                display: none;
            }
            
            .mobile-toggle {
                display: flex;
            }
        }

        @media (max-width: 768px) {
            .navbar {
                padding: 15px 20px;
            }
            
            .nav-logo {
                font-size: 1.3rem;
            }

            .nav-container {
                padding: 0 20px;
            }

            .gallery-filters {
                gap: 10px;
            }

            .filter-btn {
                padding: 10px 20px;
                font-size: 0.8rem;
            }

            .gallery-grid {
                gap: 15px;
            }

            .lightbox-nav {
                width: 45px;
                height: 45px;
                font-size: 1rem;
            }

            .lightbox-prev {
                left: 15px;
            }

            .lightbox-next {
                right: 15px;
            }

            .footer-links {
                flex-wrap: wrap;
                gap: 20px;
            }
        }

        @media (max-width: 480px) {
            .page-title {
                font-size: 2rem;
            }

            .gallery-grid {
                grid-template-columns: 1fr;
            }

            .gallery-item.wide,
            .gallery-item.tall {
                grid-column: span 1;
                grid-row: span 1;
                aspect-ratio: 4/3;
            }

            .gallery-title {
                font-size: 1rem;
            }
        }
    </style>
</head>
<body>

    <!-- Navigation -->
    <nav class="navbar" id="navbar">
        <a href="../index.jsp" class="nav-logo">
            <i class="fas fa-om"></i>
            VARANASI.
        </a>
        <div class="nav-links">
            <a href="../home.jsp" class="nav-link">Home</a>
            <a href="packages.jsp" class="nav-link">Packages</a>
            <a href="gallery.jsp" class="nav-link active">Gallery</a>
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
            Login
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
            <li><a href="gallery.jsp" onclick="toggleMenu()" class="active"><i class="fas fa-images"></i> Gallery</a></li>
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
    <header class="page-header">
        <div class="page-header-content">
            <span class="page-tag">Visual Journey</span>
            <h1 class="page-title">Photo Gallery</h1>
            <p class="page-desc">Discover the spiritual essence and architectural beauty of Varanasi through our curated collection</p>
        </div>
    </header>

    <!-- Hero Carousel Section -->
    <section class="hero-carousel-section">
        <div class="carousel-container">
            <div class="carousel-wrapper">
                <div class="carousel-track" id="carouselTrack">
                    <div class="carousel-card pos-0 side-3" data-index="0">
                        <img src="../images/img/Kashi%20Vishwanath%20Temple.jpg" alt="Kashi Vishwanath Temple">
                    </div>
                    <div class="carousel-card pos-1 side-2" data-index="1">
                        <img src="../images/img/Ganga%20Aarti.jpg" alt="Ganga Aarti">
                    </div>
                    <div class="carousel-card pos-2 side-1" data-index="2">
                        <img src="../images/img/assi%20ghat.jpg" alt="Assi Ghat">
                    </div>
                    <div class="carousel-card pos-3 active" data-index="3">
                        <img src="../images/img/Namo%20Ghat.jpg" alt="Namo Ghat">
                    </div>
                    <div class="carousel-card pos-4 side-1" data-index="4">
                        <img src="../images/img/Sankat%20Mochan%20Temple.jpg" alt="Sankat Mochan Temple">
                    </div>
                    <div class="carousel-card pos-5 side-2" data-index="5">
                        <img src="../images/img/Sarnath.jpg" alt="Sarnath">
                    </div>
                    <div class="carousel-card pos-6 side-3" data-index="6">
                        <img src="../images/img/Tulsi%20Manas%20Temple.jpg" alt="Tulsi Manas Temple">
                    </div>
                    <div class="carousel-card side-3" data-index="7">
                        <img src="../images/img/Nepali%20Temple.jpg" alt="Nepali Temple">
                    </div>
                    <div class="carousel-card side-3" data-index="8">
                        <img src="../images/img/Panchganga%20Ghat.jpg" alt="Panchganga Ghat">
                    </div>
                    <div class="carousel-card side-3" data-index="9">
                        <img src="../images/img/Great%20manikarnika%20ghat.jpg" alt="Manikarnika Ghat">
                    </div>
                    <div class="carousel-card side-3" data-index="10">
                        <img src="../images/img/Ratneshwar%20Mahadev%20Temple.jpg" alt="Ratneshwar Mahadev Temple">
                    </div>
                    <div class="carousel-card side-3" data-index="11">
                        <img src="../images/img/Ramnagar%20Fort.jpg" alt="Ramnagar Fort">
                    </div>
                    <div class="carousel-card side-3" data-index="12">
                        <img src="../images/img/Vishalakshi%20Temple.jpg" alt="Vishalakshi Temple">
                    </div>
                    <div class="carousel-card side-3" data-index="13">
                        <img src="../images/img/New%20Vishwanath%20Temple%20-%20BHU%20Varanasi.jpg" alt="BHU Vishwanath Temple">
                    </div>
                </div>
            </div>
            <div class="carousel-content">
                <h2 class="carousel-title show" id="carouselTitle">Kashi Vishwanath Temple</h2>
                <p class="carousel-description show" id="carouselDescription">The most famous temple in Varanasi, dedicated to Lord Shiva. It stands on the western bank of the holy river Ganga, and is one of the twelve Jyotirlingas.</p>
                <div class="carousel-controls">
                    <button class="carousel-nav-btn" onclick="moveCarousel(-1)">
                        <i class="fas fa-chevron-left"></i>
                    </button>
                    <div class="carousel-dots" id="carouselDots"></div>
                    <button class="carousel-nav-btn" onclick="moveCarousel(1)">
                        <i class="fas fa-chevron-right"></i>
                    </button>
                </div>
            </div>
        </div>
    </section>

    <!-- Gallery Section -->
    <section class="gallery-section">
        <div class="container">
            <!-- Filter Buttons -->
            <div class="gallery-filters">
                <button class="filter-btn active" data-filter="all">All</button>
                <button class="filter-btn" data-filter="temple">Temples</button>
                <button class="filter-btn" data-filter="ghat">Ghats</button>
                <button class="filter-btn" data-filter="heritage">Heritage</button>
            </div>

            <!-- Gallery Grid -->
            <div class="gallery-grid">
                <div class="gallery-item wide" data-category="temple" onclick="openLightbox(0)">
                    <img src="../images/img/Kashi Vishwanath Temple.jpg" alt="Kashi Vishwanath Temple">
                    <div class="gallery-overlay">
                        <div class="gallery-icon"><i class="fas fa-expand"></i></div>
                        <h3 class="gallery-title">Kashi Vishwanath Temple</h3>
                        <span class="gallery-category">Temple</span>
                    </div>
                </div>

                <div class="gallery-item" data-category="ghat" onclick="openLightbox(1)">
                    <img src="../images/img/Ganga Aarti.jpg" alt="Ganga Aarti">
                    <div class="gallery-overlay">
                        <div class="gallery-icon"><i class="fas fa-expand"></i></div>
                        <h3 class="gallery-title">Ganga Aarti</h3>
                        <span class="gallery-category">Ghat</span>
                    </div>
                </div>

                <div class="gallery-item" data-category="ghat" onclick="openLightbox(2)">
                    <img src="../images/img/assi ghat.jpg" alt="Assi Ghat">
                    <div class="gallery-overlay">
                        <div class="gallery-icon"><i class="fas fa-expand"></i></div>
                        <h3 class="gallery-title">Assi Ghat</h3>
                        <span class="gallery-category">Ghat</span>
                    </div>
                </div>

                <div class="gallery-item tall" data-category="ghat" onclick="openLightbox(3)">
                    <img src="../images/img/Namo Ghat.jpg" alt="Namo Ghat">
                    <div class="gallery-overlay">
                        <div class="gallery-icon"><i class="fas fa-expand"></i></div>
                        <h3 class="gallery-title">Namo Ghat</h3>
                        <span class="gallery-category">Ghat</span>
                    </div>
                </div>

                <div class="gallery-item" data-category="temple" onclick="openLightbox(4)">
                    <img src="../images/img/Sankat Mochan Temple.jpg" alt="Sankat Mochan Temple">
                    <div class="gallery-overlay">
                        <div class="gallery-icon"><i class="fas fa-expand"></i></div>
                        <h3 class="gallery-title">Sankat Mochan Temple</h3>
                        <span class="gallery-category">Temple</span>
                    </div>
                </div>

                <div class="gallery-item" data-category="heritage" onclick="openLightbox(5)">
                    <img src="../images/img/Sarnath.jpg" alt="Sarnath">
                    <div class="gallery-overlay">
                        <div class="gallery-icon"><i class="fas fa-expand"></i></div>
                        <h3 class="gallery-title">Sarnath</h3>
                        <span class="gallery-category">Heritage</span>
                    </div>
                </div>

                <div class="gallery-item wide" data-category="temple" onclick="openLightbox(6)">
                    <img src="../images/img/Tulsi Manas Temple.jpg" alt="Tulsi Manas Temple">
                    <div class="gallery-overlay">
                        <div class="gallery-icon"><i class="fas fa-expand"></i></div>
                        <h3 class="gallery-title">Tulsi Manas Temple</h3>
                        <span class="gallery-category">Temple</span>
                    </div>
                </div>

                <div class="gallery-item" data-category="temple" onclick="openLightbox(7)">
                    <img src="../images/img/Nepali Temple.jpg" alt="Nepali Temple">
                    <div class="gallery-overlay">
                        <div class="gallery-icon"><i class="fas fa-expand"></i></div>
                        <h3 class="gallery-title">Nepali Temple</h3>
                        <span class="gallery-category">Temple</span>
                    </div>
                </div>

                <div class="gallery-item" data-category="ghat" onclick="openLightbox(8)">
                    <img src="../images/img/Panchganga Ghat.jpg" alt="Panchganga Ghat">
                    <div class="gallery-overlay">
                        <div class="gallery-icon"><i class="fas fa-expand"></i></div>
                        <h3 class="gallery-title">Panchganga Ghat</h3>
                        <span class="gallery-category">Ghat</span>
                    </div>
                </div>

                <div class="gallery-item" data-category="ghat" onclick="openLightbox(9)">
                    <img src="../images/img/Great manikarnika ghat.jpg" alt="Manikarnika Ghat">
                    <div class="gallery-overlay">
                        <div class="gallery-icon"><i class="fas fa-expand"></i></div>
                        <h3 class="gallery-title">Manikarnika Ghat</h3>
                        <span class="gallery-category">Ghat</span>
                    </div>
                </div>

                <div class="gallery-item" data-category="temple" onclick="openLightbox(10)">
                    <img src="../images/img/Ratneshwar Mahadev Temple.jpg" alt="Ratneshwar Mahadev Temple">
                    <div class="gallery-overlay">
                        <div class="gallery-icon"><i class="fas fa-expand"></i></div>
                        <h3 class="gallery-title">Ratneshwar Mahadev Temple</h3>
                        <span class="gallery-category">Temple</span>
                    </div>
                </div>

                <div class="gallery-item" data-category="heritage" onclick="openLightbox(11)">
                    <img src="../images/img/Ramnagar Fort.jpg" alt="Ramnagar Fort">
                    <div class="gallery-overlay">
                        <div class="gallery-icon"><i class="fas fa-expand"></i></div>
                        <h3 class="gallery-title">Ramnagar Fort</h3>
                        <span class="gallery-category">Heritage</span>
                    </div>
                </div>

                <div class="gallery-item" data-category="temple" onclick="openLightbox(12)">
                    <img src="../images/img/Vishalakshi Temple.jpg" alt="Vishalakshi Temple">
                    <div class="gallery-overlay">
                        <div class="gallery-icon"><i class="fas fa-expand"></i></div>
                        <h3 class="gallery-title">Vishalakshi Temple</h3>
                        <span class="gallery-category">Temple</span>
                    </div>
                </div>

                <div class="gallery-item" data-category="temple" onclick="openLightbox(13)">
                    <img src="../images/img/New Vishwanath Temple - BHU Varanasi.jpg" alt="BHU Vishwanath Temple">
                    <div class="gallery-overlay">
                        <div class="gallery-icon"><i class="fas fa-expand"></i></div>
                        <h3 class="gallery-title">BHU Vishwanath Temple</h3>
                        <span class="gallery-category">Temple</span>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Lightbox -->
    <div class="lightbox" id="lightbox">
        <div class="lightbox-counter">
            <span id="currentIndex">1</span> / <span id="totalCount">14</span>
        </div>
        <button class="lightbox-close" onclick="closeLightbox()">
            <i class="fas fa-times"></i>
        </button>
        <button class="lightbox-nav lightbox-prev" onclick="changeImage(-1)">
            <i class="fas fa-chevron-left"></i>
        </button>
        <div class="lightbox-content">
            <img class="lightbox-img" id="lightboxImg" src="" alt="">
            <div class="lightbox-caption">
                <h3 id="lightboxTitle"></h3>
                <p id="lightboxCategory"></p>
            </div>
        </div>
        <button class="lightbox-nav lightbox-next" onclick="changeImage(1)">
            <i class="fas fa-chevron-right"></i>
        </button>
    </div>

    <!-- Footer -->
    <footer class="footer">
        <div class="footer-content">
            <div class="footer-logo">VARANASI<span>.</span></div>
            <div class="footer-links">
                <a href="../home.jsp">Home</a>
                <a href="packages.jsp">Packages</a>
                <a href="gallery.jsp">Gallery</a>
                <a href="../about.html">About</a>
            </div>
            <div class="footer-social">
                <a href="#"><i class="fab fa-facebook-f"></i></a>
                <a href="#"><i class="fab fa-instagram"></i></a>
                <a href="#"><i class="fab fa-twitter"></i></a>
                <a href="#"><i class="fab fa-youtube"></i></a>
            </div>
            <p class="footer-copy">&copy; 2025 Varanasi Travel. All rights reserved.</p>
        </div>
    </footer>

    <script>
        // Carousel data with descriptions
        const carouselData = [
            { src: '../images/img/Kashi%20Vishwanath%20Temple.jpg', title: 'Kashi Vishwanath Temple', description: 'The most famous temple in Varanasi, dedicated to Lord Shiva. It stands on the western bank of the holy river Ganga, and is one of the twelve Jyotirlingas.' },
            { src: '../images/img/Ganga%20Aarti.jpg', title: 'Ganga Aarti Ceremony', description: 'Experience the magical evening ritual where priests perform synchronized worship with fire, accompanied by chants and the sound of bells along the riverbank.' },
            { src: '../images/img/assi%20ghat.jpg', title: 'Assi Ghat', description: 'A vibrant ghat at the confluence of Ganga and Assi rivers, famous for morning rituals, boat rides, and evening cultural performances.' },
            { src: '../images/img/Namo%20Ghat.jpg', title: 'Namo Ghat', description: 'Named after PM Modi, this modern ghat features stunning architecture and LED-lit ghats, offering a spectacular evening view of the river.' },
            { src: '../images/img/Sankat%20Mochan%20Temple.jpg', title: 'Sankat Mochan Temple', description: 'An ancient temple dedicated to Lord Hanuman, known for its spiritual significance and peaceful atmosphere away from the main ghats.' },
            { src: '../images/img/Sarnath.jpg', title: 'Sarnath', description: 'Where Buddha delivered his first sermon after enlightenment. A UNESCO World Heritage site with ancient stupas and the famous Dhamek Stupa.' },
            { src: '../images/img/Tulsi%20Manas%20Temple.jpg', title: 'Tulsi Manas Temple', description: 'Built where Tulsidas composed the Ramcharitmanas, this marble temple features inscriptions of the epic on its walls.' },
            { src: '../images/img/Nepali%20Temple.jpg', title: 'Nepali Temple', description: 'A beautiful wooden temple built in Nepali architectural style, featuring intricate carvings and pagoda-style roof.' },
            { src: '../images/img/Panchganga%20Ghat.jpg', title: 'Panchganga Ghat', description: 'Where five sacred rivers are believed to meet. Features the Alamgir Mosque and ancient bathing steps used for centuries.' },
            { src: '../images/img/Great%20manikarnika%20ghat.jpg', title: 'Manikarnika Ghat', description: 'The most sacred cremation ghat where Hindus believe liberation from the cycle of rebirth is attained.' },
            { src: '../images/img/Ratneshwar%20Mahadev%20Temple.jpg', title: 'Ratneshwar Temple', description: 'A unique temple with a leaning structure that has partially submerged in the river, creating a mysterious appearance.' },
            { src: '../images/img/Ramnagar%20Fort.jpg', title: 'Ramnagar Fort', description: 'A 17th-century fort and palace on the eastern bank, housing a museum with vintage cars, royal artifacts, and manuscripts.' },
            { src: '../images/img/Vishalakshi%20Temple.jpg', title: 'Vishalakshi Temple', description: 'Dedicated to Goddess Parvati as Vishalakshi, this temple is one of the significant Shakti Peethas in Hindu tradition.' },
            { src: '../images/img/New%20Vishwanath%20Temple%20-%20BHU%20Varanasi.jpg', title: 'BHU Vishwanath Temple', description: 'Located in Banaras Hindu University, this white marble temple is open to all castes and religions, promoting spiritual unity.' }
        ];

        let carouselIndex = 0;
        let autoSlideInterval;
        const AUTO_SLIDE_DELAY = 5000;

        // Initialize carousel
        function initCarousel() {
            const dotsContainer = document.getElementById('carouselDots');

            // Create dots only (cards now exist in HTML)
            carouselData.forEach((item, index) => {
                const dot = document.createElement('div');
                dot.className = 'carousel-dot';
                dot.onclick = () => {
                    carouselIndex = index;
                    updateCarousel();
                    resetAutoSlide();
                };
                dotsContainer.appendChild(dot);
            });

            // Add click handlers to cards
            document.querySelectorAll('.carousel-card').forEach((card, index) => {
                card.onclick = () => {
                    carouselIndex = index;
                    updateCarousel();
                    resetAutoSlide();
                };
            });

            updateCarousel();
            startAutoSlide();
        }

        // Update carousel positions and content
        function updateCarousel() {
            const cards = document.querySelectorAll('.carousel-card');
            const dots = document.querySelectorAll('.carousel-dot');
            const total = carouselData.length;

            cards.forEach((card, index) => {
                // Calculate position relative to current index
                let diff = index - carouselIndex;
                
                // Handle wrap-around
                if (diff > total / 2) diff -= total;
                if (diff < -total / 2) diff += total;

                // Remove all position and state classes
                card.className = 'carousel-card';
                
                // Apply new state based on position
                if (diff === 0) {
                    card.classList.add('active', 'pos-3');
                } else if (Math.abs(diff) === 1) {
                    card.classList.add('side-1', diff < 0 ? 'pos-2' : 'pos-4');
                } else if (Math.abs(diff) === 2) {
                    card.classList.add('side-2', diff < 0 ? 'pos-1' : 'pos-5');
                } else if (Math.abs(diff) === 3) {
                    card.classList.add('side-3', diff < 0 ? 'pos-0' : 'pos-6');
                } else {
                    // Hide cards far from center
                    card.style.opacity = '0';
                    card.style.pointerEvents = 'none';
                }

                // Reset hidden cards when they come back
                if (Math.abs(diff) <= 3) {
                    card.style.opacity = '';
                    card.style.pointerEvents = '';
                }
            });

            // Update dots
            dots.forEach((dot, index) => {
                dot.classList.toggle('active', index === carouselIndex);
            });

            // Update content with animation
            const title = document.getElementById('carouselTitle');
            const description = document.getElementById('carouselDescription');
            
            title.classList.remove('show');
            description.classList.remove('show');

            setTimeout(() => {
                title.textContent = carouselData[carouselIndex].title;
                description.textContent = carouselData[carouselIndex].description;
                title.classList.add('show');
                description.classList.add('show');
            }, 200);
        }

        // Move carousel
        function moveCarousel(direction) {
            carouselIndex += direction;
            if (carouselIndex < 0) carouselIndex = carouselData.length - 1;
            if (carouselIndex >= carouselData.length) carouselIndex = 0;
            updateCarousel();
            resetAutoSlide();
        }

        // Auto-slide functionality
        function startAutoSlide() {
            autoSlideInterval = setInterval(() => {
                carouselIndex++;
                if (carouselIndex >= carouselData.length) carouselIndex = 0;
                updateCarousel();
            }, AUTO_SLIDE_DELAY);
        }

        function resetAutoSlide() {
            clearInterval(autoSlideInterval);
            startAutoSlide();
        }

        // Pause auto-slide on hover
        document.querySelector('.carousel-wrapper').addEventListener('mouseenter', () => {
            clearInterval(autoSlideInterval);
        });

        document.querySelector('.carousel-wrapper').addEventListener('mouseleave', () => {
            startAutoSlide();
        });

        // Navbar scroll hide/show
        let lastScroll = 0;
        const navbar = document.querySelector('.navbar');
        
        window.addEventListener('scroll', () => {
            const currentScroll = window.pageYOffset;
            
            // Add scrolled class for background change
            if (currentScroll > 100) {
                navbar.classList.add('scrolled');
            } else {
                navbar.classList.remove('scrolled');
            }
            
            // Hide on scroll down, show on scroll up
            if (currentScroll > lastScroll && currentScroll > 100) {
                navbar.classList.add('hidden');
            } else {
                navbar.classList.remove('hidden');
            }
            
            lastScroll = currentScroll;
        });

        // Initialize on page load
        initCarousel();

        // Gallery data
        const galleryData = [
            { src: '../images/img/Kashi Vishwanath Temple.jpg', title: 'Kashi Vishwanath Temple', category: 'Temple' },
            { src: '../images/img/Ganga Aarti.jpg', title: 'Ganga Aarti', category: 'Ghat' },
            { src: '../images/img/assi ghat.jpg', title: 'Assi Ghat', category: 'Ghat' },
            { src: '../images/img/Namo Ghat.jpg', title: 'Namo Ghat', category: 'Ghat' },
            { src: '../images/img/Sankat Mochan Temple.jpg', title: 'Sankat Mochan Temple', category: 'Temple' },
            { src: '../images/img/Sarnath.jpg', title: 'Sarnath', category: 'Heritage' },
            { src: '../images/img/Tulsi Manas Temple.jpg', title: 'Tulsi Manas Temple', category: 'Temple' },
            { src: '../images/img/Nepali Temple.jpg', title: 'Nepali Temple', category: 'Temple' },
            { src: '../images/img/Panchganga Ghat.jpg', title: 'Panchganga Ghat', category: 'Ghat' },
            { src: '../images/img/Great manikarnika ghat.jpg', title: 'Manikarnika Ghat', category: 'Ghat' },
            { src: '../images/img/Ratneshwar Mahadev Temple.jpg', title: 'Ratneshwar Mahadev Temple', category: 'Temple' },
            { src: '../images/img/Ramnagar Fort.jpg', title: 'Ramnagar Fort', category: 'Heritage' },
            { src: '../images/img/Vishalakshi Temple.jpg', title: 'Vishalakshi Temple', category: 'Temple' },
            { src: '../images/img/New Vishwanath Temple - BHU Varanasi.jpg', title: 'BHU Vishwanath Temple', category: 'Temple' }
        ];

        let currentIndex = 0;

        // Navbar and Mobile Menu Functions
        function toggleMenu() {
            const mobileMenu = document.getElementById('mobileMenu');
            const menuOverlay = document.getElementById('menuOverlay');
            mobileMenu.classList.toggle('active');
            menuOverlay.classList.toggle('active');
            document.body.style.overflow = mobileMenu.classList.contains('active') ? 'hidden' : '';
        }

        function toggleDropdown(dropdownId) {
            const dropdown = document.getElementById(dropdownId);
            dropdown.classList.toggle('active');
        }

        // Close dropdowns when clicking outside
        document.addEventListener('click', function(e) {
            if (!e.target.closest('.user-menu')) {
                document.querySelectorAll('.user-dropdown').forEach(d => d.classList.remove('active'));
            }
        });

        // Navbar scroll effect
        window.addEventListener('scroll', () => {
            const navbar = document.getElementById('navbar');
            if (window.scrollY > 50) {
                navbar.classList.add('scrolled');
            } else {
                navbar.classList.remove('scrolled');
            }
        });

        // Mobile Navigation Toggle (old function - keeping for compatibility)
        function toggleMobileNav() {
            toggleMenu();
        }

        // Filter functionality
        document.querySelectorAll('.filter-btn').forEach(btn => {
            btn.addEventListener('click', function() {
                // Update active state
                document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
                this.classList.add('active');

                const filter = this.dataset.filter;
                const items = document.querySelectorAll('.gallery-item');

                items.forEach(item => {
                    if (filter === 'all' || item.dataset.category === filter) {
                        item.style.display = 'block';
                        setTimeout(() => {
                            item.style.opacity = '1';
                            item.style.transform = 'scale(1)';
                        }, 10);
                    } else {
                        item.style.opacity = '0';
                        item.style.transform = 'scale(0.8)';
                        setTimeout(() => {
                            item.style.display = 'none';
                        }, 300);
                    }
                });
            });
        });

        // Lightbox functions
        function openLightbox(index) {
            currentIndex = index;
            updateLightbox();
            document.getElementById('lightbox').classList.add('active');
            document.body.style.overflow = 'hidden';
        }

        function closeLightbox() {
            document.getElementById('lightbox').classList.remove('active');
            document.body.style.overflow = '';
        }

        function changeImage(direction) {
            currentIndex += direction;
            if (currentIndex < 0) currentIndex = galleryData.length - 1;
            if (currentIndex >= galleryData.length) currentIndex = 0;
            updateLightbox();
        }

        function updateLightbox() {
            const data = galleryData[currentIndex];
            document.getElementById('lightboxImg').src = data.src;
            document.getElementById('lightboxTitle').textContent = data.title;
            document.getElementById('lightboxCategory').textContent = data.category;
            document.getElementById('currentIndex').textContent = currentIndex + 1;
        }

        // Keyboard navigation
        document.addEventListener('keydown', function(e) {
            if (!document.getElementById('lightbox').classList.contains('active')) return;
            
            if (e.key === 'Escape') closeLightbox();
            if (e.key === 'ArrowLeft') changeImage(-1);
            if (e.key === 'ArrowRight') changeImage(1);
        });

        // Close on background click
        document.getElementById('lightbox').addEventListener('click', function(e) {
            if (e.target === this) closeLightbox();
        });
    </script>

</body>
</html>
