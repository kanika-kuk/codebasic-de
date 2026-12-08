--Answer 3
--Checking completed order first. Can use line_amount too, it seems calculated value but for safer side using SUM(quantity*unit_price)
--Using dense rank to get top product and row number to deal with duplicates
WITH product_total_revenue AS (
SELECT product_id,
	   SUM(quantity*unit_price) OVER (PARTITION BY product_id) AS total_revenue,
	   ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY product_id) AS rn
FROM fact_order_items
WHERE EXISTS
(SELECT 1 FROM fact_orders WHERE UPPER(order_status) = 'COMPLETED')
),
product_total_revenue_ranked AS
(SELECT category_name, product_name, total_revenue, 
DENSE_RANK() OVER (PARTITION BY prod.category_id ORDER BY total_revenue DESC) as revenue_rank
FROM dim_category cust
JOIN dim_product prod
ON cust.category_id = prod.category_id
JOIN product_total_revenue fact
ON prod.product_id = fact.product_id
WHERE rn = 1)
SELECT * FROM product_total_revenue_ranked
WHERE revenue_rank <= 3
ORDER BY category_name, revenue_rank;
