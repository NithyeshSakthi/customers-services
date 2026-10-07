--- ==========================================
--- 1 Scalar Subqueries (FROM Subqueries)
--- ==========================================
--- 1.1 Get product details greater than the avg unit price
--- 1.2 customer latest orders compared to global avg

--- ==========================================
--- 3️⃣ Table Subqueries (FROM Subqueries)
--- ==========================================
--- 3.1 Average orders per customer
--- 3.2 Order item counts
--- ==========================================
--- 4️⃣ EXISTS / NOT EXISTS Subqueries
--- ==========================================
--- 4.1 customer who ordered 
--- 4.2  SELECT products nevere ordered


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






--- ⭐ PART 1 — EASY SUBQUERY QUESTIONS (must‑know)


--- 1️⃣ Find customers who placed at least one order.
--- Tables: customers, orders - Concept: IN subquery

--- 2️⃣ Find products that were never ordered.
--- Tables: products, order_details-Concept: NOT IN

--- 3️⃣ Find employees who processed at least one order.
--- Tables: employees, orders- Concept: IN

--- 4️⃣ Find customers who ordered product 42.
--- Tables: customers, orders, order_details --- Concept: subquery with JOIN inside

--- 5️⃣ Find orders with freight greater than the average freight.
--- Tables: orders - Concept: scalar subquery

--- ⭐ PART 2 — MEDIUM SUBQUERY QUESTIONS (common in interviews) These test filtering + aggregation.

--- 6️⃣ Find customers whose total orders exceed the average customer order count.
--- Tables: customers, orders Concept: aggregate inside subquery

--- 7️⃣ Find products priced above the average product price.
--- Tables: products Concept: scalar subquery

--- 8️⃣ Find employees who processed more orders than employee “Nancy Davolio”.
--- Tables: employees, orders Concept: correlated subquery

--- 9️⃣ Find customers whose latest order is after the average order date.
--- Tables: customers, orders Concept: MAX() inside subquery

--- 🔟 Find orders that contain more items than the average order.
--- Tables: orders, order_details Concept: COUNT() inside subquery

--- ⭐ PART 3 — TOUGH SUBQUERY QUESTIONS (Data Engineer level)

These test multi‑table logic + correlated subqueries.

1️⃣1️⃣ Find customers who ordered ALL products in category “Beverages”.
Tables: customers, orders, order_details, products, categories
Concept: NOT EXISTS anti‑join pattern

1️⃣2️⃣ Find employees who served customers from more than 3 different countries.
Tables: employees, orders, customers
Concept: correlated subquery with DISTINCT

1️⃣3️⃣ Find products that were ordered by more than 50 different customers.
Tables: products, order_details, orders
Concept: COUNT(DISTINCT) inside subquery

1️⃣4️⃣ Find customers whose total spending is higher than the average spending of all customers.
Tables: customers, orders, order_details, products
Concept: SUM() inside subquery

1️⃣5️⃣ Find suppliers whose products were ordered more than the average supplier order count.
Tables: suppliers, products, order_details
Concept: correlated subquery

--- ⭐ PART 4 — VERY TOUGH SUBQUERY QUESTIONS (senior DE interviews)
These test deep SQL thinking + correlated logic.

1️⃣6️⃣ Find customers whose second order amount is greater than the average order amount.
Tables: customers, orders, order_details
Concept: window function inside subquery

1️⃣7️⃣ Find employees whose average order value is above the company average.
Tables: employees, orders, order_details
Concept: HAVING + subquery

1️⃣8️⃣ Find products whose price increased compared to their previous order.
Tables: products, order_details
Concept: correlated subquery + LAG logic

1️⃣9️⃣ Find customers who ordered the same product more than 10 times.
Tables: customers, orders, order_details
Concept: COUNT() inside correlated subquery

2️⃣0️⃣ Find customers whose order frequency is increasing year over year.
Tables: customers, orders
Concept: correlated subquery + year grouping

⭐ PART 5 — EXTREME SUBQUERY QUESTIONS (rare but impressive)
These test advanced analytics + business logic.

2️⃣1️⃣ Find the product that generated the highest revenue in each country.
Tables: products, order_details, orders, customers
Concept: correlated subquery + GROUP BY

2️⃣2️⃣ Find customers whose first order was shipped late compared to the average shipping delay.
Tables: customers, orders
Concept: MIN() + date comparison subquery

2️⃣3️⃣ Find employees who handled orders for customers in different continents.
Tables: employees, orders, customers
Concept: correlated subquery with DISTINCT

2️⃣4️⃣ Find products ordered in every year from 1996 to 1998.
Tables: products, order_details, orders
Concept: NOT EXISTS pattern

2️⃣5️⃣ Find customers whose maximum order value is above the maximum order value of all customers.
Tables: customers, orders, order_details
Concept: MAX() inside subquery


