--- 1. Row Numbers
SELECT orderID, unitPrice, ROW_NUMBER() OVER (ORDER BY quantity DESC) AS top_qunatity FROM order_details

--- 2. Ranking function(with gaps)
SELECT orderID, unitPrice, RANK() OVER(ORDER BY quantity) AS rtank_quantity FROM order_details

SELECT *, 
    RANK() OVER(PARTITION BY orderID ORDER BY unitPrice ASC) AS rank_    
 FROM order_details

--- 3. Dense rank (without gaps)
SELECT *, 
    DENSE_RANK() OVER(PARTITION BY orderID ORDER BY unitPrice ASC) dense_rnk
FROM order_details

--- 4. percent rank ()

--- 5.sum()