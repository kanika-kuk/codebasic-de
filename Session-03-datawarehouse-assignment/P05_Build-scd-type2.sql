--Dropping to make sure table doesn't exixts
DROP TABLE dw.DimPassengerSCD;

--Creating passenger table with SCD type 2 fields
CREATE TABLE dw.DimPassengerSCD (
    PassengerKey       BIGINT PRIMARY KEY,
    PassengerID        BIGINT NOT NULL,
    PassengerName      NVARCHAR(255),
    HomeAirportCode    NVARCHAR(255),
    FrequentFlyerTier  NVARCHAR(255),
    is_current         BIT NOT NULL,
    effective_from     DATE NOT NULL,
    effective_to       DATE NULL
);
GO

--Inserting values
INSERT INTO dw.DimPassengerSCD (
    PassengerKey,
    PassengerID,
    PassengerName,
    HomeAirportCode,
    FrequentFlyerTier,
    is_current,
    effective_from,
    effective_to
)
SELECT
    ROW_NUMBER() OVER (ORDER BY passenger_id),
    passenger_id,
    passenger_name,
    home_airport_code,
    frequent_flyer_tier,
    1,
    ISNULL(signup_date, CAST(GETDATE() AS DATE)),
    NULL
FROM dbo.bronze_passengers;
GO

--Updating mismatch info and epireing those passengers id and inserting brand new ones
--since row number can't be used in" when not match" condition so using CTE. However, this will create a gap between surrogate key
--workaround can be done to fix the gaps but it will make the query complex. 
--Since it's a surroagte key and not a business id so gap should not cause any concern
WITH stg_passenger_updates_rn AS
(
    SELECT
        src.*,
        ROW_NUMBER() OVER (ORDER BY src.passenger_id) AS rn
    FROM dbo.stg_passenger_updates src
)
MERGE INTO dw.DimPassengerSCD AS tgt
     USING stg_passenger_updates_rn AS src
        ON tgt.PassengerID = src.passenger_id
      AND tgt.is_current = 1
WHEN MATCHED AND 
            (ISNULL(tgt.FrequentFlyerTier, '') <> ISNULL(src.frequent_flyer_tier, '')
                OR
             ISNULL(tgt.HomeAirportCode, '') <> ISNULL(src.home_airport_code, '')) THEN
    UPDATE SET tgt.is_current   = 0,
               tgt.effective_to = CAST(GETDATE() AS DATE)
WHEN NOT MATCHED BY TARGET THEN
    INSERT (PassengerKey, PassengerID, PassengerName, HomeAirportCode, FrequentFlyerTier, is_current, effective_from, effective_to)
    VALUES (
        (SELECT MAX(PassengerKey) FROM dw.DimPassengerSCD) + src.rn,
        src.passenger_id, src.passenger_name, src.home_airport_code, src.frequent_flyer_tier, 1, 
        CAST(GETDATE() AS DATE), NULL
    );
GO

--Inserting expired ids with new info
INSERT INTO dw.DimPassengerSCD (
    PassengerKey,
    PassengerID,
    PassengerName,
    HomeAirportCode,
    FrequentFlyerTier,
    is_current,
    effective_from,
    effective_to
)
SELECT
    (SELECT MAX(PassengerKey) FROM dw.DimPassengerSCD) + ROW_NUMBER() OVER (ORDER BY passenger_id),
    passenger_id,
    passenger_name,
    home_airport_code,
    frequent_flyer_tier,
    1,
    CAST(GETDATE() AS DATE),
    NULL
FROM dbo.stg_passenger_updates src
JOIN dw.DimPassengerSCD expired
       ON expired.PassengerID = src.passenger_id
      AND expired.is_current = 0
      AND expired.effective_to = CAST(GETDATE() AS DATE)
WHERE NOT EXISTS (
    SELECT 1 FROM dw.DimPassengerSCD cur
    WHERE cur.PassengerID = src.passenger_id AND cur.is_current = 1
);
GO
