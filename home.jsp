<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%
    // Check if user is logged in
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    boolean isLoggedIn = (userId != null);
    String profileLink = isLoggedIn ? "pages/profile.jsp" : "auth/login.jsp";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Varanasi Travel - Sacred Journeys</title>
    <style>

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

/* Reset & Base */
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

.container {
    max-width: 1200px;
    margin: 0 auto;
    padding: 0 20px;
}

img {
    max-width: 100%;
    height: auto;
    display: block;
}

a {
    text-decoration: none;
    color: inherit;
    transition: var(--transition);
}

/* ========================================
   PREMIUM NAVIGATION - Dark Blue Theme
   ======================================== */
.new-navbar {
    display: none;
}

.nav-container {
    position: relative;
    max-width: 1400px;
    margin: 0 auto;
    padding: 0 50px;
    display: flex;
    align-items: center;
    height: 100%;
}

/* Elegant Horizontal Line */
.nav-line {
    position: absolute;
    top: 50%;
    left: 50px;
    right: 50px;
    height: 1px;
    background: linear-gradient(90deg, 
        transparent 0%, 
        rgba(255,255,255,0.2) 15%, 
        rgba(255,255,255,0.2) 85%, 
        transparent 100%);
    z-index: 0;
}

/* Left Section */
.nav-left {
    flex: 0 0 22%;
    display: flex;
    align-items: center;
    gap: 45px;
    z-index: 2;
}

/* Center Section */
.nav-center {
    flex: 0 0 56%;
    display: flex;
    justify-content: center;
    align-items: center;
    z-index: 3;
}

/* Right Section */
.nav-right {
    flex: 0 0 22%;
    display: flex;
    align-items: center;
    justify-content: flex-end;
    gap: 45px;
    z-index: 2;
}

/* Nav Items - Elegant Styling */
.nav-item {
    font-family: 'Poppins', sans-serif;
    font-size: 0.8rem;
    font-weight: 500;
    color: rgba(255,255,255,0.8);
    text-decoration: none;
    text-transform: uppercase;
    letter-spacing: 2.5px;
    padding: 8px 4px;
    position: relative;
    transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
    line-height: 1;
}

.nav-item::before {
    content: '';
    position: absolute;
    top: 50%;
    left: 50%;
    width: 0;
    height: 30px;
    background: rgba(255,107,53,0.15);
    border-radius: 15px;
    transform: translate(-50%, -50%);
    transition: all 0.3s ease;
    z-index: -1;
}

.nav-item:hover::before {
    width: calc(100% + 20px);
}

.nav-item::after {
    content: '';
    position: absolute;
    bottom: 0;
    left: 50%;
    width: 0;
    height: 2px;
    background: #ff6b35;
    transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
    transform: translateX(-50%);
}

.nav-item:hover {
    color: #ffffff;
    letter-spacing: 3px;
}

.nav-item:hover::after {
    width: 100%;
}

/* Premium Center Badge */
.nav-badge {
    font-family: 'Poppins', sans-serif;
    font-size: 0.95rem;
    font-weight: 700;
    color: #ffffff;
    background: linear-gradient(135deg, #ff6b35 0%, #ff8c42 100%);
    border: none;
    border-radius: 50px;
    padding: 14px 32px;
    text-transform: uppercase;
    letter-spacing: 4px;
    box-shadow: 
        0 4px 20px rgba(255,107,53,0.3),
        inset 0 2px 4px rgba(255,255,255,0.2);
    white-space: nowrap;
    transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}

.nav-badge:hover {
    transform: scale(1.02);
    box-shadow: 
        0 6px 30px rgba(255,107,53,0.4),
        inset 0 2px 4px rgba(255,255,255,0.3);
}

/* Mobile Toggle */
.mobile-toggle {
    display: none;
    background: none;
    border: none;
    font-size: 1.4rem;
    color: rgba(255,255,255,0.9);
    cursor: pointer;
    z-index: 10;
    padding: 8px;
    transition: all 0.3s ease;
}

.mobile-toggle:hover {
    color: #ff6b35;
    transform: scale(1.1);
}

/* Mobile Navigation */
.mobile-nav {
    position: fixed;
    top: 0;
    right: -100%;
    width: 320px;
    height: 100vh;
    background: linear-gradient(180deg, #0f172a 0%, #1e293b 100%);
    z-index: 2000;
    padding: 100px 40px 40px;
    transition: right 0.5s cubic-bezier(0.4, 0, 0.2, 1);
    box-shadow: -10px 0 40px rgba(0,0,0,0.4);
}

.mobile-nav.active {
    right: 0;
}

.mobile-close {
    position: absolute;
    top: 25px;
    right: 25px;
    background: none;
    border: none;
    font-size: 1.8rem;
    color: rgba(255,255,255,0.9);
    cursor: pointer;
    transition: all 0.3s ease;
}

.mobile-close:hover {
    color: #ff6b35;
    transform: rotate(90deg);
}

.mobile-links {
    list-style: none;
}

.mobile-links li {
    margin-bottom: 5px;
    opacity: 0;
    transform: translateX(20px);
    animation: slideIn 0.4s ease forwards;
}

.mobile-links li:nth-child(1) { animation-delay: 0.1s; }
.mobile-links li:nth-child(2) { animation-delay: 0.2s; }
.mobile-links li:nth-child(3) { animation-delay: 0.3s; }
.mobile-links li:nth-child(4) { animation-delay: 0.4s; }

@keyframes slideIn {
    to {
        opacity: 1;
        transform: translateX(0);
    }
}

.mobile-links a {
    font-family: 'Poppins', sans-serif;
    font-size: 1rem;
    font-weight: 500;
    color: rgba(255,255,255,0.8);
    text-decoration: none;
    display: block;
    padding: 15px 0;
    border-bottom: 1px solid rgba(255,255,255,0.1);
    text-transform: uppercase;
    letter-spacing: 3px;
    transition: all 0.3s ease;
}

.mobile-links a:hover {
    color: #ff6b35;
    padding-left: 10px;
    border-bottom-color: #ff6b35;
}

/* Responsive Design */
@media (max-width: 1024px) {
    .nav-container {
        padding: 0 35px;
    }
    
    .nav-left, .nav-right {
        gap: 30px;
    }
    
    .nav-item {
        font-size: 0.75rem;
        letter-spacing: 2px;
    }
    
    .nav-badge {
        font-size: 0.85rem;
        padding: 12px 26px;
        letter-spacing: 3px;
    }
    
    .nav-line {
        left: 35px;
        right: 35px;
    }
}

@media (max-width: 768px) {
    .new-navbar {
        height: 70px;
    }
    
    .nav-left,
    .nav-right {
        display: none;
    }
    
    .nav-center {
        flex: 1;
        justify-content: flex-start;
    }
    
    .mobile-toggle {
        display: block;
        margin-left: auto;
    }
    
    .nav-line {
        left: 20px;
        right: 20px;
        top: 50%;
    }
    
    .nav-badge {
        font-size: 0.8rem;
        padding: 10px 20px;
        letter-spacing: 2.5px;
    }
    
    .nav-container {
        padding: 0 20px;
    }
}

@media (max-width: 480px) {
    .nav-badge {
        font-size: 0.7rem;
        padding: 8px 16px;
        letter-spacing: 2px;
    }
    
    .mobile-toggle {
        font-size: 1.2rem;
    }
    
    .mobile-nav {
        width: 280px;
        padding: 80px 30px 30px;
    }
}

/* ========================================
   SPLIT-SCREEN HERO SECTION - Premium Animated
   ======================================== */
.split-hero {
    position: relative;
    width: 100%;
    height: 100vh;
    overflow: hidden;
    background: #0f172a;
    display: flex;
}

/* Background Layer */
.hero-bg-layer {
    position: absolute;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    z-index: 1;
}

.hero-bg-slide {
    position: absolute;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    opacity: 0;
    transition: opacity 0.8s ease, transform 6s ease;
}

.hero-bg-slide.active {
    opacity: 1;
}

.hero-bg-slide img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    transform: scale(1.1);
}

.hero-bg-slide.active img {
    transform: scale(1);
}

/* Dark Overlay */
.hero-overlay-split {
    position: absolute;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    background: linear-gradient(
        90deg,
        rgba(15, 23, 42, 0.95) 0%,
        rgba(15, 23, 42, 0.85) 45%,
        rgba(15, 23, 42, 0.6) 100%
    );
    z-index: 2;
}

/* Transparent Top Navbar */
.hero-top-split {
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    z-index: 100;
    padding: 20px 50px;
    display: flex;
    justify-content: space-between;
    align-items: center;
}

.hero-logo-split {
    font-family: 'Poppins', sans-serif;
    font-size: 1.6rem;
    font-weight: 800;
    color: #ffffff;
    text-decoration: none;
    letter-spacing: 4px;
    transition: color 0.3s ease;
}

.hero-logo-split span {
    color: #ff6b35;
}

.hero-logo-split:hover {
    color: #ff6b35;
}

.hero-nav-split {
    display: flex;
    gap: 35px;
    align-items: center;
}

.nav-link-split {
    font-family: 'Poppins', sans-serif;
    font-size: 0.85rem;
    font-weight: 500;
    color: rgba(255,255,255,0.9);
    text-decoration: none;
    letter-spacing: 2px;
    text-transform: uppercase;
    transition: all 0.3s ease;
    position: relative;
}

.nav-link-split:hover {
    color: #ff6b35;
}

.nav-link-split::after {
    content: '';
    position: absolute;
    bottom: -5px;
    left: 0;
    width: 0;
    height: 2px;
    background: #ff6b35;
    transition: width 0.3s ease;
}

.nav-link-split:hover::after {
    width: 100%;
}

.nav-login-split {
    font-family: 'Poppins', sans-serif;
    font-size: 0.85rem;
    font-weight: 600;
    color: #ffffff;
    text-decoration: none;
    letter-spacing: 1px;
    text-transform: uppercase;
    padding: 12px 28px;
    background: linear-gradient(135deg, #ff6b35 0%, #ff8c42 100%);
    border-radius: 50px;
    transition: all 0.3s ease;
    box-shadow: 0 4px 15px rgba(255, 107, 53, 0.35);
}

.nav-login-split:hover {
    transform: translateY(-2px);
    box-shadow: 0 8px 25px rgba(255, 107, 53, 0.45);
}

/* Hero Content Container */
.hero-content-split {
    position: relative;
    z-index: 10;
    width: 100%;
    height: 100%;
    display: flex;
    padding-top: 80px;
}

/* LEFT SIDE - Dynamic Text */
.hero-left {
    flex: 0 0 50%;
    display: flex;
    align-items: center;
    padding: 0 60px 0 80px;
}

.hero-text-container {
    max-width: 550px;
}

.hero-small-text {
    font-family: 'Poppins', sans-serif;
    font-size: 0.75rem;
    font-weight: 600;
    letter-spacing: 4px;
    color: #ff6b35;
    text-transform: uppercase;
    margin-bottom: 20px;
    display: block;
}

.hero-title-wrapper {
    overflow: hidden;
    margin-bottom: 25px;
}

.hero-title-split {
    font-family: 'Poppins', sans-serif;
    font-size: clamp(2.5rem, 5vw, 4.5rem);
    font-weight: 800;
    color: #ffffff;
    line-height: 1.1;
    letter-spacing: -1px;
    transform: translateY(100%);
    opacity: 0;
    transition: transform 0.6s cubic-bezier(0.4, 0, 0.2, 1), opacity 0.6s ease;
}

.hero-title-split.animate-in {
    transform: translateY(0);
    opacity: 1;
}

.hero-title-split .highlight {
    color: #ff6b35;
    display: block;
}

.hero-desc-split {
    font-size: 1.1rem;
    color: rgba(255, 255, 255, 0.75);
    line-height: 1.7;
    margin-bottom: 35px;
    max-width: 480px;
    opacity: 0;
    transform: translateY(30px);
    transition: transform 0.6s cubic-bezier(0.4, 0, 0.2, 1) 0.1s, opacity 0.6s ease 0.1s;
}

.hero-desc-split.animate-in {
    transform: translateY(0);
    opacity: 1;
}

.hero-cta-split {
    display: inline-flex;
    align-items: center;
    gap: 12px;
    padding: 16px 36px;
    background: linear-gradient(135deg, #ff6b35 0%, #ff8c42 100%);
    color: #ffffff;
    font-family: 'Poppins', sans-serif;
    font-size: 0.9rem;
    font-weight: 600;
    letter-spacing: 2px;
    text-transform: uppercase;
    text-decoration: none;
    border: none;
    border-radius: 50px;
    cursor: pointer;
    transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
    box-shadow: 0 6px 25px rgba(255, 107, 53, 0.4);
    opacity: 0;
    transform: translateY(20px);
}

.hero-cta-split.animate-in {
    opacity: 1;
    transform: translateY(0);
}

.hero-cta-split:hover {
    transform: translateY(-3px) scale(1.02);
    box-shadow: 0 12px 35px rgba(255, 107, 53, 0.5);
}

.hero-cta-split i {
    transition: transform 0.3s ease;
}

.hero-cta-split:hover i {
    transform: translateX(5px);
}

/* RIGHT SIDE - Card Slider - Infinite Carousel */
.hero-right {
    flex: 0 0 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    padding-left: 40px;
    overflow: visible;
    perspective: 1200px;
}

.hero-cards-container {
    width: 400px;
    height: 450px;
    position: relative;
    display: flex;
    align-items: center;
    justify-content: center;
}

.hero-cards-track {
    position: relative;
    width: 100%;
    height: 100%;
}

.hero-card {
    position: absolute;
    width: 280px;
    height: 380px;
    border-radius: 24px;
    overflow: hidden;
    box-shadow: 0 20px 60px rgba(0, 0, 0, 0.4);
    border: 1px solid rgba(255, 255, 255, 0.1);
    transition: all 0.8s cubic-bezier(0.4, 0, 0.2, 1);
    top: 50%;
    left: 50%;
    margin-left: -140px;
    margin-top: -190px;
}

/* Card positions in the infinite cycle */
.hero-card.position-center {
    transform: translateX(0) scale(1);
    opacity: 1;
    z-index: 3;
    box-shadow: 0 30px 80px rgba(255, 107, 53, 0.25);
    border: 1px solid rgba(255, 107, 53, 0.3);
}

.hero-card.position-right {
    transform: translateX(220px) scale(0.85) rotateY(-15deg);
    opacity: 0.6;
    z-index: 2;
    filter: brightness(0.8);
}

.hero-card.position-back {
    transform: translateX(-100px) translateZ(-200px) scale(0.7);
    opacity: 0.4;
    z-index: 1;
    filter: brightness(0.6);
}

.hero-card.position-hidden {
    transform: translateX(0) translateZ(-500px) scale(0.5);
    opacity: 0;
    z-index: 0;
    pointer-events: none;
}

.hero-card img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    transition: transform 0.6s ease;
}

.hero-card.position-center:hover img {
    transform: scale(1.1);
}

.hero-card-content {
    position: absolute;
    bottom: 0;
    left: 0;
    right: 0;
    padding: 30px 25px;
    background: linear-gradient(to top, rgba(15, 23, 42, 0.95), transparent);
    transition: opacity 0.4s ease;
}

.hero-card.position-right .hero-card-content,
.hero-card.position-back .hero-card-content {
    opacity: 0.7;
}

.hero-card-title {
    font-family: 'Poppins', sans-serif;
    font-size: 1.3rem;
    font-weight: 700;
    color: #ffffff;
    margin-bottom: 8px;
}

.hero-card-subtitle {
    font-size: 0.9rem;
    color: rgba(255, 255, 255, 0.7);
}

/* Navigation Controls */
.hero-nav-controls {
    position: absolute;
    bottom: 50px;
    left: 80px;
    z-index: 20;
    display: flex;
    align-items: center;
    gap: 30px;
}

.hero-arrows {
    display: flex;
    gap: 15px;
}

.hero-arrow-split {
    width: 50px;
    height: 50px;
    display: flex;
    align-items: center;
    justify-content: center;
    background: rgba(255, 255, 255, 0.1);
    border: 1px solid rgba(255, 255, 255, 0.2);
    border-radius: 50%;
    cursor: pointer;
    transition: all 0.3s ease;
    color: #ffffff;
    font-size: 1rem;
    backdrop-filter: blur(10px);
}

.hero-arrow-split:hover {
    background: #ff6b35;
    border-color: #ff6b35;
    transform: scale(1.1);
}

.hero-dots-split {
    display: flex;
    gap: 12px;
}

.dot-split {
    width: 12px;
    height: 12px;
    background: rgba(255, 255, 255, 0.3);
    border-radius: 50%;
    cursor: pointer;
    transition: all 0.3s ease;
    position: relative;
}

.dot-split::before {
    content: '';
    position: absolute;
    top: 50%;
    left: 50%;
    width: 0;
    height: 0;
    background: #ff6b35;
    border-radius: 50%;
    transform: translate(-50%, -50%);
    transition: all 0.3s ease;
}

.dot-split.active::before {
    width: 100%;
    height: 100%;
}

.dot-split.active {
    background: transparent;
    transform: scale(1.2);
}

/* Slide Counter */
.slide-counter {
    font-family: 'Poppins', sans-serif;
    font-size: 0.9rem;
    color: rgba(255, 255, 255, 0.6);
    letter-spacing: 2px;
}

.slide-counter .current {
    font-size: 1.5rem;
    font-weight: 700;
    color: #ff6b35;
}

/* Mobile Menu Button */
.menu-btn-split {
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

.menu-btn-split:hover {
    background: #ff6b35;
    border-color: #ff6b35;
}

/* Scroll Down Indicator */
.scroll-down-split {
    position: absolute;
    bottom: 50px;
    right: 80px;
    z-index: 20;
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 10px;
    color: rgba(255, 255, 255, 0.6);
    cursor: pointer;
    transition: all 0.3s ease;
}

.scroll-down-split:hover {
    color: #ff6b35;
}

.scroll-down-split span {
    font-family: 'Poppins', sans-serif;
    font-size: 0.7rem;
    letter-spacing: 3px;
    text-transform: uppercase;
    writing-mode: vertical-rl;
}

.scroll-down-split i {
    font-size: 1rem;
    animation: bounceDown 2s infinite;
}

@keyframes bounceDown {
    0%, 20%, 50%, 80%, 100% {
        transform: translateY(0);
    }
    40% {
        transform: translateY(10px);
    }
    60% {
        transform: translateY(5px);
    }
}

/* Mobile Overlay & Menu */
.menu-overlay-split {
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

.menu-overlay-split.active {
    opacity: 1;
    visibility: visible;
}

.mobile-menu-split {
    position: fixed;
    top: 0;
    right: -100%;
    width: 100%;
    max-width: 400px;
    height: 100vh;
    background: linear-gradient(180deg, #0f172a 0%, #1e293b 100%);
    z-index: 1000;
    padding: 100px 50px;
    transition: right 0.5s cubic-bezier(0.4, 0, 0.2, 1);
}

.mobile-menu-split.active {
    right: 0;
}

.menu-close-split {
    position: absolute;
    top: 30px;
    right: 30px;
    width: 44px;
    height: 44px;
    display: flex;
    align-items: center;
    justify-content: center;
    background: rgba(255, 255, 255, 0.1);
    border: 1px solid rgba(255, 255, 255, 0.2);
    border-radius: 50%;
    cursor: pointer;
    transition: all 0.3s ease;
    color: #ffffff;
    font-size: 1.2rem;
}

.menu-close-split:hover {
    background: #ff6b35;
    border-color: #ff6b35;
}

.menu-links-split {
    list-style: none;
}

.menu-links-split li {
    margin-bottom: 25px;
    opacity: 0;
    transform: translateX(30px);
}

.mobile-menu-split.active .menu-links-split li {
    animation: slideInMenu 0.4s ease forwards;
}

.mobile-menu-split.active .menu-links-split li:nth-child(1) { animation-delay: 0.1s; }
.mobile-menu-split.active .menu-links-split li:nth-child(2) { animation-delay: 0.2s; }
.mobile-menu-split.active .menu-links-split li:nth-child(3) { animation-delay: 0.3s; }
.mobile-menu-split.active .menu-links-split li:nth-child(4) { animation-delay: 0.4s; }
.mobile-menu-split.active .menu-links-split li:nth-child(5) { animation-delay: 0.5s; }

@keyframes slideInMenu {
    to {
        opacity: 1;
        transform: translateX(0);
    }
}

.menu-links-split a {
    font-size: 1.6rem;
    font-weight: 600;
    color: #ffffff;
    text-decoration: none;
    display: block;
    transition: all 0.3s ease;
}

.menu-links-split a:hover {
    color: #ff6b35;
    padding-left: 10px;
}

/* Responsive Styles */
@media (max-width: 1200px) {
    .hero-left {
        padding: 0 40px 0 50px;
    }
    
    .hero-right {
        padding-left: 20px;
    }
    
    .hero-card {
        flex: 0 0 240px;
        height: 340px;
    }
}

@media (max-width: 1024px) {
    .hero-top-split {
        padding: 20px 30px;
    }
    
    .hero-nav-split {
        display: none;
    }
    
    .menu-btn-split {
        display: flex;
    }
    
    .hero-content-split {
        flex-direction: column;
        padding-top: 100px;
    }
    
    .hero-left, .hero-right {
        flex: none;
        width: 100%;
    }
    
    .hero-left {
        padding: 40px 30px;
        text-align: center;
        order: 2;
    }
    
    .hero-text-container {
        max-width: 100%;
        display: flex;
        flex-direction: column;
        align-items: center;
    }
    
    .hero-desc-split {
        max-width: 500px;
    }
    
    .hero-right {
        padding: 20px 30px;
        order: 1;
        height: 45vh;
        min-height: 350px;
    }
    
    .hero-overlay-split {
        background: linear-gradient(
            180deg,
            rgba(15, 23, 42, 0.95) 0%,
            rgba(15, 23, 42, 0.9) 40%,
            rgba(15, 23, 42, 0.7) 100%
        );
    }
    
    .hero-nav-controls {
        left: 50%;
        transform: translateX(-50%);
        bottom: 30px;
    }
    
    .scroll-down-split {
        display: none;
    }
    
    .hero-cards-track {
        justify-content: center;
    }
}

@media (max-width: 768px) {
    .hero-left {
        padding: 30px 20px;
    }
    
    .hero-title-split {
        font-size: clamp(2rem, 8vw, 3rem);
    }
    
    .hero-desc-split {
        font-size: 1rem;
    }
    
    .hero-cta-split {
        padding: 14px 28px;
        font-size: 0.85rem;
    }
    
    .hero-card {
        flex: 0 0 200px;
        height: 280px;
    }
    
    .hero-card-title {
        font-size: 1.1rem;
    }
    
    .mobile-menu-split {
        max-width: 100%;
        padding: 80px 30px;
    }
}

@media (max-width: 480px) {
    .hero-logo-split {
        font-size: 1.2rem;
        letter-spacing: 2px;
    }
    
    .hero-arrow-split {
        width: 40px;
        height: 40px;
    }
    
    .dot-split {
        width: 10px;
        height: 10px;
    }
}

/* OLD HERO STYLES - Hide (keeping for reference) */
.landing-hero,
.hero-bg,
.hero-overlay,
.hero-content,
.hero-tag,
.hero-title,
.hero-desc,
.hero-cta,
.hero-arrow,
.hero-dots,
.scroll-down,
.hero-top,
.hero-logo,
.hero-nav,
.nav-link,
.nav-login,
.menu-btn,
.menu-overlay,
.mobile-menu,
.menu-close,
.menu-links {
    display: none !important;
}

/* ========================================
   BUTTONS
   ======================================== */
.btn-primary {
    display: inline-flex;
    align-items: center;
    gap: 10px;
    padding: 14px 32px;
    background: var(--gradient);
    color: var(--light);
    font-weight: 700;
    font-size: 1rem;
    border-radius: 50px;
    border: none;
    cursor: pointer;
    transition: var(--transition);
    box-shadow: 0 5px 15px rgba(255,107,53,0.3);
}

.btn-primary:hover {
    transform: translateY(-3px);
    box-shadow: 0 8px 25px rgba(255,107,53,0.4);
}

.btn-outline {
    display: inline-flex;
    align-items: center;
    gap: 10px;
    padding: 14px 32px;
    background: transparent;
    color: var(--light);
    font-weight: 700;
    font-size: 1rem;
    border-radius: 50px;
    border: 2px solid var(--light);
    cursor: pointer;
    transition: var(--transition);
}

.btn-outline:hover {
    background: var(--light);
    color: var(--dark);
}

.btn-large {
    padding: 16px 40px;
    font-size: 1.1rem;
}

.btn-ghost {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    color: var(--light);
    font-weight: 600;
    font-size: 0.95rem;
}

.btn-ghost:hover {
    gap: 12px;
}

/* ========================================
   SECTION HEADERS
   ======================================== */
.section-header {
    text-align: center;
    max-width: 600px;
    margin: 0 auto 50px;
}

.section-tag {
    display: inline-block;
    font-size: 0.85rem;
    font-weight: 700;
    letter-spacing: 2px;
    text-transform: uppercase;
    color: var(--primary);
    margin-bottom: 15px;
}

.section-header h2 {
    font-size: clamp(2rem, 4vw, 2.8rem);
    font-weight: 800;
    color: var(--secondary);
    margin-bottom: 15px;
}

.section-header p {
    color: var(--gray);
    font-size: 1.05rem;
}

.section-footer {
    text-align: center;
    margin-top: 50px;
}

/* ========================================
   FEATURED PACKAGES - Enhanced Design
   ======================================== */
.featured-packages {
    padding: 100px 0;
    background: linear-gradient(180deg, #f1f5f9 0%, #e2e8f0 100%);
}

.packages-grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 30px;
}

.package-card {
    background: var(--light);
    border-radius: var(--radius-lg);
    overflow: hidden;
    box-shadow: 0 4px 20px rgba(15, 23, 42, 0.08);
    transition: var(--transition);
    border: 1px solid rgba(30, 41, 59, 0.1);
}

.package-card:hover {
    transform: translateY(-10px);
    box-shadow: 0 20px 40px rgba(15, 23, 42, 0.15);
}

.package-card.featured {
    transform: scale(1.02);
    border: 2px solid var(--primary);
    box-shadow: 0 8px 30px rgba(255, 107, 53, 0.2);
}

.package-card.featured:hover {
    transform: scale(1.02) translateY(-10px);
    box-shadow: 0 25px 50px rgba(255, 107, 53, 0.25);
}

.card-image {
    position: relative;
    height: 220px;
    overflow: hidden;
}

.card-image img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    transition: transform 0.5s ease;
}

.package-card:hover .card-image img {
    transform: scale(1.1);
}

.card-badge {
    position: absolute;
    top: 15px;
    left: 15px;
    background: linear-gradient(135deg, #ff6b35 0%, #ff8c42 100%);
    color: var(--light);
    padding: 8px 18px;
    border-radius: 50px;
    font-size: 0.75rem;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 1px;
    box-shadow: 0 4px 15px rgba(255, 107, 53, 0.3);
}

.card-content {
    padding: 25px;
}

.card-content h3 {
    font-size: 1.25rem;
    font-weight: 700;
    color: #0f172a;
    margin-bottom: 12px;
    line-height: 1.3;
}

.card-desc {
    color: #64748b;
    font-size: 0.95rem;
    margin-bottom: 20px;
    line-height: 1.6;
}

.card-includes {
    display: flex;
    flex-wrap: wrap;
    gap: 8px;
    margin-bottom: 20px;
}

.card-includes span {
    font-size: 0.8rem;
    color: #475569;
    background: #f1f5f9;
    padding: 6px 14px;
    border-radius: 20px;
    border: 1px solid #e2e8f0;
}

.card-includes i {
    color: #ff6b35;
    margin-right: 5px;
}

.card-footer {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding-top: 20px;
    border-top: 1px solid #e2e8f0;
}

.price {
    display: flex;
    align-items: baseline;
    gap: 2px;
}

.price .currency {
    font-size: 1.1rem;
    font-weight: 700;
    color: #ff6b35;
}

.price .amount {
    font-size: 1.8rem;
    font-weight: 800;
    color: #0f172a;
}

.price .per {
    font-size: 0.85rem;
    color: #64748b;
    margin-left: 3px;
}

.btn-book {
    padding: 12px 24px;
    background: linear-gradient(135deg, #0f172a 0%, #1e293b 100%);
    color: var(--light);
    font-weight: 600;
    font-size: 0.9rem;
    border-radius: 50px;
    transition: var(--transition);
    border: none;
    cursor: pointer;
}

.btn-book:hover {
    background: linear-gradient(135deg, #ff6b35 0%, #ff8c42 100%);
    transform: translateY(-2px);
    box-shadow: 0 5px 20px rgba(255, 107, 53, 0.3);
}

/* ========================================
   GHATS SECTION - Premium Modern Design
   ======================================== */
.ghats-section {
    padding: 120px 0;
    background: linear-gradient(180deg, #020617 0%, #0f172a 50%, #1e293b 100%);
    position: relative;
    overflow: hidden;
}

.ghats-section::before {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    height: 1px;
    background: linear-gradient(90deg, transparent 0%, rgba(255, 107, 53, 0.3) 50%, transparent 100%);
}

.ghats-section .section-header {
    margin-bottom: 60px;
}

.ghats-section .section-tag {
    display: inline-block;
    font-size: 0.75rem;
    font-weight: 700;
    letter-spacing: 4px;
    text-transform: uppercase;
    color: #ff6b35;
    margin-bottom: 20px;
}

.ghats-section .section-header h2 {
    font-size: clamp(2.2rem, 5vw, 3.2rem);
    font-weight: 800;
    color: #ffffff;
    margin-bottom: 16px;
    letter-spacing: -1px;
}

.ghats-section .section-header p {
    color: #94a3b8;
    font-size: 1.1rem;
    max-width: 600px;
    margin: 0 auto;
}

/* Premium 2-Column Layout */
.ghats-showcase {
    display: grid;
    grid-template-columns: 40% 60%;
    gap: 30px;
    align-items: stretch;
}

/* Featured Large Card - Left Side */
.ghat-featured {
    position: relative;
    border-radius: 24px;
    overflow: hidden;
    height: 100%;
    min-height: 520px;
    box-shadow: 0 25px 60px rgba(0, 0, 0, 0.5);
    border: 1px solid rgba(255, 255, 255, 0.1);
    transition: all 0.5s cubic-bezier(0.4, 0, 0.2, 1);
    opacity: 0;
    transform: translateY(40px);
    animation: fadeUpCard 0.8s ease forwards;
}

.ghat-featured:hover {
    transform: translateY(-8px);
    box-shadow: 0 35px 80px rgba(0, 0, 0, 0.6), 0 0 40px rgba(255, 107, 53, 0.15);
    border-color: rgba(255, 107, 53, 0.3);
}

.ghat-featured img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    transition: transform 0.8s ease;
}

.ghat-featured:hover img {
    transform: scale(1.08);
}

.ghat-featured .featured-overlay {
    position: absolute;
    bottom: 0;
    left: 0;
    right: 0;
    padding: 50px 35px 35px;
    background: linear-gradient(to top, rgba(2, 6, 23, 0.95) 0%, rgba(2, 6, 23, 0.7) 50%, transparent 100%);
    color: #ffffff;
}

.ghat-featured .featured-badge {
    display: inline-block;
    padding: 8px 16px;
    background: rgba(255, 107, 53, 0.2);
    border: 1px solid rgba(255, 107, 53, 0.4);
    border-radius: 50px;
    font-size: 0.7rem;
    font-weight: 700;
    letter-spacing: 2px;
    text-transform: uppercase;
    color: #ff6b35;
    margin-bottom: 15px;
}

.ghat-featured h3 {
    font-size: 2rem;
    font-weight: 800;
    margin-bottom: 12px;
    color: #ffffff;
    letter-spacing: -0.5px;
}

.ghat-featured p {
    font-size: 1rem;
    color: #cbd5e1;
    line-height: 1.6;
    margin-bottom: 20px;
}

.ghat-featured .btn-explore {
    display: inline-flex;
    align-items: center;
    gap: 10px;
    padding: 14px 28px;
    background: linear-gradient(135deg, #ff6b35 0%, #ff8c42 100%);
    color: #ffffff;
    font-weight: 600;
    font-size: 0.9rem;
    border-radius: 50px;
    text-decoration: none;
    transition: all 0.3s ease;
    box-shadow: 0 4px 20px rgba(255, 107, 53, 0.3);
}

.ghat-featured .btn-explore:hover {
    transform: translateX(5px);
    box-shadow: 0 6px 30px rgba(255, 107, 53, 0.4);
}

/* Right Side - Stacked Cards Grid */
.ghats-grid {
    display: flex;
    flex-direction: column;
    gap: 20px;
}

/* Glassmorphism Cards */
.ghat-card {
    display: grid;
    grid-template-columns: 140px 1fr;
    gap: 20px;
    background: rgba(30, 41, 59, 0.4);
    backdrop-filter: blur(20px);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 20px;
    padding: 20px;
    transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
    cursor: pointer;
    opacity: 0;
    transform: translateY(30px);
}

.ghat-card:nth-child(1) { animation: fadeUpCard 0.6s ease 0.2s forwards; }
.ghat-card:nth-child(2) { animation: fadeUpCard 0.6s ease 0.4s forwards; }
.ghat-card:nth-child(3) { animation: fadeUpCard 0.6s ease 0.6s forwards; }

@keyframes fadeUpCard {
    to {
        opacity: 1;
        transform: translateY(0);
    }
}

.ghat-card:hover {
    transform: translateY(-5px);
    background: rgba(30, 41, 59, 0.6);
    border-color: rgba(255, 107, 53, 0.4);
    box-shadow: 0 20px 40px rgba(0, 0, 0, 0.4), 0 0 30px rgba(255, 107, 53, 0.1);
}

.ghat-card-img {
    width: 140px;
    height: 100px;
    border-radius: 14px;
    overflow: hidden;
    flex-shrink: 0;
}

.ghat-card-img img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    transition: transform 0.5s ease;
}

.ghat-card:hover .ghat-card-img img {
    transform: scale(1.15);
}

.ghat-card-content {
    display: flex;
    flex-direction: column;
    justify-content: center;
}

.ghat-card-badge {
    display: inline-block;
    font-size: 0.65rem;
    font-weight: 700;
    letter-spacing: 2px;
    text-transform: uppercase;
    color: #ff6b35;
    margin-bottom: 8px;
}

.ghat-card h4 {
    font-size: 1.2rem;
    font-weight: 700;
    color: #ffffff;
    margin-bottom: 6px;
    letter-spacing: -0.3px;
}

.ghat-card p {
    font-size: 0.9rem;
    color: #94a3b8;
    line-height: 1.5;
}

/* CTA Button */
.ghats-cta {
    text-align: center;
    margin-top: 50px;
}

.ghats-cta .btn-ghats {
    display: inline-flex;
    align-items: center;
    gap: 12px;
    padding: 16px 36px;
    background: transparent;
    border: 2px solid rgba(255, 107, 53, 0.5);
    color: #ff6b35;
    font-weight: 600;
    font-size: 1rem;
    border-radius: 50px;
    text-decoration: none;
    transition: all 0.3s ease;
}

.ghats-cta .btn-ghats:hover {
    background: linear-gradient(135deg, #ff6b35 0%, #ff8c42 100%);
    border-color: transparent;
    color: #ffffff;
    transform: translateY(-3px);
    box-shadow: 0 10px 30px rgba(255, 107, 53, 0.3);
}

/* Responsive Design */
@media (max-width: 1024px) {
    .ghats-showcase {
        grid-template-columns: 1fr;
    }
    
    .ghat-featured {
        min-height: 400px;
    }
    
    .ghat-featured h3 {
        font-size: 1.6rem;
    }
}

@media (max-width: 768px) {
    .ghats-section {
        padding: 80px 0;
    }
    
    .ghat-featured {
        min-height: 350px;
    }
    
    .ghat-featured h3 {
        font-size: 1.4rem;
    }
    
    .ghat-card {
        grid-template-columns: 120px 1fr;
        padding: 16px;
    }
    
    .ghat-card-img {
        width: 120px;
        height: 90px;
    }
    
    .ghat-card h4 {
        font-size: 1.1rem;
    }
    
    .ghat-card p {
        font-size: 0.85rem;
    }
}

@media (max-width: 480px) {
    .ghat-featured {
        min-height: 300px;
    }
    
    .ghat-featured .featured-overlay {
        padding: 35px 25px 25px;
    }
    
    .ghat-featured h3 {
        font-size: 1.2rem;
    }
    
    .ghat-card {
        grid-template-columns: 1fr;
    }
    
    .ghat-card-img {
        width: 100%;
        height: 150px;
    }
}

/* ========================================
   TEMPLES SECTION - Premium Gallery Style
   ======================================== */
.temples-section {
    padding: 120px 0;
    background: linear-gradient(180deg, #0f172a 0%, #1e293b 50%, #020617 100%);
    position: relative;
    overflow: hidden;
}

.temples-section::before {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    height: 1px;
    background: linear-gradient(90deg, transparent 0%, rgba(255, 107, 53, 0.3) 50%, transparent 100%);
}

.temples-section .section-header {
    margin-bottom: 60px;
}

.temples-section .section-header h2 {
    font-size: clamp(2.2rem, 5vw, 3.2rem);
    font-weight: 800;
    color: #ffffff;
    margin-bottom: 16px;
    letter-spacing: -1px;
}

.temples-section .section-header p {
    color: #94a3b8;
    font-size: 1.1rem;
    max-width: 600px;
    margin: 0 auto;
}

/* Gallery Layout - 2 Column */
.temples-gallery {
    display: grid;
    grid-template-columns: 40% 60%;
    gap: 25px;
    align-items: stretch;
}

/* Featured Temple - Left Side */
.temple-featured {
    position: relative;
    border-radius: 24px;
    overflow: hidden;
    height: 100%;
    min-height: 520px;
    box-shadow: 0 25px 60px rgba(0, 0, 0, 0.5);
    border: 1px solid rgba(255, 255, 255, 0.1);
    cursor: pointer;
    opacity: 0;
    transform: translateY(40px);
    animation: fadeUpTemple 0.8s ease forwards;
}

.temple-featured:hover {
    transform: translateY(-8px);
    box-shadow: 0 35px 80px rgba(0, 0, 0, 0.6), 0 0 40px rgba(255, 107, 53, 0.15);
    border-color: rgba(255, 107, 53, 0.3);
}

.temple-featured img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    transition: transform 0.8s ease;
}

.temple-featured:hover img {
    transform: scale(1.1);
}

.temple-featured::after {
    content: '';
    position: absolute;
    inset: 0;
    background: linear-gradient(to top, rgba(2, 6, 23, 0.95) 0%, rgba(2, 6, 23, 0.5) 50%, rgba(2, 6, 23, 0.2) 100%);
    transition: background 0.4s ease;
}

.temple-featured:hover::after {
    background: linear-gradient(to top, rgba(2, 6, 23, 0.9) 0%, rgba(2, 6, 23, 0.4) 50%, rgba(2, 6, 23, 0.1) 100%);
}

.temple-featured-content {
    position: absolute;
    bottom: 0;
    left: 0;
    right: 0;
    padding: 45px 35px 35px;
    z-index: 2;
    color: #ffffff;
}

.temple-badge {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    padding: 8px 16px;
    background: rgba(255, 107, 53, 0.2);
    border: 1px solid rgba(255, 107, 53, 0.4);
    border-radius: 50px;
    font-size: 0.7rem;
    font-weight: 700;
    letter-spacing: 2px;
    text-transform: uppercase;
    color: #ff6b35;
    margin-bottom: 15px;
}

.temple-badge i {
    color: #fbbf24;
    font-size: 0.8rem;
}

.temple-featured-content h3 {
    font-size: 1.8rem;
    font-weight: 800;
    margin-bottom: 12px;
    color: #ffffff;
    letter-spacing: -0.5px;
}

.temple-featured-content p {
    font-size: 0.95rem;
    color: #cbd5e1;
    line-height: 1.6;
}



/* Gallery Grid - Right Side */
.temples-grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    grid-template-rows: 1fr 1fr;
    gap: 20px;
}

/* Gallery Cards - Image First Design */
.temple-gallery-card {
    position: relative;
    border-radius: 20px;
    overflow: hidden;
    cursor: pointer;
    box-shadow: 0 10px 30px rgba(0, 0, 0, 0.4);
    border: 1px solid rgba(255, 255, 255, 0.1);
    opacity: 0;
    transform: translateY(30px);
}

.temple-gallery-card:nth-child(1) { animation: fadeUpTemple 0.6s ease 0.2s forwards; }
.temple-gallery-card:nth-child(2) { animation: fadeUpTemple 0.6s ease 0.35s forwards; }
.temple-gallery-card:nth-child(3) { animation: fadeUpTemple 0.6s ease 0.5s forwards; }
.temple-gallery-card:nth-child(4) { animation: fadeUpTemple 0.6s ease 0.65s forwards; }

@keyframes fadeUpTemple {
    to {
        opacity: 1;
        transform: translateY(0);
    }
}

.temple-gallery-card::before {
    content: '';
    position: absolute;
    inset: 0;
    background: linear-gradient(to top, rgba(2, 6, 23, 0.9) 0%, rgba(2, 6, 23, 0.3) 50%, transparent 100%);
    z-index: 1;
    transition: background 0.4s ease;
}

.temple-gallery-card:hover::before {
    background: linear-gradient(to top, rgba(2, 6, 23, 0.85) 0%, rgba(255, 107, 53, 0.1) 60%, rgba(255, 107, 53, 0.05) 100%);
}

.temple-gallery-card img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    transition: transform 0.6s ease;
}

.temple-gallery-card:hover {
    transform: translateY(-5px);
    box-shadow: 0 20px 50px rgba(0, 0, 0, 0.5), 0 0 30px rgba(255, 107, 53, 0.1);
    border-color: rgba(255, 107, 53, 0.3);
}

.temple-gallery-card:hover img {
    transform: scale(1.12);
}

.temple-gallery-info {
    position: absolute;
    bottom: 0;
    left: 0;
    right: 0;
    padding: 25px 20px 20px;
    z-index: 2;
}

.temple-gallery-info h4 {
    font-size: 1.1rem;
    font-weight: 700;
    color: #ffffff;
    margin-bottom: 4px;
}

.temple-gallery-info p {
    font-size: 0.8rem;
    color: #94a3b8;
}

/* CTA Button */
.temples-cta {
    text-align: center;
    margin-top: 50px;
}

.temples-cta .btn-gallery {
    display: inline-flex;
    align-items: center;
    gap: 12px;
    padding: 16px 36px;
    background: transparent;
    border: 2px solid rgba(255, 107, 53, 0.5);
    color: #ff6b35;
    font-weight: 600;
    font-size: 1rem;
    border-radius: 50px;
    text-decoration: none;
    transition: all 0.3s ease;
}

.temples-cta .btn-gallery:hover {
    background: linear-gradient(135deg, #ff6b35 0%, #ff8c42 100%);
    border-color: transparent;
    color: #ffffff;
    transform: translateY(-3px);
    box-shadow: 0 10px 30px rgba(255, 107, 53, 0.3);
}

/* Responsive Design */
@media (max-width: 1024px) {
    .temples-gallery {
        grid-template-columns: 1fr;
    }
    
    .temple-featured {
        min-height: 400px;
    }
    
    .temple-featured-content h3 {
        font-size: 1.5rem;
    }
}

@media (max-width: 768px) {
    .temples-section {
        padding: 80px 0;
    }
    
    .temples-grid {
        grid-template-columns: 1fr;
        gap: 15px;
    }
    
    .temple-gallery-card {
        min-height: 200px;
    }
    
    .temple-featured {
        min-height: 350px;
    }
}

@media (max-width: 480px) {
    .temple-featured {
        min-height: 300px;
    }
    
    .temple-featured-content {
        padding: 35px 25px 25px;
    }
    
    .temple-featured-content h3 {
        font-size: 1.3rem;
    }
}

/* ========================================
   EXPERIENCE SECTION - Premium Glassmorphism Design
   ======================================== */
.experience-section {
    position: relative;
    padding: 120px 0;
    overflow: hidden;
    min-height: 800px;
    display: flex;
    align-items: center;
}

.experience-bg {
    position: absolute;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    background: linear-gradient(135deg, #0a0f1c 0%, #0f172a 40%, #1a2438 70%, #0f172a 100%);
    z-index: 1;
}

.experience-bg::before {
    content: '';
    position: absolute;
    top: -50%;
    right: -20%;
    width: 800px;
    height: 800px;
    background: radial-gradient(circle, rgba(255, 107, 53, 0.08) 0%, transparent 70%);
    border-radius: 50%;
    pointer-events: none;
}

.experience-bg::after {
    content: '';
    position: absolute;
    bottom: -30%;
    left: -10%;
    width: 600px;
    height: 600px;
    background: radial-gradient(circle, rgba(255, 140, 66, 0.06) 0%, transparent 70%);
    border-radius: 50%;
    pointer-events: none;
}

.experience-overlay {
    position: absolute;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    background: 
        linear-gradient(180deg, transparent 0%, rgba(10, 15, 28, 0.4) 100%),
        url("data:image/svg+xml,%3Csvg viewBox='0 0 400 400' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='noiseFilter'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='4' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23noiseFilter)'/%3E%3C/svg%3E");
    opacity: 0.03;
    z-index: 2;
    pointer-events: none;
}

.experience-content {
    position: relative;
    z-index: 3;
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 80px;
    align-items: center;
}

.experience-text {
    max-width: 560px;
}

.section-tag-premium {
    display: inline-flex;
    align-items: center;
    gap: 10px;
    font-size: 0.85rem;
    font-weight: 700;
    letter-spacing: 3px;
    text-transform: uppercase;
    color: #ff6b35;
    margin-bottom: 20px;
    padding: 10px 20px;
    background: rgba(255, 107, 53, 0.1);
    border: 1px solid rgba(255, 107, 53, 0.2);
    border-radius: 50px;
    backdrop-filter: blur(10px);
}

.section-tag-premium i {
    font-size: 0.9rem;
    color: #ff8c42;
}

.experience-title {
    font-size: clamp(2.2rem, 4vw, 3.2rem);
    font-weight: 800;
    color: #ffffff;
    margin-bottom: 20px;
    line-height: 1.2;
    background: linear-gradient(135deg, #ffffff 0%, #e2e8f0 50%, #cbd5e1 100%);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    background-clip: text;
}

.experience-subtitle {
    color: #94a3b8;
    font-size: 1.1rem;
    margin-bottom: 45px;
    line-height: 1.8;
    max-width: 520px;
}

/* Feature Cards Grid */
.features-grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 20px;
    margin-bottom: 45px;
}

.feature-card {
    display: flex;
    align-items: flex-start;
    gap: 16px;
    padding: 22px 20px;
    background: linear-gradient(135deg, rgba(30, 41, 59, 0.6) 0%, rgba(15, 23, 42, 0.4) 100%);
    border: 1px solid rgba(255, 255, 255, 0.08);
    border-radius: 16px;
    backdrop-filter: blur(20px);
    transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
    position: relative;
    overflow: hidden;
}

.feature-card::before {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    height: 1px;
    background: linear-gradient(90deg, transparent, rgba(255, 107, 53, 0.5), transparent);
    opacity: 0;
    transition: opacity 0.4s ease;
}

.feature-card:hover {
    transform: translateY(-8px);
    background: linear-gradient(135deg, rgba(30, 41, 59, 0.8) 0%, rgba(15, 23, 42, 0.6) 100%);
    border-color: rgba(255, 107, 53, 0.3);
    box-shadow: 
        0 20px 40px rgba(0, 0, 0, 0.3),
        0 0 40px rgba(255, 107, 53, 0.1),
        inset 0 1px 0 rgba(255, 255, 255, 0.1);
}

.feature-card:hover::before {
    opacity: 1;
}

.feature-card-icon {
    position: relative;
    width: 50px;
    height: 50px;
    display: flex;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
}

.icon-glow {
    position: absolute;
    width: 100%;
    height: 100%;
    background: linear-gradient(135deg, #ff6b35 0%, #ff8c42 100%);
    border-radius: 12px;
    opacity: 0.2;
    filter: blur(8px);
    transition: all 0.4s ease;
}

.feature-card:hover .icon-glow {
    opacity: 0.4;
    filter: blur(12px);
    transform: scale(1.2);
}

.feature-card-icon i {
    position: relative;
    z-index: 1;
    font-size: 1.4rem;
    color: #ff6b35;
    transition: all 0.3s ease;
}

.feature-card:hover .feature-card-icon i {
    color: #ff8c42;
    transform: scale(1.1);
}

.feature-card-content h4 {
    font-size: 1rem;
    font-weight: 700;
    color: #ffffff;
    margin-bottom: 6px;
    transition: color 0.3s ease;
}

.feature-card:hover .feature-card-content h4 {
    color: #ff6b35;
}

.feature-card-content p {
    font-size: 0.85rem;
    color: #94a3b8;
    line-height: 1.6;
}

/* Premium CTA Button */
.btn-premium {
    display: inline-flex;
    align-items: center;
    gap: 12px;
    padding: 18px 36px;
    background: linear-gradient(135deg, #ff6b35 0%, #ff8c42 100%);
    color: #ffffff;
    font-weight: 700;
    font-size: 1.05rem;
    border-radius: 50px;
    border: none;
    cursor: pointer;
    text-decoration: none;
    transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
    box-shadow: 
        0 8px 25px rgba(255, 107, 53, 0.35),
        0 0 0 1px rgba(255, 255, 255, 0.1) inset;
    position: relative;
    overflow: hidden;
}

.btn-premium::before {
    content: '';
    position: absolute;
    top: 0;
    left: -100%;
    width: 100%;
    height: 100%;
    background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.2), transparent);
    transition: left 0.5s ease;
}

.btn-premium:hover {
    transform: translateY(-4px);
    box-shadow: 
        0 15px 35px rgba(255, 107, 53, 0.45),
        0 0 0 1px rgba(255, 255, 255, 0.15) inset,
        0 0 30px rgba(255, 140, 66, 0.2);
}

.btn-premium:hover::before {
    left: 100%;
}

.btn-premium i {
    transition: transform 0.3s ease;
}

.btn-premium:hover i {
    transform: translateX(6px);
}

/* Visual Side */
.experience-visual {
    position: relative;
    display: flex;
    flex-direction: column;
    align-items: center;
}

.visual-frame {
    position: relative;
    width: 100%;
    max-width: 480px;
    aspect-ratio: 4/5;
    border-radius: 24px;
    overflow: hidden;
}

.frame-border {
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    bottom: 0;
    border: 1px solid rgba(255, 107, 53, 0.3);
    border-radius: 24px;
    z-index: 2;
    pointer-events: none;
    box-shadow: 
        inset 0 0 60px rgba(255, 107, 53, 0.1),
        0 0 0 1px rgba(255, 255, 255, 0.05);
}

.visual-frame img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    border-radius: 24px;
    transition: transform 0.6s cubic-bezier(0.4, 0, 0.2, 1);
}

.visual-frame:hover img {
    transform: scale(1.05);
}

.visual-glow {
    position: absolute;
    bottom: -50px;
    left: 50%;
    transform: translateX(-50%);
    width: 80%;
    height: 100px;
    background: radial-gradient(ellipse, rgba(255, 107, 53, 0.3) 0%, transparent 70%);
    z-index: -1;
    pointer-events: none;
}

/* Stats Card */
.stats-card {
    position: absolute;
    bottom: -30px;
    left: 50%;
    transform: translateX(-50%);
    display: flex;
    align-items: center;
    gap: 0;
    background: linear-gradient(135deg, rgba(30, 41, 59, 0.95) 0%, rgba(15, 23, 42, 0.95) 100%);
    padding: 25px 35px;
    border-radius: 20px;
    border: 1px solid rgba(255, 107, 53, 0.2);
    backdrop-filter: blur(20px);
    box-shadow: 
        0 20px 60px rgba(0, 0, 0, 0.5),
        0 0 0 1px rgba(255, 255, 255, 0.05) inset;
    z-index: 10;
}

.stat-item {
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: 0 25px;
    text-align: center;
}

.stat-number {
    font-size: 2rem;
    font-weight: 800;
    color: #ff6b35;
    line-height: 1;
}

.stat-suffix {
    font-size: 1rem;
    font-weight: 700;
    color: #ff8c42;
    margin-left: 2px;
}

.stat-label {
    font-size: 0.8rem;
    color: #94a3b8;
    font-weight: 500;
    margin-top: 6px;
    letter-spacing: 0.5px;
}

.stat-divider {
    width: 1px;
    height: 40px;
    background: linear-gradient(180deg, transparent, rgba(255, 107, 53, 0.3), transparent);
}

/* Responsive Design */
@media (max-width: 1024px) {
    .experience-content {
        gap: 50px;
    }
    
    .features-grid {
        grid-template-columns: 1fr;
        gap: 15px;
    }
    
    .visual-frame {
        max-width: 400px;
    }
}

@media (max-width: 768px) {
    .experience-section {
        padding: 80px 0 120px;
    }
    
    .experience-content {
        grid-template-columns: 1fr;
        gap: 60px;
    }
    
    .experience-text {
        max-width: 100%;
        text-align: center;
    }
    
    .section-tag-premium {
        margin: 0 auto 20px;
    }
    
    .experience-subtitle {
        margin: 0 auto 40px;
    }
    
    .features-grid {
        max-width: 500px;
        margin: 0 auto 40px;
    }
    
    .btn-premium {
        margin: 0 auto;
    }
    
    .stats-card {
        position: relative;
        bottom: auto;
        margin-top: 30px;
        padding: 20px 25px;
        flex-wrap: wrap;
        justify-content: center;
        gap: 15px;
    }
    
    .stat-divider {
        display: none;
    }
    
    .stat-item {
        padding: 10px 20px;
        min-width: 100px;
    }
}

@media (max-width: 480px) {
    .experience-title {
        font-size: 1.8rem;
    }
    
    .experience-subtitle {
        font-size: 1rem;
    }
    
    .feature-card {
        padding: 18px 16px;
    }
    
    .visual-frame {
        max-width: 320px;
    }
    
    .stats-card {
        border-radius: 16px;
        padding: 18px 20px;
    }
    
    .stat-number {
        font-size: 1.6rem;
    }
    
    .btn-premium {
        padding: 16px 28px;
        font-size: 0.95rem;
    }
}

.main-footer {
    background: linear-gradient(180deg, #0f172a 0%, #020617 100%);
    color: var(--light);
    padding: 70px 0 30px;
    border-top: 1px solid rgba(255, 255, 255, 0.1);
}

.footer-grid {
    display: grid;
    grid-template-columns: 2fr 1fr 1fr 1.5fr;
    gap: 50px;
    margin-bottom: 50px;
}

.footer-logo {
    display: flex;
    align-items: center;
    gap: 10px;
    font-weight: 800;
    font-size: 1.5rem;
    color: #ffffff;
    margin-bottom: 20px;
}

.footer-logo i {
    color: #ff6b35;
    font-size: 1.8rem;
}

.footer-brand > p {
    color: #94a3b8;
    font-size: 0.95rem;
    line-height: 1.7;
    margin-bottom: 25px;
}

.social-links {
    display: flex;
    gap: 15px;
}

.social-links a {
    width: 40px;
    height: 40px;
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.1);
    display: flex;
    align-items: center;
    justify-content: center;
    color: #ffffff;
    transition: var(--transition);
    border: 1px solid rgba(255, 255, 255, 0.1);
}

.social-links a:hover {
    background: linear-gradient(135deg, #ff6b35 0%, #ff8c42 100%);
    border-color: transparent;
    transform: translateY(-3px);
}

.footer-links h4,
.footer-contact h4 {
    font-size: 1.1rem;
    font-weight: 700;
    margin-bottom: 25px;
    color: #ffffff;
}

.footer-links ul {
    list-style: none;
}

.footer-links li {
    margin-bottom: 12px;
}

.footer-links a {
    color: #94a3b8;
    font-size: 0.95rem;
    transition: var(--transition);
}

.footer-links a:hover {
    color: #ff6b35;
    padding-left: 5px;
}

.footer-contact p {
    color: #94a3b8;
    font-size: 0.95rem;
    margin-bottom: 15px;
    display: flex;
    align-items: flex-start;
    gap: 10px;
}

.footer-contact i {
    color: #ff6b35;
    margin-top: 3px;
}

.footer-bottom {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding-top: 30px;
    border-top: 1px solid rgba(255, 255, 255, 0.1);
}

.footer-bottom p {
    color: #64748b;
    font-size: 0.9rem;
}

.footer-legal {
    display: flex;
    gap: 25px;
}

.footer-legal a {
    color: #64748b;
    font-size: 0.9rem;
}

.footer-legal a:hover {
    color: #ff6b35;
}

/* ========================================
   RESPONSIVE DESIGN
   ======================================== */
@media (max-width: 1024px) {
    .packages-grid,
    .temples-carousel {
        grid-template-columns: repeat(2, 1fr);
    }

    .ghats-showcase {
        grid-template-columns: 1fr;
    }

    .ghat-card.large {
        grid-row: auto;
        min-height: 350px;
    }

    .footer-grid {
        grid-template-columns: 1fr 1fr;
    }
}

@media (max-width: 768px) {
    .nav-links {
        display: none;
    }

    .mobile-toggle {
        display: block;
    }

    .nav-wrapper {
        padding: 0 20px;
    }

    .packages-grid,
    .temples-carousel,
    .ghats-grid {
        grid-template-columns: 1fr;
    }

    .experience-content {
        grid-template-columns: 1fr;
        gap: 40px;
    }

    .experience-stats {
        position: relative;
        bottom: auto;
        left: auto;
        transform: none;
        margin-top: 20px;
        flex-wrap: wrap;
        justify-content: center;
    }

    .footer-grid {
        grid-template-columns: 1fr;
        gap: 40px;
    }

    .footer-bottom {
        flex-direction: column;
        gap: 20px;
        text-align: center;
    }

    .btn-primary {
        width: 100%;
        justify-content: center;
    }
}

@media (max-width: 480px) {
    .container {
        padding: 0 15px;
    }

    .featured-packages,
    .ghats-section,
    .temples-section,
    .experience-section {
        padding: 60px 0;
    }

    .slide-content h1 {
        font-size: 2rem;
    }

    .experience-text h2 {
        font-size: 1.8rem;
    }

    .stat-number {
        font-size: 1.4rem;
    }
}
/* ========================================
   USER MENU - Profile Icon & Dropdown
   ======================================== */
.user-menu {
    position: relative;
}

.user-btn {
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 10px 20px;
    background: rgba(255, 255, 255, 0.1);
    border: 1px solid rgba(255, 255, 255, 0.2);
    border-radius: 30px;
    color: #ffffff;
    font-family: 'Poppins', sans-serif;
    font-size: 0.85rem;
    font-weight: 500;
    cursor: pointer;
    transition: all 0.3s ease;
    text-decoration: none;
}

.user-btn:hover {
    background: linear-gradient(135deg, #ff6b35 0%, #ff8c42 100%);
    border-color: #ff6b35;
}

.user-btn i {
    font-size: 1.2rem;
}

.user-dropdown {
    position: absolute;
    top: 100%;
    right: 0;
    margin-top: 10px;
    background: rgba(30, 41, 59, 0.98);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 12px;
    padding: 10px 0;
    min-width: 200px;
    box-shadow: 0 10px 30px rgba(0, 0, 0, 0.4);
    display: none;
    z-index: 1000;
}

.user-dropdown.active {
    display: block;
}

.user-dropdown a {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 12px 20px;
    color: rgba(255, 255, 255, 0.9);
    text-decoration: none;
    font-size: 0.9rem;
    transition: all 0.3s ease;
    font-family: 'Poppins', sans-serif;
}

.user-dropdown a:hover {
    background: rgba(255, 107, 53, 0.15);
    color: #ff6b35;
}

.user-dropdown a i {
    width: 20px;
    text-align: center;
}

/* Profile icon in hero nav */
.hero-nav .user-menu {
    margin-left: 20px;
}

.hero-nav .user-btn {
    padding: 8px 16px;
    background: rgba(255, 107, 53, 0.2);
    border-color: rgba(255, 107, 53, 0.4);
}

.hero-nav .user-btn:hover {
    background: linear-gradient(135deg, #ff6b35 0%, #ff8c42 100%);
}

/* Mobile user menu */
.mobile-links .user-menu-mobile {
    display: flex;
    flex-direction: column;
    gap: 10px;
}

.mobile-links .user-menu-mobile a {
    color: #ff6b35;
}

/* Hide login button on mobile when logged in */
@media (max-width: 1024px) {
    .user-dropdown {
        position: fixed;
        top: 70px;
        right: 20px;
        left: auto;
        margin-top: 0;
    }
}

    </style>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@300;400;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>
    <!-- Navigation -->
    <nav class="new-navbar">
        <div class="nav-line"></div>
        <div class="nav-container">
            <!-- Left Menu -->
            <div class="nav-left">
                <a href="home.jsp" class="nav-item">HOME</a>
                <a href="pages/packages.jsp" class="nav-item">Packages</a>
            </div>
            
            <!-- Center Badge -->
            <div class="nav-center">
                <a href="index.jsp">
                    <div class="nav-badge">VARANASI</div>
                </a>
            </div>
            
            <!-- Right Menu -->
            <div class="nav-right">
                <a href="about.html" class="nav-item">ABOUT</a>
                <% if (isLoggedIn) { %>
                <div class="user-menu">
                    <button class="user-btn" onclick="toggleDropdown('userDropdown1')">
                        <i class="fas fa-user-circle"></i>
                        <span><%= userName %></span>
                        <i class="fas fa-chevron-down"></i>
                    </button>
                    <div class="user-dropdown" id="userDropdown1">
                        <a href="pages/profile.jsp">
                            <i class="fas fa-user"></i> My Profile
                        </a>
                        <a href="pages/my-bookings.jsp">
                            <i class="fas fa-calendar-check"></i> My Bookings
                        </a>
                        <a href="auth/logout.jsp">
                            <i class="fas fa-sign-out-alt"></i> Logout
                        </a>
                    </div>
                </div>
                <% } else { %>
                <a href="auth/login.jsp" class="nav-item">LOGIN</a>
                <% } %>
            </div>
            
            <!-- Mobile Toggle -->
            <button class="mobile-toggle" onclick="toggleMobileNav()">
                <i class="fas fa-bars"></i>
            </button>
        </div>
    </nav>

    <!-- Mobile Navigation -->
    <div class="mobile-nav" id="mobileNav">
        <button class="mobile-close" onclick="toggleMobileNav()">
            <i class="fas fa-times"></i>
        </button>
        <ul class="mobile-links">
            <li><a href="home.jsp">HOME</a></li>
            <li><a href="pages/packages.jsp">Packages</a></li>
            <li><a href="about.html">ABOUT</a></li>
            <% if (isLoggedIn) { %>
            <li><a href="pages/profile.jsp"><i class="fas fa-user-circle"></i> <%= userName %></a></li>
            <li><a href="auth/logout.jsp"><i class="fas fa-sign-out-alt"></i> Logout</a></li>
            <% } else { %>
            <li><a href="auth/login.jsp">LOGIN</a></li>
            <% } %>
        </ul>
    </div>

    <!-- Split-Screen Hero Section - Premium Animated -->
    <section class="split-hero" id="splitHero">
        <!-- Background Layers -->
        <div class="hero-bg-layer">
            <div class="hero-bg-slide active" data-slide="0">
                <img src="images/img/assi ghat.jpg" alt="Assi Ghat Varanasi">
            </div>
            <div class="hero-bg-slide" data-slide="1">
                <img src="images/img/Kashi Vishwanath Temple.jpg" alt="Kashi Vishwanath Temple">
            </div>
            <div class="hero-bg-slide" data-slide="2">
                <img src="images/img/Sarnath.jpg" alt="Sarnath Dhamekh Stupa">
            </div>
            <div class="hero-bg-slide" data-slide="3">
                <img src="images/img/Namo Ghat.jpg" alt="Namo Ghat Varanasi">
            </div>
            <div class="hero-bg-slide" data-slide="4">
                <img src="images/img/Ramnagar Fort.jpg" alt="Ramnagar Fort Varanasi">
            </div>
            <div class="hero-bg-slide" data-slide="5">
                <img src="images/img/New Vishwanath Temple - BHU Varanasi.jpg" alt="BHU New Vishwanath Temple">
            </div>
            <div class="hero-bg-slide" data-slide="6">
                <img src="images/img/assi ghat.jpg" alt="Varanasi Sunrise">
            </div>
        </div>

        <!-- Overlay -->
        <div class="hero-overlay-split"></div>

        <!-- Top Navbar -->
        <div class="hero-top-split">
            <a href="index.jsp" class="hero-logo-split">VARA<span>NASI.</span></a>
            <nav class="hero-nav-split">
                <a href="home.jsp" class="nav-link-split">Home</a>
                <a href="pages/packages.jsp" class="nav-link-split">Packages</a>
                <a href="pages/gallery.jsp" class="nav-link-split">Gallery</a>
                <a href="about.html" class="nav-link-split">About</a>
            </nav>
            <% if (!isLoggedIn) { %>
            <a href="auth/login.jsp" class="nav-login-split">Login</a>
            <% } else { %>
            <div class="user-menu">
                <button class="user-btn" onclick="toggleDropdown('userDropdownHero')">
                    <i class="fas fa-user-circle"></i>
                    <span><%= userName %></span>
                    <i class="fas fa-chevron-down"></i>
                </button>
                <div class="user-dropdown" id="userDropdownHero">
                    <a href="pages/profile.jsp"><i class="fas fa-user"></i> My Profile</a>
                    <a href="pages/my-bookings.jsp"><i class="fas fa-calendar-check"></i> My Bookings</a>
                    <a href="auth/logout.jsp"><i class="fas fa-sign-out-alt"></i> Logout</a>
                </div>
            </div>
            <% } %>
            <button class="menu-btn-split" onclick="toggleMenuSplit()">
                <i class="fas fa-bars"></i>
            </button>
        </div>

        <!-- Hero Content - Split Layout -->
        <div class="hero-content-split">
            <!-- LEFT SIDE - Dynamic Text -->
            <div class="hero-left">
                <div class="hero-text-container">
                    <span class="hero-small-text" id="heroSmallText">TRAVEL / LET'S</span>
                    <div class="hero-title-wrapper">
                        <h1 class="hero-title-split animate-in" id="heroTitleSplit">
                            EXPLORE <span class="highlight">VARANASI</span>
                        </h1>
                    </div>
                    <p class="hero-desc-split animate-in" id="heroDescSplit">
                        Witness the divine evening Ganga Aarti at Dashashwamedh Ghat, where thousands gather to celebrate the holy Ganges with lamps, chants, and spiritual devotion.
                    </p>
                    <a href="#packages" class="hero-cta-split animate-in" id="heroCtaSplit">
                        Explore <i class="fas fa-arrow-right"></i>
                    </a>
                </div>
            </div>

            <!-- RIGHT SIDE - Card Slider -->
            <div class="hero-right">
                <div class="hero-cards-container">
                    <div class="hero-cards-track" id="heroCardsTrack">
                        <!-- Card 1 - Assi Ghat -->
                        <div class="hero-card position-center" data-card="0">
                            <img src="images/img/assi ghat.jpg" alt="Assi Ghat Varanasi">
                            <div class="hero-card-content">
                                <h3 class="hero-card-title">Assi Ghat</h3>
                                <p class="hero-card-subtitle">Serene Morning Aarti & Ganga Views</p>
                            </div>
                        </div>
                        <!-- Card 2 - Kashi Vishwanath -->
                        <div class="hero-card position-right" data-card="1">
                            <img src="images/img/Kashi Vishwanath Temple.jpg" alt="Kashi Vishwanath Temple">
                            <div class="hero-card-content">
                                <h3 class="hero-card-title">Kashi Vishwanath</h3>
                                <p class="hero-card-subtitle">Sacred Jyotirlinga Temple</p>
                            </div>
                        </div>
                        <!-- Card 3 - Sarnath -->
                        <div class="hero-card position-hidden" data-card="2">
                            <img src="images/img/Sarnath.jpg" alt="Sarnath Dhamekh Stupa">
                            <div class="hero-card-content">
                                <h3 class="hero-card-title">Sarnath</h3>
                                <p class="hero-card-subtitle">Buddha's First Sermon Site</p>
                            </div>
                        </div>
                        <!-- Card 4 - Namo Ghat -->
                        <div class="hero-card position-hidden" data-card="3">
                            <img src="images/img/Namo Ghat.jpg" alt="Namo Ghat Varanasi">
                            <div class="hero-card-content">
                                <h3 class="hero-card-title">Namo Ghat</h3>
                                <p class="hero-card-subtitle">Modern Ghat with Light Shows</p>
                            </div>
                        </div>
                        <!-- Card 5 - Ramnagar Fort -->
                        <div class="hero-card position-hidden" data-card="4">
                            <img src="images/img/Ramnagar Fort.jpg" alt="Ramnagar Fort Varanasi">
                            <div class="hero-card-content">
                                <h3 class="hero-card-title">Ramnagar Fort</h3>
                                <p class="hero-card-subtitle">18th Century Heritage Palace</p>
                            </div>
                        </div>
                        <!-- Card 6 - BHU Temple -->
                        <div class="hero-card position-hidden" data-card="5">
                            <img src="images/img/New Vishwanath Temple - BHU Varanasi.jpg" alt="BHU New Vishwanath Temple">
                            <div class="hero-card-content">
                                <h3 class="hero-card-title">BHU Temple</h3>
                                <p class="hero-card-subtitle">New Vishwanath Temple Campus</p>
                            </div>
                        </div>
                        <!-- Card 7 - Ganga Aarti -->
                        <div class="hero-card position-hidden" data-card="6">
                            <img src="images/img/Ganga Aarti.jpg" alt="Ganga Aarti Varanasi">
                            <div class="hero-card-content">
                                <h3 class="hero-card-title">Ganga Aarti</h3>
                                <p class="hero-card-subtitle">Evening Prayer Ceremony</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Navigation Controls -->
        <div class="hero-nav-controls">
            <div class="hero-arrows">
                <button class="hero-arrow-split" onclick="changeSlideSplit(-1)" aria-label="Previous">
                    <i class="fas fa-chevron-left"></i>
                </button>
                <button class="hero-arrow-split" onclick="changeSlideSplit(1)" aria-label="Next">
                    <i class="fas fa-chevron-right"></i>
                </button>
            </div>
            <div class="hero-dots-split">
                <span class="dot-split active" onclick="goToSlideSplit(0)"></span>
                <span class="dot-split" onclick="goToSlideSplit(1)"></span>
                <span class="dot-split" onclick="goToSlideSplit(2)"></span>
                <span class="dot-split" onclick="goToSlideSplit(3)"></span>
                <span class="dot-split" onclick="goToSlideSplit(4)"></span>
                <span class="dot-split" onclick="goToSlideSplit(5)"></span>
                <span class="dot-split" onclick="goToSlideSplit(6)"></span>
            </div>
            <div class="slide-counter">
                <span class="current" id="slideCurrent">01</span> / <span id="slideTotal">07</span>
            </div>
        </div>

    </section>

    <!-- Menu Overlay -->
    <div class="menu-overlay-split" id="menuOverlaySplit" onclick="toggleMenuSplit()"></div>

    <!-- Mobile Menu -->
    <div class="mobile-menu-split" id="mobileMenuSplit">
        <button class="menu-close-split" onclick="toggleMenuSplit()">
            <i class="fas fa-times"></i>
        </button>
        <ul class="menu-links-split">
            <li><a href="home.jsp" onclick="toggleMenuSplit()">Home</a></li>
            <li><a href="packages.jsp" onclick="toggleMenuSplit()">Packages</a></li>
            <li><a href="about.html" onclick="toggleMenuSplit()">About</a></li>
            <% if (isLoggedIn) { %>
            <li><a href="profile.jsp" onclick="toggleMenuSplit()"><i class="fas fa-user-circle"></i> <%= userName %></a></li>
            <li><a href="logout.jsp" onclick="toggleMenuSplit()">Logout</a></li>
            <% } else { %>
            <li><a href="login.jsp" onclick="toggleMenuSplit()">Login</a></li>
            <li><a href="register.jsp" onclick="toggleMenuSplit()">Register</a></li>
            <% } %>
        </ul>
    </div>

    <!-- Featured Packages -->
    <section id="packages" class="featured-packages">
        <div class="container">
            <div class="section-header">
                <span class="section-tag">Curated Experiences</span>
                <h2>Popular Travel Packages</h2>
                <p>Discover our handpicked packages combining ghats, temples, and authentic experiences</p>
            </div>
            
            <div class="packages-grid">
                <% 
                // Fetch top 3 featured packages from database
                Connection conn = null;
                PreparedStatement pstmt = null;
                ResultSet rs = null;
                int pkgCount = 0;
                
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    String url = "jdbc:mysql://localhost:3306/varanasi_travel?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
                    conn = DriverManager.getConnection(url, "root", "");
                    
                    String sql = "SELECT * FROM packages WHERE is_active = TRUE AND is_featured = TRUE ORDER BY rating DESC, review_count DESC LIMIT 3";
                    pstmt = conn.prepareStatement(sql);
                    rs = pstmt.executeQuery();
                    
                    while (rs.next()) {
                        pkgCount++;
                        int pkgId = rs.getInt("id");
                        String pkgName = rs.getString("name");
                        String pkgDesc = rs.getString("description");
                        String pkgImage = rs.getString("image_url");
                        if (pkgImage == null || pkgImage.isEmpty()) {
                            pkgImage = "https://images.unsplash.com/photo-1561361058-c24cecae35ca?w=600&q=80";
                        }
                        double pkgPrice = rs.getDouble("price");
                        String pkgCategory = rs.getString("category");
                        String includes = rs.getString("includes");
                        boolean isFeatured = rs.getBoolean("is_featured");
                        
                        // Parse first 3 includes
                        String[] includeItems = includes != null ? includes.split(",") : new String[0];
                %>
                <div class="package-card <%= isFeatured && pkgCount == 1 ? "featured" : "" %>">
                    <div class="card-image">
                        <img src="<%= pkgImage %>" alt="<%= pkgName %>" crossorigin="anonymous">
                        <% if (isFeatured && pkgCount == 1) { %>
                        <div class="card-badge">Most Popular</div>
                        <% } else { %>
                        <div class="card-badge"><%= pkgCategory %></div>
                        <% } %>
                    </div>
                    <div class="card-content">
                        <h3><%= pkgName %></h3>
                        <p class="card-desc"><%= pkgDesc.length() > 80 ? pkgDesc.substring(0, 80) + "..." : pkgDesc %></p>
                        <div class="card-includes">
                            <% for (int i = 0; i < Math.min(3, includeItems.length); i++) { %>
                            <span><i class="fas fa-check"></i> <%= includeItems[i].trim() %></span>
                            <% } %>
                        </div>
                        <div class="card-footer">
                            <div class="price">
                                <span class="currency">₹</span>
                                <span class="amount"><%= String.format("%,.0f", pkgPrice) %></span>
                                <span class="per">/person</span>
                            </div>
                            <a href="booking.jsp?package_id=<%= pkgId %>" class="btn-book">Book Now</a>
                        </div>
                    </div>
                </div>
                <% 
                    }
                } catch (Exception e) {
                    // Silently handle error
                } finally {
                    try { if (rs != null) rs.close(); } catch (Exception e) {}
                    try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
                    if (conn != null) {
                        try { conn.close(); } catch (Exception e) {}
                    }
                }
                
                // If no packages found, show message
                if (pkgCount == 0) {
                %>
                <div style="text-align: center; grid-column: 1/-1; padding: 40px;">
                    <p>No packages available at the moment.</p>
                </div>
                <% } %>
            </div>

            <div class="section-footer">
                <a href="packages.jsp" class="btn-outline">View All Packages <i class="fas fa-arrow-right"></i></a>
            </div>
        </div>
    </section>

    <!-- Premium Ghats Section -->
    <section class="ghats-section" id="ghats">
        <div class="container">
            <div class="section-header">
                <span class="section-tag">Sacred Riverfront</span>
                <h2>Iconic Ghats</h2>
                <p>84 ghats lining the holy Ganges, each with its own story and spiritual significance</p>
            </div>

            <div class="ghats-showcase">
                <!-- Left Side - Featured Large Card -->
                <div class="ghat-featured">
                    <img src="images/img/Ganga Aarti.jpg" alt="Dashashwamedh Ghat">
                    <div class="featured-overlay">
                        <span class="featured-badge">Featured</span>
                        <h3>Dashashwamedh Ghat</h3>
                        <p>The main ghat, known for spectacular Ganga Aarti every evening with thousands of lamps floating on the sacred river.</p>
                        <a href="package-detail.jsp?id=1" class="btn-explore">Explore <i class="fas fa-arrow-right"></i></a>
                    </div>
                </div>

                <!-- Right Side - Stacked Cards -->
                <div class="ghats-grid">
                    <div class="ghat-card">
                        <div class="ghat-card-img">
                            <img src="images/img/assi ghat.jpg" alt="Assi Ghat">
                        </div>
                        <div class="ghat-card-content">
                            <span class="ghat-card-badge">Spiritual</span>
                            <h4>Assi Ghat</h4>
                            <p>Favorite among students and spiritual seekers for morning rituals</p>
                        </div>
                    </div>

                    <div class="ghat-card">
                        <div class="ghat-card-img">
                            <img src="images/img/Great manikarnika ghat.jpg" alt="Manikarnika Ghat">
                        </div>
                        <div class="ghat-card-content">
                            <span class="ghat-card-badge">Cultural</span>
                            <h4>Manikarnika Ghat</h4>
                            <p>The sacred cremation ghat, gateway to liberation</p>
                        </div>
                    </div>

                    <div class="ghat-card">
                        <div class="ghat-card-img">
                            <img src="images/img/Panchganga Ghat.jpg" alt="Panchganga Ghat">
                        </div>
                        <div class="ghat-card-content">
                            <span class="ghat-card-badge">Spiritual</span>
                            <h4>Panchganga Ghat</h4>
                            <p>Where five sacred rivers are believed to converge</p>
                        </div>
                    </div>
                </div>
            </div>

            <div class="ghats-cta">
                <a href="packages.jsp" class="btn-ghats">Explore All Ghats <i class="fas fa-arrow-right"></i></a>
            </div>
        </div>
    </section>

    <!-- Premium Temples Gallery Section -->
    <section class="temples-section" id="temples">
        <div class="container">
            <div class="section-header">
                <span class="section-tag">Sacred Shrines</span>
                <h2>Ancient Temples</h2>
                <p>Discover magnificent temples that have stood for centuries, witness to countless prayers</p>
            </div>

            <div class="temples-gallery">
                <!-- Left Side - Featured Temple -->
                <div class="temple-featured" onclick="window.location.href='package-detail.jsp?id=3'">
                    <img src="images/img/Kashi Vishwanath Temple.jpg" alt="Kashi Vishwanath Temple">
                    <div class="temple-featured-content">
                        <span class="temple-badge"><i class="fas fa-star"></i> Jyotirlinga</span>
                        <h3>Kashi Vishwanath Temple</h3>
                        <p>One of the 12 Jyotirlingas, this sacred Shiva temple attracts millions of devotees seeking spiritual liberation.</p>
                    </div>
                </div>

                <!-- Right Side - Gallery Grid -->
                <div class="temples-grid">
                    <div class="temple-gallery-card" onclick="window.location.href='package-detail.jsp?id=4'">
                        <img src="images/img/Sankat Mochan Temple.jpg" alt="Sankat Mochan Temple">
                        <div class="temple-gallery-info">
                            <h4>Sankat Mochan Temple</h4>
                            <p>Dedicated to Lord Hanuman</p>
                        </div>
                    </div>

                    <!-- <div class="temple-gallery-card" onclick="window.location.href='package-detail.jsp?id=5'">
                        <img src="images/img/Durga Temple.jpg" alt="Durga Temple">
                        <div class="temple-gallery-info">
                            <h4>Durga Temple</h4>
                            <p>The famous Monkey Temple</p>
                        </div>
                    </div> -->

                    <div class="temple-gallery-card" onclick="window.location.href='package-detail.jsp?id=6'">
                        <img src="images/img/New Vishwanath Temple - BHU Varanasi.jpg" alt="BHU New Vishwanath Temple">
                        <div class="temple-gallery-info">
                            <h4>New Vishwanath Temple</h4>
                            <p>BHU Campus - Birla Temple</p>
                        </div>
                    </div>

                    <div class="temple-gallery-card" onclick="window.location.href='package-detail.jsp?id=7'">
                        <img src="images/img/Tulsi Manas Temple.jpg" alt="Tulsi Manas Temple">
                        <div class="temple-gallery-info">
                            <h4>Tulsi Manas Temple</h4>
                            <p>Where Ramcharitmanas was written</p>
                        </div>
                    </div>
                </div>
            </div>

            <div class="temples-cta">
                <a href="packages.jsp" class="btn-gallery">View Full Gallery <i class="fas fa-arrow-right"></i></a>
            </div>
        </div>
    </section>

    <!-- Experience Section - Premium Design -->
    <section class="experience-section">
        <div class="experience-bg"></div>
        <div class="experience-overlay"></div>
        <div class="container">
            <div class="experience-content">
                <div class="experience-text">
                    <span class="section-tag-premium">
                        <i class="fas fa-sparkles"></i>
                        Why Choose Us
                    </span>
                    <h2 class="experience-title">Authentic Varanasi Experience</h2>
                    <p class="experience-subtitle">We don't just show you places; we immerse you in the spiritual essence of Kashi. Our local experts share hidden stories and ancient traditions that transform your journey into a sacred pilgrimage.</p>
                    
                    <div class="features-grid">
                        <div class="feature-card">
                            <div class="feature-card-icon">
                                <div class="icon-glow"></div>
                                <i class="fas fa-user-tie"></i>
                            </div>
                            <div class="feature-card-content">
                                <h4>Expert Local Guides</h4>
                                <p>Scholars and priests who share authentic knowledge passed down through generations</p>
                            </div>
                        </div>
                        <div class="feature-card">
                            <div class="feature-card-icon">
                                <div class="icon-glow"></div>
                                <i class="fas fa-om"></i>
                            </div>
                            <div class="feature-card-content">
                                <h4>Spiritual Immersion</h4>
                                <p>Participate in rituals, not just observe them. Experience the true essence of devotion</p>
                            </div>
                        </div>
                        <div class="feature-card">
                            <div class="feature-card-icon">
                                <div class="icon-glow"></div>
                                <i class="fas fa-shield-alt"></i>
                            </div>
                            <div class="feature-card-content">
                                <h4>Safe & Comfortable</h4>
                                <p>Verified stays and secure transport throughout your spiritual journey</p>
                            </div>
                        </div>
                        <div class="feature-card">
                            <div class="feature-card-icon">
                                <div class="icon-glow"></div>
                                <i class="fas fa-heart"></i>
                            </div>
                            <div class="feature-card-content">
                                <h4>Personalized Care</h4>
                                <p>Tailored experiences that match your spiritual aspirations and preferences</p>
                            </div>
                        </div>
                    </div>

                    <a href="packages.jsp" class="btn-premium">
                        Begin Your Spiritual Journey
                        <i class="fas fa-arrow-right"></i>
                    </a>
                </div>
                <div class="experience-visual">
                    <div class="visual-frame">
                        <div class="frame-border"></div>
                        <img src="images/img/Ganga Aarti.jpg" alt="Sacred Varanasi Ganga Aarti Experience" crossorigin="anonymous">
                        <div class="visual-glow"></div>
                    </div>
                    <div class="stats-card">
                        <div class="stat-item">
                            <span class="stat-number" data-target="10000">0</span>
                            <span class="stat-suffix">+</span>
                            <span class="stat-label">Happy Travelers</span>
                        </div>
                        <div class="stat-divider"></div>
                        <div class="stat-item">
                            <span class="stat-number" data-target="50">0</span>
                            <span class="stat-suffix">+</span>
                            <span class="stat-label">Curated Packages</span>
                        </div>
                        <div class="stat-divider"></div>
                        <div class="stat-item">
                            <span class="stat-number" data-target="49">0</span>
                            <span class="stat-suffix">/5</span>
                            <span class="stat-label">Average Rating</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <footer class="main-footer">
        <div class="container">
            <div class="footer-grid">
                <div class="footer-brand">
                    <a href="home.jsp" class="footer-logo">
                        <i class="fas fa-om"></i>
                        <span>VARANASI</span>
                    </a>
                    <p>Your trusted companion for exploring the spiritual heart of India. Authentic experiences, sacred memories.</p>
                    <div class="social-links">
                        <a href="#"><i class="fab fa-facebook-f"></i></a>
                        <a href="#"><i class="fab fa-instagram"></i></a>
                        <a href="#"><i class="fab fa-twitter"></i></a>
                        <a href="#"><i class="fab fa-youtube"></i></a>
                    </div>
                </div>
                
                <div class="footer-links">
                    <h4>Quick Links</h4>
                    <ul>
                        <li><a href="home.jsp">Home</a></li>
                        <li><a href="packages.jsp">Packages</a></li>
                        <li><a href="booking-form.jsp">Book Now</a></li>
                        <li><a href="profile.jsp">My Account</a></li>
                        <li><a href="auth/admin-login.jsp">Admin</a></li>
                    </ul>
                </div>

                <div class="footer-links">
                    <h4>Destinations</h4>
                    <ul>
                        <li><a href="#ghats">Ghats</a></li>
                        <li><a href="#temples">Temples</a></li>
                        <li><a href="#">Sarnath</a></li>
                        <li><a href="#">Ganga Aarti</a></li>
                    </ul>
                </div>

                <div class="footer-contact">
                    <h4>Contact Us</h4>
                    <p><i class="fas fa-map-marker-alt"></i> Godowlia, Varanasi, UP 221001</p>
                    <p><i class="fas fa-phone"></i> +91 98765 43210</p>
                    <p><i class="fas fa-envelope"></i> info@varanasitravel.com</p>
                </div>
            </div>
            
            <div class="footer-bottom">
                <p>&copy; 2024 Varanasi Travel. All rights reserved.</p>
                <div class="footer-legal">
                    <a href="#">Privacy Policy</a>
                    <a href="#">Terms of Service</a>
                </div>
            </div>
        </div>
    </footer>

    <script>
        // Split-Screen Hero Slider Data - 7 Slides
        const heroSlides = [
            {
                smallText: 'SACRED / RITUAL',
                titleLine1: 'WITNESS',
                titleHighlight: 'GANGA AARTI',
                description: 'Experience the divine evening ritual at Dashashwamedh Ghat, where thousands of devotees gather to celebrate the holy Ganges with flickering lamps, melodious chants, and profound spiritual devotion.',
                ctaText: 'Book Aarti',
                ctaLink: 'booking-form.jsp?package=1',
                cardTitle: 'Ganga Aarti',
                cardSubtitle: 'Evening Ritual at Dashashwamedh Ghat'
            },
            {
                smallText: 'DIVINE / TEMPLE',
                titleLine1: 'VISIT',
                titleHighlight: 'KASHI VISHWANATH',
                description: 'Step into the sacred Kashi Vishwanath Temple, one of the twelve Jyotirlingas and the spiritual heart of Varanasi. Feel the divine presence of Lord Shiva in this 18th-century architectural marvel.',
                ctaText: 'Book Darshan',
                ctaLink: 'booking-form.jsp?package=2',
                cardTitle: 'Kashi Vishwanath',
                cardSubtitle: 'Sacred Jyotirlinga Temple'
            },
            {
                smallText: 'BUDDHIST / HERITAGE',
                titleLine1: 'EXPLORE',
                titleHighlight: 'SARNATH',
                description: 'Walk in the footsteps of Lord Buddha at Sarnath, where he delivered his first sermon under the Bodhi tree. Discover the magnificent Dhamekh Stupa and ancient Buddhist monasteries.',
                ctaText: 'View Tours',
                ctaLink: 'packages.jsp?category=buddhist',
                cardTitle: 'Sarnath',
                cardSubtitle: "Buddha's First Sermon Site"
            },
            {
                smallText: 'SUNRISE / SERENITY',
                titleLine1: 'GLIDE ON',
                titleHighlight: 'THE GANGES',
                description: 'Drift peacefully on a traditional wooden boat as the golden sun rises over the Ganges. Witness ancient rituals, holy bathers, and the awakening of the spiritual city from the water.',
                ctaText: 'Book Boat Ride',
                ctaLink: 'booking-form.jsp?package=3',
                cardTitle: 'Sunrise Boat Ride',
                cardSubtitle: 'Peaceful Ganges Journey'
            },
            {
                smallText: 'SACRED / LIBERATION',
                titleLine1: 'VISIT',
                titleHighlight: 'MANIKARNIKA',
                description: 'Experience the profound spirituality of Manikarnika Ghat, the sacred cremation ground where Hindus believe the soul attains liberation (moksha) from the cycle of rebirth.',
                ctaText: 'Learn More',
                ctaLink: 'packages.jsp?category=spiritual',
                cardTitle: 'Manikarnika Ghat',
                cardSubtitle: 'Sacred Cremation Ghat'
            },
            {
                smallText: 'HERITAGE / KNOWLEDGE',
                titleLine1: 'DISCOVER',
                titleHighlight: 'BHU CAMPUS',
                description: 'Explore Asia\'s largest residential university, founded in 1916. Admire the stunning architecture of the Birla Temple, the grand library, and the sprawling 1,300-acre campus.',
                ctaText: 'Campus Tour',
                ctaLink: 'packages.jsp?category=cultural',
                cardTitle: 'Banaras Hindu University',
                cardSubtitle: 'Historic Academic Campus'
            },
            {
                smallText: 'FLAVORS / TRADITION',
                titleLine1: 'TASTE',
                titleHighlight: 'BANARASI FOOD',
                description: 'Savor the legendary flavors of Varanasi - from crispy kachoris and sweet jalebis to the famous Banarasi paan. A culinary journey through centuries-old recipes and street food culture.',
                ctaText: 'Food Tours',
                ctaLink: 'packages.jsp?category=food',
                cardTitle: 'Banarasi Cuisine',
                cardSubtitle: 'Street Food & Delicacies'
            }
        ];

        let currentSlideIndex = 0;
        const totalSlides = heroSlides.length;
        let autoSlideInterval;

        // Initialize slider
        function initSlider() {
            updateSlide(0, true);
            startAutoSlide();
        }

        // Change slide function
        function changeSlideSplit(direction) {
            const newIndex = (currentSlideIndex + direction + totalSlides) % totalSlides;
            goToSlideSplit(newIndex);
        }

        // Go to specific slide
        function goToSlideSplit(index) {
            if (index === currentSlideIndex) return;
            updateSlide(index);
            resetAutoSlide();
        }

        // Update slide with synced animations - INFINITE CAROUSEL (3D position-based)
        function updateSlide(index, isInitial = false) {
            const slide = heroSlides[index];
            
            // Update background
            const bgSlides = document.querySelectorAll('.hero-bg-slide');
            bgSlides.forEach((bg, i) => {
                bg.classList.toggle('active', i === index);
            });

            // Animate text out
            const title = document.getElementById('heroTitleSplit');
            const desc = document.getElementById('heroDescSplit');
            const cta = document.getElementById('heroCtaSplit');
            const smallText = document.getElementById('heroSmallText');

            if (!isInitial) {
                title.classList.remove('animate-in');
                desc.classList.remove('animate-in');
                cta.classList.remove('animate-in');
            }

            // Show only 2 cards: Current = center, Next = right, All others = hidden
            const cards = document.querySelectorAll('.hero-card');
            cards.forEach((card, i) => {
                card.classList.remove('position-center', 'position-right', 'position-back', 'position-hidden');
                
                if (i === index) {
                    // Current slide - front and center
                    card.classList.add('position-center');
                } else if (i === (index + 1) % totalSlides) {
                    // Next slide - on the right
                    card.classList.add('position-right');
                } else {
                    // All other cards including previous - hidden
                    card.classList.add('position-hidden');
                }
            });

            // Update dots
            const dots = document.querySelectorAll('.dot-split');
            dots.forEach((dot, i) => {
                dot.classList.toggle('active', i === index);
            });

            // Update counter
            document.getElementById('slideCurrent').textContent = String(index + 1).padStart(2, '0');

            // Update text content after short delay
            setTimeout(() => {
                smallText.textContent = slide.smallText;
                title.innerHTML = `${slide.titleLine1} <span class="highlight">${slide.titleHighlight}</span>`;
                desc.textContent = slide.description;
                cta.innerHTML = `${slide.ctaText} <i class="fas fa-arrow-right"></i>`;
                cta.href = slide.ctaLink;

                // Animate text in
                title.classList.add('animate-in');
                desc.classList.add('animate-in');
                cta.classList.add('animate-in');
            }, isInitial ? 0 : 400);

            currentSlideIndex = index;
        }

        // Toggle Mobile Menu
        function toggleMenuSplit() {
            const mobileMenu = document.getElementById('mobileMenuSplit');
            const menuOverlay = document.getElementById('menuOverlaySplit');
            const body = document.body;

            mobileMenu.classList.toggle('active');
            menuOverlay.classList.toggle('active');

            if (mobileMenu.classList.contains('active')) {
                body.style.overflow = 'hidden';
            } else {
                body.style.overflow = '';
            }
        }

        // Toggle User Dropdown
        function toggleDropdown(dropdownId) {
            const dropdown = document.getElementById(dropdownId);
            const allDropdowns = document.querySelectorAll('.user-dropdown');
            
            allDropdowns.forEach(d => {
                if (d.id !== dropdownId) {
                    d.classList.remove('active');
                }
            });
            
            dropdown.classList.toggle('active');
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

        // Auto-slide functionality
        function startAutoSlide() {
            autoSlideInterval = setInterval(() => {
                changeSlideSplit(1);
            }, 5000);
        }

        function resetAutoSlide() {
            clearInterval(autoSlideInterval);
            startAutoSlide();
        }

        // Keyboard Navigation
        document.addEventListener('keydown', (e) => {
            if (e.key === 'ArrowLeft') {
                changeSlideSplit(-1);
                resetAutoSlide();
            } else if (e.key === 'ArrowRight') {
                changeSlideSplit(1);
                resetAutoSlide();
            } else if (e.key === 'Escape') {
                const mobileMenu = document.getElementById('mobileMenuSplit');
                if (mobileMenu.classList.contains('active')) {
                    toggleMenuSplit();
                }
            }
        });

        // Touch swipe support
        let touchStartX = 0;
        let touchEndX = 0;
        const heroSection = document.getElementById('splitHero');

        if (heroSection) {
            heroSection.addEventListener('touchstart', (e) => {
                touchStartX = e.changedTouches[0].screenX;
            }, { passive: true });

            heroSection.addEventListener('touchend', (e) => {
                touchEndX = e.changedTouches[0].screenX;
                handleSwipe();
            }, { passive: true });
        }

        function handleSwipe() {
            const swipeThreshold = 50;
            if (touchEndX < touchStartX - swipeThreshold) {
                changeSlideSplit(1);
                resetAutoSlide();
            } else if (touchEndX > touchStartX + swipeThreshold) {
                changeSlideSplit(-1);
                resetAutoSlide();
            }
        }

        // Pause auto-slide on hover
        const splitHero = document.getElementById('splitHero');
        if (splitHero) {
            splitHero.addEventListener('mouseenter', () => clearInterval(autoSlideInterval));
            splitHero.addEventListener('mouseleave', startAutoSlide);
        }

        // Stats Count-up Animation
        function initStatsAnimation() {
            const statNumbers = document.querySelectorAll('.stat-number');
            
            const countUp = (element, target, duration = 2000) => {
                let startTime = null;
                const startValue = 0;
                
                // Format function based on target value
                const formatNumber = (num) => {
                    if (target >= 1000) {
                        return (num / 1000).toFixed(0) + 'K';
                    }
                    if (target === 49) {
                        return (num / 10).toFixed(1);
                    }
                    return Math.floor(num);
                };
                
                const easeOutQuart = (t) => 1 - Math.pow(1 - t, 4);
                
                const animate = (currentTime) => {
                    if (!startTime) startTime = currentTime;
                    const elapsed = currentTime - startTime;
                    const progress = Math.min(elapsed / duration, 1);
                    const easedProgress = easeOutQuart(progress);
                    const currentValue = Math.floor(startValue + (target - startValue) * easedProgress);
                    
                    if (target >= 1000) {
                        element.textContent = Math.floor(currentValue / 1000) + 'K';
                    } else if (target === 49) {
                        element.textContent = (currentValue / 10).toFixed(1);
                    } else {
                        element.textContent = currentValue;
                    }
                    
                    if (progress < 1) {
                        requestAnimationFrame(animate);
                    } else {
                        // Ensure final value is exact
                        if (target >= 1000) {
                            element.textContent = '10K';
                        } else if (target === 49) {
                            element.textContent = '4.9';
                        } else {
                            element.textContent = target;
                        }
                    }
                };
                
                requestAnimationFrame(animate);
            };
            
            const observerOptions = {
                threshold: 0.5,
                rootMargin: '0px'
            };
            
            const statsObserver = new IntersectionObserver((entries) => {
                entries.forEach(entry => {
                    if (entry.isIntersecting) {
                        const target = parseInt(entry.target.dataset.target);
                        countUp(entry.target, target, 2000);
                        statsObserver.unobserve(entry.target);
                    }
                });
            }, observerOptions);
            
            statNumbers.forEach(stat => statsObserver.observe(stat));
        }

        // Initialize on load
        document.addEventListener('DOMContentLoaded', () => {
            initSlider();
            initStatsAnimation();
        });
    </script>
    <script src="<%=request.getContextPath()%>/js/main.js"></script>
</body>
</html>
