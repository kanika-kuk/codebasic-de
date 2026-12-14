# Medallion Architecture and Data Contract

## (a) Medallion Layer Mapping

The pipeline follows the Medallion Architecture, where data moves through Bronze, Silver and Gold layers.

### Bronze Layer – Raw Source Data

| Table | Layer | Reason |
|---|---|---|
| bronze_airports | Bronze | Contains raw airport information received from the source system. |
| bronze_aircraft | Bronze | Stores raw aircraft details, including model, manufacturer and seat capacity. |
| bronze_passengers | Bronze | Contains original passenger information received from the source. |
| bronze_flights | Bronze | Stores raw flight details, including flight number, route and aircraft. |
| bronze_bookings | Bronze | Contains raw booking transactions, including fares, taxes and booking status. |

### Silver Layer – Staging and Prepared Data

| Table | Layer | Reason |
|---|---|---|
| stg_passenger_updates | Silver | Holds incoming passenger changes for validation and processing before applying SCD Type 2 logic. |

### Gold Layer – Business-Ready Dimensional Model

| Table | Layer | Reason |
|---|---|---|
| DimDate | Gold | Provides standardized calendar attributes for analytical reporting. |
| DimPassenger | Gold | Stores passenger information as a business dimension. |
| DimPassengerSCD | Gold | Maintains historical passenger versions using SCD Type 2. |
| DimFlight | Gold | Provides flight attributes for analytical queries. |
| DimAirport | Gold | Provides airport attributes in a denormalized dimension. |
| DimAircraft | Gold | Provides aircraft attributes for reporting and analysis. |
| FactTicketSales | Gold | Stores booking-related measures and dimension keys for sales analytics. |
| DimCountry | Gold | Stores country-level geographical information in the normalized dimensional model. |
| DimCity | Gold | Stores city information linked to countries. |
| DimAirportNormalized | Gold | Stores airport information linked to the normalized city and country dimensions. |

**Note:** The normalized airport tables represent an alternative snowflake dimensional model for comparison with the original denormalized DimAirport table.

---

## (b) Data Contract – bronze_bookings

### 1. Overview

| Attribute | Details |
|---|---|
| Dataset name | bronze_bookings |
| Layer | Bronze |
| Description | Contains raw airline booking transactions received from the booking source system. |
| Data producer | Airline Booking Management System |
| Data consumer | Data Engineering / Analytics Platform |
| Owner | Booking Platform Product Owner (source owner); Data Engineering Team (data pipeline owner) |
| Delivery frequency | Daily |
| Freshness SLA | Previous day's booking data must be available by 06:00 AM IST on the following day. |

### 2. Schema Definition

| Column | Data Type | Description |
|---|---|---|
| booking_id | BIGINT | Unique identifier for each booking. |
| passenger_id | BIGINT | Identifier of the passenger associated with the booking. |
| flight_id | BIGINT | Identifier of the booked flight. |
| booking_date | DATE | Date on which the booking was created. |
| travel_date | DATE | Scheduled travel date. |
| fare_class | NVARCHAR(255) | Booking fare category. |
| fare_amount | DECIMAL(18,2) | Base fare charged for the booking. |
| tax_amount | DECIMAL(18,2) | Applicable taxes charged. |
| booking_status | NVARCHAR(255) | Current status of the booking. |
| miles_earned | BIGINT | Frequent flyer miles earned from the booking. |

### 3. Primary Key and Data Quality Rules

- `booking_id` must be unique and non-null.
- `passenger_id` and `flight_id` must reference valid passenger and flight records.
- `booking_date` and `travel_date` must contain valid date values.
- `fare_amount`, `tax_amount` and `miles_earned` must not be negative.
- The source must provide all required columns with the agreed data types.

### 4. Allowed Values

**fare_class**

Proposed allowed values:

- Economy
- Premium Economy
- Business
- First Class

**booking_status**

Proposed allowed values:

- NoShow
- Confirmed
- Cancelled

The producer and consumer teams must formally agree on these enumerations. New values should not be introduced without notifying the data engineering team.

### 5. Freshness and Delivery SLA

- Data must be delivered daily.
- Previous day's booking transactions must arrive by 06:00 AM IST.
- Any delay beyond the agreed SLA must be communicated to the data engineering team.
- Failed or incomplete deliveries must be reported and reprocessed.

### 6. Schema Change Management

#### Breaking Change Example

Changing the data type of `booking_id` from `BIGINT` to `NVARCHAR(255)`.

**Why it is breaking:**

- Existing downstream transformations and joins may fail.
- The change can affect primary-key relationships and data validation.
- Consumers may need to modify their pipelines.

Such changes require prior notification, impact assessment and consumer approval.

#### Non-Breaking Change Example

Adding a new nullable column named `promotion_code` of type `NVARCHAR(100)`.

**Why it is non-breaking:**

- Existing columns and their data types remain unchanged.
- Existing consumers can continue processing the current schema.
- Consumers can adopt the new column when required.

### 7. Change Notification

- Breaking changes must be communicated at least 30 days before implementation.
- Non-breaking changes must be communicated before deployment.
- The data contract must be updated whenever an approved schema or business-rule change occurs.
  
