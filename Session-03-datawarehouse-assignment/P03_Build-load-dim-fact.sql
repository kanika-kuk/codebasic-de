
--DimDate: UNION removes duplicate dates, ensuring each date appears only once
--All dimensions tables: keeping distinct and not exists to prevent duplicate records from being inserted or failing while running twice due to duplicate addition on FK constraint 
--Airport, aircraft, factsale table: since there is no id from which surrogate key can be generated so simply keeping row number

-- =========================================
-- 1. DATE DIMENSION
-- =========================================
INSERT INTO dw.DimDate (
    DateKey,
    DateValue,
    DayNumber,
    MonthNumber,
    YearNumber
)
SELECT
    CONVERT(INT, CONVERT(CHAR(8), d.DateValue, 112)),
    d.DateValue,
    DAY(d.DateValue),
    MONTH(d.DateValue),
    YEAR(d.DateValue)
FROM (
    SELECT booking_date AS DateValue
    FROM dbo.bronze_bookings

    UNION

    SELECT travel_date
    FROM dbo.bronze_bookings

    UNION

    SELECT flight_date
    FROM dbo.bronze_flights

    UNION

    SELECT signup_date
    FROM dbo.bronze_passengers
) d
WHERE d.DateValue IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM dw.DimDate tgt
    WHERE tgt.DateValue = d.DateValue
);
GO


-- =========================================
-- 2. PASSENGER DIMENSION
-- =========================================
INSERT INTO dw.DimPassenger (
    PassengerKey,
    PassengerID,
    PassengerName,
    HomeAirportCode,
    FrequentFlyerTier,
    SignupDate
)
SELECT DISTINCT
    ISNULL((SELECT MAX(passenger_id) FROM dbo.bronze_passengers), 0)
        + ROW_NUMBER() OVER (ORDER BY src.passenger_id),
    src.passenger_id,
    src.passenger_name,
    src.home_airport_code,
    src.frequent_flyer_tier,
    src.signup_date
FROM dbo.bronze_passengers src
WHERE NOT EXISTS (
    SELECT 1
    FROM dw.DimPassenger tgt
    WHERE tgt.PassengerID = src.passenger_id
);
GO


-- =========================================
-- 3. FLIGHT DIMENSION
-- =========================================
INSERT INTO dw.DimFlight (
    FlightKey,
    FlightID,
    FlightNumber
)
SELECT DISTINCT
    ISNULL((SELECT MAX(flight_id) FROM dbo.bronze_flights), 0)
        + ROW_NUMBER() OVER (ORDER BY src.flight_id),
    src.flight_id,
    src.flight_number
FROM dbo.bronze_flights src
WHERE NOT EXISTS (
    SELECT 1
    FROM dw.DimFlight tgt
    WHERE tgt.FlightID = src.flight_id
);
GO


-- =========================================
-- 4. AIRPORT DIMENSION
-- =========================================
INSERT INTO dw.DimAirport (
    AirportKey,
    AirportCode,
    AirportName,
    City,
    Country,
    Region
)
SELECT DISTINCT
    ROW_NUMBER() OVER (ORDER BY src.airport_code),
    src.airport_code,
    src.airport_name,
    src.city,
    src.country,
    src.region
FROM dbo.bronze_airports src
WHERE NOT EXISTS (
    SELECT 1
    FROM dw.DimAirport tgt
    WHERE tgt.AirportCode = src.airport_code
);
GO


-- =========================================
-- 5. AIRCRAFT DIMENSION
-- =========================================
INSERT INTO dw.DimAircraft (
    AircraftKey,
    AircraftCode,
    Model,
    Manufacturer,
    SeatCapacity
)
SELECT DISTINCT
    ROW_NUMBER() OVER (ORDER BY src.aircraft_code),
    src.aircraft_code,
    src.model,
    src.manufacturer,
    src.seat_capacity
FROM dbo.bronze_aircraft src
WHERE NOT EXISTS (
    SELECT 1
    FROM dw.DimAircraft tgt
    WHERE tgt.AircraftCode = src.aircraft_code
);
GO


-- =========================================
-- 6. CENTRAL FACT TABLE
-- =========================================
INSERT INTO dw.FactTicketSales (
    FactTicketSalesKey,
    DateKey,
    PassengerKey,
    FlightKey,
    AirportKey,
    AircraftKey,
    FareAmount,
    TaxAmount,
    MilesEarned
)
SELECT
    ROW_NUMBER() OVER (ORDER BY b.booking_id),
    d.DateKey,
    p.PassengerKey,
    fl.FlightKey,
    a.AirportKey,
    ac.AircraftKey,
    ISNULL(b.fare_amount, 0),
    ISNULL(b.tax_amount, 0),
    ISNULL(b.miles_earned, 0)
FROM dbo.bronze_bookings b

INNER JOIN dbo.bronze_flights bf
    ON b.flight_id = bf.flight_id

INNER JOIN dw.DimDate d
    ON b.booking_date = d.DateValue

INNER JOIN dw.DimPassenger p
    ON b.passenger_id = p.PassengerID

INNER JOIN dw.DimFlight fl
    ON b.flight_id = fl.FlightID

INNER JOIN dw.DimAirport a
    ON bf.origin_airport_code = a.AirportCode

INNER JOIN dw.DimAircraft ac
    ON bf.aircraft_code = ac.AircraftCode

WHERE NOT EXISTS (
    SELECT 1
    FROM dw.FactTicketSales tgt
    WHERE tgt.DateKey = d.DateKey
      AND tgt.PassengerKey = p.PassengerKey
);
GO


-- ==========================================
-- Check 1: dimensions and fact are populated
-- ==========================================
SELECT 'DimDate' AS table_name, COUNT(*) AS rows FROM dw.DimDate
UNION ALL 
SELECT 'DimPassenger', COUNT(*) FROM dw.DimPassenger
UNION ALL 
SELECT 'DimFlight', COUNT(*) FROM dw.DimFlight
UNION ALL 
SELECT 'DimAirport', COUNT(*) FROM dw.DimAirport
UNION ALL 
SELECT 'DimAircraft', COUNT(*) FROM dw.DimAircraft
UNION ALL 
SELECT 'FactTicketSales', COUNT(*) FROM dw.FactTicketSales;


-- =========================================
-- Check 2: Compare row counts
-- =========================================
SELECT
    (SELECT COUNT(*) FROM dbo.bronze_bookings) AS BronzeBookingCount,
    (SELECT COUNT(*) FROM dw.FactTicketSales) AS FactSalesCount;



-- ===================================================================================
-- Check 3: Verify that every fact row resolves to its dimensions
-- It will give 0 as there is no row from fact table that are not there in dim tables
-- ===================================================================================
SELECT COUNT(*) AS UnresolvedDimensionRows
FROM dw.FactTicketSales f

LEFT JOIN dw.DimDate bd
    ON f.DateKey = bd.DateKey

LEFT JOIN dw.DimPassenger p
    ON f.PassengerKey = p.PassengerKey

LEFT JOIN dw.DimFlight fl
    ON f.FlightKey = fl.FlightKey

LEFT JOIN dw.DimAirport oa
    ON f.AirportKey = oa.AirportKey

LEFT JOIN dw.DimAircraft ac
    ON f.AircraftKey = ac.AircraftKey

WHERE
    bd.DateKey IS NULL
    OR p.PassengerKey IS NULL
    OR fl.FlightKey IS NULL
    OR oa.AirportKey IS NULL
    OR ac.AircraftKey IS NULL;
