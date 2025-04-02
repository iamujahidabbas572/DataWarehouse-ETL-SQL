DROP DATABASE IF EXISTS lab8;
CREATE DATABASE lab8;
USE lab8;


CREATE TABLE store_dim (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(100),
    store_city VARCHAR(50),
    store_region VARCHAR(50)
);

INSERT INTO store_dim VALUES
(1, 'Downtown Store', 'New York', 'East'),
(2, 'Uptown Market', 'Boston', 'East'),
(3, 'Lakeside Mart', 'Chicago', 'Midwest'),
(4, 'Bayview Store', 'San Francisco', 'West'),
(5, 'Hilltop Shop', 'Denver', 'West'),
(6, 'Valley Market', 'Phoenix', 'West'),
(7, 'Riverfront Store', 'Dallas', 'South'),
(8, 'Seaside Shop', 'Miami', 'South'),
(9, 'Capitol Mart', 'Washington', 'East'),
(10, 'Garden Store', 'Seattle', 'West');


CREATE TABLE product_dim (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    brand VARCHAR(50),
    subcategory VARCHAR(50),
    category VARCHAR(50),
    unit_price DECIMAL(10,2),
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);


INSERT INTO product_dim (product_id, product_name, brand, subcategory, category, unit_price)
VALUES
(1, 'UltraHD TV 55"', 'Sony', 'Television', 'Electronics', 1200.00),
(2, 'Galaxy S24', 'Samsung', 'Smartphone', 'Electronics', 900.00),
(3, 'MacBook Air M3', 'Apple', 'Laptop', 'Computers', 1500.00),
(4, 'Yoga Mat Pro', 'Nike', 'Fitness', 'Sports', 50.00),
(5, 'Roadster Bike', 'Giant', 'Bicycle', 'Sports', 800.00),
(6, 'Espresso Maker', 'DeLonghi', 'Coffee Machines', 'Home Appliances', 250.00),
(7, 'Air Fryer 6L', 'Philips', 'Kitchen', 'Home Appliances', 180.00),
(8, 'Cotton T-shirt', 'H&M', 'Men', 'Clothing', 25.00),
(9, 'Denim Jacket', 'Levis', 'Unisex', 'Clothing', 90.00),
(10, 'Smartwatch X', 'Fitbit', 'Wearable', 'Electronics', 300.00);

CREATE TABLE time_dim (
    time_id INT PRIMARY KEY,
    day_date DATE,
    day_name VARCHAR(10),
    week_num INT,
    month_name VARCHAR(15),
    month_num INT,
    quarter_num INT,
    year_num INT
);

INSERT INTO time_dim VALUES
(1, '2025-01-03', 'Friday', 1, 'January', 1, 1, 2025),
(2, '2025-02-10', 'Monday', 7, 'February', 2, 1, 2025),
(3, '2025-03-15', 'Saturday', 11, 'March', 3, 1, 2025),
(4, '2025-04-20', 'Sunday', 16, 'April', 4, 2, 2025),
(5, '2025-05-05', 'Monday', 19, 'May', 5, 2, 2025),
(6, '2025-06-18', 'Wednesday', 25, 'June', 6, 2, 2025),
(7, '2025-07-22', 'Tuesday', 30, 'July', 7, 3, 2025),
(8, '2025-08-14', 'Thursday', 33, 'August', 8, 3, 2025),
(9, '2025-09-09', 'Tuesday', 37, 'September', 9, 3, 2025),
(10, '2025-10-01', 'Wednesday', 40, 'October', 10, 4, 2025);


CREATE TABLE sales_fact (
    sales_id INT PRIMARY KEY,
    product_id INT,
    time_id INT,
    store_id INT,
    revenue DECIMAL(10,2),
    quantity_sold INT,
    FOREIGN KEY (product_id) REFERENCES product_dim(product_id),
    FOREIGN KEY (time_id) REFERENCES time_dim(time_id),
    FOREIGN KEY (store_id) REFERENCES store_dim(store_id)
);

INSERT INTO sales_fact VALUES
(1, 1, 1, 1, 55000.00, 10),
(2, 2, 2, 3, 24000.00, 20),
(3, 3, 3, 2, 18000.00, 5),
(4, 4, 4, 4, 3500.00, 50),
(5, 5, 5, 5, 15000.00, 15),
(6, 6, 6, 6, 4000.00, 8),
(7, 7, 7, 7, 3200.00, 10),
(8, 8, 8, 8, 1200.00, 30),
(9, 9, 9, 9, 4500.00, 12),
(10, 10, 10, 10, 8500.00, 20);

-- 1
SELECT
p.product_name,
t.month_name,
SUM(s.revenue) as sales,
SUM(s.quantity_sold) as units_sold
FROM sales_fact s
JOIN product_dim p ON s.product_id = p.product_id
JOIN time_dim t ON s.time_id = t.time_id
JOIN store_dim st ON s.store_id= st.store_id
WHERE st.store_city = 'New York'
GROUP BY p.product_name, t.month_name;

SELECT
st.store_city,
p.subcategory,
t.month_name,
SUM(s.revenue) as sales,
SUM(s.quantity_sold) as units
FROM sales_fact s
JOIN product_dim p ON s.product_id= p.product_id
JOIN time_dim t ON s.time_id= t.time_id
JOIN store_dim st ON s.store_id = st.store_id
WHERE p.category = 'Electronics'
AND t.quarter_num = 4
AND t.year_num = 2025
AND st.store_city IN ('Seattle', 'San Francisco', 'Denver')
GROUP BY st.store_city, p.subcategory, t.month_name;

-- 3
UPDATE product_dim
SET unit_price = 899.99,
last_updated = CURRENT_TIMESTAMP
WHERE product_id = 1;-- Customer dimension with history tracking
CREATE TABLE customer_dim_scd2 (
customer_key INT PRIMARY KEY AUTO_INCREMENT,
customer_id INT, -- Natural key
customer_name VARCHAR(100),
city VARCHAR(50),
loyalty_tier VARCHAR(20),
effective_date DATE,
expiry_date DATE,
is_current BOOLEAN,
version_number INT
);

INSERT INTO customer_dim_scd2 VALUES
(1, 1001, 'Ahmed Khan', 'Lahore', 'Silver', '2023-01-01', '9999-12-31', TRUE, 1);
UPDATE customer_dim_scd2
SET expiry_date = '2023-06-30',
is_current = FALSE
WHERE customer_id = 1001 AND is_current = TRUE;
INSERT INTO customer_dim_scd2 VALUES
(2, 1001, 'Ahmed Khan', 'Islamabad', 'Gold', '2023-07-01', '9999-12-31', TRUE, 2);
SELECT * FROM customer_dim_scd2
WHERE customer_id = 1001 AND is_current = TRUE;
SELECT * FROM customer_dim_scd2
WHERE customer_id = 1001
AND '2023-03-15' BETWEEN effective_date AND expiry_date;

CREATE TABLE store_dim_scd3 (
store_id INT PRIMARY KEY,
store_name VARCHAR(100),
current_city VARCHAR(50),
previous_city VARCHAR(50),
current_manager VARCHAR(100),
previous_manager VARCHAR(100),
relocation_date DATE
);


INSERT INTO store_dim_scd3 (store_id, store_name, current_city, previous_city, current_manager, previous_manager, relocation_date) VALUES
(5, 'Hilltop Shop', 'Denver', NULL, 'Ali Khan', NULL, NULL);

UPDATE store_dim_scd3
SET previous_city = current_city,
current_city = 'Karachi',
relocation_date = '2023-08-01'
WHERE store_id = 5;



