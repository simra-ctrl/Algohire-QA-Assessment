
# Part 5 – Data Audit Report

**Project:** Shady Meadows B&B  
**Database:** PostgreSQL  
**Scope:** Rooms, Guests, Bookings, Payments and Messages

## 1. Audit Summary

The purpose of this audit is to identify data-quality problems in the sample booking database using SQL queries.

| Finding ID | Table | Data problem | Result | Severity |
|---|---|---|---|---|
| DA-01 | Rooms | Duplicate room number | Found | High |
| DA-02 | Rooms | Missing room price | Found | High |
| DA-03 | Rooms | Zero room price | Found | High |
| DA-04 | Rooms | Invalid bed count | Not found | Pass |
| DA-05 | Guests | Duplicate email addresses | Found | High |
| DA-06 | Guests | Missing email addresses | Not found | Pass |
| DA-07 | Guests | Invalid email format | Found | Medium |
| DA-08 | Guests | Duplicate phone numbers | Found | Medium |
| DA-09 | Guests | Missing phone numbers | Found | Medium |
| DA-10 | Bookings | Invalid room reference | Found | High |
| DA-11 | Bookings | Invalid guest reference | Found | High |
| DA-12 | Bookings | Invalid booking dates | Found | High |
| DA-13 | Bookings | Zero or negative booking price | Not found | Pass |
| DA-14 | Bookings | Overlapping confirmed bookings | Found | Critical |
| DA-15 | Bookings | Inconsistent status capitalization | Found | Low |
| DA-16 | Payments | Possible duplicate payment records | Found | High |
| DA-17 | Payments | Payment linked to non-existent booking | Found | High |
| DA-18 | Payments | Captured payment amount mismatch | Found | Critical |
| DA-19 | Messages | Message linked to non-existent guest | Found | Medium |
| DA-20 | Bookings | Booking price mismatch | Found | High |

## 2. Rooms Table Findings

### DA-01: Duplicate Room Number

**SQL Query:**

```sql
SELECT room_number, COUNT(*) AS duplicate_count
FROM rooms
GROUP BY room_number
HAVING COUNT(*) > 1;
```

**Output:**

| room_number | duplicate_count |
|---|---:|
| 101 | 2 |

**Possible application bug:** The room creation form allows an administrator to create multiple rooms with the same room number.

**Database prevention:** UNIQUE constraint on room_number.

### DA-02: Missing Room Price

**SQL Query:**

```sql
SELECT id, room_number, price_per_night
FROM rooms
WHERE price_per_night IS NULL;
```

**Output:**

| id | room_number | price_per_night |
|---:|---|---|
| 5 | 202 | NULL |

**Possible application bug:** The room setup form allows saving a room without entering its nightly price.

**Database prevention:** NOT NULL constraint and CHECK (price_per_night > 0).

### DA-03: Zero Room Price

**SQL Query:**

```sql
SELECT id, room_number, price_per_night
FROM rooms
WHERE price_per_night <= 0;
```

**Output:**

| id | room_number | price_per_night |
|---:|---|---:|
| 7 | 203 | 0 |

**Possible application bug:** The room setup form accepts zero as a valid room price.

**Database prevention:** CHECK (price_per_night > 0).

### DA-04: Invalid Bed Count

**SQL Query:**

```sql
SELECT id, room_number, beds
FROM rooms
WHERE beds IS NULL OR beds <= 0;
```

**Output:** 0 rows.

**Result:** No invalid bed counts found.

**Database prevention:** NOT NULL and CHECK (beds > 0).
```

## 3. Guests Table Findings

### DA-05 – Duplicate Email Addresses

**Query:**
```sql
SELECT LOWER(email) AS email, COUNT(*) AS duplicate_count
FROM guests
WHERE email IS NOT NULL
GROUP BY LOWER(email)
HAVING COUNT(*) > 1;
```

**Output:** `rahul.verma@example.com` appears twice (Guest IDs 1 and 4).

**Possible application bug:** The registration process may allow users to register with an email address that already exists, without checking case-insensitively.

**Database prevention:** Create a unique index on `LOWER(email)` after correcting existing duplicates.

### DA-06 – Missing Email Addresses

**Query:**
```sql
SELECT id, firstname, lastname, email
FROM guests
WHERE email IS NULL OR TRIM(email) = '';
```

**Output:** No rows returned.

**Possible application bug:** No missing-email issue was found in the supplied data.

**Database prevention:** Add a `NOT NULL` constraint and a check to prevent blank email values.

### DA-07 – Invalid Email Format

**Query:**
```sql
SELECT id, firstname, lastname, email
FROM guests
WHERE email IS NOT NULL
AND email !~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$';
```

**Output:** Guest ID 5 – Fatima Khan – `fatima.khanexample.com`.

**Possible application bug:** The registration form may accept an email address without validating its format.

**Database prevention:** Add an email-format check constraint or validate email format before inserting the record.

### DA-08 – Duplicate Phone Numbers

**Query:**
```sql
SELECT phone, COUNT(*) AS duplicate_count
FROM guests
WHERE phone IS NOT NULL
GROUP BY phone
HAVING COUNT(*) > 1;
```

**Output:** Phone number `9800000001` appears twice (Guest IDs 1 and 4).

**Possible application bug:** The application may allow duplicate phone numbers during guest registration.

**Database prevention:** Add a unique constraint on phone only if the business rules require every guest to have a unique phone number. Shared family numbers may be legitimate.

### DA-09 – Missing Phone Number

**Query:**
```sql
SELECT id, firstname, lastname, phone
FROM guests
WHERE phone IS NULL OR TRIM(phone) = '';
```

**Output:** Guest ID 3 – Arjun Mehta – phone is NULL.

**Possible application bug:** The guest registration form may allow users to submit the form without a phone number.

**Database prevention:** Add a `NOT NULL` constraint if phone numbers are mandatory.

## 4. Bookings Table Findings

### DA-10 – Booking References a Non-Existent Room

**Query:**
```sql
SELECT b.id, b.room_id
FROM bookings b
LEFT JOIN rooms r ON b.room_id = r.id
WHERE r.id IS NULL;
```

**Output:** Booking ID 6 references Room ID 9, which does not exist.

**Possible application bug:** The booking API may accept an invalid room ID instead of checking whether the room exists.

**Database prevention:** Add a foreign key constraint on `bookings.room_id` referencing `rooms(id)`.

### DA-11 – Booking References a Non-Existent Guest

**Query:**
```sql
SELECT b.id, b.guest_id
FROM bookings b
LEFT JOIN guests g ON b.guest_id = g.id
WHERE g.id IS NULL;
```

**Output:** Booking ID 7 references Guest ID 42, which does not exist.

**Possible application bug:** The booking process may not validate whether the guest exists.

**Database prevention:** Add a foreign key constraint on `bookings.guest_id` referencing `guests(id)`.

### DA-12 – Invalid Booking Dates

**Query:**
```sql
SELECT id, checkin, checkout
FROM bookings
WHERE checkout <= checkin;
```

**Output:**
- Booking ID 3: Check-in 2026-03-05, checkout 2026-03-03.
- Booking ID 4: Check-in and checkout are both 2026-03-20.

**Possible application bug:** The booking form or API may accept checkout dates earlier than or equal to check-in dates.

**Database prevention:** Add a check constraint requiring `checkout > checkin`.

### DA-13 – Invalid Booking Total Price

**Query:**
```sql
SELECT id, totalprice
FROM bookings
WHERE totalprice <= 0;
```

**Output:** No rows returned.

**Possible application bug:** No zero or negative booking total was found in the supplied data.

**Database prevention:** Add a check constraint requiring `totalprice > 0`.

### DA-14 – Overlapping Confirmed Bookings

**Query:**
```sql
SELECT
    b1.room_id,
    b1.id AS booking_1,
    b2.id AS booking_2,
    b1.checkin AS booking_1_checkin,
    b1.checkout AS booking_1_checkout,
    b2.checkin AS booking_2_checkin,
    b2.checkout AS booking_2_checkout
FROM bookings b1
JOIN bookings b2
    ON b1.room_id = b2.room_id
   AND b1.id < b2.id
WHERE LOWER(b1.status) = 'confirmed'
  AND LOWER(b2.status) = 'confirmed'
  AND b1.checkin < b2.checkout
  AND b2.checkin < b1.checkout;
```

**Output:** Room ID 1 has overlapping bookings:
- Booking ID 1: 2026-03-10 to 2026-03-14.
- Booking ID 2: 2026-03-12 to 2026-03-15.

The bookings overlap for two nights: March 12 and March 13.

**Possible application bug:** The booking system may not check room availability before confirming a booking, allowing two guests to reserve the same room for overlapping dates.

**Database prevention:** Use a PostgreSQL exclusion constraint on room ID and booking date range to prevent overlapping confirmed bookings. Existing conflicts must be corrected first. The `btree_gist` extension is commonly used for this.

### DA-15 – Inconsistent Booking Status Capitalization

**Query:**
```sql
SELECT id, status
FROM bookings
WHERE status <> LOWER(status);
```

**Output:** Booking ID 8 has status `Confirmed`, while other confirmed bookings use `confirmed`.

**Possible application bug:** Different parts of the application may save booking status using inconsistent capitalization.

**Database prevention:** Standardize status values and add a check constraint allowing only approved values, such as `confirmed`, `cancelled`, and `pending`.

## 5. Payments Table Findings

### DA-16 – Possible Duplicate Payment Records

**Query:**
```sql
SELECT
    booking_id,
    amount,
    kind,
    status,
    COUNT(*) AS record_count
FROM payments
GROUP BY booking_id, amount, kind, status
HAVING COUNT(*) > 1;
```

**Output:** Booking ID 2 has two captured charge records of £7,500 each.

**Possible application bug:** The payment process may have submitted or recorded the same payment more than once, possibly due to repeated requests.

**Database prevention:** Store a unique payment-provider transaction ID or idempotency key and enforce uniqueness on it. The matching records should be investigated before being classified as confirmed duplicates.

### DA-17 – Payment References a Non-Existent Booking

**Query:**
```sql
SELECT p.id, p.booking_id, p.amount
FROM payments p
LEFT JOIN bookings b ON p.booking_id = b.id
WHERE b.id IS NULL;
```

**Output:** Payment ID 7 references Booking ID 15, which does not exist.

**Possible application bug:** The payment process may allow a payment record to be created without verifying the associated booking.

**Database prevention:** Add a foreign key constraint on `payments.booking_id` referencing `bookings(id)`.

### DA-18 – Captured Payment Amount Does Not Match Booking Total

**Query:**
```sql
SELECT
    p.id AS payment_id,
    p.booking_id,
    p.amount AS payment_amount,
    b.totalprice AS booking_total
FROM payments p
JOIN bookings b ON p.booking_id = b.id
WHERE p.status = 'captured'
  AND p.amount <> b.totalprice;
```

**Output:** Payment ID 5:
- Booking ID: 8
- Captured payment: £25,000
- Booking total: £21,000

**Possible application bug:** The payment process may have charged an amount different from the booking total or used an incorrect amount.

**Database prevention:** Validate payment amounts against the booking balance in the payment transaction. Reconciliation must also account for legitimate partial payments, multiple charges, and refunds.

## 6. Messages Table Findings

### DA-19 – Message References a Non-Existent Guest

**Query:**
```sql
SELECT m.id, m.guest_id, m.subject
FROM messages m
LEFT JOIN guests g ON m.guest_id = g.id
WHERE g.id IS NULL;
```

**Output:** Message ID 3 references Guest ID 99, which does not exist.

**Possible application bug:** The messaging system may allow a message to be stored with an invalid guest ID.

**Database prevention:** Add a foreign key constraint on `messages.guest_id` referencing `guests(id)`.

## 7. Cross-Table Data Validation

### DA-20 – Booking Total Does Not Match Room Price

**Query:**
```sql
SELECT
    b.id AS booking_id,
    b.room_id,
    r.price_per_night,
    b.checkin,
    b.checkout,
    (b.checkout - b.checkin) AS nights,
    b.totalprice AS actual_total,
    (b.checkout - b.checkin) * r.price_per_night AS expected_total
FROM bookings b
JOIN rooms r ON b.room_id = r.id
WHERE r.price_per_night IS NOT NULL
  AND b.totalprice <>
      (b.checkout - b.checkin) * r.price_per_night
  AND b.checkout > b.checkin;
```

**Output:** Booking ID 8:
- Room ID: 4
- Price per night: £6,500
- Check-in: 2026-03-25
- Checkout: 2026-03-28
- Number of nights: 3
- Expected total: £19,500
- Actual total: £21,000
- Difference: £1,500

**Possible application bug:** The booking process may calculate the total price incorrectly or use an outdated room price.

**Database prevention:** Calculate the booking price using trusted server-side logic and validate it before saving. If taxes, fees, or discounts are supported, store and reconcile those separately.

## 8. Overall Conclusion

The audit identified issues involving duplicate room numbers, missing and invalid guest details, invalid foreign-key references, invalid booking dates, overlapping bookings, inconsistent status values, possible duplicate payments, and payment or booking price mismatches.

The most serious issue is the overlapping confirmed bookings for Room ID 1 because the same room is assigned to two bookings for the same nights.

These findings demonstrate the importance of application-level validation and database constraints. Both are needed to maintain reliable booking and payment data.

**Note:** This audit uses the supplied sample dataset. Some findings, such as duplicate phone numbers, repeated payment records, and price differences, require business-rule confirmation before being treated as definite defects.
