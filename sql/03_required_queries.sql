
-- =====================================================
-- File: 03_required_queries.sql
-- Project: Booking Database
-- Database: PostgreSQL
-- Purpose: Four required assessment queries
-- =====================================================


-- QUERY 1:
-- Show every room with its number of confirmed bookings
-- and total booked value, including rooms with zero bookings.

SELECT
    r.id,
    r.room_number,
    r.room_type,
    COUNT(b.id) AS confirmed_booking_count,
    COALESCE(SUM(b.totalprice), 0) AS total_booked_value
FROM rooms r
LEFT JOIN bookings b
    ON r.id = b.room_id
    AND LOWER(b.status) = 'confirmed'
GROUP BY
    r.id,
    r.room_number,
    r.room_type
ORDER BY r.id;


-- QUERY 2:
-- Find guests who have made more than one booking
-- using GROUP BY and HAVING.

SELECT
    g.id AS guest_id,
    g.firstname,
    g.lastname,
    COUNT(b.id) AS total_bookings
FROM guests g
INNER JOIN bookings b
    ON g.id = b.guest_id
GROUP BY
    g.id,
    g.firstname,
    g.lastname
HAVING COUNT(b.id) > 1
ORDER BY g.id;


-- QUERY 3:
-- Find rooms available for every night from
-- 2026-03-12 to the morning of 2026-03-14.
-- A guest checking out on March 14 does not block that day.

SELECT
    r.id,
    r.room_number,
    r.room_type
FROM rooms r
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings b
    WHERE b.room_id = r.id
      AND LOWER(b.status) = 'confirmed'
      AND b.checkin < DATE '2026-03-14'
      AND b.checkout > DATE '2026-03-12'
)
ORDER BY r.id;


-- QUERY 4:
-- Calculate the total number of booked nights per room
-- during March 2026.
-- Exclude invalid date ranges and cancelled bookings.

SELECT
    r.id,
    r.room_number,
    r.room_type,
    COALESCE(
        SUM(
            CASE
                WHEN b.id IS NOT NULL THEN
                    LEAST(b.checkout, DATE '2026-04-01')
                    -
                    GREATEST(b.checkin, DATE '2026-03-01')
                ELSE 0
            END
        ),
        0
    ) AS nights_booked
FROM rooms r
LEFT JOIN bookings b
    ON r.id = b.room_id
    AND LOWER(b.status) = 'confirmed'
    AND b.checkout > b.checkin
    AND b.checkin < DATE '2026-04-01'
    AND b.checkout > DATE '2026-03-01'
GROUP BY
    r.id,
    r.room_number,
    r.room_type
ORDER BY r.id;


-- =====================================================
-- End of required queries
-- =====================================================
