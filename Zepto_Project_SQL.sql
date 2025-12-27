create database powerBI_Project;
use powerBI_Project;
select * from orders;
select * from products;
select * from stores;
select * from inventory;
select * from delivery_partners;

DESCRIBE orders;
ALTER TABLE Orders
MODIFY order_time DATETIME,
MODIFY delivery_time DATETIME;

DESCRIBE products;
DESCRIBE stores;
DESCRIBE inventory;
DESCRIBE delivery_partners;

select * from orders;
# Deleting the duplicate rows from the orders table
ALTER TABLE orders ADD COLUMN temp_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY;

DELETE o
FROM orders o
JOIN (
    SELECT 
        temp_id,
        ROW_NUMBER() OVER (PARTITION BY Order_ID ORDER BY temp_id) AS rn
    FROM orders
) x ON o.temp_id = x.temp_id
WHERE x.rn > 1;


ALTER TABLE orders DROP COLUMN temp_id;

DESCRIBE Products;
# Delete the duplicates from the Products table
ALTER TABLE products
ADD COLUMN temp_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY;

DELETE p
FROM products p
JOIN (
    SELECT 
        temp_id,
        ROW_NUMBER() OVER (PARTITION BY Product_ID ORDER BY temp_id) AS rn
    FROM products
) x ON p.temp_id = x.temp_id
WHERE x.rn > 1;

ALTER TABLE products DROP COLUMN temp_id;

DESCRIBE inventory;
# Deleting the duplicate rows from the inventory table

ALTER TABLE inventory
ADD COLUMN temp_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY;

DELETE p
FROM inventory p
JOIN (
    SELECT 
        temp_id,
        ROW_NUMBER() OVER (PARTITION BY Store_ID ORDER BY temp_id) AS rn
    FROM inventory
) x ON p.temp_id = x.temp_id
WHERE x.rn > 1;

ALTER TABLE inventory DROP COLUMN temp_id;

DESCRIBE delivery_partners;
# Deleting the duplicate rows from the delivery_partners table

ALTER TABLE delivery_partners
ADD COLUMN temp_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY;

DELETE p
FROM delivery_partners p
JOIN (
    SELECT 
        temp_id,
        ROW_NUMBER() OVER (PARTITION BY Partner_ID ORDER BY temp_id) AS rn
    FROM delivery_partners
) x ON p.temp_id = x.temp_id
WHERE x.rn > 1;

ALTER TABLE delivery_partners DROP COLUMN temp_id;

# Creating PrimaryKey and Cleaning in the Orders table
DESCRIBE Orders;
ALTER TABLE orders
ADD PRIMARY KEY (order_id);

ALTER TABLE orders
MODIFY Status VARCHAR(50);

ALTER TABLE orders
MODIFY Order_Value DECIMAL(10,2),
MODIFY Delivery_Fee DECIMAL(10,2),
MODIFY Discount DECIMAL(10,2);

SELECT 
    SUM(Order_ID IS NULL) AS null_order_id,
    SUM(order_time IS NULL) AS null_order_time,
    SUM(delivery_time IS NULL) AS null_delivery_time,
    SUM(Order_Value IS NULL) AS null_order_value
FROM orders;

# Creating Primary key for the Products table
DESCRIBE Products;
ALTER TABLE Products
ADD PRIMARY KEY (Product_ID);

ALTER TABLE Products
MODIFY Category VARCHAR(50),
MODIFY Subcategory VARCHAR(50),
MODIFY Selling_Price DECIMAL(10,2),
MODIFY Cost_price DECIMAL(10,2);
    

# Creating the Primary key in the stores table
DESCRIBE Stores;
ALTER TABLE stores
ADD PRIMARY KEY (Store_ID);

ALTER TABLE Stores
MODIFY City VARCHAR(50);

# Creating the Primary table in the Inventory table
DESCRIBE Inventory;
ALTER TABLE inventory
ADD PRIMARY KEY (Store_ID,Product_ID);

# Creating the Primary key in the Delivery_Partners table
DESCRIBE delivery_partners;
ALTER TABLE delivery_partners
ADD PRIMARY KEY (Partner_ID);

ALTER TABLE delivery_partners
MODIFY Rating DECIMAL(3,2),
MODIFY Average_Delivery_Time DECIMAL(5,2);


# BUSINESS ANALYSIS QUESTIONS
SELECT * FROM orders;
SELECT * FROM products;
SELECT * FROM stores;
SELECT * FROM inventory;
SELECT * FROM delivery_partners;

# 1.What is the Total NO of Orders per Store
SELECT Store_ID,SUM(Order_ID) AS no_of_orders
FROM orders
GROUP BY Store_ID
ORDER BY no_of_orders DESC;

# 2.What are the Top 10 Best selling Products
SELECT o.Product_ID,p.Category,p.Subcategory,COUNT(o.Product_ID) as no_of_products
FROM orders AS o
JOIN products as p
ON o.Product_ID = p.Product_ID
GROUP BY o.Product_ID,p.Category,p.Subcategory
ORDER BY no_of_products DESC;

# 3.What is the Average Delivery Time for the Each Delivery Partner
SELECT Partner_ID,ROUND(AVG(Average_Delivery_Time),3) AS avg_delivery_time
FROM delivery_partners
GROUP BY Partner_ID
ORDER BY avg_delivery_time;

# 4.Which store has the highest cancellation rate
SELECT store_id,
       SUM(status = 'Cancelled') / COUNT(order_id) AS cancellation_rate
FROM orders
GROUP BY store_id
ORDER BY cancellation_rate DESC;

# 5.What Percentage of Orders are delivered on time
SELECT (SUM(status = 'Delivered') / COUNT(order_id)) * 100 AS on_tim_percentage
FROM orders;

# 6.Identify Products with Zero Inventory(StockOut Products)
SELECT Product_ID,COUNT(*) AS no_of_times 
FROM inventory
WHERE Stockout_Events = 0
GROUP BY Product_ID;

# 7.Revenue Earned Per Store
SELECT o.Store_ID,s.City,SUM(o.Order_Value) AS total_earnings
FROM orders AS O
JOIN stores as s
ON o.Store_ID = s.Store_ID
GROUP BY o.Store_ID,s.City
ORDER BY total_earnings DESC;

# 8.Hourly Ordering Pattern - (Peak Ordering Hours)
SELECT HOUR(Order_Time) AS hour_of_day,COUNT(Order_ID) AS total_orders
FROM orders
GROUP BY hour_of_day
ORDER BY total_orders DESC;

# 9.HIGHEST and lowest delivery_stores
WITH highest_delivery_store AS (
	SELECT o.Store_ID,s.city,COUNT(o.Order_ID) as total_orders
	FROM orders AS o
	JOIN stores AS s
	ON o.Store_ID = s.Store_ID
	GROUP BY o.Store_ID,s.city
	ORDER BY total_orders DESC
	LIMIT 1
),
lowest_delivery_store AS (
	SELECT o.Store_ID,s.city,COUNT(o.Order_ID) as total_orders
	FROM orders AS o
	JOIN stores AS s
	ON o.Store_ID = s.Store_ID
	GROUP BY o.Store_ID,s.city
	ORDER BY total_orders 
	LIMIT 1
)
SELECT * FROM highest_delivery_store
UNION ALL
SELECT * FROM lowest_delivery_store;

# 10.Repeat Customers Count
SELECT Customer_ID,COUNT(Order_ID) as orders_count
FROM orders
GROUP BY Customer_ID
ORDER BY orders_count DESC;



