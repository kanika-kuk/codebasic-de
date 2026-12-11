### 1. Grain

-- Grain: Each row represents a single booking made by a passenger for a specific flight,
-- capturing the booking details, travel information, fare, taxes, booking status,
-- and miles earned for that booking.

### 2. Column Classification
**Dimension Keys / Dimension-related columns:**
- `booking_id` – Booking identifier
- `passenger_id` – Passenger identifier
- `flight_id` – Flight identifier
- `booking_date` – Booking date
- `travel_date` – Travel date
- `fare_class` – Fare category
- `booking_status` – Booking status
- `flight_number` – Flight number
- `origin_airport_code` – Departure airport
- `dest_airport_code` – Destination airport
- `aircraft_code` – Aircraft identifier
- `flight_date` – Flight date

**Measures:**
- `fare_amount` – Fare collected per booking
- `tax_amount` – Tax collected per booking
- `miles_earned` – Miles earned per booking

### 3. Additive vs. Non-additive Measures

-- Additive measures: fare_amount, tax_amount and miles_earned can be summed across bookings. 
-- Non-additive measures: average fare, profit margin (%) and discount percentage, as these cannot be meaningfully summed across records.
