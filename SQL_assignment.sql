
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

