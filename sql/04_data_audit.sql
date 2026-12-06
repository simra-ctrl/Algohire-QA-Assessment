
-- =====================================================
-- PART 5: DATA AUDIT QUERIES
-- Database: PostgreSQL
-- =====================================================

-- =========================
-- 1. ROOMS TABLE
-- =========================

-- DA-01: Find duplicate room numbers.
SELECT room_number, COUNT(*) AS duplicate_count
FROM rooms
GROUP BY room_number
HAVING COUNT(*) > 1;

-- DA-02: Find missing room prices.
SELECT id, room_number, price_per_night
FROM rooms
WHERE price_per_night IS NULL;

-- DA-03: Find zero or negative room prices.
SELECT id, room_number, price_per_night
FROM rooms
WHERE price_per_night <= 0;

-- DA-04: Find invalid bed counts.
SELECT id, room_number, beds
FROM rooms
WHERE beds IS NULL OR beds <= 0;


-- =========================
-- 2. GUESTS TABLE
-- =========================

-- DA-05: Find duplicate email addresses (case-insensitive).
SELECT LOWER(email) AS email_address,
       COUNT(*) AS duplicate_count
FROM guests
WHERE email IS NOT NULL
GROUP BY LOWER(email)
HAVING COUNT(*) > 1;

-- DA-06: Find missing email addresses.
SELECT id, firstname, lastname, email
FROM guests
WHERE email IS NULL OR TRIM(email) = '';

-- DA-07: Find invalid email formats.
SELECT id, firstname, lastname, email
FROM guests
WHERE email IS NOT NULL
AND email !~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$';

-- DA-08: Find duplicate phone numbers.
SELECT phone, COUNT(*) AS duplicate_count
FROM guests
WHERE phone IS NOT NULL
GROUP BY phone
HAVING COUNT(*) > 1;

-- DA-09: Find missing phone numbers.
SELECT id, firstname, lastname, phone
FROM guests
WHERE phone IS NULL OR TRIM(phone) = '';


-- =========================
-- 3. BOOKINGS TABLE
-- =========================

-- DA-10: Find bookings with invalid room references.
SELECT b.id AS booking_id, b.room_id, b.guest_id
FROM bookings b
LEFT JOIN rooms r ON b.room_id = r.id
WHERE r.id IS NULL;

-- DA-11: Find bookings with invalid guest references.
SELECT b.id AS booking_id, b.guest_id, b.room_id
FROM bookings b
LEFT JOIN guests g ON b.guest_id = g.id
WHERE g.id IS NULL;

-- DA-12: Find invalid booking dates.
SELECT id AS booking_id, room_id, guest_id, checkin, checkout
FROM bookings
WHERE checkout <= checkin;

-- DA-13: Find zero or negative booking prices.
SELECT id AS booking_id, room_id, guest_id, totalprice
FROM bookings
WHERE totalprice <= 0;

-- DA-14: Find overlapping confirmed bookings.
SELECT
    b1.room_id,
    b1.id AS booking_id_1,
    b2.id AS booking_id_2,
    b1.checkin AS checkin_1,
    b1.checkout AS checkout_1,
    b2.checkin AS checkin_2,
    b2.checkout AS checkout_2
FROM bookings b1
JOIN bookings b2
    ON b1.room_id = b2.room_id
   AND b1.id < b2.id
WHERE b1.status ILIKE 'confirmed'
  AND b2.status ILIKE 'confirmed'
  AND b1.checkin < b2.checkout
  AND b2.checkin < b1.checkout;

-- Additional check: Find inconsistent status capitalization.
SELECT id AS booking_id, status
FROM bookings
WHERE status <> LOWER(status);

-- =========================
-- 4. PAYMENTS TABLE
-- =========================

-- DA-16: Find duplicate payment records.
SELECT booking_id, amount, kind, status,
       COUNT(*) AS duplicate_count
FROM payments
GROUP BY booking_id, amount, kind, status
HAVING COUNT(*) > 1;

-- DA-17: Find payments linked to non-existent bookings.
SELECT p.id AS payment_id, p.booking_id, p.amount, p.status
FROM payments p
LEFT JOIN bookings b ON p.booking_id = b.id
WHERE b.id IS NULL;

-- DA-18: Find captured payment amount mismatches.
SELECT
    p.id AS payment_id,
    p.booking_id,
    p.amount AS payment_amount,
    b.totalprice AS booking_total
FROM payments p
JOIN bookings b ON p.booking_id = b.id
WHERE p.status = 'captured'
  AND p.amount <> b.totalprice;


-- =========================
-- 5. MESSAGES TABLE
-- =========================

-- DA-19: Find messages linked to non-existent guests.
SELECT m.id AS message_id, m.guest_id, m.subject
FROM messages m
LEFT JOIN guests g ON m.guest_id = g.id
WHERE g.id IS NULL;


-- =========================
-- 6. BOOKING PRICE VERIFICATION
-- =========================

-- DA-20: Find booking price mismatches against room price and nights.
SELECT
    b.id AS booking_id,
    b.room_id,
    r.price_per_night,
    b.checkin,
    b.checkout,
    b.totalprice,
    (b.checkout - b.checkin) * r.price_per_night
        AS expected_price
FROM bookings b
JOIN rooms r ON b.room_id = r.id
WHERE b.checkout > b.checkin
  AND r.price_per_night IS NOT NULL
  AND b.totalprice <>
      (b.checkout - b.checkin) * r.price_per_night;
