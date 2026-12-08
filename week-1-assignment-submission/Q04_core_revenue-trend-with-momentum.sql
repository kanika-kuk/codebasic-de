--Answer 4
--Using order_total from fact order table here instead of SUM(quantity*unit_price) from fact_order_items as fact_order_items doesn't have order date so it won't give proper results
--first applied GROUP BY Because we need monthly revenue before calculating cumulative revenue and MoM change.
--LAG() To access the previous month's value which is require to calculate MoM change.
--BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW - To define the cumulative window frame.
--NULLIF() To avoid division by zero.
WITH monthly_revenue AS (
SELECT CONCAT(YEAR(order_date),'-',
    RIGHT('0' + CAST(MONTH(order_date) AS VARCHAR(2)), 2)) AS order_month,
	SUM(order_total) AS monthly_revenue
FROM fact_orders WHERE UPPER(order_status) = 'COMPLETED'
GROUP BY CONCAT(YEAR(order_date),'-',
    RIGHT('0' + CAST(MONTH(order_date) AS VARCHAR(2)), 2))
),
revenue_analysis AS
(
    SELECT
        order_month,
        monthly_revenue,
        SUM(monthly_revenue) OVER (
            ORDER BY order_month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS running_total,
        LAG(monthly_revenue) OVER (ORDER BY order_month) 
       AS previous_month_revenue
    FROM monthly_revenue
)
SELECT
    order_month,
    monthly_revenue,
    running_total,
    ROUND(
        (monthly_revenue - previous_month_revenue) * 100.0
        / NULLIF(previous_month_revenue, 0),
        2
    ) AS mom_pct_change
FROM revenue_analysis
ORDER BY order_month;
