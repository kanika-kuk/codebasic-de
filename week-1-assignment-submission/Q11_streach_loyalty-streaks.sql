---Answer 11 - Bonus
---DATEFROMPARTS bring all the dates to day 1
---simply putting the row number in next cte that can be used to form a group based on customer id. 
---Let's say of there is one month gap of sale in a customer then 2 group would be formed for that customer
---Then in further CTE we can pick the max group
WITH monthly_orders AS
(
    -- One record per customer per month
    SELECT DISTINCT
        customer_id,
        DATEFROMPARTS(
            YEAR(order_date),
            MONTH(order_date),
            1
        ) AS order_month
    FROM fact_orders
    WHERE UPPER(order_status) = 'COMPLETED'
),
numbered_months AS
(
    SELECT
        customer_id,
        order_month,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY order_month
        ) AS rn
    FROM monthly_orders
),
streak_groups AS
(
    SELECT
        customer_id,
        order_month,
        DATEADD(
            MONTH,
            -CAST(rn AS INT),
            order_month
        ) AS streak_group
    FROM numbered_months
),
streaks AS
(
    SELECT
        customer_id,
        streak_group,
        COUNT(*) AS streak_months
    FROM streak_groups
    GROUP BY
        customer_id,
        streak_group
),
longest_streaks AS
(
    SELECT
        customer_id,
        MAX(streak_months) AS longest_streak_months
    FROM streaks
    GROUP BY customer_id
)
SELECT
    c.customer_id,
    c.customer_name,
    ls.longest_streak_months
FROM longest_streaks ls
JOIN dim_customer c
    ON c.customer_id = ls.customer_id;
