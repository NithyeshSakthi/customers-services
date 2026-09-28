--- 1.1 Find all customers who placed at least one order.
--- 1.2 List all orders with the employee who processed them.
--- 1.3 Show product name and supplier name.
--- 1.4 Show orderID, productName, and quantity ordered.
--- 1.5 Find customers who have NOT placed any orders.

--- 2.1 Find each customer’s latest order date.
--- 2.2 Find total quantity ordered for each product.
--- 2.3 Find employees and the customers they served.
--- 2.4 Find orders where the shipping region is NULL.
--- 2.5 Find customers who ordered more than 5 different products.


--- 3.1 Find the top 5 customers by total money spent.
--- 3.2 Find the top 3 most sold products in each category.
--- 3.3 Find employees who handled orders for customers in a different country.
--- 3.4 Find customers who placed orders every year (1996, 1997, 1998).
--- 3.5 Find products that were never ordered.
--- 3.6 Find customers whose first order was shipped late.


SELECT DISTINCT c.contactName, o.orderDate FROM orders AS o
INNER  JOIN customers AS c 
	ON c.customerID = o.customerID

SELECT 
	CONCAT(e.firstName, " ", e.lastName) AS employe_name,
	o.*
FROM orders AS o
LEFT JOIN employees AS e
ON o.employeeID = e.employeeID

SELECT  p.productName, s.companyName
FROM suppliers As s
INNER JOIN products AS p
ON s.supplierID = p.supplierID

SELECT o.orderID, o.quantity, p.productName 
FROM order_details AS o
LEFT JOIN products AS p
ON o.productID = p.productID

--- 1.5 Find customers who have NOT placed any orders.
SELECT c.contactName FROM customers AS c
LEFT JOIN orders AS o
ON c.customerID = o.customerID
WHERE o.customerID IS NULL

--- ===== Part 2 intermedidate =======

--- ===== Part 3 Eng level =======

