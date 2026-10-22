
--- 1. Find the latest order for each customer.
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

--- 2. Find the first order for each customer.
 SELECT DISTINCT c.contactName, t.customerID, t.orderDate
 FROM
	 (SELECT customerID, orderDate,
	 RANK() OVER(PARTITION BY customerID ORDER BY orderDate ASC) AS rnk
	 FROM orders) t
JOIN customers c
ON c.customerID = t.customerID
WHERE rnk =1