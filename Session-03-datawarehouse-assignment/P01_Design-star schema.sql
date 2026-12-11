-- Making sure that schema doesn't exists and then creating data warehouse schema
IF SCHEMA_ID('dw') IS NULL
    EXEC('CREATE SCHEMA dw');
GO

-- Dropping tables first to make sure it doesn't exists. Starting with central fact table due to forgein key constaints 
-- All the fields with "key" in it are surrogate key and IDs fields are business IDs


DROP TABLE IF EXISTS dw.FactTicketSales;
GO

-- =========================================
-- 1. DATE DIMENSION
-- =========================================
DROP TABLE IF EXISTS dw.DimDate;
GO

CREATE TABLE dw.DimDate (
    DateKey       INT PRIMARY KEY,
    DateValue     DATE NOT NULL UNIQUE,
    DayNumber     INT,
    MonthNumber   INT,
    YearNumber    INT
);
GO

-- =========================================
-- 2. PASSENGER DIMENSION
-- =========================================
DROP TABLE IF EXISTS dw.DimPassenger;
GO

CREATE TABLE dw.DimPassenger (
    PassengerKey       BIGINT PRIMARY KEY,
    PassengerID        BIGINT NOT NULL UNIQUE,
    PassengerName      NVARCHAR(255),
    HomeAirportCode    NVARCHAR(255),
    FrequentFlyerTier  NVARCHAR(255),
    SignupDate         DATE
);
GO

-- =========================================
-- 3. FLIGHT DIMENSION
-- =========================================
DROP TABLE IF EXISTS dw.DimFlight;
GO

CREATE TABLE dw.DimFlight (
    FlightKey     BIGINT PRIMARY KEY,
    FlightID      BIGINT NOT NULL UNIQUE,
    FlightNumber  NVARCHAR(255)
);
GO

-- =========================================
-- 4. AIRPORT DIMENSION
-- =========================================
DROP TABLE IF EXISTS dw.DimAirport;
GO

CREATE TABLE dw.DimAirport (
    AirportKey   BIGINT PRIMARY KEY,
    AirportCode  NVARCHAR(255) NOT NULL UNIQUE,
    AirportName  NVARCHAR(255),
    City         NVARCHAR(255),
    Country      NVARCHAR(255),
    Region       NVARCHAR(255)
);
GO

-- =========================================
-- 5. AIRCRAFT DIMENSION
-- =========================================
DROP TABLE IF EXISTS dw.DimAircraft;
GO

CREATE TABLE dw.DimAircraft (
    AircraftKey   BIGINT PRIMARY KEY,
    AircraftCode  NVARCHAR(255) NOT NULL UNIQUE,
    Model         NVARCHAR(255),
    Manufacturer  NVARCHAR(255),
    SeatCapacity  BIGINT
);
GO

-- =========================================
-- 6. CENTRAL FACT TABLE
-- =========================================
CREATE TABLE dw.FactTicketSales (
    FactTicketSalesKey BIGINT PRIMARY KEY,

    -- Dimension foreign keys
    DateKey      INT NOT NULL,
    PassengerKey       BIGINT NOT NULL,
    FlightKey          BIGINT NOT NULL,
    AirportKey   BIGINT NOT NULL,
    AircraftKey        BIGINT NOT NULL,

    -- Additive measures
    FareAmount   DECIMAL(18,2) NOT NULL,
    TaxAmount    DECIMAL(18,2) NOT NULL,
    MilesEarned  BIGINT NOT NULL,

    -- Foreign key constraints
    CONSTRAINT FK_Fact_Date
        FOREIGN KEY (DateKey)
        REFERENCES dw.DimDate(DateKey),

    CONSTRAINT FK_Fact_Passenger
        FOREIGN KEY (PassengerKey)
        REFERENCES dw.DimPassenger(PassengerKey),

    CONSTRAINT FK_Fact_Flight
        FOREIGN KEY (FlightKey)
        REFERENCES dw.DimFlight(FlightKey),

    CONSTRAINT FK_Fact_Airport
        FOREIGN KEY (AirportKey)
        REFERENCES dw.DimAirport(AirportKey),

    CONSTRAINT FK_Fact_Aircraft
        FOREIGN KEY (AircraftKey)
        REFERENCES dw.DimAircraft(AircraftKey)
);
GO
