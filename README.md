# Varanasi Travel Booking Application

A Java/JSP travel booking website for Varanasi spiritual tours and experiences. The application provides user authentication, package browsing, booking management, and an admin dashboard for managing packages, users, and bookings.

## Key Features

- Public landing pages: `index.jsp`, `about.html`, `home.jsp`
- User registration and login flows
- Browse travel packages and view detailed package pages
- Book travel packages with user profile and booking history
- Favorites and gallery pages for enhanced user experience
- Admin portal for package, booking, and user management
- JDBC/MySQL backend integration for users, bookings, and packages

## Technology Stack

- Java Servlet / JSP
- Apache Tomcat 10
- MySQL
- HTML, CSS, JavaScript
- Server-side pages under `auth/`, `admin/`, `pages/`

## Application Structure

- `index.jsp` – public landing page
- `home.jsp` – main authenticated homepage with package highlights
- `about.html` – brand story and company details
- `auth/` – login, register, logout and admin login flows
- `pages/` – booking, gallery, packages, profile, ticket, and user pages
- `admin/` – admin dashboard, package and booking management pages
- `css/` – styling files
- `images/` – visual assets for the website
- `WEB-INF/web.xml` – application configuration and servlet mappings

## Database

The app connects to a MySQL database named `varanasi_travel`.

Typical JDBC URL found in source:

```text
jdbc:mysql://localhost:3306/varanasi_travel?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true
```

Update the connection details in the source if your DB credentials differ.

## Running Locally

1. Install Apache Tomcat 10 and MySQL.
2. Deploy the `varanasi` webapp to the Tomcat `webapps` folder.
3. Ensure the MySQL database `varanasi_travel` is available and populated.
4. Start Tomcat and open the app in your browser.

## Important Pages

- Public: `index.jsp`, `about.html`, `pages/packages.jsp`, `pages/gallery.jsp`
- Auth: `auth/login.jsp`, `auth/register.jsp`, `auth/logout.jsp`
- User: `pages/profile.jsp`, `pages/my-bookings.jsp`, `pages/booking.jsp`
- Admin: `auth/admin-login.jsp`, `admin/dashboard.jsp`, `admin/packages.jsp`, `admin/bookings.jsp`

## Admin Access

The admin portal is available at `auth/admin-login.jsp`.

> Sample admin credentials from source:
>
> - Email: `admin@varanasi.com`
> - Password: `admin123`

## Notes

- The servlet config is declared in `WEB-INF/web.xml` for `LoginServlet` and `RegisterServlet`.
- The app uses both JSP pages and static HTML for the website experience.
- Customize the database connection and deploy path as needed for your local Tomcat setup.
