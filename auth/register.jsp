<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register - Varanasi Travel</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@300;400;600;700;800&family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        /* CSS Variables */
        :root {
            --primary: #ff6b35;
            --primary-dark: #e55a2b;
            --secondary: #0f172a;
            --accent: #1e293b;
            --dark: #020617;
            --light: #ffffff;
            --gray: #94a3b8;
            --gray-light: #cbd5e1;
            --gradient: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Montserrat', sans-serif;
            min-height: 100vh;
            display: flex;
            background: #0f172a;
        }

        /* Left Side - Image */
        .image-section {
            flex: 1;
            background: url('https://i.pinimg.com/736x/8e/73/03/8e73032d50d3f42e87fd01f7d9f66af1.jpg') center/cover;
            position: relative;
            display: none;
        }

        .image-section::after {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: linear-gradient(135deg, rgba(15, 23, 42, 0.9) 0%, rgba(255, 107, 53, 0.3) 100%);
        }

        .image-content {
            position: absolute;
            bottom: 60px;
            left: 60px;
            right: 60px;
            z-index: 2;
            color: white;
        }

        .image-content h2 {
            font-family: 'Poppins', sans-serif;
            font-size: 2.5rem;
            font-weight: 700;
            margin-bottom: 15px;
            line-height: 1.2;
        }

        .image-content p {
            font-size: 1.1rem;
            opacity: 0.9;
            line-height: 1.6;
        }

        .brand-logo {
            position: absolute;
            top: 40px;
            left: 60px;
            z-index: 2;
            font-family: 'Poppins', sans-serif;
            font-size: 1.8rem;
            font-weight: 700;
            color: white;
            letter-spacing: 3px;
            text-decoration: none;
        }

        /* Right Side - Form */
        .form-section {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 40px;
            background: linear-gradient(135deg, #0f172a 0%, #1e293b 50%, #0f172a 100%);
        }

        .mobile-logo {
            display: block;
            text-align: center;
            font-family: 'Poppins', sans-serif;
            font-size: 1.8rem;
            font-weight: 700;
            color: #ff6b35;
            letter-spacing: 3px;
            margin-bottom: 30px;
            text-decoration: none;
        }

        .register-container {
            width: 100%;
            max-width: 480px;
        }

        .register-header {
            text-align: center;
            margin-bottom: 35px;
        }

        .register-header h1 {
            font-family: 'Poppins', sans-serif;
            font-size: 2.2rem;
            font-weight: 700;
            color: #ffffff;
            margin-bottom: 10px;
        }

        .register-header p {
            color: #94a3b8;
            font-size: 1rem;
        }

        /* Form Styles */
        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
        }

        .form-group {
            margin-bottom: 22px;
        }

        .form-label {
            display: block;
            font-family: 'Poppins', sans-serif;
            font-size: 0.8rem;
            font-weight: 500;
            color: #94a3b8;
            margin-bottom: 8px;
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        .input-group {
            position: relative;
        }

        .input-icon {
            position: absolute;
            left: 18px;
            top: 50%;
            transform: translateY(-50%);
            color: #ff6b35;
            font-size: 1.1rem;
        }

        .form-input {
            width: 100%;
            padding: 14px 16px 14px 50px;
            background: rgba(15, 23, 42, 0.6);
            border: 2px solid rgba(255, 255, 255, 0.1);
            border-radius: 10px;
            color: #ffffff;
            font-family: 'Poppins', sans-serif;
            font-size: 0.95rem;
            transition: all 0.3s ease;
        }

        .form-input:focus {
            outline: none;
            border-color: #ff6b35;
            box-shadow: 0 0 0 4px rgba(255, 107, 53, 0.15);
        }

        .form-input::placeholder {
            color: #64748b;
        }

        /* Terms Checkbox */
        .terms-group {
            margin-bottom: 25px;
        }

        .terms-check {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            cursor: pointer;
        }

        .terms-check input[type="checkbox"] {
            width: 20px;
            height: 20px;
            accent-color: #ff6b35;
            cursor: pointer;
            margin-top: 2px;
        }

        .terms-check span {
            color: #94a3b8;
            font-size: 0.9rem;
            line-height: 1.5;
        }

        .terms-check a {
            color: #ff6b35;
            text-decoration: none;
        }

        .terms-check a:hover {
            text-decoration: underline;
        }

        /* Submit Button */
        .btn-submit {
            width: 100%;
            padding: 16px;
            background: linear-gradient(135deg, #ff6b35 0%, #ff8c42 100%);
            color: #ffffff;
            font-family: 'Poppins', sans-serif;
            font-size: 1rem;
            font-weight: 600;
            letter-spacing: 1px;
            text-transform: uppercase;
            border: none;
            border-radius: 10px;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 8px 25px rgba(255, 107, 53, 0.35);
            margin-bottom: 25px;
        }

        .btn-submit:hover {
            transform: translateY(-2px);
            box-shadow: 0 12px 35px rgba(255, 107, 53, 0.45);
        }

        .login-link {
            color: #94a3b8;
            font-size: 1rem;
            text-align: center;
            margin-top: 20px;
        }

        .login-link a {
            color: #ff6b35;
            font-weight: 600;
            text-decoration: none;
        }

        .login-link a:hover {
            text-decoration: underline;
        }

        .home-link {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            color: #94a3b8;
            font-size: 0.95rem;
            text-decoration: none;
            margin-bottom: 20px;
            transition: color 0.3s ease;
        }

        .home-link:hover {
            color: #ff6b35;
        }

        .home-link i {
            font-size: 1.1rem;
        }

        /* Responsive */
        @media (min-width: 1024px) {
            .image-section {
                display: block;
            }
            .mobile-logo {
                display: none;
            }
        }

        @media (max-width: 768px) {
            .form-section {
                padding: 30px 20px;
            }

            .register-header h1 {
                font-size: 1.8rem;
            }

            .mobile-logo {
                font-size: 1.5rem;
                margin-bottom: 25px;
            }

            .form-row {
                grid-template-columns: 1fr;
                gap: 0;
            }
        }
    </style>
</head>
<body>
    <!-- Image Section -->
    <div class="image-section">
        <a href="index.jsp" class="brand-logo">VARANASI</a>
        <div class="image-content">
            <h2>Begin Your Spiritual Journey</h2>
            <p>Join thousands of travelers who have discovered the divine beauty of Varanasi. Create your account and start exploring today.</p>
        </div>
    </div>

    <!-- Form Section -->
    <div class="form-section">
        <div class="register-container">
            <a href="index.jsp" class="mobile-logo">VARANASI</a>
            
            <div class="register-header">
                <h1>Create Account</h1>
                <p>Fill in your details to get started</p>
            </div>

            <form action="register" method="POST">
                <div class="form-row">
                    <div class="form-group">
                        <label class="form-label">First Name</label>
                        <div class="input-group">
                            <i class="fas fa-user input-icon"></i>
                            <input type="text" name="firstname" class="form-input" placeholder="First name" required>
                        </div>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Last Name</label>
                        <div class="input-group">
                            <i class="fas fa-user input-icon"></i>
                            <input type="text" name="lastname" class="form-input" placeholder="Last name" required>
                        </div>
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label">Email Address</label>
                    <div class="input-group">
                        <i class="fas fa-envelope input-icon"></i>
                        <input type="email" name="email" class="form-input" placeholder="Enter your email" required>
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label">Phone Number</label>
                    <div class="input-group">
                        <i class="fas fa-phone input-icon"></i>
                        <input type="tel" name="phone" class="form-input" placeholder="Enter your phone number">
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="form-label">Password</label>
                        <div class="input-group">
                            <i class="fas fa-lock input-icon"></i>
                            <input type="password" name="password" class="form-input" placeholder="Create password" required>
                        </div>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Confirm Password</label>
                        <div class="input-group">
                            <i class="fas fa-lock input-icon"></i>
                            <input type="password" name="confirm_password" class="form-input" placeholder="Confirm password" required>
                        </div>
                    </div>
                </div>

                <div class="terms-group">
                    <label class="terms-check">
                        <input type="checkbox" name="terms" required>
                        <span>I agree to the <a href="#">Terms of Service</a> and <a href="#">Privacy Policy</a></span>
                    </label>
                </div>

                <button type="submit" class="btn-submit">
                    <i class="fas fa-user-plus"></i> Create Account
                </button>
            </form>

            <% 
                // Display error or success messages
                String error = (String) session.getAttribute("error");
                String success = (String) session.getAttribute("success");
                if (error != null) {
                    session.removeAttribute("error");
            %>
                <div class="alert alert-error">
                    <i class="fas fa-exclamation-circle"></i> <%= error %>
                </div>
            <% } else if (success != null) {
                    session.removeAttribute("success");
            %>
                <div class="alert alert-success">
                    <i class="fas fa-check-circle"></i> <%= success %>
                </div>
            <% } %>

            <a href="../home.jsp" class="home-link">
                <i class="fas fa-home"></i> Back to Home
            </a>

            <p class="login-link">
                Already have an account? <a href="login.jsp">Sign in</a>
            </p>
        </div>
    </div>
</body>
</html>
