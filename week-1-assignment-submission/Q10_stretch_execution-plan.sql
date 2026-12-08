---Answer 10 -- Execution plan and query optimization
---Used CTE to rewrite the query instead of subquery and changes date function to date range
---In date function, it will evaluate each row but in range, it will directly navigate to matching date range
---In first query, it's scanning whole table. After adding index, it's using index seek, which will avoid reading whole data
---Screenshot of both execution plan attached on same path

SET STATISTICS IO, TIME ON
--provided query
SELECT o.customer_id, COUNT(*) AS orders_2024,
(SELECT SUM(oi.line_amount)
FROM fact_order_items oi
JOIN fact_orders o2 ON o2.order_id = oi.order_id
WHERE o2.customer_id = o.customer_id) AS lifetime_value
FROM fact_orders o
WHERE YEAR(o.order_date) = 2024
GROUP BY o.customer_id;

--Index creation
CREATE NONCLUSTERED INDEX IX_fact_orders_order_date
ON fact_orders (order_date, customer_id)
INCLUDE (order_id);

--Rewriting the query
WITH customer_orders AS
(
    SELECT
        customer_id,
        COUNT(*) AS orders_2024
    FROM fact_orders
    WHERE order_date >= '20240101'
      AND order_date <  '20250101'
    GROUP BY customer_id
),
customer_lifetime AS
(
    SELECT
        o.customer_id,
        SUM(oi.line_amount) AS lifetime_value
    FROM customer_orders co
    JOIN fact_orders o
        ON o.customer_id = co.customer_id
    JOIN fact_order_items oi
        ON oi.order_id = o.order_id
    GROUP BY o.customer_id
)
SELECT
    co.customer_id,
    co.orders_2024,
    cl.lifetime_value
FROM customer_orders co
LEFT JOIN customer_lifetime cl
    ON cl.customer_id = co.customer_id;
