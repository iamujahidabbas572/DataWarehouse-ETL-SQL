CREATE DATABASE IF NOT EXISTS lab14;
use lab14;

--  Dimension Tables
CREATE TABLE dim_time (
    time_id INT PRIMARY KEY,
    day_date DATE,
    day_name VARCHAR(10),
    week INT,
    month VARCHAR(10),
    quarter VARCHAR(2),
    year INT
);

CREATE TABLE dim_product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    product_group VARCHAR(50),
    product_family VARCHAR(50)
);

CREATE TABLE dim_geography (
    geo_id INT PRIMARY KEY,
    store_name VARCHAR(100),
    city VARCHAR(50),
    district VARCHAR(50),
    region VARCHAR(50),
    country VARCHAR(50)
);

-- Fact Table
CREATE TABLE fact_sales (
    sale_id INT PRIMARY KEY AUTO_INCREMENT,
    time_id INT,
    product_id INT,
    geo_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    total_amount DECIMAL(12,2),
    FOREIGN KEY (time_id) REFERENCES dim_time(time_id),
    FOREIGN KEY (product_id) REFERENCES dim_product(product_id),
    FOREIGN KEY (geo_id) REFERENCES dim_geography(geo_id),
    INDEX idx_time (time_id),
    INDEX idx_product (product_id),
    INDEX idx_geo (geo_id)
);

--  Sample Data
INSERT INTO dim_time VALUES
(1, '2024-01-15', 'Monday', 3, 'January', 'Q1', 2024),
(2, '2024-01-20', 'Saturday', 3, 'January', 'Q1', 2024),
(3, '2024-02-10', 'Saturday', 6, 'February', 'Q1', 2024),
(4, '2024-03-05', 'Tuesday', 10, 'March', 'Q1', 2024),
(5, '2024-04-12', 'Friday', 15, 'April', 'Q2', 2024),
(6, '2024-12-20', 'Friday', 51, 'December', 'Q4', 2024);

INSERT INTO dim_product VALUES
(1, 'iPhone 15', 'Smartphone', 'Electronics', 'Mobile Devices'),
(2, 'Samsung Galaxy S24', 'Smartphone', 'Electronics', 'Mobile Devices'),
(3, 'MacBook Pro', 'Laptop', 'Electronics', 'Computers'),
(4, 'Dell XPS 15', 'Laptop', 'Electronics', 'Computers'),
(5, 'Sony TV 55"', 'Television', 'Electronics', 'Home Entertainment'),
(6, 'Nike Air Max', 'Shoes', 'Apparel', 'Footwear');

INSERT INTO dim_geography VALUES
(1, 'Tech Store Downtown', 'New York', 'Manhattan', 'Northeast', 'USA'),
(2, 'Tech Store Brooklyn', 'New York', 'Brooklyn', 'Northeast', 'USA'),
(3, 'Tech Store Berlin', 'Berlin', 'Mitte', 'Central', 'Germany'),
(4, 'Tech Store Munich', 'Munich', 'City Center', 'South', 'Germany'),
(5, 'Tech Store Paris', 'Paris', 'Central', 'Ile-de-France', 'France');

INSERT INTO fact_sales (time_id, product_id, geo_id, quantity, unit_price, total_amount) VALUES
(1, 1, 1, 5, 999.00, 4995.00),
(1, 2, 2, 3, 899.00, 2697.00),
(2, 3, 1, 2, 1999.00, 3998.00),
(3, 1, 3, 10, 999.00, 9990.00),
(3, 4, 3, 4, 1499.00, 5996.00),
(4, 5, 4, 6, 799.00, 4794.00),
(5, 2, 5, 8, 899.00, 7192.00),
(6, 6, 2, 15, 129.00, 1935.00);


-- ROLLUP: 
SELECT COALESCE(t.year, 'Grand Total') AS Year, COALESCE(t.quarter, 'Year Total') AS Quarter, COALESCE(t.month, 'Quarter Total') AS Month, SUM(f.total_amount) as Total_Sales
FROM fact_sales f
JOIN dim_time t ON f.time_id = t.time_id
GROUP BY t.year, t.quarter, t.month WITH ROLLUP;

-- PIVOT TABLE
SELECT g.country AS Country,SUM(CASE WHEN t.quarter = 'Q1' THEN f.total_amount ELSE 0 END) AS 'Q1 Sales', SUM(CASE WHEN t.quarter = 'Q2' THEN f.total_amount ELSE 0 END) AS 'Q2 Sales',SUM(CASE WHEN t.quarter = 'Q3' THEN f.total_amount ELSE 0 END) AS 'Q3 Sales',SUM(CASE WHEN t.quarter = 'Q4' THEN f.total_amount ELSE 0 END) AS 'Q4 Sales', SUM(f.total_amount) AS 'Total Yearly Sales'
FROM fact_sales f
JOIN dim_geography g ON f.geo_id = g.geo_id
JOIN dim_time t ON f.time_id = t.time_id
GROUP BY g.country;

-- Unoptimized Star-Join 
SELECT p.category, g.region, t.quarter,SUM(f.total_amount) as total_sales
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
JOIN dim_geography g ON f.geo_id = g.geo_id
JOIN dim_time t ON f.time_id = t.time_id
WHERE p.product_group = 'Electronics' AND g.country = 'Germany' AND t.year = 2024
GROUP BY p.category, g.region, t.quarter;

-- 2. Optimized Star-Join 
SELECT p.category, g.region, t.quarter, SUM(f.total_amount) as total_sales
FROM fact_sales f
JOIN (SELECT product_id, category FROM dim_product WHERE product_group = 'Electronics') p ON f.product_id = p.product_id
JOIN (SELECT geo_id, region FROM dim_geography WHERE country = 'Germany') g ON f.geo_id = g.geo_id
JOIN (SELECT time_id, quarter FROM dim_time WHERE year = 2024) t ON f.time_id = t.time_id
GROUP BY p.category, g.region, t.quarter;


-- Materialized View
CREATE TABLE mv_quarterly_country_product AS
SELECT t.year,t.quarter,g.country,p.product_family,SUM(f.quantity) as total_quantity,SUM(f.total_amount) as total_sales
FROM fact_sales f
JOIN dim_time t ON f.time_id = t.time_id
JOIN dim_geography g ON f.geo_id = g.geo_id
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY t.year, t.quarter, g.country, p.product_family;

-- Indexing
CREATE INDEX idx_mv_qcp ON mv_quarterly_country_product(year, quarter, country);

-- Find Q1 2024 sales for each country, sorted by total_sales descending
SELECT country, product_family, total_sales
FROM mv_quarterly_country_product
WHERE year = 2024 AND quarter = 'Q1'
ORDER BY total_sales DESC;

-- Refresh Procedure
DELIMITER $$

CREATE PROCEDURE refresh_quarterly_mv()
BEGIN
    TRUNCATE TABLE mv_quarterly_country_product;
    
    INSERT INTO mv_quarterly_country_product
    SELECT t.year,t.quarter,g.country,p.product_family,SUM(f.quantity),SUM(f.total_amount)
    FROM fact_sales f
    JOIN dim_time t ON f.time_id = t.time_id
    JOIN dim_geography g ON f.geo_id = g.geo_id
    JOIN dim_product p ON f.product_id = p.product_id
    GROUP BY t.year, t.quarter, g.country, p.product_family;
END$$

DELIMITER ;

-- Testing Refresh Logic
--  Insert new data into Fact Table
INSERT INTO fact_sales (time_id, product_id, geo_id, quantity, unit_price, total_amount) VALUES
(1, 3, 5, 2, 1999.00, 3998.00), -- New Q1 sale (France)
(2, 4, 3, 1, 1499.00, 1499.00); -- New Q1 sale (Germany)

-- Call the refresh procedure
CALL refresh_quarterly_mv();

-- Verify new data appears 
SELECT * FROM mv_quarterly_country_product 
WHERE year = 2024 AND quarter = 'Q1'
ORDER BY country;