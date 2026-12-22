-- ============================================
-- SQL Server — Class 3 Homework
-- BikeStores Sample Database
-- Topics: GROUP BY · HAVING · Subqueries · EXISTS
-- ============================================

-- Q1: Count how many products each brand has in the catalog.
-- Show brand name and product count.
-- Sort by count descending.
select PB.brand_id,PB.brand_name,count(P.product_id) AS product_count from [production].[brands] PB inner join [production].[products] P on PB.brand_id = P.brand_id group by PB.brand_id,PB.brand_name order by PB.brand_id DESC
-- Q2: For each category, show:
-- category name,
-- total number of products,
-- cheapest price,
-- most expensive price,
-- average price (rounded to 2 decimals).
-- Sort by average price descending.
select C.category_name,Min(list_price) As Cheapest_Price,Max(list_price) As Most_Expensive_Price,CAST(ROUND(AVG(P.list_price), 2) AS DECIMAL(10,2)) AS Average_Price,count(P.product_id) AS Total_Products from [production].[categories] C inner join [production].[products] P on C.category_id = p.category_id group by C.category_name ORDER BY Average_Price DESC;
-- Q3: Show the number of orders placed per order status.
-- Display the status value and order count.
-- Sort by order_status ascending.
select order_status,count(order_id) As Orders_count from [sales].[orders] group by order_status Order by order_status
-- Q4: For each store, calculate total revenue:
-- (quantity × list_price × (1 – discount)) from order_items.
-- Show store name and total revenue.
-- Sort by revenue descending.
select S.store_name,SUM(OI.quantity * OI.list_price * (1 - OI.discount)) As Total_Revenue from [sales].[orders] O inner join [sales].[stores] S on O.store_id = S.store_id inner join [sales].[order_items] OI on O.order_id = OI.order_id group by S.store_id, S.store_name ORDER BY Total_Revenue DESC;
-- Q5: Show total number of products per brand per model year.
-- Display brand name, model year, and product count.
-- Sort by brand name then model year.
select PB.brand_name,count(p.product_id) As Total_Products_per_brand,P.model_year from [production].[brands] PB inner join [production].[products] P on P.brand_id = PB.brand_id GROUP BY PB.brand_id,PB.brand_name,P.model_year ORDER BY PB.brand_name ASC,P.model_year ASC;
-- Q6: Find all brands that have more than 25 products in the catalog.
-- Show brand name and product count.
select PB.brand_name,count(p.product_id) As Product_count from [production].[brands] PB inner join [production].[products] P on P.brand_id = PB.brand_id GROUP BY PB.brand_id,PB.brand_name having count(p.product_id) > 25
-- Q7: Among products from year 2018 only,
-- find categories whose average price is above $1500.
-- Show category name, product count, and average price.
select C.category_name,count(P.product_id) AS product_count,AVG(P.list_price) As average_price from [production].[categories] C inner join [production].[products] P on C.category_id = P.category_id where model_year = 2018 group by C.category_name,C.category_id having AVG(P.list_price) > 1500
-- Q8: Find customers who have placed 3 or more orders.
-- Show customer full name and order count.
-- Sort by order count descending.
select count(O.order_id) As order_count, C.first_name + ' ' + C.last_name As customer_full_name from [sales].[customers] C inner join [sales].[orders] O on C.customer_id = O.customer_id group by C.first_name + ' ' + C.last_name,C.customer_id having count(O.order_id) >= 3 ORDER BY order_count DESC;
-- Q9: Find all products whose list price is higher than
-- the average list price of all products.
-- Show product name and price.
-- Sort by price descending.
select product_name,list_price from [production].[products] where list_price > (select AVG(list_price) from [production].[products]) ORDER BY list_price DESC;
-- Q10: Find all orders placed by customers from state 'TX'.
-- Use a subquery (NOT a JOIN).
-- Show order ID, customer ID, and order date.
select O.order_id,O.customer_id,O.order_date from [sales].[orders] O where O.customer_id IN (select customer_id from [sales].[customers] where state = 'TX')
-- Q11: For each brand, show its average price,
-- but only for brands whose average price exceeds overall product average.
-- Use a subquery in FROM (derived table).
-- Show brand name and average price.
SELECT B.brand_id, B.AvgPrice FROM (SELECT brand_id, AVG(list_price) AS AvgPrice FROM [production].[products] GROUP BY brand_id) AS B WHERE B.AvgPrice > (SELECT AVG(list_price) FROM [production].[products])
-- Q12: Using EXISTS:
-- Find all customers who have placed at least one order.
-- Show customer full name and email.
SELECT C.first_name + ' ' + C.last_name As customer_full_name, C.email FROM sales.customers C Where EXISTS (SELECT 1 FROM sales.orders O Where O.customer_id = C.customer_id)
-- Q13: Using NOT EXISTS:
-- Find all products that have never appeared in any order (order_items).
-- Show product name and list price.
select product_name,list_price from [production].[products] P Where not EXISTS (select 1 from [sales].[order_items] OI where P.product_id = OI.product_id)