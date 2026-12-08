CREATE DATABASE Voltkart;

USE Voltkart;

--Answer 1
--Joining the customer table to get the customenr name. 
--However, couldn't find any table with sales rep name so keeping the id. 
--Also, there are 2 tables having same schema with different records. Didn't understand the need for that. So using the fact_orders table here
--used upper for safer side to avoid case mismatch
SELECT order_id, order_date, order_status, customer_name, sales_rep_id, order_total 
FROM fact_orders AS odr
LEFT JOIN dim_customer AS cust
ON odr.customer_id = cust.customer_id
WHERE UPPER(order_status) = 'COMPLETED';


--Answer 2
--making sure customer has signed up
--not taking order status into consideration here. Even if status is Returned, Cancelled or Completed, at least a customer has bought
--in real world scenrio, this could be a question to stakeholder, if cancelled status need to be consider here
--using stg_orders_incr here instead of fact_orders for testing purpose because there are no customer in customer table which are not there in fact order
SELECT customer_id, customer_name, signup_date 
FROM dim_customer cust
WHERE NOT EXISTS 
(SELECT 1 FROM stg_orders_incr odr
WHERE cust.customer_id = odr.customer_id);



--Answer 3
--Checking completed order first. Can use line_amount too, it seems calculated value but for safer side SUM(quantity*unit_price)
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
on cust.category_id = prod.category_id
JOIN product_total_revenue fact
ON prod.product_id = fact.product_id
WHERE rn = 1)
SELECT * FROM product_total_revenue_ranked
WHERE revenue_rank <= 3
ORDER BY category_name, revenue_rank;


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


---Answer 6 - to generate the depth
WITH ctgryCTE AS (
    SELECT 
        category_id,
        category_name,
        1 AS depth_level,
        CAST(category_name AS VARCHAR(MAX)) AS category_path
    FROM dim_category
    WHERE parent_category_id IS NULL
    UNION ALL
    SELECT 
        main_ctgry.category_id,
        main_ctgry.category_name,
        cte.depth_level + 1,
        CAST(cte.category_path + ' -> ' + main_ctgry.category_name AS VARCHAR(MAX))
    FROM dim_category AS main_ctgry
    INNER JOIN ctgryCTE AS cte 
        ON main_ctgry.parent_category_id = cte.category_id
)
SELECT 
    category_id,
    REPLICATE('    ', depth_level - 1) + category_name AS category_name,
    depth_level,
    category_path
FROM ctgryCTE
ORDER BY category_path;


--Answer 7
--Understaning sales_rep_id is an employee id was bit tricky here
WITH employee_hierarchy AS
(
    SELECT
        employee_id AS manager_employee_id,
        employee_id AS team_member_id,
        role
    FROM dim_employee

    UNION ALL

    SELECT
        eh.manager_employee_id,
        emp.employee_id AS team_member_id,
        eh.role
    FROM employee_hierarchy eh
    INNER JOIN dim_employee emp
        ON emp.manager_id = eh.team_member_id
),
employee_sales AS
(
    -- Calculate individual completed sales
    SELECT
        sales_rep_id,
        SUM(order_total) AS own_sales
    FROM fact_orders
    WHERE UPPER(order_status) = 'COMPLETED'
    GROUP BY sales_rep_id
)
SELECT
    emp.employee_id,
    emp.employee_name,
    emp.role,
    COALESCE(SUM(es.own_sales), 0) AS team_completed_sales
FROM dim_employee emp
LEFT JOIN employee_hierarchy eh
    ON emp.employee_id = eh.manager_employee_id
LEFT JOIN employee_sales es
    ON eh.team_member_id = es.sales_rep_id
GROUP BY
    emp.employee_id,
    emp.employee_name,
    emp.role
ORDER BY
    emp.employee_id
OPTION (MAXRECURSION 0);


---Answer 8 - merge operation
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
VALUES (order_id, order_date, customer_id, sales_rep_id, order_status, order_total);
