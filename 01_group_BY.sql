--- 1.1GroupBY 
COUNT(*) GROUP BY + HAVING

SELECT col1, count(*)
FROM table1
GROUP BY col1
HAVING
ORDER BY
LIMIT

SELECT country, count(*) AS no_customers
FROM customers
GROUP BY country

---- 1.2 groupby multiple columns
SELECT country, city, count(*)
FROM customers
GROUP BY country, city
ORDER BY country, count(*)

--- 1.3 Group By year expression
SELECT YEAR(orderDate), count(*)
FROM orders
GROUP BY YEAR(orderDate)

--- 1.4 group by having
SELECT 
	customerID, 
	count(*)	
FROM orders
GROUP BY customerID
HAVING count(*) > 5
order BY count(*) 

--- 1.5 groupby, having, orderby
SELECT shipCountry country, count(*) no_orders
FROM orders
GROUP BY shipCountry
ORDER BY no_orders DESC

--- 1.6 find all sum of productID 
SELECT productID, sum(quantity)
FROM order_details 
GROUp BY productID
