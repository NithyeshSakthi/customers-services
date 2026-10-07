--- 1. Row Numbers
SELECT orderID, unitPrice, ROW_NUMBER() OVER (ORDER BY quantity DESC) AS top_qunatity FROM order_details