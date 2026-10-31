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
-- Q15 Find customer names and total orders.
-- Q16 Find product names and total quantity sold.
-- Q17 Find supplier names and total products supplied.
-- Q18 Find employee names and total orders processed.
-- Q19 Find category names and total quantity sold.
-- Q20 Find shipper names and total orders shipped.

⭐ 3.1 MULTIPLE CTE + JOIN

Purpose:

Plain Text
CTE1
JOIN
CTE2
-- Q21 Calculate customer revenue and customer order count, show both together.(***)
-- 
-- Q22 Calculate employee sales and employee order count, show both.
-- 
-- Q23 Calculate product sales and product order frequency.
-- 
-- Q24 Calculate supplier product count and supplier sales quantity.
-- 
-- Q25 Calculate category product count and category sales quantity.


⭐ 3.2 AGGREGATED CTE + JOIN

Purpose:

Plain Text
GROUP BY
↓
CTE
↓
JOIN
-- Q26 Show customer name and total revenue.
-- Q27 Show product name and average quantity sold.
-- Q28 Show employee name and total freight handled.
-- Q29 Show supplier name and total sales quantity.
-- Q30 Show category name and average sales quantity.

⭐ 4. CTE + AGGREGATION

Purpose:

Plain Text
Aggregate
↓
Aggregate Again

-- Q31 Find customers whose revenue exceeds average customer revenue.
-- Q32 Find employees whose order count exceeds average employee order count.
-- Q33 Find products whose quantity sold exceeds average product quantity.
-- Q34 Find suppliers whose product count exceeds average supplier product count.
-- Q35 Find categories whose quantity sold exceeds average category quantity.
-- Q36 Find customers whose maximum order value exceeds average maximum order value.
-- Q37 Find employees whose average freight exceeds company average freight.
⭐ 5. CTE + WINDOW FUNCTIONS

Most important section.

ROW_NUMBER()

-- Q38 Find latest order for each customer.
-- Q39 Find first order for each customer.
-- Q40 Find latest order processed by each employee.
-- Q41 Find second most expensive product.
-- Q42 Find second order for each customer.

RANK()
-- Q43 Rank products by price.
-- Q45 Rank customers by revenue.
-- Q44 Rank employees by total orders.
-- Q45 Rank customers by revenue.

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

-- Q12 Calculate yearly sales, then find the best year.
WITH 
cte1 AS(
	SELECT od.orderID,YEAR(o.orderDate) year1, 
		sum(od.unitPrice * od.quantity *(1-od.discount)) total_sales
	FROM order_details od
	JOIN orders o 
		ON o.orderID = od.orderID
	GROUP BY od.orderID, YEAR(o.orderDate)
	),
cte2 AS(
	SELECT year1, SUM(total_sales) yearly_sales FROM cte1
	GROUP BY year1
)SELECT * FROM cte2 ORDER BY yearly_sales DESC LIMIT 1


-- Q13 Calculate employee sales, then compare with average employee sales.
WITH cte1 AS (
	SELECT o.employeeID, SUM(od.unitPrice) total_per_sale
	FROM orders o
	JOIN order_details od 
	GROUP BY o.employeeID)
SELECT * FROM cte1 WHERE total_per_sale  >  (SELECT AVG(cte1.total_per_sale) FROM cte1)

-- Q15 Find customer names and total orders.
WITH 
cte1 AS
	(SELECT customerID, count(*) total_orders
	FROM orders
	GROUP BY customerID)
SELECT contactName,total_orders 
FROM cte1 
JOIN customers c
ON c.customerID = cte1.customerID

-- Q16 Find product names and total quantity sold.

WITH 
total_quantity AS(
	SELECT productID, SuM(quantity) total_q FROM order_details
	GROUP BY productID 
	)
SELECT productName, total_q FROM products p
JOIN total_quantity t
ON t.productId = p.productID

-- Q17 Find supplier names and total products supplied.

SELECT * FROM suppliers

WITH 
total_supplied AS (
	SELECT productID, SUM(quantity) total_qun FROM order_details 
	GROUP BY productID)
SELECT t.total_qun, s.companyName, s.contactName
FROM total_supplied t
JOIN products p
	ON p.productID =t.productID 
JOIN suppliers s
	ON p.supplierID = s.supplierID


-- Q18 Find employee names and total orders processed.

WITH cte AS
(
SELECT employeeID, count(*) total_orders FROM orders
GROUP BY employeeID 
)
SELECT e.firstName, e.lastName, total_orders
FROM cte
JOIN employees e
ON e.employeeID = cte.employeeID

-- Q19 Find category names and total quantity sold.

WITH total_sold AS 
(SELECT productID, SUM(quantity) total
FROM order_details
GROUP BY productID)
SELECT c.categoryName, t.total
FROM total_sold t
JOIN products p
ON p.productID = t.productID
JOIN categories c
ON c.categoryID = p.categoryID


-- Q20 Find shipper names and total orders shipped.
SHOW tables

SELECT * FROM shippers

WITH 
total_order AS
	(SELECT shipVia, count(*) FROM orders
	GROUP BY shipVia)
SELECT s.companyName,t.* FROM total_order t
JOIN shippers s
ON s.shipperID = t.shipVia

-- Q21 Calculate customer revenue and customer order count, show both together.

WITH 
cte1 AS
	(SELECT  o.customerID, od.orderID, SUM(od.quantity*od.unitPrice) total_sales
	FROM order_details od
	JOIN orders o
	ON o.orderID = od.orderID 
	GROUP BY od.orderID,o.customerID),
cte2 AS
(
	SELECT  customerID, count(*) total_orders
	FROM orders
	GROUP BY customerID)
SELECT DISTINCT cte2.customerID, cte2.total_orders,SUM(cte1.total_sales) customer_revenue
FROM cte2 
JOIN cte1 
ON cte2.customerID = cte1.customerID 
GROUP BY cte2.customerID,cte2.total_orders

-- Q22 Calculate employee sales and employee order count, show both.
WITH 
cte1 AS
	(SELECT o.employeeID, 
		SUM(od.unitPrice*od.quantity*(1-discount)) AS total_sales
	FROM order_details od
	JOIN orders o
	ON o.orderID = od.orderID
	GROUP BY o.employeeID),
cte2 AS(
	SELECT employeeID, COUNT(*) total_orders
	FROM orders
	GROUP BY  employeeID )
SELECT t.employeeID, x.total_orders, SUM(total_sales)
FROM cte1 t
JOIN cte2 x
ON t.employeeID = x.employeeID
GROUP BY t.employeeID, x.total_orders
ORDER BY t.employeeID


-- Q26 Show customer name and total revenue.
WITH sales_table AS
	(SELECT
        o.customerID,o.orderID,
        SUM(od.unitPrice *od.quantity *(1 - od.discount)) AS total_revenue
    FROM order_details od
    JOIN orders o
        ON o.orderID = od.orderID
    GROUP BY
        o.customerID,o.orderID)
SELECT c.customerID,c.contactName, SUM(s.total_revenue) AS customer_revenue
FROM sales_table s
JOIN customers c
    ON c.customerID = s.customerID
GROUP BY
    c.customerID, c.contactName;

-- Q27 Show product name and average quantity sold.
WITH total_products AS
	(SELECT o.productName, od.productID, AVG(od.quantity) total_sales
	FROM order_details od
	JOIN products o
	ON o.productID = od.productID
	GROUP BY od.productID,o.productName)
SELECT productName, total_sales FROM total_products 

-- Q31 Find customers whose revenue exceeds average customer revenue.
WITH customer_revenue AS
	(SELECT o.customerID,
		SUM(od.quantity*od.unitPrice*(1-od.discount)) total_rev
	FROM orders o
	JOIN order_details od
	ON od.orderID = o.orderID
	GROUP BY o.customerID)
SELECT * FROM customer_revenue 
WHERE total_rev > (SELECT AVG(total_rev) FROM customer_revenue )


-- Q38 Find latest order for each customer. 
WITH 
order_date AS
(SELECT *,
	ROW_NUMBER() OVER(PArtition BY customerID ORDER BY orderDate DESC ) row_
	FROM orders)
SELECT customerID, orderID, orderDate FROM order_date WHERE row_ =1