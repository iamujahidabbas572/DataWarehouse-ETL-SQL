drop database lab3;
create database lab3;
use lab3;

CREATE TABLE dim_customer (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100),
    Region VARCHAR(50),
    City VARCHAR(50),
    Country VARCHAR(50)
);

CREATE TABLE dim_product (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2)
);

CREATE TABLE dim_date (
    DateID INT PRIMARY KEY,
    FullDate DATE,
    Day INT,
    Month INT,
    Quarter INT,
    Year INT
);

CREATE TABLE fact_sales (
    SaleID INT PRIMARY KEY,
    CustomerID INT,
    ProductID INT,
    DateID INT,
    Quantity INT,
    Price DECIMAL(10,2),
    FOREIGN KEY (CustomerID) REFERENCES dim_customer(CustomerID),
    FOREIGN KEY (ProductID) REFERENCES dim_product(ProductID),
    FOREIGN KEY (DateID) REFERENCES dim_date(DateID)
);


INSERT INTO dim_customer VALUES
(1, 'Alice Johnson', 'North America', 'New York', 'USA'),
(2, 'Bob Smith', 'Europe', 'London', 'UK'),
(3, 'Chen Wei', 'Asia', 'Beijing', 'China'),
(4, 'Diana Silva', 'South America', 'São Paulo', 'Brazil'),
(5, 'Ethan Kumar', 'Asia', 'Mumbai', 'India'),
(6, 'Fatima Ali', 'Middle East', 'Dubai', 'UAE');

INSERT INTO dim_product VALUES
(101, 'iPhone 14', 'Electronics', 999.99),
(102, 'Samsung TV', 'Electronics', 799.50),
(103, 'Nike Shoes', 'Apparel', 120.00),
(104, 'Dell Laptop', 'Electronics', 1100.00),
(105, 'Wooden Chair', 'Furniture', 150.00),
(106, 'Levi Jeans', 'Apparel', 60.00);

INSERT INTO dim_date VALUES
(1001, '2023-01-15', 15, 1, 1, 2023),
(1002, '2023-05-10', 10, 5, 2, 2023),
(1003, '2023-09-25', 25, 9, 3, 2023),
(1004, '2024-02-05', 5, 2, 1, 2024),
(1005, '2024-07-19', 19, 7, 3, 2024),
(1006, '2025-03-11', 11, 3, 1, 2025);

INSERT INTO fact_sales VALUES
(5001, 1, 101, 1001, 2, 999.99),   -- Alice buys iPhones
(5002, 2, 102, 1002, 1, 799.50),   -- Bob buys TV
(5003, 3, 103, 1003, 3, 120.00),   -- Chen buys shoes
(5004, 4, 104, 1004, 1, 1100.00),  -- Diana buys laptop
(5005, 5, 105, 1005, 4, 150.00),   -- Ethan buys chairs
(5006, 6, 106, 1006, 5, 60.00),    -- Fatima buys jeans
(5007, 3, 101, 1002, 1, 999.99),   -- Chen buys iPhone
(5008, 2, 103, 1005, 2, 120.00),   -- Bob buys shoes
(5009, 1, 104, 1003, 1, 1100.00),  -- Alice buys laptop
(5010, 5, 106, 1004, 3, 60.00);    -- Ethan buys jeans




-- Extraction Queries
-- 1. Extract all sales for the year 2023.
SELECT f.SaleID, c.CustomerName, p.ProductName, f.Quantity, f.Price, d.FullDate
FROM fact_sales f
JOIN dim_customer c ON f.CustomerID = c.CustomerID
JOIN dim_product p ON f.ProductID = p.ProductID
JOIN dim_date d ON f.DateID = d.DateID
WHERE d.Year = 2023;

-- 2. Extract all customers who purchased a product in the “Electronics” category.
SELECT DISTINCT c.CustomerName, c.Region, p.ProductName, p.Category
FROM fact_sales f
JOIN dim_customer c ON f.CustomerID = c.CustomerID
JOIN dim_product p ON f.ProductID = p.ProductID
WHERE p.Category = 'Electronics';

-- 3. Extract sales where Quantity > 10 and region = “Asia”.
SELECT f.SaleID, c.CustomerName, c.Region, p.ProductName, f.Quantity, f.Price
FROM fact_sales f
JOIN dim_customer c ON f.CustomerID = c.CustomerID
JOIN dim_product p ON f.ProductID = p.ProductID
WHERE f.Quantity > 10
  AND c.Region = 'Asia';

-- 4. Extract all orders with missing or null Price.
SELECT f.SaleID, c.CustomerName, p.ProductName, f.Quantity, f.Price
FROM fact_sales f
JOIN dim_customer c ON f.CustomerID = c.CustomerID
JOIN dim_product p ON f.ProductID = p.ProductID
WHERE f.Price IS NULL;

-- 5. Extract top 5 customers by total sales in 2024.
SELECT c.CustomerName, SUM(f.Quantity * f.Price) AS TotalSales
FROM fact_sales f
JOIN dim_customer c ON f.CustomerID = c.CustomerID
JOIN dim_date d ON f.DateID = d.DateID
WHERE d.Year = 2024
GROUP BY c.CustomerName
ORDER BY TotalSales DESC
LIMIT 5;




-- Transformation Queries
-- 1. Replace all NULL Quantity values with 0 in staging.
UPDATE fact_sales
SET Quantity = 0
WHERE Quantity is NULL;

-- 2. Standardize ProductName so that the first letter of each word is capitalized.
-- Note: INITCAP is not available in MySQL. Using CONCAT + UPPER + LOWER instead.
UPDATE dim_product
SET ProductName = CONCAT(UPPER(SUBSTRING(ProductName, 1, 1)), LOWER(SUBSTRING(ProductName, 2)));

-- 3. Create a derived column TotalSales = Quantity × Price.
ALTER TABLE fact_sales ADD TotalSales DECIMAL(12,2);
UPDATE fact_sales
SET TotalSales = Quantity * Price;

-- 4. Create a discount column: 10% discount if Quantity > 10.
ALTER TABLE fact_sales ADD Discount DECIMAL(12,2);
UPDATE fact_sales
SET Discount = CASE 
	WHEN Quantity > 10 THEN (Quantity * Price) * 0.10
	ELSE 0
END;

-- 5. Round TotalSales to 2 decimal places.
UPDATE fact_sales
SET TotalSales = ROUND(TotalSales, 2);





-- Monitoring Queries
-- 1. Find the top 3 products by total revenue.
SELECT p.ProductName, 
       SUM(f.Quantity * f.Price) AS TotalRevenue
FROM fact_sales f
JOIN dim_product p ON f.ProductID = p.ProductID
GROUP BY p.ProductName
ORDER BY TotalRevenue DESC
LIMIT 3;

-- 2. Find the top 5 customers by total purchases.
SELECT c.CustomerName, 
       SUM(f.Quantity * f.Price) AS TotalPurchases
FROM fact_sales f
JOIN dim_customer c ON f.CustomerID = c.CustomerID
GROUP BY c.CustomerName
ORDER BY TotalPurchases DESC
LIMIT 5;

-- 3. Show monthly sales trends for 2023.
SELECT d.Month, 
       SUM(f.Quantity * f.Price) AS MonthlySales
FROM fact_sales f
JOIN dim_date d ON f.DateID = d.DateID
WHERE d.Year = 2023
GROUP BY d.Month
ORDER BY d.Month;

-- 4. Find total sales per region.
SELECT c.Region, 
       SUM(f.Quantity * f.Price) AS TotalSales
FROM fact_sales f
JOIN dim_customer c ON f.CustomerID = c.CustomerID
GROUP BY c.Region
ORDER BY TotalSales DESC;

-- 5. Find the year with the highest sales.
SELECT d.Year, 
       SUM(f.Quantity * f.Price) AS YearlySales
FROM fact_sales f
JOIN dim_date d ON f.DateID = d.DateID
GROUP BY d.Year
ORDER BY YearlySales DESC
LIMIT 1;
