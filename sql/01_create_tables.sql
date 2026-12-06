
-- Part 5: Create booking database tables
-- Database: PostgreSQL

-- 1. Rooms table
CREATE TABLE rooms (
    id INT PRIMARY KEY,
    room_number TEXT,
    room_type TEXT,
    beds INT,
    price_per_night INT,
    accessible BOOLEAN
);

-- 2. Guests table
CREATE TABLE guests (
    id INT PRIMARY KEY,
    firstname TEXT,
    lastname TEXT,
    email TEXT,
    phone TEXT,
    created_at DATE
);

-- 3. Bookings table
CREATE TABLE bookings (
    id INT PRIMARY KEY,
    room_id INT,
    guest_id INT,
    checkin DATE,
    checkout DATE,
    totalprice INT,
    depositpaid BOOLEAN,
    status TEXT,
    created_at TIMESTAMP
);

-- 4. Payments table
CREATE TABLE payments (
    id INT PRIMARY KEY,
    booking_id INT,
    amount INT,
    kind TEXT,
    status TEXT,
    paid_at TIMESTAMP
);

-- 5. Messages table
CREATE TABLE messages (
    id INT PRIMARY KEY,
    guest_id INT,
    subject TEXT,
    created_at TIMESTAMP,
    is_read BOOLEAN
);
