# Part 6: Bug Reports

**Project:** Shady Meadows B&B – QA Engineer Assessment  
**Testing areas:** RESTful Booker API, Website UI and PostgreSQL Data Verification  
**Environment:** Google Chrome, Windows 11, Postman and PostgreSQL

---

## BUG-01: API accepts malformed JSON with a trailing comma

**Type:** Functional Defect – API Validation  
**Environment:** RESTful Booker API, Postman

**Steps to Reproduce:**
1. Open the booking creation API.
2. Send a POST request with a JSON body containing an invalid trailing comma.
3. Observe the API response.

**Actual Result:** The API accepted the malformed JSON request instead of rejecting it.

**Expected Result:** The API should reject malformed JSON with an appropriate 400 Bad Request response.

**Expected Result Source:** JSON syntax standards and expected API request validation.

**Severity:** Medium  
**Priority:** P2

**Reason:** Accepting malformed input can lead to inconsistent request handling and weak input validation.

**Evidence:** Postman request body containing the trailing comma and the successful API response observed during testing.

---

## BUG-02: API accepts invalid booking date values

**Type:** Functional Defect – API Validation  
**Environment:** RESTful Booker API, Postman

**Steps to Reproduce:**
1. Open the booking creation API.
2. Submit a booking request with invalid booking dates.
3. Observe the HTTP response.
4. Attempt to retrieve the created booking using its booking ID.

**Actual Result:** The API returned HTTP 200 OK for the invalid-date request. A subsequent GET request returned 404 for the booking ID checked during testing.

**Expected Result:** The API should validate booking dates and reject invalid date combinations with an appropriate client error response.

**Expected Result Source:** Booking business rules and API input-validation expectations.

**Severity:** Medium  
**Priority:** P2

**Reason:** Incorrect date validation can result in unreliable booking operations.

**Evidence:** Postman POST response showing HTTP 200 OK and subsequent GET response showing 404.

---

## BUG-03: API accepts a zero room price

**Type:** Data Validation Defect – API  
**Environment:** RESTful Booker API, Postman

**Steps to Reproduce:**
1. Open the booking creation API.
2. Submit a booking request with the total price set to zero.
3. Observe the response.

**Actual Result:** The API returned HTTP 200 OK for the request containing a zero total price.

**Expected Result:** The API should validate the booking price against applicable business rules and reject invalid zero-price bookings where a positive price is required.

**Expected Result Source:** Room pricing requirements and booking business rules.

**Severity:** Medium  
**Priority:** P2

**Reason:** Incorrect price validation can result in inaccurate booking and payment information.

**Evidence:** Postman request containing totalprice: 0 and the corresponding response.

---

## BUG-04: Long room information is difficult to view on the website

**Type:** UX Issue  
**Environment:** Shady Meadows B&B website, Chrome

**Steps to Reproduce:**
1. Open the public website.
2. Navigate to the Rooms section.
3. Inspect the room information and available content.

**Actual Result:** Room information and page content are difficult to navigate and review when moving between sections.

**Expected Result:** Room information should be clearly presented and easily accessible to users.

**Expected Result Source:** Usability and information accessibility expectations.

**Severity:** Low  
**Priority:** P3

**Reason:** This affects the browsing experience but does not directly prevent booking.

**Evidence:** Screenshot of the Rooms section.

---

## BUG-05: Booking form validation does not adequately validate contact information

**Type:** Functional Defect / UX Issue  
**Environment:** Shady Meadows B&B website, Chrome

**Steps to Reproduce:**
1. Navigate to the booking section.
2. Enter guest information.
3. Enter an invalid email or phone number.
4. Attempt to submit the booking form.

**Actual Result:** Contact information validation does not adequately prevent invalid input.

**Expected Result:** The booking form should validate email and phone number formats and provide clear error messages before accepting the information.

**Expected Result Source:** Form validation and data-quality requirements.

**Severity:** Medium  
**Priority:** P2

**Reason:** Invalid contact information can prevent the hotel from communicating with guests.

**Evidence:** Screenshot of the form and the invalid contact information entered during testing.

---

## BUG-06: Database contains a room with zero nightly price

**Type:** Data Quality Issue  
**Environment:** PostgreSQL, assessment booking database

**Steps to Reproduce:**
1. Execute the SQL query to retrieve rooms with zero or invalid prices.
2. Inspect the returned room records.
3. Verify the room price against expected pricing rules.

**Actual Result:** The database contained a room record with room ID 7, room number 203, and a nightly price of 0.

**Expected Result:** Every bookable room should have a valid nightly price according to the room pricing rules.

**Expected Result Source:** Assessment room pricing information and database business rules.

**Severity:** High  
**Priority:** P1

**Reason:** A zero room price can cause incorrect booking totals and revenue calculations.

**Evidence:** SQL query output showing room ID 7, room number 203 and price_per_night = 0.

---

## BUG-07: Booking update and retrieval behaviour requires stronger consistency verification

**Type:** State Management / Data Consistency Issue  
**Environment:** RESTful Booker API, Postman

**Steps to Reproduce:**
1. Create a booking using the POST booking endpoint.
2. Record the returned booking ID.
3. Update the booking using the PUT or PATCH endpoint.
4. Retrieve the same booking using GET.
5. Compare the updated information with the submitted request.

**Actual Result:** Booking update and retrieval were tested, but the assessment observations did not establish a confirmed persistent data mismatch.

**Expected Result:** Successfully updated booking information should be consistently returned by subsequent GET requests.

**Expected Result Source:** REST API update and retrieval expectations.

**Severity:** Medium  
**Priority:** P2

**Reason:** Booking state consistency is important to prevent users from receiving incorrect booking information.

**Evidence:** Saved Postman update request and corresponding GET response.

---

## BUG-08: Admin login does not provide sufficient password visibility support

**Type:** UX / Accessibility Issue  
**Environment:** Shady Meadows B&B website, Chrome

**Steps to Reproduce:**
1. Open the Admin section.
2. Navigate to the login form.
3. Enter a password.
4. Inspect the password field for a visibility control.

**Actual Result:** The password is displayed as masked characters and no show/hide password option is available.

**Expected Result:** The login form should provide an accessible password visibility control so users can verify their input when needed.

**Expected Result Source:** Usability and accessibility best practices.

**Severity:** Low  
**Priority:** P3

**Reason:** The absence of a visibility control can make password entry less convenient, particularly for users who make typing errors.

**Evidence:** Screenshot of the Admin login page showing the password field.

---

## Summary of Findings

| Bug ID | Category | Severity | Priority |
|---|---|---|---|
| BUG-01 | API validation | Medium | P2 |
| BUG-02 | API validation | Medium | P2 |
| BUG-03 | API validation | Medium | P2 |
| BUG-04 | UX | Low | P3 |
| BUG-05 | Form validation | Medium | P2 |
| BUG-06 | Data quality | High | P1 |
| BUG-07 | State consistency – investigation | Medium | P2 |
| BUG-08 | UX / Accessibility | Low | P3 |

**Conclusion:**

The testing activities identified API input-validation concerns, a database pricing anomaly and opportunities to improve the website's usability and accessibility. These findings highlight the importance of validating input at both UI and API levels, maintaining accurate booking data and verifying state changes through independent retrieval checks.

Some findings require further confirmation before being treated as reproducible defects. The attached evidence should be used to distinguish confirmed observations from investigation items.