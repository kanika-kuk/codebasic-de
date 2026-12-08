--Answer 2
--making sure customer has signed up
--not taking order status into consideration here. Even if status is Returned, Cancelled or Completed, at least a customer has bought
--in real world scenrio, this could be a question to stakeholder, if cancelled status need to be consider here
--using stg_orders_incr here instead of fact_orders for testing purpose because there are no customer in customer table which are not there in fact order
SELECT customer_id, customer_name, signup_date 
FROM dim_customer cust
WHERE NOT EXISTS 
(SELECT 1 FROM stg_orders_incr odr
WHERE cust.customer_id = odr.customer_id)
AND signup_date IS NOT NULL;
