-- Step 1: Setup Data

--  Create Database
CREATE DATABASE superstore_db;
USE superstore_db;

-- Verify Imported Data
SELECT *
FROM superstore_raw
LIMIT 10;

-- Create Customers Table
CREATE TABLE customers (
    customer_id VARCHAR(20) PRIMARY KEY,
    customer_name VARCHAR(100),
    segment VARCHAR(50)
);

-- Create Orders Table
CREATE TABLE orders (
    order_id VARCHAR(30),
    order_date DATE,
    ship_date DATE,
    ship_mode VARCHAR(50),
    customer_id VARCHAR(20),
    sales DECIMAL(10,2),
    quantity INT,
    discount DECIMAL(5,2),
    profit DECIMAL(10,2)
);

-- Insert Data into Customers
INSERT INTO customers (customer_id, customer_name, segment)
SELECT DISTINCT
`Customer ID`,
`Customer Name`,
Segment
FROM superstore_raw;

-- Create Products Table
CREATE TABLE products (
    product_id VARCHAR(30),
    product_name VARCHAR(200),
    category VARCHAR(50),
    sub_category VARCHAR(50)
);

-- Insert Data into products
INSERT INTO products
(product_id, product_name, category, sub_category)
SELECT DISTINCT
`Product ID`,
`Product Name`,
Category,
`Sub-Category`
FROM superstore_raw;

-- Insert Data into orders
INSERT INTO orders
(order_id, order_date, ship_date, ship_mode,
customer_id, sales, quantity, discount, profit)
SELECT DISTINCT
`Order ID`,
STR_TO_DATE(`Order Date`, '%m/%d/%Y'),
STR_TO_DATE(`Ship Date`, '%m/%d/%Y'),
`Ship Mode`,
`Customer ID`,
Sales,
Quantity,
Discount,
Profit
FROM superstore_raw;

-- Step 2: Perform Required Queries
SELECT *
FROM orders
WHERE sales >
(
    SELECT AVG(sales)
    FROM orders
);


SELECT o.*
FROM orders o
JOIN (
    SELECT customer_id,
           MAX(sales) AS max_sales
    FROM orders
    GROUP BY customer_id
) m
ON o.customer_id = m.customer_id
AND o.sales = m.max_sales;

WITH customer_sales AS
(
    SELECT
        customer_id,
        SUM(sales) AS total_sales
    FROM orders
    GROUP BY customer_id
)
SELECT *
FROM customer_sales;

WITH customer_sales AS
(SELECT
        customer_id,
        SUM(sales) AS total_sales
    FROM orders
    GROUP BY customer_id
)
SELECT *
FROM customer_sales
WHERE total_sales >
(
    SELECT AVG(total_sales)
    FROM customer_sales
);


SELECT
    customer_id,
    SUM(sales) AS total_sales,
    RANK() OVER (ORDER BY SUM(sales) DESC) AS customer_rank
FROM orders
GROUP BY customer_id;

SELECT
    customer_id,
    order_id,
    order_date,
    sales,
    ROW_NUMBER() OVER(
        PARTITION BY customer_id
        ORDER BY order_date
    ) AS row_num
FROM orders;


WITH customer_sales AS
(
    SELECT
        customer_id,
        SUM(sales) AS total_sales
    FROM orders
    GROUP BY customer_id
)

SELECT
    customer_id,
    total_sales
FROM
(
    SELECT *,
           RANK() OVER(ORDER BY total_sales DESC) AS rnk
    FROM customer_sales
) t
WHERE rnk <= 3;


-- Step 3: Final Combined Query 
WITH customer_sales AS
(
    SELECT
        customer_id,
        SUM(sales) AS total_sales
    FROM orders
    GROUP BY customer_id
)

SELECT
    c.customer_name,
    cs.total_sales,
    RANK() OVER(ORDER BY cs.total_sales DESC) AS customer_rank
FROM customer_sales cs
JOIN customers c
ON cs.customer_id = c.customer_id;



-- Mini Project: Customer Sales Insights 
WITH customer_sales AS
(
    SELECT customer_id,
           SUM(sales) AS total_sales
    FROM orders
    GROUP BY customer_id
)
SELECT *
FROM customer_sales
ORDER BY total_sales DESC
LIMIT 5;

WITH customer_sales AS
(
    SELECT customer_id,
           SUM(sales) AS total_sales
    FROM orders
    GROUP BY customer_id
)

SELECT *
FROM customer_sales
ORDER BY total_sales ASC
LIMIT 5;

SELECT
    customer_id,
    COUNT(DISTINCT order_id) AS total_orders
FROM orders
GROUP BY customer_id
HAVING COUNT(DISTINCT order_id) = 1;


WITH customer_sales AS
(
    SELECT customer_id,
           SUM(sales) AS total_sales
    FROM orders
    GROUP BY customer_id
)

SELECT *
FROM customer_sales
WHERE total_sales >
(
    SELECT AVG(total_sales)
    FROM customer_sales
);


SELECT
    customer_id,
    MAX(sales) AS highest_order_value
FROM orders
GROUP BY customer_id;