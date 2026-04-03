<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Check if user is logged in
    Integer userId = (Integer) session.getAttribute("userId");
    boolean isLoggedIn = (userId != null);
    String profileLink = isLoggedIn ? "pages/profile.jsp" : "auth/login.jsp";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>VARANASI - Spiritual Journey</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        html, body {
            height: 100%;
            font-family: 'Poppins', sans-serif;
            overflow-x: hidden;
            background: #0a0a0a;
        }

        /* Hero Container */
        .hero {
            position: relative;
            width: 100%;
            height: 100vh;
            overflow: hidden;
        }

        /* Background Image with Parallax */
        .hero-bg {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            z-index: 1;
        }

        .hero-bg img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transform: scale(1.1);
            animation: bgZoom 20s ease-in-out infinite alternate;
        }

        @keyframes bgZoom {
            0% { transform: scale(1.1); }
            100% { transform: scale(1.2); }
        }

        /* Dark Overlay */
        .hero-overlay {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(
                135deg,
                rgba(0, 0, 0, 0.85) 0%,
                rgba(0, 0, 0, 0.5) 50%,
                rgba(0, 0, 0, 0.3) 100%
            );
            z-index: 2;
        }

        /* Vignette Effect */
        .hero-overlay::after {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: radial-gradient(
                ellipse at center,
                transparent 0%,
                rgba(0, 0, 0, 0.4) 100%
            );
        }

        /* Top Navigation */
        .top-nav {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            z-index: 100;
            padding: 40px 60px;
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
        }

        /* Left Branding */
        .brand {
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .brand-text {
            font-size: 0.75rem;
            font-weight: 600;
            letter-spacing: 4px;
            color: rgba(255, 255, 255, 0.6);
            text-transform: uppercase;
            line-height: 1;
        }

        .brand-sub {
            font-size: 0.65rem;
            font-weight: 500;
            letter-spacing: 6px;
            color: rgba(255, 255, 255, 0.4);
            text-transform: uppercase;
            line-height: 1;
        }

        /* Right Icons */
        .nav-icons {
            display: flex;
            gap: 20px;
            align-items: center;
        }

        .nav-icon {
            width: 44px;
            height: 44px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: rgba(255, 255, 255, 0.08);
            border: 1px solid rgba(255, 255, 255, 0.15);
            border-radius: 50%;
            cursor: pointer;
            transition: all 0.3s ease;
            backdrop-filter: blur(10px);
        }

        .nav-icon:hover {
            background: rgba(255, 107, 53, 0.2);
            border-color: rgba(255, 107, 53, 0.4);
            transform: scale(1.05);
        }

        .nav-icon svg {
            width: 20px;
            height: 20px;
            stroke: rgba(255, 255, 255, 0.9);
            stroke-width: 1.5;
            fill: none;
        }

        /* Hero Content */
        .hero-content {
            position: absolute;
            top: 50%;
            left: 60px;
            transform: translateY(-50%);
            z-index: 10;
            max-width: 700px;
        }

        /* Pre-title */
        .pre-title {
            font-size: 0.7rem;
            font-weight: 500;
            letter-spacing: 8px;
            color: rgba(255, 255, 255, 0.5);
            text-transform: uppercase;
            margin-bottom: 20px;
            display: block;
            opacity: 0;
            transform: translateY(30px);
            animation: fadeUp 0.8s ease forwards;
        }

        /* Main Title */
        .main-title {
            margin-bottom: 30px;
        }

        .title-line {
            display: block;
            font-size: clamp(2.5rem, 6vw, 4.5rem);
            font-weight: 800;
            line-height: 1;
            letter-spacing: -1px;
            opacity: 0;
            transform: translateY(50px);
            animation: fadeUp 1s ease forwards;
        }

        .title-line.white {
            color: #ffffff;
            animation-delay: 0.1s;
        }

        .title-line.saffron {
            color: #ff6b35;
            background: linear-gradient(135deg, #ff6b35 0%, #ff8c42 50%, #ff6b35 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            text-shadow: 0 0 60px rgba(255, 107, 53, 0.3);
            animation-delay: 0.2s;
        }

        @keyframes fadeUp {
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        /* Description */
        .description {
            font-size: 1rem;
            font-weight: 400;
            color: rgba(255, 255, 255, 0.65);
            line-height: 1.8;
            max-width: 420px;
            margin-bottom: 40px;
            opacity: 0;
            transform: translateY(30px);
            animation: fadeUp 0.8s ease 0.4s forwards;
        }

        /* CTA Button */
        .cta-btn {
            display: inline-flex;
            align-items: center;
            gap: 12px;
            padding: 18px 36px;
            background: linear-gradient(135deg, #ff6b35 0%, #ff8c42 100%);
            color: #ffffff;
            font-family: 'Poppins', sans-serif;
            font-size: 0.9rem;
            font-weight: 600;
            letter-spacing: 1px;
            text-transform: uppercase;
            border: none;
            border-radius: 50px;
            cursor: pointer;
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            box-shadow: 0 10px 40px rgba(255, 107, 53, 0.35);
            opacity: 0;
            transform: translateY(30px);
            animation: fadeUp 0.8s ease 0.5s forwards;
        }

        .cta-btn:hover {
            transform: translateY(-3px) scale(1.02);
            box-shadow: 0 15px 50px rgba(255, 107, 53, 0.5);
            background: linear-gradient(135deg, #ff5722 0%, #ff6b35 100%);
        }

        .cta-btn svg {
            width: 18px;
            height: 18px;
            stroke: currentColor;
            stroke-width: 2;
            fill: none;
            transition: transform 0.3s ease;
        }

        .cta-btn:hover svg {
            transform: translateX(4px);
        }

        /* Slide Indicators */
        .slide-indicators {
            position: absolute;
            right: 60px;
            top: 50%;
            transform: translateY(-50%);
            z-index: 10;
            display: flex;
            flex-direction: column;
            gap: 20px;
        }

        .slide-indicator {
            font-size: 0.75rem;
            font-weight: 500;
            letter-spacing: 2px;
            color: rgba(255, 255, 255, 0.3);
            cursor: pointer;
            transition: all 0.3s ease;
            padding: 5px 0;
        }

        .slide-indicator.active {
            color: #ff6b35;
            font-weight: 600;
        }

        .slide-indicator:hover {
            color: rgba(255, 255, 255, 0.7);
        }

        .slide-indicator.active:hover {
            color: #ff6b35;
        }

        .indicator-line {
            width: 1px;
            height: 40px;
            background: rgba(255, 255, 255, 0.2);
            margin: 0 auto;
        }

        /* Mobile Menu */
        .mobile-menu {
            position: fixed;
            top: 0;
            right: -100%;
            width: 100%;
            max-width: 400px;
            height: 100vh;
            background: linear-gradient(180deg, #1a1a2e 0%, #0f0f1a 100%);
            z-index: 1000;
            padding: 100px 50px;
            transition: right 0.5s cubic-bezier(0.4, 0, 0.2, 1);
        }

        .mobile-menu.active {
            right: 0;
        }

        .menu-close {
            position: absolute;
            top: 40px;
            right: 40px;
            width: 44px;
            height: 44px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: rgba(255, 255, 255, 0.05);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 50%;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .menu-close:hover {
            background: rgba(255, 107, 53, 0.2);
            border-color: rgba(255, 107, 53, 0.3);
        }

        .menu-close svg {
            width: 20px;
            height: 20px;
            stroke: rgba(255, 255, 255, 0.8);
            stroke-width: 2;
        }

        .menu-links {
            list-style: none;
        }

        .menu-links li {
            margin-bottom: 30px;
            opacity: 0;
            transform: translateX(30px);
        }

        .mobile-menu.active .menu-links li {
            animation: slideIn 0.5s ease forwards;
        }

        .mobile-menu.active .menu-links li:nth-child(1) { animation-delay: 0.1s; }
        .mobile-menu.active .menu-links li:nth-child(2) { animation-delay: 0.2s; }
        .mobile-menu.active .menu-links li:nth-child(3) { animation-delay: 0.3s; }
        .mobile-menu.active .menu-links li:nth-child(4) { animation-delay: 0.4s; }
        .mobile-menu.active .menu-links li:nth-child(5) { animation-delay: 0.5s; }

        @keyframes slideIn {
            to {
                opacity: 1;
                transform: translateX(0);
            }
        }

        .menu-links a {
            font-size: 1.8rem;
            font-weight: 600;
            color: rgba(255, 255, 255, 0.9);
            text-decoration: none;
            display: block;
            transition: all 0.3s ease;
            letter-spacing: 1px;
        }

        .menu-links a:hover {
            color: #ff6b35;
            padding-left: 10px;
        }

        .menu-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.6);
            backdrop-filter: blur(5px);
            z-index: 999;
            opacity: 0;
            visibility: hidden;
            transition: all 0.4s ease;
        }

        .menu-overlay.active {
            opacity: 1;
            visibility: visible;
        }

        /* Responsive */
        @media (max-width: 1024px) {
            .hero-content {
                left: 40px;
                max-width: 550px;
            }

            .top-nav {
                padding: 30px 40px;
            }

            .slide-indicators {
                right: 40px;
            }
        }

        @media (max-width: 768px) {
            .top-nav {
                padding: 25px 25px;
            }

            .hero-content {
                left: 25px;
                right: 25px;
                max-width: 100%;
            }

            .title-line {
                font-size: clamp(3rem, 12vw, 5rem);
                letter-spacing: -1px;
            }

            .description {
                font-size: 0.95rem;
                max-width: 100%;
            }

            .slide-indicators {
                display: none;
            }

            .mobile-menu {
                max-width: 100%;
            }

            .menu-links a {
                font-size: 1.5rem;
            }
        }

        @media (max-width: 480px) {
            .brand-text {
                font-size: 0.65rem;
            }

            .title-line {
                font-size: 2.8rem;
            }

            .cta-btn {
                width: 100%;
                justify-content: center;
                padding: 16px 30px;
            }

            .description {
                font-size: 0.9rem;
            }
        }
    </style>
</head>
<body>
    <!-- Hero Section -->
    <section class="hero">
        <!-- Background Image -->
        <div class="hero-bg">
            <img src="images/img/1.jpg" alt="Ganga Aarti at Dashashwamedh Ghat, Varanasi">
        </div>
        
        <!-- Overlay -->
        <div class="hero-overlay"></div>

        <!-- Top Navigation -->
        <div class="top-nav">
            <!-- Left Branding -->
            <div class="brand">
                <span class="brand-text">India</span>
                <!-- <span class="brand-sub">LET'S</span> -->
            </div>

            <!-- Right Icons -->
            <div class="nav-icons">
                <button class="nav-icon" aria-label="Profile" onclick="window.location.href='<%= profileLink %>'">
                    <svg viewBox="0 0 24 24">
                        <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                        <circle cx="12" cy="7" r="4"></circle>
                    </svg>
                </button>
                <button class="nav-icon" aria-label="Menu" onclick="toggleMenu()">
                    <svg viewBox="0 0 24 24">
                        <line x1="3" y1="12" x2="21" y2="12"></line>
                        <line x1="3" y1="6" x2="21" y2="6"></line>
                        <line x1="3" y1="18" x2="21" y2="18"></line>
                    </svg>
                </button>
            </div>
        </div>

        <!-- Hero Content -->
        <div class="hero-content">
            <span class="pre-title">LET</span>
            <h1 class="main-title">
                <span class="title-line white">EXPLORE</span>
                <span class="title-line saffron">VARANASI</span>
            </h1>
            <p class="description">
                Discover the spiritual heart of India. Experience sacred ghats, ancient temples, Ganga Aarti, and unforgettable journeys in Varanasi.
            </p>
            <button class="cta-btn" onclick="window.location.href='home.jsp'">
                <span>Explore</span>
                <svg viewBox="0 0 24 24">
                    <line x1="5" y1="12" x2="19" y2="12"></line>
                    <polyline points="12 5 19 12 12 19"></polyline>
                </svg>
            </button>
        </div>

        <!-- Slide Indicators -->
        <div class="slide-indicators">
            <span class="slide-indicator active" onclick="goToSlide(0)">Assi Ghat</span>
            <div class="indicator-line"></div>
            <span class="slide-indicator" onclick="goToSlide(1)">Kashi Vishwanath</span>
            <div class="indicator-line"></div>
            <span class="slide-indicator" onclick="goToSlide(2)">Sarnath</span>
            <div class="indicator-line"></div>
            <span class="slide-indicator" onclick="goToSlide(3)">Namo Ghat</span>
            <div class="indicator-line"></div>
            <span class="slide-indicator" onclick="goToSlide(4)">Ramnagar Fort</span>
            <div class="indicator-line"></div>
            <span class="slide-indicator" onclick="goToSlide(5)">BHU Temple</span>
        </div>

    </section>

    <!-- Menu Overlay -->
    <div class="menu-overlay" id="menuOverlay" onclick="toggleMenu()"></div>

    <!-- Mobile Menu -->
    <div class="mobile-menu" id="mobileMenu">
        <button class="menu-close" onclick="toggleMenu()">
            <svg viewBox="0 0 24 24">
                <line x1="18" y1="6" x2="6" y2="18"></line>
                <line x1="6" y1="6" x2="18" y2="18"></line>
            </svg>
        </button>
        <ul class="menu-links">
            <li><a href="home.jsp" onclick="toggleMenu()">Home</a></li>
            <li><a href="pages/packages.jsp" onclick="toggleMenu()">Packages</a></li>
            <li><a href="pages/gallery.jsp" onclick="toggleMenu()">Gallery</a></li>
            <li><a href="about.html" onclick="toggleMenu()">About</a></li>
            <li><a href="auth/login.jsp" onclick="toggleMenu()">Login</a></li>
            <li><a href="auth/register.jsp" onclick="toggleMenu()">Register</a></li>
        </ul>
    </div>

    <script>
        // Toggle Mobile Menu
        function toggleMenu() {
            const mobileMenu = document.getElementById('mobileMenu');
            const menuOverlay = document.getElementById('menuOverlay');
            const body = document.body;

            mobileMenu.classList.toggle('active');
            menuOverlay.classList.toggle('active');

            if (mobileMenu.classList.contains('active')) {
                body.style.overflow = 'hidden';
            } else {
                body.style.overflow = '';
            }
        }

        // Parallax Effect on Scroll
        window.addEventListener('scroll', () => {
            const scrolled = window.pageYOffset;
            const heroBg = document.querySelector('.hero-bg img');
            if (heroBg) {
                heroBg.style.transform = `scale(1.1) translateY(${scrolled * 0.4}px)`;
            }
        });

        // Current slide index
        let currentSlide = 0;
        const totalSlides = 6;
        const slideData = [
            {
                image: 'images/img/assi ghat.jpg',
                title: 'EXPLORE',
                subtitle: 'VARANASI',
                preTitle: 'ASSI GHAT',
                description: 'Experience the serene morning aarti at Assi Ghat, where spirituality meets the holy Ganges. A peaceful retreat for meditation and yoga.'
            },
            {
                image: 'images/img/Kashi Vishwanath Temple.jpg',
                title: 'VISIT',
                subtitle: 'KASHI VISHWANATH',
                preTitle: 'SACRED TEMPLE',
                description: 'Step into the divine Kashi Vishwanath Temple, one of the twelve Jyotirlingas. Feel the spiritual energy of Lord Shiva in this sacred abode.'
            },
            {
                image: 'images/img/Sarnath.jpg',
                title: 'EXPLORE',
                subtitle: 'SARNATH',
                preTitle: 'BUDDHIST HERITAGE',
                description: 'Walk in the footsteps of Lord Buddha at Sarnath, where he delivered his first sermon. Discover the magnificent Dhamekh Stupa and ancient monasteries.'
            },
            {
                image: 'images/img/Namo Ghat.jpg',
                title: 'DISCOVER',
                subtitle: 'NAMO GHAT',
                preTitle: 'MODERN GHAT',
                description: 'Visit Namo Ghat, a modern ghat with spectacular light shows and evening aarti. Experience the blend of tradition and technology.'
            },
            {
                image: 'images/img/Ramnagar Fort.jpg',
                title: 'EXPLORE',
                subtitle: 'RAMNAGAR FORT',
                preTitle: 'HERITAGE PALACE',
                description: 'Explore the historic Ramnagar Fort, an 18th-century palace showcasing royal artifacts, vintage cars, and the rich cultural heritage of Varanasi.'
            },
            {
                image: 'images/img/New Vishwanath Temple - BHU Varanasi.jpg',
                title: 'VISIT',
                subtitle: 'BHU TEMPLE',
                preTitle: 'UNIVERSITY TEMPLE',
                description: 'Admire the stunning New Vishwanath Temple at BHU, a modern architectural marvel within Asia\'s largest residential university campus.'
            }
        ];

        // Change image function
        function changeImage(direction) {
            currentSlide = (currentSlide + direction + totalSlides) % totalSlides;
            updateSlide(currentSlide);
        }

        // Go to specific slide
        function goToSlide(index) {
            currentSlide = index;
            updateSlide(currentSlide);
        }

        // Update slide function
        function updateSlide(index) {
            const heroBg = document.querySelector('.hero-bg img');
            const indicators = document.querySelectorAll('.slide-indicator');
            const data = slideData[index];

            // Update indicators
            indicators.forEach((ind, i) => {
                ind.classList.toggle('active', i === index);
            });

            // Update content with animation
            document.querySelector('.pre-title').textContent = data.preTitle;
            document.querySelector('.title-line.white').textContent = data.title;
            document.querySelector('.title-line.saffron').textContent = data.subtitle;
            document.querySelector('.description').textContent = data.description;

            // Change image with transition
            heroBg.style.opacity = '0';
            setTimeout(() => {
                heroBg.src = data.image;
                heroBg.style.opacity = '1';
            }, 3000);
        }

        // Slide Indicator Click
        document.querySelectorAll('.slide-indicator').forEach((indicator, index) => {
            indicator.addEventListener('click', () => {
                goToSlide(index);
                resetAutoSlide();
            });
        });

        // Auto-slide functionality
        let autoSlideInterval;
        
        function startAutoSlide() {
            autoSlideInterval = setInterval(() => {
                changeImage(1);
            }, 5000);
        }
        
        function resetAutoSlide() {
            clearInterval(autoSlideInterval);
            startAutoSlide();
        }
        
        // Start auto-slide on page load
        startAutoSlide();
        
        // Pause auto-slide on user interaction
        document.querySelector('.hero').addEventListener('mouseenter', () => {
            clearInterval(autoSlideInterval);
        });
        
        document.querySelector('.hero').addEventListener('mouseleave', () => {
            startAutoSlide();
        });

        // Keyboard Navigation
        document.addEventListener('keydown', (e) => {
            if (e.key === 'Escape') {
                const mobileMenu = document.getElementById('mobileMenu');
                if (mobileMenu.classList.contains('active')) {
                    toggleMenu();
                }
            }
        });

    </script>
</body>
</html>
