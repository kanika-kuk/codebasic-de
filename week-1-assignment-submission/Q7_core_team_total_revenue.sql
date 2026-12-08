--Answer 7
--performing self join using recursive cte in first one and then using sum to get the total sale done by each employee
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
