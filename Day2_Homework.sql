-- Q1
-- Show all product names along with their brand name. Sort by brand name, then by product name alphabetically.
select p.product_name, b.brand_name
FROM 
production.products p
inner join
production.brands b on p.brand_id = b.brand_id
order by b.brand_name asc, p.product_name asc

-- Q2
-- List all products with their category name and list price. Sort by category name, then by price from cheapest to most expensive.
select product_name,c.category_name,p.list_price from [production].[products] P inner join [production].[categories] c on p.category_id = c.category_id order by c.category_name asc,p.list_price asc
-- Q3
-- Show all orders with the customer's full name and order date. Sort by order date from newest to oldest.
select C.first_name + ' ' + C.last_name AS Customer_name, o.order_id , O.order_date from [sales].[orders] O inner join [sales].[customers] C on O.customer_id = C.customer_id order by O.order_date DESC
-- Q4
-- Display each order item with the product name, quantity, unit price, and a computed column called "Line Total" (quantity × list_price). Sort by order ID.
select p.product_name,oi.list_price,oi.quantity, oi.list_price*oi.quantity AS Line_Total from [sales].[order_items] oi inner join [production].[products] p on oi.product_id = p.product_id order by order_id ASC
-- Q5
-- Show each order along with the store name where it was placed and the order date. Sort by store name.
select o.order_id,s.store_name,o.order_date from [sales].[orders] o inner join [sales].[stores] s on o.store_id = s.store_id order by s.store_name ASC
-- Q6
-- Show each order with: order ID, customer full name, store name, and the staff member's full name who handled it.
select o.order_id,c.first_name + ' ' + c.last_name AS Customer_fullname, s.first_name + ' ' + s.last_name AS Staff_fullname,ss.store_name from [sales].[orders] o inner join [sales].[customers] c on o.customer_id = c.customer_id inner join sales.staffs s on o.staff_id = s.staff_id inner join [sales].[stores] ss on o.store_id = ss.store_id
-- Q7
-- List all products from the brand "Trek" along with their category name and price. Sort by price descending. (Use JOIN — do NOT filter by brand_id directly.)
select p.product_name,c.category_name,p.list_price,b.brand_name from [production].[products] p inner join [production].[brands] b on p.brand_id = b.brand_id inner join [production].[categories] c on c.category_id = p.category_id where b.brand_name = 'Trek' order by p.list_price DESC 
-- Q8
-- Find all customers from the state of "NY" who have placed at least one order. Show customer full name, city, and order date. (Use JOIN — do not use a subquery.)
select C.first_name + ' ' + C.last_name AS Customer_name, c.city , O.order_date from [sales].[customers] c inner join [sales].[orders] o on c.customer_id = o.customer_id where state = 'NY' 
-- Q9
-- Show all completed orders (order_status = 4) from the store "Rowlett Bikes". Display order ID, customer full name, and order date.
select o.order_id,C.first_name + ' ' + C.last_name AS Customer_name,o.order_date from [sales].[orders] o inner join [sales].[stores] s on o.store_id = s.store_id inner join [sales].[customers] c on c.customer_id = o.customer_id where o.order_status = 4 and s.store_name = 'Rowlett Bikes'
-- Q10
-- List ALL customers and any orders they have placed. Include customers who have never placed an order (show NULL for order columns). Sort by customer ID.
select C.first_name + ' ' + C.last_name AS Customer_name,o.order_id from [sales].[customers] c left join [sales].[orders] o on o.customer_id = c.customer_id order by c.customer_id ASC
-- Q11
-- Find all customers who have NEVER placed an order. Show their full name and email.
select C.first_name + ' ' + C.last_name AS Customer_name,c.email from [sales].[customers] c left join [sales].[orders] o on o.customer_id = c.customer_id where o.order_id is null order by c.customer_id ASC
-- Q12
-- List all products and their stock quantity at every store. Include products that have NO stock record at all. Show product name, store ID, and quantity.
select p.product_name, s.store_id, s.quantity from production.products p left join production.stocks s on p.product_id = s.product_id-- Q13
-- Find all products that have NEVER been ordered (no record in order_items). Show product name and list price.
select p.product_name,p.list_price from [sales].[order_items] oi left join [production].[products] p on oi.product_id = p.product_id where oi.product_id is null
-- Q14
-- List each staff member along with the full name of their manager. Staff with no manager (top-level) should still appear — show NULL for manager name.
select s.first_name + ' ' + s.last_name as Staff_fullname, m.first_name + ' ' + m.last_name as Manager_fullname
from sales.staffs s
left join sales.staffs m on s.manager_id = m.staff_id
-- Q15
-- Create a view called vw_bike_catalog that shows product_name, brand_name, category_name, model_year, and list_price. Then query it to show only products priced over $2,000, sorted by price descending.
CREATE VIEW vw_bike_catalog AS
SELECT p.product_name, b.brand_name, c.category_name, p.model_year, p.list_price FROM production.products p inner join production.brands b ON p.brand_id = b.brand_id inner join production.categories c ON p.category_id = c.category_id;


SELECT * 
FROM vw_bike_catalog
WHERE list_price > 2000
ORDER BY list_price DESC;
-- Q16
-- BONUS: Create a view called vw_customer_orders showing: customer full name, order_id, order_date, store_name, and order_status. Then query it to show only orders where the customer city is "New York", sorted by order_date.
CREATE VIEW vw_customer_orders AS SELECT C.first_name + ' ' + C.last_name AS Customer_name, o.order_id, o.order_date, s.store_name, o.order_status, c.city FROM sales.orders o inner join sales.customers c ON o.customer_id = c.customer_id inner join sales.stores s ON o.store_id = s.store_id;

SELECT 
    Customer_name,
    order_id,
    order_date,
    store_name,
    order_status
FROM vw_customer_orders
WHERE city = 'New York'
ORDER BY order_date ASC