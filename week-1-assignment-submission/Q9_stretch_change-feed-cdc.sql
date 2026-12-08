---Answer 9 -- CDC
---Enabeling first at database and then on table
---Using static data to update and insert since focus is on CDC
---Then checking CDC result
IF NOT EXISTS (
    SELECT 1
    FROM sys.databases
    WHERE name = DB_NAME()  -- enabling on DB
      AND is_cdc_enabled = 1
)
BEGIN
    EXEC sys.sp_cdc_enable_db;
END
GO

--enabling on table
IF NOT EXISTS (
    SELECT 1
    FROM cdc.change_tables
    WHERE source_object_id = OBJECT_ID('dbo.dim_product')
)
BEGIN
    EXEC sys.sp_cdc_enable_table
        @source_schema = 'dbo',
        @source_name = 'dim_product',
        @role_name = NULL,
        @supports_net_changes = 0;
END
GO

--All the changes -- Update, Insert, Delete
MERGE INTO dim_product AS prod
USING
(
    VALUES
        (900000, 'TabAir Tablet Pro 4 Gen2', 112, 33554, 25110.990234375, '2024-05-07'),
        (900001, 'AirBeats Earbuds Lite 2 Gen2', 115, 6022, 3914.14990234375, '2024-12-15'),
        (900400, 'TabAir Tablet Pro 4 Gen2', 112, 33554, 25110.990234375, '2024-05-07')
) AS static_prod (product_id, product_name, category_id, unit_price, unit_cost, launch_date)

ON prod.product_id = static_prod.product_id
WHEN MATCHED AND prod.product_id = 900000
THEN DELETE
WHEN MATCHED
     AND (prod.unit_price <> static_prod.unit_price)
THEN
    UPDATE SET
        prod.unit_price = static_prod.unit_price

WHEN NOT MATCHED BY TARGET
THEN
    INSERT (product_id, product_name, category_id, unit_price, unit_cost, launch_date)
    VALUES (static_prod.product_id, static_prod.product_name, static_prod.category_id, static_prod.unit_price, static_prod.unit_cost, static_prod.launch_date)
;

---checking CDC result 
SELECT
    CASE __$operation
        WHEN 1 THEN 'DELETE'
        WHEN 2 THEN 'INSERT'
        WHEN 3 THEN 'UPDATE_BEFORE'
        WHEN 4 THEN 'UPDATE_AFTER'
    END AS OperationType,
    product_id, product_name, category_id, unit_price, unit_cost, launch_date,
    __$start_lsn
FROM cdc.dbo_dim_product_CT
ORDER BY __$start_lsn;
GO
