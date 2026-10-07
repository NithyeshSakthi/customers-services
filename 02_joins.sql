
---- 3.3 SELF JOIN
---- ==============
--- Q1. Using employees.csv (which has ReportsTo), write a self-join producing employee_name, manager_name for every employee.
--- Q1. INNER JOIN orders to customers to get CompanyName per order; then rewrite as LEFT JOIN starting from customers to find customers with ZERO orders.
--- Q4. List employees and the departments they belong to, but only for employees assigned to a valid department.
--- Q5. Show all products that appear in the order_items table, including product name and quantity ordered.
--- Q6. Display all products and their supplier names, including products without suppliers.
--- Q7. List all orders and the customers who placed them, including orders with missing customer info.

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

--self JOIN 
-- Q1. Using employees.csv (which has ReportsTo), write a self-join producing employee_name, manager_name for every employee.

SELECT e.firstName, m.firstName ManagerName , e.employeeID, m.employeeID ManagerID 
FROM employees e
LEFT JOIN employees m
ON m.employeeID = e.reportsTO

--- 1.1 Find all customers who placed at least one order.

SELECT DISTINCT c.contactName, o.orderDate FROM orders AS o
INNER  JOIN customers AS c 
	ON c.customerID = o.customerID
--- 1.2 List all orders with the employee who processed them.

SELECT 
	CONCAT(e.firstName, " ", e.lastName) AS employe_name,
	o.*
FROM orders AS o
LEFT JOIN employees AS e
ON o.employeeID = e.employeeID
--- 1.3 Show product name and supplier name.

SELECT  p.productName, s.companyName
FROM suppliers As s
INNER JOIN products AS p
ON s.supplierID = p.supplierID
--- 1.4 Show orderID, productName, and quantity ordered.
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

--- 2.1 Find each customer’s latest order date.
SELECT c.contactName, MAX(o.orderDate) recent_orders
FROM orders o
LEFT JOIN customers c
ON o.customerID = c.customerID
GROUP BY c.contactName

-- 2.2 Find total quantity ordered for each product.
SELECT od.productID,p.productName, count(od.quantity) 
FROM order_details od
LEFT JOIN products p
ON p.productID = od.productID
GROUP BY od.productID 
order BY od.productID ASC


--- 2.3 Find employees and the customers they served.
SELECT c.contactName, CONCAT(e.firstName, " ", e.lastName) employeeName, 
o.orderID, o.orderDate
FROM orders o 
LEFT JOIN employees e 
ON o.employeeID = e.employeeID 
LEFT JOIN customers c
ON o.customerID = c.customerID

--- 2.5 Find customers who ordered more than 5 different products.
SELECT 
	c.contactName, c.customerID, count(DISTINCT od.productID) num_pro
FROM orders o
INNER JOIN customers c
	ON c.customerID = o.customerID
INNER JOIN order_details od
	ON o.orderID = od.orderID
GROUP BY c.contactName, c.customerID
HAVING num_pro > 5

--- ===== Part 3 Eng level =======

