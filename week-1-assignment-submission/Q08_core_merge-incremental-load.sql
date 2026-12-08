---Answer 8 - merge operation -- each step explained further
-- Store before and after row counts
DECLARE @BeforeCount BIGINT;
DECLARE @AfterCount BIGINT;

-- Capture MERGE actions and old/new values
DECLARE @MergeAudit TABLE
(
    action_type VARCHAR(10),
    order_id BIGINT,
    old_status VARCHAR(30),
    new_status VARCHAR(30),
    old_total DECIMAL(18,2),
    new_total DECIMAL(18,2)
);

-- Capture count before MERGE
SELECT @BeforeCount = COUNT_BIG(*)
FROM dbo.fact_orders;


--Incremental load with stored output in temp table
MERGE INTO fact_orders AS tgt
USING stg_orders_incr AS src
ON tgt.order_id = src.order_id

WHEN MATCHED AND (
       ISNULL(tgt.order_status,'') <> ISNULL(src.order_status,'')
    OR ISNULL(tgt.order_total,'') <> ISNULL(src.order_total,'')
)
THEN UPDATE SET
    tgt.order_status = src.order_status,
    tgt.order_total = src.order_total

WHEN NOT MATCHED BY TARGET THEN
INSERT (order_id, order_date, customer_id, sales_rep_id, order_status, order_total)
VALUES (order_id, order_date, customer_id, sales_rep_id, order_status, order_total)

OUTPUT
    $action,
    inserted.order_id,
    deleted.order_status,
    inserted.order_status,
    deleted.order_total,
    inserted.order_total
INTO @MergeAudit;



-- Capture count after MERGE
SELECT @AfterCount = COUNT_BIG(*)
FROM dbo.fact_orders;

-- showing the count difference
SELECT
    @BeforeCount AS row_count_before,
    @AfterCount AS row_count_after,
    @AfterCount - @BeforeCount AS net_rows_added;

-- sample row updated
SELECT TOP 10
    order_id,
    old_status,
    new_status,
    old_total,
    new_total
FROM @MergeAudit
WHERE action_type = 'UPDATE'
ORDER BY order_id;

--records affected
SELECT
    action_type,
    COUNT(*) AS records_affected
FROM @MergeAudit
GROUP BY action_type;
