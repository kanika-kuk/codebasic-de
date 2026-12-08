---Answer 1
---Joining the customer table to get the customenr name and employee table to get the sales representative name
---used upper for safer side to avoid case mismatch
SELECT TOP 20 order_id, order_date, customer_name, employee_name as sales_rep_name, order_total 
FROM fact_orders AS odr
JOIN dim_customer AS cust
ON odr.customer_id = cust.customer_id
JOIN dim_employee ON employee_id = sales_rep_id
WHERE UPPER(order_status) = 'COMPLETED';
