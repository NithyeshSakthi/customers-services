--- 1.	Scalar Subqueries - Compare ONE value against another ONE value.
--- 2.	Correlated Subqueries – Subquery depends on outer query.
--- 3.	Table (FROM) Subqueries -Create a temporary table.
--- 4.	EXISTS / NOT EXISTS - Checks whether rows exist.
--- 5.	Aggregate Correlated Subqueries- 
--- 6.	EXISTS with JOIN




--- ==========================================
--- 1 Scalar Subqueries (FROM Subqueries)
--- ==========================================
--- 1.1 Get product details greater than the avg unit price
--- 1.2 customer latest orders compared to global avg
--- 1.3 Find products below average unit price.

--- ==========================================
--- 2.Correlated Subqueries
--- ==========================================
--- 2.1 Find customers who placed more than 5 orders.
--- 2.2 Find employees who processed more than 50 orders.
--- 2.3 Find products sold more than 100 times.

--- ==========================================
--- 3️⃣ Table Subqueries (FROM Subqueries)
--- ==========================================
--- 3.1 Average orders per customer
--- 3.2 Find customer with highest orders.
--- 3.3 Find average quantity sold per product.

--- ==========================================
--- 4️⃣ EXISTS / NOT EXISTS Subqueries
--- ==========================================
--- 4.1 Find customers who placed orders.
--- 4.2 Find employees who processed orders.
--- 4.3 Find suppliers whose products were ordered.
--- 4.4 Products never ordered.
--- 4.5 Find customers with no orders.
--- 4.4 Find employees who never processed orders.

--- 1.1 Get product details greater than the avg unit price
SELECT * FROM products 
WHERE unitPrice >(
SELECT AVG(unitPrice) FROM products)
--- 1.2 customer latest orders compared to global avg
SELECT customerID FROM orders 
WHERE(	SELECT MAX(orderDate) FROM orders 
	WHERE orderDate )
>	(SELECT avg(orderDate) FROM orders) 
--- 1.3 Find products below average unit price.
SELECT productID, unitPrice FROM products 
WHERE unitPrice < ( SELECT AVG(unitPrice)FROM products)


--- 2.1 Find customers who placed more than 5 orders.
SELECT customerID, contactName FROM customers c
WHERE(
	SELECT count(*) FROM orders o WHERE c.customerID =o. customerID ) > 5
--- 2.2 Find employees who processed more than 50 orders.
SELECT DISTINCT e.employeeID,e.firstName FROM employees e
WHERE(
SELECT count(*) FROM orders o  WHERE e.employeeID = o.employeeID ) > 50 
--- 2.3 Find products sold more than 100 times.
SELECT productID FROM products p
WHERE
	(SELECT count(*) cnt FROM order_details o WHERE o.productID = p.productID ) > 100

--- 3.1 Average orders per customer
SELECT AVG(no_ord) FROM (
	SELECT customerID, count(*) no_ord FROM orders GROUP BY customerID )t
--- 3.2 Find customer with highest orders.
SELECT * FROM (
	SELECT customerID, count(*) nos_order FROM orders GROUP BY customerID) t 
Order BY nos_order DESC 
LIMIT 1
--- 3.3 Find average quantity sold per product.
SELECT AVG(sum_quan)
FROM (
	SELECT productID, SUM(quantity) sum_quan FROM order_details GROUP BY productID) t 

--- 4.1 Find customers who placed orders.
SELECT customerID, contactName FROM customers c
WHERE EXISTS (SELECT 1 FROM orders o WHERE o.customerID= c.customerID)
--- 4.2 Find employees who processed orders.
SELECT employeeID, firstName FROM employees e
WHERE EXISTS ( SELECT 1 FROM orders o WHERE o.employeeID = e.employeeID)
--- 4.3 Find suppliers whose products were ordered.
SELECT DISTINCT supplierID from products p
WHERE EXISTS (SELECT 1 FROM order_details o WHERE o.productID = p.productID)

INSERT INTO products VALUES(78, "Samosa", 1, 1, "20 nos-12 boxes", 20, 26,12, 10 , 0 )
--- 4.4 Products never ordered.
SELECT productName, productID FROM products p
WHERE NOT EXISTS(SELECT 1 FROM order_details od WHERE od.productID = p.productID)
--- 4.5 Find customers with no orders.
SElECT customerID, contactName FROM customers c
WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customerID = c.customerID)


--- Find customers who ordered Product 42.


--- 1. Single value(subquery)
--- Find the orders whose orders are greater than the AVG fregiht 
SELECT orderid , freight as greater_avg_freight
FROM orders 
where freight >(
	SELECT AVG(freight) FROM orders
)

--- Get product details greater than the avg unit price
SELECT productID, unitPrice, productName 
FROM products p 
WHERE unitPrice > (
	SELECT AVG(unitPrice) FROM products)
ORDER BY unitPrice ASC

--- 3.customer latest orders compared to global avg
--- (Get the customer who ordered latest than avergae order data)
SELECT c.customerID, c.contactName FROM customers c
WHERE 
	(SELECT MAX(orderDate) 
	FROM orders o
	WHERE o.customerID= c.customerID) 
	> (SELECT AVG(orderDate)FROM orders)
 {# (HINt Using the -❌ Wrong comparison( row to aggregate) orderDate > AVG(orderDate) 
```````````✔ Correct comparison(aggregate to aggregate) MAX(orderDate for customer) > AVG(orderDate globally)
) #}

--- Find products whose highest order quantity is above the global average quantity.
SELECT p.productName, p.productID FROM products p
WHERE (
SELECT  MAX(quantity) FROM order_details od
WHERE p.productID = od.productID)
> (SELECT AVG(quantity) FROM order_details)

--- ==========================================
--- 2.Multi- Value Subqueries (IN / NOT IN)
--- ==========================================
--- 2.1 customers who placed the orders
SELECT customerID, contactName
FROM customers
WHERE customerID IN (
	SELECT customerID FROM orders)

--- insert the value
INSERT INTO products VALUES(78, "Samosa", 1, 1, "20 nos-12 boxes", 20, 26,12, 10 , 0 )

--- 2.3 Products never ordered
SELECT *
FROM products
WHERE productID NOT IN (
	SELECT productID FROM order_details)

SELECT productName , productID
FROM products
WHERE productID IN (
	SELECT productID FROM order_details)

--- 2.4 Customers who ordered product 42

SELECT customerID from orders o
WHERE orderID IN(
SELECT orderID from order_details where productID = 42)

--- better
SELECT * FROM customers
WHERE customerID IN (
	SELECT customerID FROM orders o
	JOIN order_details od 
	ON o.orderID = od.orderID
	WHERE od.productID = 42)

--- ==========================================
--- 3️⃣ Table Subqueries (FROM Subqueries)
--- ==========================================

--- Average orders per customer
SELECT customerID, no_order
FROM (
	SELECT customerID, count(*) AS no_order FROM orders
	GROUP BY customerID 
) t
WHERE no_order > 5;

--- AVg count per orderID
SELECT orderID, order_counts 
FROM (
	SELECT orderID, count(*) order_counts 	
	FROM order_details 
	GROUP BY orderID) x
WHERE order_counts >(
SELECT AVG(no_orders) AS avg_orders
FROM (
	SELECT orderID, count(*) no_orders
	FROM order_details
	GROUP BY orderID) t
)


--- ==========================================
--- 4️⃣ EXISTS / NOT EXISTS Subqueries
--- ==========================================

--- 4.Exists & Non-exisits
--- D/B
{# IN & Exisits IN compares values. EXISTS checks if a row exists.
Both return the same result only when the subquery has no NULLs and you only check existence. #}

-- 1.1 customer who ordered 
SELECT * FROM customers WHERE customerID IN (
	SELECT customerID FROM orders)
--- 1.1.1 customer who ordered (atleast one)
SELECT * FROM customers c WHERE EXISTS(
	SELECT 1 FROM orders o WHERE o.customerID = c.customerID)

--- SELECT products nevere ordered
SELECT productName, productID 
FROM products p WHERE NOT EXISTS(
SELECT 1 FROM order_details od WHERE od.productID = p.productID )


--- Group 1 → EXISTS / NOT EXISTS
--- Group 2 → Scalar Subqueries
--- Group 3 → Correlated Subqueries
--- Group 4 → Aggregate Subqueries
--- Group 5 → Multi-Table Correlated
--- Group 6 → Window + Subquery 
⭐ 1. EXISTS / NOT EXISTS (Learn First)

These are the easiest to understand.

EXISTS
--- Q1 Find customers who placed at least one order.
--- Q2 Find employees who processed at least one order.
--- Q3 Find customers who ordered product 42.

NOT EXISTS
--- Q4 Find products that were never ordered.
--- Q5 Find customers who ordered ALL products in category "Beverages".
--- Q6 Find products ordered in every year from 1996 to 1998.

⭐ 2. Scalar Subqueries

Returns one value.

Think: Plain Text, Average,Max, Min,Highest,Lowest
-- Q7 Find orders with freight greater than the average freight.
-- Q8 Find products priced above the average product price
-- Q9 Find customers whose latest order is after the average order date.
-- Q10 Find customers whose first order was shipped late compared to the average shipping delay.
-- Q11 Find customers whose maximum order value is above the maximum order value of all customers.(Not done)


⭐ 3. Correlated Subqueries

Think:

Plain Text
For each customer
For each employee
For each product
-- Q12 Find employees who processed more orders than employee Nancy Davolio.
-- Q13 Find employees who served customers from more than 3 different countries.
-- Q14 Find products that were ordered by more than 50 different customers.
-- Q15 Find suppliers whose products were ordered more than the average supplier order count.
-- Q16 Find customers who ordered the same product more than 10 times.
-- Q17 Find employees who handled orders for customers in different continents.

⭐ 4. Aggregate Subqueries

Think:

Plain Text
Average of something
Total spending
More than average
 
Q18

Find customers whose total orders exceed the average customer order count.

Q19

Find orders that contain more items than the average order.

Q20

Find customers whose total spending is higher than the average spending of all customers.

Q21

Find employees whose average order value is above the company average.

⭐ 5. Multi-Table Correlated Subqueries

These are the real Data Engineer types.

Q22

Find the product that generated the highest revenue in each country.

Q23

Find customers whose order frequency is increasing year over year.

⭐ 6. Window Function + Subquery

These are actually Window Function questions disguised as subqueries.

Learn these AFTER window functions.

Q24

Find customers whose second order amount is greater than the average order amount.

Q25

Find products whose price increased compared to their previous order.




--- Q1 Find customers who placed at least one order.

SELECT customerID, contactName, companyName FROM customers c
WHERE EXISTS (
	SELECT 1 FROM orders o WHERE o.customerID = c.customerID)

--- Q2 Find employees who processed at least one order.
SELECT employeeID, firstName 
FROM employees e 
WHERE EXISTS 
	(SELECT 1 FROM orders o WHERE o.employeeID = e.employeeID)
	
--- Q3 Find customers who ordered product 42.

SELECT o.customerID, c.contactName, c.companyName FROM orders o
JOIN customers c
ON c.customerID = o.customerID
WHERE EXISTS (
SELECT 1 FROM order_details od WHERE od.productID = 42)



--- Q4 Find products that were never ordered.
SELECT productID, productName FROM products p
WHERE NOT EXISTS ( SELECT 1 FROM order_details od WHERE od.productID = p.productID)

--- Q5 Find customers who ordered ALL products in category "Beverages".

SELECT DISTINCT od.orderID, o.customerID, c.contactName FROM order_details od
JOIN orders o 
ON o.orderId = od.orderID
JOIN customers c
ON c.customerID = o.customerID
WHERE EXISTS (SELECT 1 FROM categories od where categoryId =1)

-- Q7 Find orders with freight greater than the average freight.
SELECT orderID, freight FROM orders
WHERE freight >(SELECT AVG(freight) FROM orders)


-- Q8 Find products priced above the average product price
SELECT productID, unitPrice FROM products
WHERE unitPrice > (SELECT AVG(unitPrice)FROM products)
-- Q9 Find customers whose latest order is after the average order date.
SELECT * 
FROM customers c
WHERE (SELECT MAX(orderDate) FROM orders o WHERE c.customerID = o.customerID)
> (SELECT AVG(orderDate) FROM orders)

SELECT o.customerID, MAX(o.orderDate)
FROM orders o
GROUP BY o.customerID 
HAVING MAX(o.orderDate) 
> (SELECT AVG(orderDate) FROM orders)




-- Q10 Find customers whose first order was shipped late compared to the average shipping delay.
SELECT DISTINCT customerID, DATEDIFF(shippedDate,orderDate) AS dayDiff, first_orderDate
FROM 
(SELECT 
	customerID, orderDate, shippedDate,
	Rank() OVER(PARTITION BY customerID ORDER BY orderDate) AS first_orderDate
FROM orders)t
WHERE first_orderDate =1 AND DATEDIFF(shippedDate,orderDate) >
(SELECT AVG(DATEDIFF(shippedDate, orderDate)) FROM orders)



-- Q12 Find employees who processed more orders than employee Nancy Davolio.

SELECT e.firstName, e.lastName FROM employees e
WHERE
(SELECT count(*)
FROM orders o
WHERE  o.employeeID = e.employeeID)
>
(SELECT COUNT(*)
FROM orders o
JOIN employees e
ON e.employeeID = o.employeeID
WHERE  e.firstName = 'Nancy' AND e.lastName = 'Davolio')

-- Q13 Find employees who served customers from more than 3 different countries.

SELECT e.employeeID, e.firstName, e.lastName FROM employees e
WHERE
(SELECT count(c.country) cnt
FROM orders o
JOIN customers c
ON c.customerID = o.customerID
WHERE e.employeeID = o.employeeID
) 
 > 3
