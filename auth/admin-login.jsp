<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login - Varanasi Travel</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@300;400;600;700;800&family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #ff6b35;
            --primary-dark: #e55a2b;
            --secondary: #0f172a;
            --accent: #1e293b;
            --dark: #020617;
            --light: #ffffff;
            --gray: #94a3b8;
            --gray-light: #cbd5e1;
            --admin: #dc2626;
            --admin-dark: #b91c1c;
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

        .image-section {
            flex: 1;
            background: url('https://i.pinimg.com/1200x/18/a8/ee/18a8ee610094d363d54540ef3406ee99.jpg') center/cover;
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
            background: linear-gradient(135deg, rgba(15, 23, 42, 0.9) 0%, rgba(220, 38, 38, 0.3) 100%);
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

        .admin-badge {
            position: absolute;
            top: 40px;
            right: 60px;
            z-index: 2;
            background: linear-gradient(135deg, #dc2626 0%, #b91c1c 100%);
            color: white;
            padding: 8px 20px;
            border-radius: 20px;
            font-family: 'Poppins', sans-serif;
            font-size: 0.85rem;
            font-weight: 600;
            letter-spacing: 1px;
            text-transform: uppercase;
        }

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
            color: #dc2626;
            letter-spacing: 3px;
            margin-bottom: 10px;
            text-decoration: none;
        }

        .mobile-admin-badge {
            display: block;
            text-align: center;
            background: linear-gradient(135deg, #dc2626 0%, #b91c1c 100%);
            color: white;
            padding: 6px 16px;
            border-radius: 15px;
            font-family: 'Poppins', sans-serif;
            font-size: 0.75rem;
            font-weight: 600;
            letter-spacing: 1px;
            text-transform: uppercase;
            margin: 0 auto 25px;
            width: fit-content;
        }

        .login-header {
            text-align: center;
            margin-bottom: 35px;
        }

        .login-header h1 {
            font-family: 'Poppins', sans-serif;
            font-size: 2.2rem;
            font-weight: 700;
            color: #ffffff;
            margin-bottom: 10px;
        }

        .login-header p {
            color: #94a3b8;
            font-size: 1rem;
        }

        .form-group {
            margin-bottom: 25px;
        }

        .form-label {
            display: block;
            font-family: 'Poppins', sans-serif;
            font-size: 0.85rem;
            font-weight: 500;
            color: #94a3b8;
            margin-bottom: 10px;
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        .input-group {
            position: relative;
        }

        .input-icon {
            position: absolute;
            left: 20px;
            top: 50%;
            transform: translateY(-50%);
            color: #dc2626;
            font-size: 1.2rem;
        }

        .form-input {
            width: 100%;
            padding: 16px 20px 16px 55px;
            background: rgba(15, 23, 42, 0.6);
            border: 2px solid rgba(255, 255, 255, 0.1);
            border-radius: 12px;
            color: #ffffff;
            font-family: 'Poppins', sans-serif;
            font-size: 1rem;
            transition: all 0.3s ease;
        }

        .form-input:focus {
            outline: none;
            border-color: #dc2626;
            box-shadow: 0 0 0 4px rgba(220, 38, 38, 0.15);
        }

        .form-input::placeholder {
            color: #64748b;
        }

        .form-options {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
        }

        .remember-me {
            display: flex;
            align-items: center;
            gap: 10px;
            cursor: pointer;
        }

        .remember-me input[type="checkbox"] {
            width: 20px;
            height: 20px;
            accent-color: #dc2626;
            cursor: pointer;
        }

        .remember-me span {
            color: #94a3b8;
            font-size: 0.95rem;
        }

        .forgot-link {
            color: #dc2626;
            font-size: 0.95rem;
            font-weight: 500;
            text-decoration: none;
            transition: color 0.3s ease;
        }

        .forgot-link:hover {
            color: #ef4444;
            text-decoration: underline;
        }

        .btn-submit {
            width: 100%;
            padding: 18px;
            background: linear-gradient(135deg, #dc2626 0%, #b91c1c 100%);
            color: #ffffff;
            font-family: 'Poppins', sans-serif;
            font-size: 1.1rem;
            font-weight: 600;
            letter-spacing: 1px;
            text-transform: uppercase;
            border: none;
            border-radius: 12px;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 10px 30px rgba(220, 38, 38, 0.3);
            margin-bottom: 25px;
        }

        .btn-submit:hover {
            transform: translateY(-3px);
            box-shadow: 0 15px 40px rgba(220, 38, 38, 0.4);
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
            color: #dc2626;
        }

        .home-link i {
            font-size: 1.1rem;
        }

        .alert {
            padding: 14px 20px;
            border-radius: 10px;
            margin-bottom: 20px;
            font-family: 'Poppins', sans-serif;
            font-size: 0.95rem;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .alert-error {
            background: rgba(239, 68, 68, 0.15);
            border: 1px solid rgba(239, 68, 68, 0.3);
            color: #fca5a5;
        }

        .alert-success {
            background: rgba(34, 197, 94, 0.15);
            border: 1px solid rgba(34, 197, 94, 0.3);
            color: #86efac;
        }

        .alert i {
            font-size: 1.1rem;
        }

        .security-notice {
            text-align: center;
            color: #64748b;
            font-size: 0.85rem;
            margin-top: 20px;
            padding: 15px;
            border-top: 1px solid rgba(255, 255, 255, 0.1);
        }

        .security-notice i {
            color: #dc2626;
            margin-right: 5px;
        }

        .demo-credentials {
            text-align: center;
            color: #94a3b8;
            font-size: 0.85rem;
            margin-top: 15px;
            padding: 12px 15px;
            background: rgba(220, 38, 38, 0.1);
            border: 1px dashed rgba(220, 38, 38, 0.3);
            border-radius: 8px;
        }

        .demo-credentials i {
            color: #dc2626;
            margin-right: 5px;
        }

        .demo-credentials strong {
            color: #fca5a5;
        }

        @media (min-width: 1024px) {
            .image-section {
                display: block;
            }
            .mobile-logo, .mobile-admin-badge {
                display: none;
            }
        }

        @media (max-width: 768px) {
            .form-section {
                padding: 30px 20px;
            }

            .login-container {
                padding: 40px 25px;
            }

            .login-header h1 {
                font-size: 1.8rem;
            }

            .mobile-logo {
                font-size: 1.5rem;
                margin-bottom: 10px;
            }
        }
    </style>
</head>
<body>
    <div class="image-section">
        <a href="../home.jsp" class="brand-logo">VARANASI</a>
        <div class="admin-badge"><i class="fas fa-shield-alt"></i> Admin Portal</div>
        <div class="image-content">
            <h2>Administrator Access</h2>
            <p>Secure login for authorized administrators only. Manage packages, bookings, and users from the admin dashboard.</p>
        </div>
    </div>

    <div class="form-section">
        <div class="login-container">
            <a href="../home.jsp" class="mobile-logo">VARANASI</a>
            <div class="mobile-admin-badge"><i class="fas fa-shield-alt"></i> Admin Portal</div>
            
            <div class="login-header">
                <h1>Admin Sign In</h1>
                <p>Authorized personnel only. Please enter your admin credentials.</p>
            </div>

            <form action="login-process.jsp" method="POST">
                <input type="hidden" name="redirect" value="../admin/dashboard.jsp">
                
                <div class="form-group">
                    <label class="form-label">Email Address</label>
                    <div class="input-group">
                        <i class="fas fa-envelope input-icon"></i>
                        <input type="email" name="email" class="form-input" placeholder="Enter admin email" required>
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label">Password</label>
                    <div class="input-group">
                        <i class="fas fa-lock input-icon"></i>
                        <input type="password" name="password" class="form-input" placeholder="Enter admin password" required>
                    </div>
                </div>

                <div class="form-options">
                    <label class="remember-me">
                        <input type="checkbox" name="remember">
                        <span>Remember me</span>
                    </label>
                </div>

                <button type="submit" class="btn-submit">
                    <i class="fas fa-sign-in-alt"></i> Admin Sign In
                </button>
            </form>

            <% 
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

            <div class="security-notice">
                <i class="fas fa-lock"></i> This is a restricted area. Unauthorized access is prohibited.
            </div>

            <div class="demo-credentials">
                <i class="fas fa-info-circle"></i>
                <strong>Demo Account:</strong><br>
                Email: admin@varanasi.com<br>
                Password: admin123
            </div>
        </div>
    </div>
</body>
</html>
