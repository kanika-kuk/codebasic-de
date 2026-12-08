--Answer 5
--Since it's not clear that on which basis quartile need to be be divide so using ntile with desc to keep highest spend as 1 and lowest as 4
WITH customer_spend AS
(
    SELECT
        customer_id,
        SUM(order_total) AS lifetime_spend
    FROM fact_orders
    WHERE UPPER(order_status) = 'COMPLETED'
    GROUP BY customer_id
),
customer_quartiles AS
(
    SELECT
        customer_id,
        lifetime_spend,
        NTILE(4) OVER (
            ORDER BY lifetime_spend DESC
        ) AS spend_quartile
    FROM customer_spend   
)
SELECT
    spend_quartile,
    COUNT(*) AS customer_count,
    AVG(CAST(lifetime_spend AS DECIMAL(18,2))) AS avg_lifetime_spend
FROM customer_quartiles
GROUP BY spend_quartile
ORDER BY spend_quartile;
