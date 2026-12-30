-- ================================================================================
-- HOMEWORK: CLASS 4 - MODIFYING DATA, DDL, DATA TYPES & CONSTRAINTS
-- Database: BikeStores Sample Database
-- Instructions: Write SQL statements to solve each problem below.
-- Answers will be provided in a separate file.
-- ================================================================================

-- ================================================================================
-- SECTION A: DATA TYPES & CONSTRAINTS (Conceptual Questions)
-- ================================================================================

-- Q1: What data type would you use for a product's weight (e.g., 2.5 kg)?

   Weight DECIMAL(8,2)


-- Q2: In the sales.stores table, the zip_code is VARCHAR(5). Why not use INT?
We use VARCHAR for ZIP codes because they are identifiers rather than numerical values. We do not perform mathematical calculations on ZIP codes. Using INT could also remove leading zeros, and some postal codes contain letters and numbers.
-- Q3: Look at sales.orders.order_status. The comment says 1=Pending,2=Processing,3=Rejected,4=Completed.
--     Is TINYINT a good choice? Why not use INT?

TINYINT is a good choice because order_status only stores small numeric values (1 to 4). TINYINT uses 1 byte of storage, whereas INT uses 4 bytes. Therefore, TINYINT saves storage space and is more suitable for this limited range of values.

-- Q4: If you add a CHECK constraint that rating must be BETWEEN 1 AND 5, what happens if you try to INSERT rating = 0?

The CHECK constraint prevents inserting or updating values outside the specified range. Since 0 is not between 1 and 5, SQL Server will reject the INSERT operation.

-- Q5: Why does sales.staffs have UNIQUE constraint on email but not on phone?
The email column has a UNIQUE constraint to ensure that every staff member has a distinct email address. The phone column may be nullable and is not necessarily required to be unique, as multiple staff members might share a contact number.


-- ================================================================================
-- SECTION B: DDL (CREATE, ALTER, DROP)
-- ================================================================================

-- Q6: Create a new table called sales.loyalty_programs with the following columns:
--     - program_id (INT, auto-increment starting 1, PRIMARY KEY)
--     - program_name (VARCHAR(100), NOT NULL, UNIQUE)
--     - discount_rate (DECIMAL(3,2), NOT NULL, DEFAULT 0.05, CHECK between 0.00 and 0.50)
--     - start_date (DATE, NOT NULL, DEFAULT GETDATE())
--     - end_date (DATE, NULL)

CREATE TABLE sales.loyalty_programs (
    program_id INT IDENTITY(1,1) NOT NULL,
    program_name VARCHAR(100) NOT NULL UNIQUE,
    
    discount_rate DECIMAL(3,2) NOT NULL
        DEFAULT 0.05
        CHECK (discount_rate BETWEEN 0.00 AND 0.50),

    start_date DATE NOT NULL DEFAULT GETDATE(),
    end_date DATE NULL
);


-- Q7: Add a new column 'loyalty_program_id' (INT, NULL) to the sales.customers table.

    alter table sales.customers
    add [loyalty_program_id] INT null;



-- Q8: Add a FOREIGN KEY constraint to sales.customers.loyalty_program_id that references 
--     sales.loyalty_programs.program_id.
ALTER TABLE sales.customers
ADD CONSTRAINT FK_customers_loyalty_programs
FOREIGN KEY (loyalty_program_id)
REFERENCES sales.loyalty_programs(program_id);
-- Q9: Change the data type of sales.customers.zip_code from VARCHAR(5) to VARCHAR(10).

    ALTER TABLE sales.customers
    ALTER COLUMN zip_code VARCHAR(10);

-- Q10: Drop the column 'birth_date' from sales.customers (first add it if it doesn't exist, then drop it).
IF COL_LENGTH('sales.customers', 'birth_date') IS NULL
BEGIN
    ALTER TABLE sales.customers
    ADD birth_date DATE NULL;
END;

ALTER TABLE sales.customers
DROP COLUMN birth_date;
-- Q11: Create a new table production.product_reviews with appropriate columns and constraints:
--      - review_id (PK, auto-increment)
--      - product_id (FK to production.products)
--      - customer_id (FK to sales.customers)
--      - rating (TINYINT, 1-5)
--      - review_text (VARCHAR(1000))
--      - review_date (DATE, default today)
CREATE TABLE [production].[product_reviews]
(
    review_id INT IDENTITY(1,1) PRIMARY KEY,

    product_id INT NOT NULL,
    customer_id INT NOT NULL,

    rating TINYINT NOT NULL
        CHECK (rating BETWEEN 1 AND 5),

    review_text VARCHAR(1000) NULL,

    review_date DATE NOT NULL
        DEFAULT (CAST(GETDATE() AS DATE)),

    CONSTRAINT FK_product_reviews_products
        FOREIGN KEY (product_id)
        REFERENCES [production].[products](product_id),

    CONSTRAINT FK_product_reviews_customers
        FOREIGN KEY (customer_id)
        REFERENCES [sales].[customers](customer_id)
);
-- ================================================================================
-- SECTION C: INSERT STATEMENTS
-- ================================================================================

-- Q12: Insert a new brand called 'Santa Cruz' into production.brands.

INSERT INTO production.brands
(BRAND_NAME)
VALUES ('Santa Cruz');
-- Q13: Insert three new categories at once: 'Mountain', 'Road', 'Hybrid'.
 INSERT INTO production.categories
 (category_name)
 VALUES ('Mountain'), ('Road'), ('Hybrid')
        

-- Q14: Insert a new product with the following details:
--      product_name = 'Santa Cruz Bronson'
--      brand_id = (the brand_id of 'Santa Cruz' from Q12)
--      category_id = (category_id of 'Mountain' from Q13)
--      model_year = 2025
--      list_price = 4299.99
INSERT INTO [production].[products]
(
    product_name,
    brand_id,
    category_id,
    model_year,
    list_price
)
VALUES
(
    'Santa Cruz Bronson',
    10,
    8,
    2025,
    4299.99
);

SELECT *
FROM [production].[products]
WHERE product_name = 'Santa Cruz Bronson';
-- Q15: Copy all customers from California (state = 'CA') into a new table called sales.ca_customers_backup.
--      (Create the table first with the same structure as sales.customers)
CREATE TABLE [sales].[ca_customers_backup]
(
    customer_id INT NOT NULL,
    first_name VARCHAR(255) NOT NULL,
    last_name VARCHAR(255) NOT NULL,
    phone VARCHAR(25) NULL,
    email VARCHAR(255) NOT NULL,
    street VARCHAR(255) NULL,
    city VARCHAR(50) NULL,
    state VARCHAR(25) NULL,
    zip_code VARCHAR(5) NULL
);
INSERT INTO [sales].[ca_customers_backup]
(
    customer_id,
    first_name,
    last_name,
    phone,
    email,
    street,
    city,
    state,
    zip_code
)
SELECT
    customer_id,
    first_name,
    last_name,
    phone,
    email,
    street,
    city,
    state,
    zip_code
FROM [sales].[customers]
WHERE state = 'CA';
-- ================================================================================
-- SECTION D: UPDATE STATEMENTS
-- ================================================================================

-- Q16: Update the phone number of customer with customer_id = 10 to '(555) 123-4567'.
update sales.customers set phone = '(555) 123-4567' where customer_id = 10
-- Q17: Increase the list price of all products in the 'Road' category by 8%.
UPDATE P
SET P.list_price = P.list_price * 8 / 100
FROM [production].[products] P
INNER JOIN [production].[categories] C
    ON P.category_id = C.category_id
WHERE C.category_name = 'Road';
-- Q18: Mark all orders that have status = 4 (Completed) and shipped_date IS NULL 
--      to set shipped_date = order_date + 3 days.
UPDATE [sales].[orders]
SET shipped_date = DATEADD(DAY, 3, order_date)
WHERE order_status = 4
AND shipped_date IS NULL;
-- Q19: Set the manager_id of all staffs working at store_id = 1 to staff_id = 5 
--      (assume staff_id 5 is the manager of that store).
 UPDATE [sales].[staffs]
SET manager_id = 5
WHERE store_id = 1;
-- Q20: Update the discount for order_items where order_id = 100 and item_id = 2 to 0.15 (15%).
UPDATE [sales].[order_items]
SET discount = 0.15
WHERE order_id = 100
AND item_id = 2;
-- ================================================================================
-- SECTION E: DELETE STATEMENTS
-- ================================================================================

-- Q21: Delete the brand 'Santa Cruz' you inserted in Q12.
DELETE FROM production.products
WHERE product_name = 'Santa Cruz Bronson';

DELETE FROM production.brands
WHERE brand_name = 'Santa Cruz';
-- Q22: Delete all order_items that have quantity = 0.
Delete from [sales].[order_items] where quantity = 0
-- Q23: Delete all customers who have never placed an order (use subquery with NOT EXISTS).
DELETE FROM [sales].[customers]
WHERE NOT EXISTS
(
    SELECT 1
    FROM [sales].[orders] O
    WHERE O.customer_id = customers.customer_id
);
-- Q24: Delete all products that have list_price > 10000 and model_year < 2020.
Delete from [production].[products] where list_price > 10000 and model_year < 2020
-- Q25: Delete the loyalty_programs table you created in Q6 (clean up).
DROP TABLE sales.loyalty_programs;
-- ================================================================================
-- SECTION F: COMBINED & CHALLENGE QUESTIONS
-- ================================================================================

-- Q26: Write a single transaction that:
--      1. Creates a new store called 'Downtown LA'
--      2. Adds 3 new staff members to that store
--      3. Inserts 100 units of product_id = 1 into stocks for that store
--      (ROLLBACK if any step fails)
BEGIN TRY

    BEGIN TRANSACTION;

    DECLARE @StoreID INT;
    INSERT INTO [sales].[stores] (store_name)
    VALUES ('Downtown LA');

    SET @StoreID = SCOPE_IDENTITY();
    INSERT INTO [sales].[staffs]
    (store_id, first_name, last_name, email, active)
    VALUES
    (@StoreID, 'Jacob', 'Rails', 'jacob.rails@example.com', 1),
    (@StoreID, 'Joe', 'Roots', 'joe.roots@example.com', 1),
    (@StoreID, 'Jeris', 'Roile', 'jeris.roile@example.com', 1);
    INSERT INTO [production].[stocks]
    (store_id, product_id, quantity)
    VALUES
    (@StoreID, 1, 100);


    COMMIT TRANSACTION;

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
-- Q27: Change the schema of sales.order_items: add a new column 'tax_amount' DECIMAL(8,2) DEFAULT 0.00,
--      then update it to be (list_price * quantity * discount * 0.08) for all existing rows.
Alter table sales.order_items ADD tax_amount DECIMAL(8,2) DEFAULT 0.00
Update sales.order_items set  tax_amount = list_price * quantity * discount * 0.08

-- Q28: Identify and delete duplicate email addresses in sales.customers (keeping the smallest customer_id).
;WITH CTE AS
(
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY email
               ORDER BY customer_id ASC
           ) AS rn
    FROM sales.customers
)
DELETE FROM CTE
WHERE rn > 1;
-- Q29: Archive all orders from year 2020 or older: 
--      Insert them into a new table sales.orders_archive, then delete from sales.orders.
SELECT TOP 0 *
INTO sales.orders_archive
FROM sales.orders;

SET IDENTITY_INSERT sales.orders_archive ON;

INSERT INTO sales.orders_archive
(
    order_id,
    customer_id,
    order_status,
    order_date,
    required_date,
    shipped_date,
    store_id,
    staff_id
)
SELECT
    order_id,
    customer_id,
    order_status,
    order_date,
    required_date,
    shipped_date,
    store_id,
    staff_id
FROM sales.orders
WHERE order_date < '2021-01-01';

SET IDENTITY_INSERT sales.orders_archive OFF;

DELETE FROM sales.orders
WHERE order_date < '2021-01-01';
-- Q30: Add a CHECK constraint to production.products ensuring list_price >= 0 AND model_year BETWEEN 1900 AND YEAR(GETDATE())+1.
ALTER TABLE production.products
ADD CONSTRAINT CK_products_price_model_year
CHECK
(
    list_price >= 0
    AND model_year BETWEEN 1900 AND YEAR(GETDATE()) + 1
);
-- ================================================================================
-- END OF HOMEWORK QUESTIONS
-- ================================================================================E