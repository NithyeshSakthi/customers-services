-- Q1 Find customers with more than 5 orders.
-- Q2 Find products whose total quantity sold exceeds 500.
-- Q3 Find employees who processed more than 50 orders.(ND)
-- Q4 Find suppliers supplying more than 10 products.(ND)
-- Q5 Find categories with more than 5 products.
-- Q6 Find customers whose total freight exceeds 500.(ND)
-- Q7 Find products whose average quantity sold exceeds 20.(ND)
-- Q8 Find employees whose average freight handled exceeds 50.

-- ⭐ 2. MULTI-CTE (CHAINED CTE)
-- 
-- Purpose:
-- 
-- Plain Text
-- CTE1
-- ↓
-- CTE2
-- ↓
-- Final Query

-- Q9 Calculate order value for every order, then find the average order value.
-- Q10 Calculate order value, customer revenue, then find top customers.
-- Q11 Calculate quantity sold, category totals, then rank categories.
-- Q12 Calculate yearly sales, then find the best year.
-- Q13 Calculate employee sales, then compare with average employee sales.
-- Q14 Calculate product sales, then compare with category average sales.


⭐ 3. CTE + JOIN

Purpose:

Plain Text
CTE
+
JOIN
Q15

Find customer names and total orders.

Q16

Find product names and total quantity sold.

Q17

Find supplier names and total products supplied.

Q18

Find employee names and total orders processed.

Q19

Find category names and total quantity sold.

Q20

Find shipper names and total orders shipped.

⭐ 3.1 MULTIPLE CTE + JOIN

Purpose:

Plain Text
CTE1
JOIN
CTE2
Q21

Calculate customer revenue and customer order count, show both together.

Q22

Calculate employee sales and employee order count, show both.

Q23

Calculate product sales and product order frequency.

Q24

Calculate supplier product count and supplier sales quantity.

Q25

Calculate category product count and category sales quantity.

⭐ 3.2 AGGREGATED CTE + JOIN

Purpose:

Plain Text
GROUP BY
↓
CTE
↓
JOIN
Q26

Show customer name and total revenue.

Q27

Show product name and average quantity sold.

Q28

Show employee name and total freight handled.

Q29

Show supplier name and total sales quantity.

Q30

Show category name and average sales quantity.

⭐ 4. CTE + AGGREGATION

Purpose:

Plain Text
Aggregate
↓
Aggregate Again
Q31

Find customers whose revenue exceeds average customer revenue.

Q32

Find employees whose order count exceeds average employee order count.

Q33

Find products whose quantity sold exceeds average product quantity.

Q34

Find suppliers whose product count exceeds average supplier product count.

Q35

Find categories whose quantity sold exceeds average category quantity.

Q36

Find customers whose maximum order value exceeds average maximum order value.

Q37

Find employees whose average freight exceeds company average freight.

⭐ 5. CTE + WINDOW FUNCTIONS

Most important section.

ROW_NUMBER()
Q38

Find latest order for each customer.

Q39

Find first order for each customer.

Q40

Find latest order processed by each employee.

Q41

Find second most expensive product.

Q42

Find second order for each customer.

RANK()
Q43

Rank products by price.

Q44

Rank employees by total orders.

Q45

Rank customers by revenue.

DENSE_RANK()
Q46

Find top 3 products in each category.

Q47

Find top 3 customers by revenue.

Q48

Find top employee in each year.

LAG()
Q49

Show previous order date per customer.

Q50

Show previous freight amount.

Q51

Calculate freight growth from previous order.

LEAD()
Q52

Show next order date.

Q53

Compare freight with next freight.

Q54

Show days until next order.

RUNNING TOTAL
Q55

Calculate cumulative freight.

Q56

Calculate cumulative quantity sold.

Q57

Calculate cumulative customer spending.

MOVING AVERAGE
Q58

Calculate 3-order moving average freight.

Q59

Calculate 3-order moving average quantity.

Q60

Calculate rolling average customer spending.

⭐ 6. RECURSIVE CTE

For now, just learn 3.

Q61

Generate numbers 1 to 100.

Q62

Generate dates between two dates.

Q63

Show employee-manager hierarchy.



--- ============== ANswers ==================
-- Q1 Find customers with more than 5 orders.
USE mysql_db

WITH cte AS(
	SELECT customerID, count(*) cnt FROM orders
	GROUP BY customerID
)
SELECT * FROM cte WHERE cnt > 5

-- Q2 Find products whose total quantity sold exceeds 500.

WITH cte1 AS
	(SELECT productID, SUM(quantity) total_
	FROM order_details
	GROUP BY productID)
SELECT * FROM cte1
WHERE total_ > 500

-- Q5 Find categories with more than 5 products.
WITH CTE AS
	(SELECT 
	categoryID, COUNT(*) cnt
	FROM products 
	GROUP BY categoryID)
SELECT * FROM CTE 	
WHERE cnt > 5

-- Q8 Find employees whose average freight handled exceeds 50.
SELECT * FROM orders_details

WITH avg_freight AS(
	SELECT employeeID, AVG(freight) average 
	FROM orders
	GROUP BY(employeeID))
SELECT e.firstName, o.* FROM avg_freight o
JOIN employees e
ON e.employeeID = o.employeeID
-- Q9 Calculate order value for every order, then find the average order value.

WITH cte AS(
	SELECT orderID, SUM(unitPrice*quantity*(1-discount)) orders_value
	FROM order_details
	GROUP BY orderID)
SELECT AVG(orders_value) FROM cte


-- Q10 Calculate order value, customer revenue, then find top customers.

WITH
cte AS 
	(SELECT 
		o.customerID, od.orderID, 
		SUM(od.unitPrice*od.quantity*(1-od.discount))order_value
	FROM order_details od
	JOIN orders o
	ON o.orderID = od.orderID
	GROUP BY o.customerID, od.orderID),
cte2 AS 
	(SELECT customerID, SUM(order_value)
	FROM cte
	GROUP BY customerID
	)
SELECT * FROM cte2 ORDER BY customerID DESC
	
-- Q11 Calculate quantity sold, category totals, then rank categories.

WITH 
cte1 AS 
(SELECT od.orderID,p.categoryID, SUM(quantity) total_quantity
FROM order_details od
JOIN products p
ON od.productID = p.productID
GROUP BY od.orderID,p.categoryID),
cte2 AS(
	SELECT categoryID, SUM(total_quantity)
	FROM cte1
	GROUP BY categoryID)
SELECT * FROM cte2 ORDER BY categoryID DESC