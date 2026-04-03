-- SQL Schema for Varanasi Travel Packages
-- Create database if not exists
CREATE DATABASE IF NOT EXISTS varanasi_travel;
USE varanasi_travel;

-- Packages Table
CREATE TABLE IF NOT EXISTS packages (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    duration VARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    original_price DECIMAL(10,2),
    discount_percent INT DEFAULT 0,
    image_url VARCHAR(500),
    rating DECIMAL(2,1) DEFAULT 4.5,
    review_count INT DEFAULT 0,
    max_guests INT DEFAULT 10,
    includes TEXT,
    excludes TEXT,
    category VARCHAR(50) DEFAULT 'Standard',
    is_featured BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Create index for better performance
CREATE INDEX idx_category ON packages(category);
CREATE INDEX idx_featured ON packages(is_featured);
CREATE INDEX idx_active ON packages(is_active);

-- View for active packages
CREATE VIEW active_packages AS
SELECT * FROM packages WHERE is_active = TRUE;

-- =====================================================
-- USERS TABLE FOR LOGIN & REGISTRATION
-- =====================================================

-- Users Table
CREATE TABLE IF NOT EXISTS users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) DEFAULT 'customer',
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Create index for email lookups
CREATE INDEX idx_email ON users(email);
CREATE INDEX idx_active_users ON users(is_active);

-- Insert a sample admin user (password: admin123)
-- Using plain text for demo - code has fallback to check plain text
INSERT INTO users (first_name, last_name, email, phone, password_hash, role) VALUES
('Admin', 'User', 'admin@varanasi.com', '9876543210', 'admin123', 'admin');

-- Insert a sample customer user (password: user123)
INSERT INTO users (first_name, last_name, email, phone, password_hash, role) VALUES
('John', 'Doe', 'john@example.com', '9876543211', 'user123', 'customer');

-- =====================================================
-- BOOKINGS TABLE (must be after users and packages)
-- =====================================================

-- Package Bookings Table (Updated structure with user linking)
CREATE TABLE IF NOT EXISTS bookings (
    id INT PRIMARY KEY AUTO_INCREMENT,
    booking_ref VARCHAR(50) UNIQUE NOT NULL,
    user_id INT,
    package_id INT NOT NULL,
    booking_date DATE NOT NULL,
    num_guests INT NOT NULL,
    total_amount DECIMAL(10,2),
    contact_name VARCHAR(100),
    contact_email VARCHAR(100),
    contact_phone VARCHAR(20),
    special_requests TEXT,
    status VARCHAR(20) DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (package_id) REFERENCES packages(id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- Create index for better performance on bookings
CREATE INDEX idx_booking_user ON bookings(user_id);
CREATE INDEX idx_booking_ref ON bookings(booking_ref);
CREATE INDEX idx_booking_status ON bookings(status);

-- =====================================================
-- FAVORITES TABLE (user favorite packages)
-- =====================================================

-- User Favorites Table
CREATE TABLE IF NOT EXISTS user_favorites (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    package_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_user_package (user_id, package_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (package_id) REFERENCES packages(id) ON DELETE CASCADE
);

-- Create index for better performance on favorites
CREATE INDEX idx_favorite_user ON user_favorites(user_id);
CREATE INDEX idx_favorite_package ON user_favorites(package_id);
INSERT INTO packages (name, description, duration, price, original_price, discount_percent, image_url, rating, review_count, max_guests, includes, excludes, category, is_featured) VALUES
('Spiritual Varanasi Tour - Complete Darshan',
 'The most popular package for first-time visitors. Experience the spiritual essence of Varanasi with VIP access to iconic temples and the magical Ganga Aarti ceremony.',
 '1 Day',
 2499.00, 2999.00, 17,
 'https://images.unsplash.com/photo-1595658658481-3b38e4b98327?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
 4.9, 342, 6,
 'Kashi Vishwanath Temple,Dashashwamedh Ghat (Ganga Aarti),Assi Ghat (Morning),Evening Boat Ride,VIP Aarti seating,Expert guide,Traditional prasad',
 'Hotel pickup,Meals,Personal expenses',
 'Spiritual', TRUE),

('Temple & Ghat Deep Dive - Heritage Experience',
 'For those seeking spiritual and cultural depth. Explore ancient temples and understand the profound significance of Varanasi sacred ghats with our expert guide.',
 '1 Day',
 1999.00, 2499.00, 20,
 'https://images.unsplash.com/photo-1564507592333-c60657eea523?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
 4.8, 187, 5,
 'Kaal Bhairav Temple,Annapurna Temple,Manikarnika Ghat,Harishchandra Ghat,Kashi Vishwanath Temple,Heritage guide,Entry fees',
 'Hotel pickup,Lunch,Personal expenses',
 'Cultural', TRUE),

('Peace & Wellness Retreat - Mind & Soul',
 'Rejuvenate your mind, body, and soul with this holistic wellness experience. Morning yoga, meditation by the Ganges, and authentic Ayurvedic therapy.',
 'Half Day',
 2999.00, 3999.00, 25,
 'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
 4.7, 156, 4,
 'Morning Yoga at Assi Ghat,Meditation Session,Ayurvedic Therapy,Sunset Ghat Walk,Wellness guide,Herbal tea,Lunch',
 'Hotel pickup,Additional treatments',
 'Premium', TRUE),

('Banaras Food & Culture Tour - Authentic Flavors',
 'A gastronomic journey through Varanasi famous food lanes. Taste authentic street food, traditional sweets, and learn about Banarasi culinary culture.',
 '4 Hours',
 899.00, 1199.00, 25,
 'https://images.unsplash.com/photo-1565557623262-b51c2513a641?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
 4.8, 423, 8,
 'Kachori Gali (Breakfast),Blue Lassi Shop,Banarasi Paan Tasting,Street Food Walk,Local Sweet Shops,Food guide,All food tastings',
 'Hotel pickup,Alcoholic beverages',
 'Food', TRUE),

('Varanasi + Sarnath Combo - Full Day Heritage',
 'The ultimate spiritual journey combining the holy city of Varanasi with the sacred Buddhist site of Sarnath where Buddha gave his first sermon.',
 '1 Day',
 1799.00, 2299.00, 22,
 'https://images.unsplash.com/photo-1548013146-72479768bada?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
 4.9, 278, 6,
 'Sarnath (Buddhist Site),Dhamek Stupa,Archaeological Museum,Varanasi Heritage Walk,Main Ghats Visit,AC Transport,Entry fees,Lunch',
 'Personal expenses,Shopping',
 'Cultural', TRUE),

('Night Aarti & Boat Experience - Evening Magic',
 'Experience the magical transformation of Varanasi as evening falls. Private boat ride during sunset followed by VIP viewing of the spectacular Ganga Aarti.',
 '3 Hours',
 1499.00, 1899.00, 21,
 'https://images.unsplash.com/photo-1595658658481-3b38e4b98327?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
 4.9, 312, 6,
 'Evening Boat Ride (Sunset),Ganga Aarti VIP View,Ghat Illumination Walk,Dashashwamedh Ghat,Private Boatman,Guide,Tea & Snacks',
 'Hotel pickup,Dinner,Gratuities',
 'Spiritual', TRUE);

('Sunrise Boat Ride & Morning Rituals',
 'Start your day with a peaceful sunrise boat ride on the Ganges. Witness ancient morning rituals, chanting, and the spiritual awakening of Varanasi ghats.',
 '2 Hours',
 799.00, 999.00, 20,
 'https://images.unsplash.com/photo-1600431521340-491eca880813?auto=format&fit=crop&w=800&q=80',
 4.8, 210, 6,
 'Sunrise Boat Ride,Assi Ghat Morning Rituals,Ghat Photography,Local Guide,Tea',
 'Hotel pickup,Breakfast',
 'Spiritual', TRUE),

('Varanasi Heritage Walk - Old City Secrets',
 'Explore the narrow lanes of old Varanasi with a local guide. Discover hidden temples, traditional houses, and the cultural richness of Banaras.',
 '3 Hours',
 699.00, 899.00, 22,
 'https://images.unsplash.com/photo-1589308078059-be1415eab4c3?auto=format&fit=crop&w=800&q=80',
 4.7, 145, 8,
 'Old City Walk,Hidden Temples,Local Markets,Street Stories,Guide',
 'Hotel pickup,Food',
 'Cultural', FALSE),

('Premium Kashi Vishwanath VIP Darshan',
 'Skip long queues with VIP access to Kashi Vishwanath Temple. Enjoy a peaceful darshan experience with guided rituals and prasad.',
 '2 Hours',
 1999.00, 2499.00, 20,
 'https://images.unsplash.com/photo-1624454002302-6b9f5c5e8f3d?auto=format&fit=crop&w=800&q=80',
 4.9, 389, 4,
 'VIP Darshan Access,Temple Guide,Prasad,Priority Entry',
 'Hotel pickup,Meals',
 'Spiritual', TRUE),

('Ghat Walk & Evening Culture Experience',
 'Walk through the famous ghats of Varanasi in the evening. Experience local life, rituals, and end your tour with a beautiful Ganga Aarti.',
 '4 Hours',
 999.00, 1299.00, 23,
 'https://images.unsplash.com/photo-1570168007204-dfb528c6958f?auto=format&fit=crop&w=800&q=80',
 4.8, 198, 6,
 'Ghat Walk,Local Guide,Ganga Aarti View,Photography Stops',
 'Hotel pickup,Dinner',
 'Cultural', FALSE),

('Banaras Silk & Shopping Tour',
 'Explore the famous Banarasi silk weaving centers and local markets. Learn about traditional craftsmanship and shop authentic silk sarees.',
 '3 Hours',
 899.00, 1199.00, 25,
 'https://images.unsplash.com/photo-1590098563170-9fddfbc2d5c0?auto=format&fit=crop&w=800&q=80',
 4.6, 132, 5,
 'Silk Factory Visit,Local Market Tour,Weaving Demo,Guide',
 'Shopping expenses,Transport',
 'Cultural', FALSE),

('2-Day Complete Varanasi Experience',
 'A complete 2-day journey covering temples, ghats, Sarnath, food tour, and boat rides. Perfect for travelers who want to explore everything.',
 '2 Days',
 4999.00, 6499.00, 23,
 'https://images.unsplash.com/photo-1587474260584-136574528ed5?auto=format&fit=crop&w=800&q=80',
 4.9, 275, 6,
 'Kashi Vishwanath Temple,Ganga Aarti,Sarnath Tour,Boat Ride,Food Tour,Guide,Transport,Hotel Stay',
 'Personal expenses,Extra meals',
 'Premium', TRUE),

('Photography Tour - Capture Varanasi',
 'A guided photography tour covering the most photogenic locations of Varanasi including sunrise ghats, temples, and hidden streets.',
 '5 Hours',
 1499.00, 1999.00, 25,
 'https://images.unsplash.com/photo-1506377247377-2a5b3b417ebb?auto=format&fit=crop&w=800&q=80',
 4.8, 164, 5,
 'Photography Guide,Best Locations,Sunrise Shoot,Ghat Walk',
 'Camera equipment,Meals',
 'Premium', FALSE),

('Evening Street Food & Night Walk',
 'Enjoy Varanasi vibrant nightlife with street food tasting and a guided walk through illuminated ghats and markets.',
 '3 Hours',
 799.00, 999.00, 20,
 'https://images.unsplash.com/photo-1601050690597-df0568f70950?auto=format&fit=crop&w=800&q=80',
 4.7, 221, 8,
 'Street Food Tasting,Night Walk,Ghat Visit,Guide',
 'Transport,Alcohol',
 'Food', FALSE);
