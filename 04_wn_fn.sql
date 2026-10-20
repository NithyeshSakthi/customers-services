--- =========================================
--- 
--- 5.sum()
1. ROW_NUMBER() — assign row_number starting from 1
2. RANK() - 
3. DENSE_RANK() — same as RANK but no gaps
4. LAG() — return value of previous row
5. LEAD() — return value of next row
6. SUM()— sum all values in rows window frame
7. AVG() — sum / count of window frame
8. FIRST_VALUE() return first row in frame
9. LAST_VALUE()
10. MIN() / MAX() — Window Min/Max
11. FIRST_VALUE() — First Value in Window
12. LAST_VALUE() — Last Value in Window (Correct Frame)
13. NTH_VALUE() — Nth Value in Window
14. PERCENT_RANK() — Relative Rank (0 to 1)
15. CUME_DIST() — Cumulative Distribution
16. QUALIFY — Filter Window Function Output (Snowflake/BigQuery)
17. Window Function + JOIN (Common Pattern)
18. Window Function Inside CTE (Best Practice)

--- ============================

SELECT
    col1,
    col2,

    -- Ranking
    ROW_NUMBER() OVER (PARTITION BY p1 ORDER BY o1) AS row_num,
    RANK() OVER (PARTITION BY p1 ORDER BY o1) AS rank_num,
    DENSE_RANK() OVER (PARTITION BY p1 ORDER BY o1) AS dense_rank_num,

    -- Navigation
    LAG(colX, 1) OVER (PARTITION BY p1 ORDER BY o1) AS prev_value,
    LEAD(colX, 1) OVER (PARTITION BY p1 ORDER BY o1) AS next_value,

    -- Aggregates
    SUM(colY) OVER (PARTITION BY p1 ORDER BY o1 ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_sum,
    AVG(colY) OVER (ORDER BY o1 ROWS BETWEEN 3 PRECEDING AND CURRENT ROW) AS moving_avg,

    -- Value functions
    FIRST_VALUE(colZ) OVER (PARTITION BY p1 ORDER BY o1) AS first_val,
    LAST_VALUE(colZ) OVER (PARTITION BY p1 ORDER BY o1 ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS last_val

FROM table_name;


--- ============================
--- 1. Row Numbers
SELECT orderID, unitPrice, ROW_NUMBER() OVER (ORDER BY quantity DESC) AS top_qunatity FROM order_details
SELECT*,
ROW_NUMBER() OVER( PARTITION BY categoryID ORDER BY productName ) AS no
FROM products

--- 2.Rank -ranking with gaps
SELECT orderID, unitPrice, RANK() OVER(ORDER BY quantity DESC) AS rank_quantity FROM order_details

SELECT * , 
	RANK() OVER(
		PARTITION BY orderID 
		ORDER BY unitPrice DESC) as ran
FROM order_details

--- 3.Dese_rank
SELECT orderID, unitPrice, DENSE_RANK() OVER(ORDER BY quantity DESC) AS dense_qunatity FROM order_details
SELECT *,
	DENSE_RANK() OVER(PARTITION BY title ORDER BY hireDate)
FROM employees

--- 3.1 Percent rank
SELECT productID, unitPrice, PERCENT_RANK() OVER(ORDER BY productID) AS pct_rank FROM products


--- 4.sum over
--- 4.1 Total Per Group (No ORDER BY Needed)
SELECT orderID, productID,unitPrice, discount,
	SUM(unitPrice) OVER(PARTITION BY orderID ) AS total_
From order_details

SELECT orderID, productID,unitPrice, discount,
	SUM(unitPrice) OVER(PARTITION BY productID) AS total_
From order_details
--- 4.2 running total
SELECT orderID, productID,unitPrice, discount,
	SUM(unitPrice) OVER(
		ORDER BY productID 
		ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
		) AS total_
From order_details

--- 5.Avg over
SELECT customerID, orderID, freight, AVG(freight) OVER( PARTITION BY customerID) AS avg_freight  FROM orders
--- 5.1 Avg - moving average
SELECT *,
	AVG(freight) OVER(
		ORDER BY shippedDate 
		ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS moving_avg_7freight
FROM orders
--- ROWS BETWEEN statements
--- 1. unbounded proeceding and current row 
SELECT firstName, salary, hireDate,
	SUM(salary) OVER(ORDER BY hireDate ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS un_pr_cr,
	SUM(salary) OVER(ORDER BY hireDate ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING) AS reverse_,
	SUM(salary) OVER(ORDER BY hireDate ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS one_to_one,
	AVG(salary) OVER(ORDER BY hireDate ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
FROM employees

--- 6. First Value
--- 7. Last Value
--- 8. LAG()
SELECT *,
	LAG(salary) OVER(ORDER BY salary DISC)
FROM employees
--- 9. LEAD()
SELECT *,
	LAG(salary) OVER(ORDER BY salary DESc) AS  previous_salary ,
	LEAD(salary) OVER(ORDER BY salary DESC) AS next_salry,
	MAX(salary) OVER(ORDER BY hireDate ASC) AS max_salary,
	MIN(salary) OVER(ORDER BY hireDate ASc) AS min_salary
FROM employees


--- 5. Rank products by unit price.
SELECT productName, unitPrice,
RANK() OVER(ORDER BY unitPrice) AS rnk
FROM products

--- 9 Find the top 3 most expensive products. 
SELECT *, 
	RANK() OVER(ORDER BY unitPrice DESC)
FROM products
LIMIT 3

--- 13. Show each customers previous order date.
SELECT customerID,orderDate, 
	LAG(orderDate) OVER(PARTITION BY customerID ORDER BY orderDate)
FROM orders


--- 17 Show next order date for each customer.
SELECT customerID, orderDate,
	LEAD(orderDate) OVER(PARTITION BY customerID order BY orderDate)
FROM orders

--- 21 Calculate cumulative freight over time.
SELECT SUM(freight) OVER(ROWs BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cum_freight_cost
FROM orders

--- 25 Calculate a 3-order moving average freight.
SELECT AVG(freight) OVER(ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
FROM orders

--- =========
--- Questions---
--- ============
 1. Find the latest order for each customer.
SELECT c.contactName, t.customerID, t.orderDate
FROM 
	 (SELECT 
		customerID, 
		orderDate,
		RANK() OVER(PARTITION BY customerID ORDER BY orderDate DESC) AS rnk
	FROM orders) t
JOIN customers c
ON c.customerID = t.customerID
WHERE rnk = 1

 2. Find the first order for each customer.
 SELECT DISTINCT c.contactName, t.customerID, t.orderDate
 FROM
	 (SELECT customerID, orderDate,
	 RANK() OVER(PARTITION BY customerID ORDER BY orderDate ASC) AS rnk
	 FROM orders) t
JOIN customers c
ON c.customerID = t.customerID
WHERE rnk =1

5. Rank products by unit price.
SELECT productName, unitPrice,
RANK() OVER(ORDER BY unitPrice) AS rnk
FROM products

9 Find the top 3 most expensive products. 
SELECT *, 
	RANK() OVER(ORDER BY unitPrice DESC)
FROM products
LIMIT 3

13. Show each customers previous order date.
SELECT customerID,orderDate, 
	LAG(orderDate) OVER(PARTITION BY customerID ORDER BY orderDate)
FROM orders





17 Show next order date for each customer.
SELECT customerID, orderDate,
	LEAD(orderDate) OVER(PARTITION BY customerID order BY orderDate)
FROM orders

21 Calculate cumulative freight over time.
SELECT SUM(freight) OVER(ROWs BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cum_freight_cost
FROM orders

25 Calculate a 3-order moving average freight.
SELECT AVG(freight) OVER(ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
FROM orders