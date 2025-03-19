drop database lab7;
CREATE DATABASE lab7;
USE lab7;

-- Product Dimension
CREATE TABLE product_dim (
    article_id INT PRIMARY KEY,
    article_name VARCHAR(100),
    brand VARCHAR(50),
    subcategory VARCHAR(50),
    category VARCHAR(50)
);
-- Time Dimension
CREATE TABLE time_dim (
    time_id INT PRIMARY KEY AUTO_INCREMENT,
    day_date DATE,
    week_num INT,
    month_name VARCHAR(20),
    quarter_num INT,
    year_num INT
);

-- Sales Fact Table
CREATE TABLE sales_fact (
    sales_id INT PRIMARY KEY AUTO_INCREMENT,
    store_key INT,
    article_key INT,
    time_key INT,
    turnover DECIMAL(12,2),
    quantity INT,
    profit DECIMAL(10,2),
    FOREIGN KEY (article_key) REFERENCES product_dim(article_id),
    FOREIGN KEY (time_key) REFERENCES time_dim(time_id)
);


-- 4. Join with Price Cube
CREATE TABLE price_cube (
    store_key INT,
    article_key INT,
    time_key INT,
    unit_price DECIMAL(10,2)
);

-- Validity Matrix
CREATE TABLE phone_hierarchy_validity (
    parent_node VARCHAR(50),
    child_node VARCHAR(50),
    valid_from DATE,
    valid_to DATE
);

-- Insert 10 Products (Electronics & Clothes)
INSERT INTO product_dim VALUES
(1, 'TR-34', 'Sony', 'Video Recorder', 'Electronics'),
(2, 'TS-56', 'Panasonic', 'Camcorder', 'Electronics'),
(3, 'TV-42', 'Samsung', 'TV', 'Electronics'),
(4, 'Speaker-X', 'Bose', 'Speakers', 'Electronics'),
(5, 'Headset-H1', 'JBL', 'Speakers', 'Electronics'),
(6, 'Air Jordan', 'Nike', 'Basketball', 'Clothes'),
(7, 'Adidas Run', 'Adidas', 'Running', 'Clothes'),
(8, 'Puma Classic', 'Puma', 'Sneakers', 'Clothes'),
(9, 'Levi Jeans', 'Levis', 'Jeans', 'Clothes'),
(10, 'Shirt-101', 'H&M', 'Shirts', 'Clothes');

INSERT INTO time_dim (day_date, week_num, month_name, quarter_num, year_num) VALUES
('2023-12-01', 48, 'December', 4, 2023),
('2023-12-02', 48, 'December', 4, 2023),
('2023-12-03', 48, 'December', 4, 2023),
('2023-12-04', 49, 'December', 4, 2023),
('2023-12-05', 49, 'December', 4, 2023),
('2023-12-06', 49, 'December', 4, 2023),
('2023-12-07', 49, 'December', 4, 2023),
('2023-12-08', 49, 'December', 4, 2023);

INSERT INTO sales_fact (store_key, article_key, time_key, turnover, quantity, profit) VALUES
(1, 1, 1, 5000, 2, 1200),
(1, 2, 2, 3000, 1, 800),
(1, 3, 3, 7000, 3, 1800),
(2, 4, 4, 2000, 5, 500),
(2, 5, 5, 4000, 4, 900),
(2, 6, 6, 2500, 2, 600),
(3, 7, 7, 3500, 3, 1000),
(3, 8, 8, 1500, 1, 400),
(3, 9, 1, 6000, 6, 2000),
(3, 10, 2, 1200, 2, 300),
(1, 1, 3, 5200, 3, 1300),
(1, 6, 4, 2300, 2, 700),
(2, 7, 5, 3800, 2, 950),
(2, 9, 6, 6100, 5, 2100),
(3, 10, 7, 1400, 2, 350);

INSERT INTO price_cube (store_key, article_key, time_key, unit_price) VALUES
(1, 1, 1, 2500.00),
(1, 2, 2, 3000.00),
(1, 3, 3, 2300.00),
(2, 4, 4, 400.00),
(2, 5, 5, 1000.00),
(2, 6, 6, 1250.00),
(3, 7, 7, 1166.67),
(3, 8, 8, 1500.00);

INSERT INTO phone_hierarchy_validity VALUES
('Mobile Phone', 'GSM', '2003-01-01', '2008-12-31'),
('Mobile Phone', '3G', '2005-01-01', '9999-12-31'),
('Mobile Phone', '4G', '2010-01-01', '9999-12-31');


-- Task1
-- Functional Dependency 
SELECT day_date, month_name, year_num
FROM time_dim
WHERE day_date = '2023-12-05';

-- Task3
-- 1. Selection (Category = Electronics)
SELECT s.*, p.category
FROM sales_fact s
JOIN product_dim p ON s.article_key = p.article_id
WHERE p.category = 'Electronics';

-- 2. Projection (Turnover, Quantity per Product)
SELECT article_key, turnover, quantity
FROM sales_fact;

-- 3. Aggregation (Total turnover per Month & Category)
SELECT t.month_name, p.category, SUM(s.turnover) AS total_turnover
FROM sales_fact s
JOIN product_dim p on s.article_key=p.article_id
JOIN time_dim t ON s.time_key=t.time_id
GROUP BY t.month_name, p.category;

-- Example Join
SELECT s.store_key, s.article_key, s.time_key, s.quantity, p.unit_price,
       (s.quantity*p.unit_price) AS revenue
FROM sales_fact s
JOIN price_cube p
ON s.store_key=p.store_key
AND s.article_key=p.article_key
AND s.time_key=p.time_key;

-- Task4
-- Base(3D) Cuboid (Product, Store, Time)
SELECT article_key, store_key, time_key, SUM(turnover) AS total_sales
FROM sales_fact
GROUP BY article_key, store_key, time_key;

-- 2D Cuboid: (Product, Store)
SELECT article_key, store_key, SUM(turnover) AS total_sales
FROM sales_fact
GROUP BY article_key, store_key;

-- 2D Cuboid: (Product, Time)
SELECT article_key, time_key, SUM(turnover) AS total_sales
FROM sales_fact
GROUP BY article_key, time_key;

-- 1D Cuboid: (Product)
SELECT article_key, SUM(turnover) AS total_sales
FROM sales_fact
GROUP BY article_key;

-- Apex (0D)
SELECT article_key, store_key, time_key, SUM(turnover) AS total_sales
FROM sales_fact
GROUP BY article_key, store_key, time_key;

-- Drill-down: Year → Month → Day
SELECT year_num, month_name, day_date, SUM(turnover) AS total_sales
FROM sales_fact s
JOIN time_dim t ON s.time_key=t.time_id
GROUP BY year_num, month_name, day_date;

-- Roll-up: Day → Month → Year
SELECT year_num, month_name, SUM(turnover) AS total_sales
FROM sales_fact s
JOIN time_dim t ON s.time_key = t.time_id
GROUP BY year_num, month_name;

-- Task5
-- "As Was" on 2007-01-01
SELECT parent_node, child_node
FROM phone_hierarchy_validity
WHERE '2007-01-01' BETWEEN valid_from AND valid_to;

-- "As Is" (Current hierarchy)
SELECT parent_node, child_node
FROM phone_hierarchy_validity
WHERE current_date() BETWEEN valid_from and valid_to;