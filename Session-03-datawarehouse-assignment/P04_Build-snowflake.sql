--IDENTITY(1,1) is another way to auto generate surrogate key
--TRADEOFF: Normalizing the airport geography into separate airport, city, and country tables reduces data duplication and improves data consistency
--However, introduces additional joins and makes reporting queries slightly more complex.

-- ================================================================
-- Making sure table doesn't exists and dropping based on FK order
-- ================================================================
DROP TABLE IF EXISTS dw.DimAirportNormalized;
GO

DROP TABLE IF EXISTS dw.DimCity;
GO

DROP TABLE IF EXISTS dw.DimCountry;
GO

-- =========================================
-- 1. Country DIMENSION
-- =========================================
CREATE TABLE dw.DimCountry (
    CountryKey  BIGINT IDENTITY(1,1) PRIMARY KEY,
    CountryName NVARCHAR(255) NOT NULL UNIQUE,
    Region      NVARCHAR(255)
);
GO


--MAX(region) ensures one country record even if multiple airports belong to that country. 
--This assumes each country has one consistent region.
INSERT INTO dw.DimCountry (
    CountryName,
    Region
)
SELECT
    country,
    MAX(region)
FROM dbo.bronze_airports
WHERE country IS NOT NULL
GROUP BY country;
GO


-- =========================================
-- 2. City DIMENSION
-- =========================================
CREATE TABLE dw.DimCity (
    CityKey     BIGINT IDENTITY(1,1) PRIMARY KEY,
    CityName    NVARCHAR(255) NOT NULL,
    CountryKey  BIGINT NOT NULL REFERENCES dw.DimCountry(CountryKey),
    UNIQUE (CityName, CountryKey)
);
GO

INSERT INTO dw.DimCity (
    CityName,
    CountryKey
)
SELECT DISTINCT
    a.city,
    c.CountryKey
FROM dbo.bronze_airports a
INNER JOIN dw.DimCountry c
    ON a.country = c.CountryName
WHERE a.city IS NOT NULL;
GO


-- =========================================
-- 3. Airport DIMENSION
-- =========================================
CREATE TABLE dw.DimAirportNormalized (
    AirportKey  BIGINT IDENTITY(1,1) PRIMARY KEY,
    AirportCode NVARCHAR(255) NOT NULL UNIQUE,
    AirportName NVARCHAR(255),
    CityKey     BIGINT NOT NULL REFERENCES dw.DimCity(CityKey)
);
GO

INSERT INTO dw.DimAirportNormalized (
    AirportCode,
    AirportName,
    CityKey
)
SELECT DISTINCT
    a.airport_code,
    a.airport_name,
    c.CityKey
FROM dbo.bronze_airports a
INNER JOIN dw.DimCountry co
    ON a.country = co.CountryName
INNER JOIN dw.DimCity c
    ON a.city = c.CityName
    AND c.CountryKey = co.CountryKey;
GO


-- ====================================================================
-- Check 1: query can resolve an airport all the way up to its country.
-- ====================================================================
SELECT
    a.AirportKey,
    a.AirportCode,
    a.AirportName,
    c.CityName,
    co.CountryName,
    co.Region
FROM dw.DimAirportNormalized a
INNER JOIN dw.DimCity c
    ON a.CityKey = c.CityKey
INNER JOIN dw.DimCountry co
    ON c.CountryKey = co.CountryKey;
