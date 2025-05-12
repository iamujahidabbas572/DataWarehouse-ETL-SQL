create database lab12;
use lab12;

-- drop database lab12;

-- TASK 1:

CREATE TABLE districts (
  district_id INT PRIMARY KEY,
  district_name VARCHAR(100),
  min_x DECIMAL(10,6),
  max_x DECIMAL(10,6),
  min_y DECIMAL(10,6),
  max_y DECIMAL(10,6),
  boundary POLYGON NOT NULL,
  SPATIAL INDEX idx_boundary (boundary)
);

CREATE TABLE properties (
  property_id INT PRIMARY KEY,
  address VARCHAR(200),
  location POINT NOT NULL,
  price DECIMAL(12,2),
  SPATIAL INDEX idx_location (location)
);

INSERT INTO districts VALUES
(1, 'Northside', -74.05, -73.95, 40.75, 40.85,
 ST_GeomFromText('POLYGON((-74.05 40.75, -73.95 40.75, -73.95 40.85, -74.05 40.85, -74.05 40.75))')
),
(2, 'Uptown', -74.00, -73.90, 40.75, 40.85,
 ST_GeomFromText('POLYGON((-74.00 40.75, -73.90 40.75, -73.90 40.85, -74.00 40.85, -74.00 40.75))')
),
(3, 'Midtown West', -74.00, -73.97, 40.73, 40.76,
 ST_GeomFromText('POLYGON((-74.00 40.73, -73.97 40.73, -73.97 40.76, -74.00 40.76, -74.00 40.73))')
),
(4, 'Midtown East', -73.98, -73.95, 40.73, 40.76,
 ST_GeomFromText('POLYGON((-73.98 40.73, -73.95 40.73, -73.95 40.76, -73.98 40.76, -73.98 40.73))')
),
(5, 'Downtown', -74.05, -73.95, 40.68, 40.73,
 ST_GeomFromText('POLYGON((-74.05 40.68, -73.95 40.68, -73.95 40.73, -74.05 40.73, -74.05 40.68))')
),
(6, 'Harbor', -74.05, -73.95, 40.66, 40.68,
 ST_GeomFromText('POLYGON((-74.05 40.66, -73.95 40.66, -73.95 40.68, -74.05 40.68, -74.05 40.66))')
);

INSERT INTO properties VALUES
(1, '1 Northside Ave', ST_GeomFromText('POINT(-74.01 40.82)'), 950000),
(2, '2 Northside Blvd', ST_GeomFromText('POINT(-73.99 40.83)'), 870000),
(3, '3 Uptown Rd', ST_GeomFromText('POINT(-73.995 40.77)'), 760000),
(4, '4 Uptown Ln', ST_GeomFromText('POINT(-73.97 40.78)'), 720000),
(5, '5 Midtown W St', ST_GeomFromText('POINT(-73.985 40.745)'), 680000),
(6, '6 Midtown W Ave', ST_GeomFromText('POINT(-73.99 40.74)'), 700000),
(7, '7 Midtown E St', ST_GeomFromText('POINT(-73.965 40.74)'), 690000),
(8, '8 Midtown E Ave', ST_GeomFromText('POINT(-73.955 40.745)'), 710000),
(9, '9 Downtown St', ST_GeomFromText('POINT(-74.01 40.70)'), 550000),
(10, '10 Downtown Pl', ST_GeomFromText('POINT(-73.98 40.69)'), 520000),
(11, '11 Harbor Way', ST_GeomFromText('POINT(-74.03 40.67)'), 480000),
(12, '12 Harbor Pier', ST_GeomFromText('POINT(-74.00 40.665)'), 500000),
(13, '13 Northside Terrace', ST_GeomFromText('POINT(-74.02 40.81)'), 930000),
(14, '14 Uptown Court', ST_GeomFromText('POINT(-73.995 40.76)'), 740000),
(15, '15 Midtown W Blvd', ST_GeomFromText('POINT(-73.985 40.745)'), 695000),
(16, '16 Downtown Terrace', ST_GeomFromText('POINT(-74.00 40.71)'), 560000),
(17, '17 Harbor Lane', ST_GeomFromText('POINT(-74.04 40.67)'), 470000),
(18, '18 Harbor Road', ST_GeomFromText('POINT(-74.02 40.668)'), 490000),
(19, '19 Uptown Square', ST_GeomFromText('POINT(-73.992 40.755)'), 730000),
(20, '20 Boundary Place', ST_GeomFromText('POINT(-73.975 40.745)'), 800000);

-- 3:
SELECT r1.district_name AS d1, r2.district_name AS d2
FROM districts r1
JOIN districts r2 ON r1.district_id < r2.district_id
WHERE ST_Intersects(r1.boundary, r2.boundary)
AND NOT ST_Equals(r1.boundary, r2.boundary);

-- 4:
SELECT p.property_id, p.address,
  d.district_name,
  ST_Within(p.location, d.boundary) AS within_flag,
  ST_Intersects(p.location, d.boundary) AS intersects_flag
FROM properties p
JOIN districts d ON ST_Intersects(p.location, d.boundary)
WHERE p.property_id = 20;

SELECT p.property_id, p.address, d.district_name
FROM properties p
JOIN districts d ON ST_Intersects(p.location, d.boundary)
WHERE p.property_id = 20;

-- 5. 
SET @search_pt = ST_GeomFromText('POINT(-73.99 40.76)');
-- Find containing district 
SELECT d.district_id, d.district_name
FROM districts d
WHERE ST_Contains(d.boundary, @search_pt);

-- retrieve properties within that district only (fast)
SELECT p.property_id, p.address, p.price
FROM properties p
JOIN districts d ON ST_Contains(d.boundary, p.location)
WHERE d.district_id = (
  SELECT d2.district_id FROM districts d2 WHERE ST_Contains(d2.boundary, @search_pt) LIMIT 1
);

-- Overlapping-regions example: create a small overlapping regions set (to demonstrate difference)
DROP TABLE IF EXISTS overlapping_districts;
CREATE TABLE overlapping_districts (
  od_id INT PRIMARY KEY,
  name VARCHAR(50),
  boundary POLYGON NOT NULL,
  SPATIAL INDEX idx_boundary (boundary)
);

INSERT INTO overlapping_districts VALUES
(1, 'Overlap_A', ST_GeomFromText('POLYGON((-74.03 40.74, -73.97 40.74, -73.97 40.78, -74.03 40.78, -74.03 40.74))')),
(2, 'Overlap_B', ST_GeomFromText('POLYGON((-74.00 40.72, -73.94 40.72, -73.94 40.76, -74.00 40.76, -74.00 40.72))'));

-- Query point against overlapping regions (point may return multiple regions)
SELECT p.property_id, p.address, od.name
FROM properties p
JOIN overlapping_districts od ON ST_Intersects(p.location, od.boundary)
WHERE p.property_id IN (3,4,14); -- sample properties in the area

-- 6. Calculate average property price per district
SELECT d.district_id, d.district_name,
  COUNT(p.property_id) AS property_count,
  ROUND(AVG(p.price),2) AS avg_price
FROM districts d
LEFT JOIN properties p ON ST_Within(p.location, d.boundary)
GROUP BY d.district_id, d.district_name
ORDER BY d.district_id;

-- TASK 2:

CREATE TABLE products_ubtree (
  product_id INT PRIMARY KEY,
  product_name VARCHAR(100),
  price_bucket INT, -- 0-15 (4 bits)
  rating_bucket INT, -- 0-15 (4 bits)
  z_value INT,
  actual_price DECIMAL(10,2),
  actual_rating DECIMAL(3,2),
  INDEX idx_z_value (z_value)
);

-- Function: calculate z-value by interleaving 4 bits of price_bucket and 4 bits of rating_bucket
DELIMITER $$
CREATE FUNCTION calculate_z_value_4bit(px INT, ry INT)
RETURNS INT
DETERMINISTIC
BEGIN
  DECLARE z INT DEFAULT 0;
  DECLARE i INT DEFAULT 0;
  -- interleave 4 bits (i = 0..3): place rating bit at even positions, price bit at odd positions
  WHILE i < 4 DO
    SET z = z | (((ry & (1 << i)) << (i)) | ((px & (1 << i)) << (i + 1)));
    SET i = i + 1;
  END WHILE;
  RETURN z;
END$$
DELIMITER ;

-- Helper: bucket mapping (price 0-1000 -> buckets 0-15, rating 0-5 -> 0-15)
-- We'll insert 20 products with varied prices and ratings
INSERT INTO products_ubtree (product_id, product_name, price_bucket, rating_bucket, z_value, actual_price, actual_rating) VALUES
(1,'Prod A', FLOOR(0/1000*15), FLOOR(4.8/5*15), 0, 10.00, 4.8),
(2,'Prod B', 2, 12, 0, 45.00, 4.0),
(3,'Prod C', 3, 9, 0, 120.00, 3.6),
(4,'Prod D', 5, 11, 0, 200.00, 4.2),
(5,'Prod E', 7, 13, 0, 320.00, 4.5),
(6,'Prod F', 9, 8, 0, 450.00, 3.4),
(7,'Prod G', 11, 10, 0, 560.00, 4.0),
(8,'Prod H', 12, 6, 0, 610.00, 3.0),
(9,'Prod I', 13, 14, 0, 750.00, 4.9),
(10,'Prod J', 14, 14, 0, 820.00, 5.0),
(11,'Prod K', 6, 7, 0, 350.00, 3.2),
(12,'Prod L', 4, 5, 0, 250.00, 2.8),
(13,'Prod M', 1, 2, 0, 60.00, 1.8),
(14,'Prod N', 8, 4, 0, 480.00, 2.2),
(15,'Prod O', 10, 3, 0, 530.00, 1.5),
(16,'Prod P', 0, 0, 0, 5.00, 0.5),
(17,'Prod Q', 15, 15, 0, 999.99, 5.0),
(18,'Prod R', 2, 6, 0, 80.00, 3.0),
(19,'Prod S', 3, 7, 0, 110.00, 3.3),
(20,'Prod T', 5, 8, 0, 225.00, 3.5);

UPDATE products_ubtree
SET z_value = calculate_z_value_4bit(price_bucket, rating_bucket);

CREATE TABLE z_regions (
  region_id INT PRIMARY KEY,
  region_name VARCHAR(50),
  z_start INT,
  z_end INT,
  INDEX idx_z_range (z_start, z_end)
);

INSERT INTO z_regions VALUES
(1, 'Z_0_31', 0, 31),
(2, 'Z_32_63', 32, 63),
(3, 'Z_64_95', 64, 95),
(4, 'Z_96_127', 96, 127),
(5, 'Z_128_159',128,159),
(6, 'Z_160_191',160,191),
(7, 'Z_192_223',192,223),
(8, 'Z_224_255',224,255);

-- 4. 
SET @price_lo := 200;
SET @price_hi := 600;
SET @rating_lo := 3.0;
SET @rating_hi := 4.5;

SET @pb_lo := FLOOR(LEAST(15, GREATEST(0, @price_lo/1000*15)));
SET @pb_hi := FLOOR(LEAST(15, GREATEST(0, @price_hi/1000*15)));
SET @rb_lo := FLOOR(LEAST(15, GREATEST(0, @rating_lo/5*15)));
SET @rb_hi := FLOOR(LEAST(15, GREATEST(0, @rating_hi/5*15)));

-- compute z-range
SET @z_start := calculate_z_value_4bit(@pb_lo, @rb_lo);
SET @z_end   := calculate_z_value_4bit(@pb_hi, @rb_hi);

-- Show the bucket mapping and z range
SELECT @pb_lo AS price_bucket_lo, @pb_hi AS price_bucket_hi,
       @rb_lo AS rating_bucket_lo, @rb_hi AS rating_bucket_hi,
       @z_start AS z_start, @z_end AS z_end;

-- 4.5: Find products whose z_value is between z_start and z_end and whose actual price/rating match the criteria
SELECT p.product_id, p.product_name, p.actual_price, p.actual_rating, p.price_bucket, p.rating_bucket, p.z_value
FROM products_ubtree p
WHERE p.z_value BETWEEN @z_start AND @z_end
  AND p.actual_price BETWEEN @price_lo AND @price_hi
  AND p.actual_rating BETWEEN @rating_lo AND @rating_hi
ORDER BY p.z_value;

-- 5. Show Z-regions accessed during the range query (which z_regions overlap the z range)
SELECT zr.region_id, zr.region_name, zr.z_start, zr.z_end
FROM z_regions zr
WHERE NOT (zr.z_end < @z_start OR zr.z_start > @z_end)
ORDER BY zr.z_start;

-- TASK 3:

CREATE TABLE customers_bitmap (
  customer_id INT PRIMARY KEY AUTO_INCREMENT,
  customer_name VARCHAR(100),
  age_group ENUM('18-25','26-35','36-45','46-60','60+'),
  income_level ENUM('Low','Medium','High'),
  region ENUM('Urban','Suburban','Rural'),
  loyalty_status ENUM('New','Regular','VIP')
);

INSERT INTO customers_bitmap (customer_name, age_group, income_level, region, loyalty_status) VALUES
('C1','18-25','Low','Urban','New'),
('C2','26-35','Medium','Suburban','Regular'),
('C3','36-45','High','Urban','VIP'),
('C4','46-60','High','Rural','Regular'),
('C5','60+','Medium','Urban','VIP'),
('C6','18-25','Low','Suburban','New'),
('C7','26-35','Medium','Urban','Regular'),
('C8','36-45','High','Suburban','VIP'),
('C9','46-60','Low','Urban','New'),
('C10','60+','High','Rural','Regular'),
('C11','18-25','Medium','Urban','Regular'),
('C12','26-35','High','Suburban','VIP'),
('C13','36-45','Medium','Urban','New'),
('C14','46-60','Low','Suburban','Regular'),
('C15','60+','Medium','Rural','VIP'),
('C16','18-25','High','Urban','Regular'),
('C17','26-35','Low','Rural','New'),
('C18','36-45','Medium','Suburban','Regular'),
('C19','46-60','High','Urban','VIP'),
('C20','60+','Low','Suburban','New'),
('C21','18-25','Medium','Urban','VIP'),
('C22','26-35','Medium','Rural','Regular'),
('C23','36-45','Low','Suburban','New'),
('C24','46-60','Medium','Urban','Regular'),
('C25','60+','High','Urban','VIP'),
('C26','18-25','Low','Rural','Regular'),
('C27','26-35','High','Urban','VIP'),
('C28','36-45','Medium','Rural','New'),
('C29','46-60','Low','Urban','Regular'),
('C30','60+','Medium','Suburban','VIP'),
('C31','18-25','High','Urban','Regular'),
('C32','26-35','Low','Suburban','New'),
('C33','36-45','Medium','Urban','VIP'),
('C34','46-60','High','Suburban','Regular'),
('C35','60+','Low','Urban','New'),
('C36','18-25','Medium','Rural','Regular'),
('C37','26-35','High','Suburban','VIP'),
('C38','36-45','Low','Urban','New'),
('C39','46-60','Medium','Rural','Regular'),
('C40','60+','High','Suburban','VIP'),
('C41','18-25','Low','Urban','Regular'),
('C42','26-35','Medium','Suburban','VIP'),
('C43','36-45','High','Rural','New'),
('C44','46-60','Low','Urban','Regular'),
('C45','60+','Medium','Rural','VIP'),
('C46','18-25','High','Suburban','New'),
('C47','26-35','Low','Urban','Regular'),
('C48','36-45','Medium','Suburban','VIP'),
('C49','46-60','High','Urban','VIP'),
('C50','60+','Low','Suburban','New');

-- 2:

-- Bitmap tables
CREATE TABLE bitmap_age (
  age_value VARCHAR(20) PRIMARY KEY,
  bit_vector BIGINT UNSIGNED
);
CREATE TABLE bitmap_income (
  income_value VARCHAR(20) PRIMARY KEY,
  bit_vector BIGINT UNSIGNED
);
CREATE TABLE bitmap_region (
  region_value VARCHAR(20) PRIMARY KEY,
  bit_vector BIGINT UNSIGNED
);
CREATE TABLE bitmap_loyalty (
  loyalty_value VARCHAR(20) PRIMARY KEY,
  bit_vector BIGINT UNSIGNED
);

-- 3:
-- Procedure to generate bitmaps using BIGINT (fits 50 customers)
DELIMITER $$
CREATE PROCEDURE generate_customer_bitmaps()
BEGIN
  DECLARE done INT DEFAULT FALSE;
  DECLARE val VARCHAR(100);
  DECLARE custCount INT;
  DECLARE cur CURSOR FOR SELECT DISTINCT age_group FROM customers_bitmap;
  DECLARE cur2 CURSOR FOR SELECT DISTINCT income_level FROM customers_bitmap;
  DECLARE cur3 CURSOR FOR SELECT DISTINCT region FROM customers_bitmap;
  DECLARE cur4 CURSOR FOR SELECT DISTINCT loyalty_status FROM customers_bitmap;

  SET custCount = (SELECT COUNT(*) FROM customers_bitmap);

  TRUNCATE bitmap_age;
  TRUNCATE bitmap_income;
  TRUNCATE bitmap_region;
  TRUNCATE bitmap_loyalty;

  -- Age groups
  OPEN cur;
  read_loop1: LOOP
    FETCH cur INTO val;
    IF done THEN LEAVE read_loop1; END IF;
    -- build bit vector as sum of (age_group = val) << (customer_id-1)
    INSERT INTO bitmap_age(age_value, bit_vector)
    SELECT val,
      SUM( (age_group = val) << (customer_id - 1) )
    FROM customers_bitmap;
  END LOOP;
  CLOSE cur;
  SET done = FALSE;

  -- Income
  OPEN cur2;
  read_loop2: LOOP
    FETCH cur2 INTO val;
    IF done THEN LEAVE read_loop2; END IF;
    INSERT INTO bitmap_income(income_value, bit_vector)
    SELECT val,
      SUM( (income_level = val) << (customer_id - 1) )
    FROM customers_bitmap;
  END LOOP;
  CLOSE cur2;
  SET done = FALSE;

  -- Region
  OPEN cur3;
  read_loop3: LOOP
    FETCH cur3 INTO val;
    IF done THEN LEAVE read_loop3; END IF;
    INSERT INTO bitmap_region(region_value, bit_vector)
    SELECT val,
      SUM( (region = val) << (customer_id - 1) )
    FROM customers_bitmap;
  END LOOP;
  CLOSE cur3;
  SET done = FALSE;

  -- Loyalty
  OPEN cur4;
  read_loop4: LOOP
    FETCH cur4 INTO val;
    IF done THEN LEAVE read_loop4; END IF;
    INSERT INTO bitmap_loyalty(loyalty_value, bit_vector)
    SELECT val,
      SUM( (loyalty_status = val) << (customer_id - 1) )
    FROM customers_bitmap;
  END LOOP;
  CLOSE cur4;
END$$
DELIMITER ;

TRUNCATE bitmap_age;
TRUNCATE bitmap_income;
TRUNCATE bitmap_region;
TRUNCATE bitmap_loyalty;

-- Populate age bitmaps
INSERT INTO bitmap_age(age_value, bit_vector)
SELECT age_group AS val,
       SUM( (age_group = age_group) << (customer_id - 1) ) AS bv
FROM customers_bitmap
GROUP BY age_group;

-- Populate income bitmaps
INSERT INTO bitmap_income(income_value, bit_vector)
SELECT income_level AS val,
       SUM( (income_level = income_level) << (customer_id - 1) ) AS bv
FROM customers_bitmap
GROUP BY income_level;

-- Populate region bitmaps
INSERT INTO bitmap_region(region_value, bit_vector)
SELECT region AS val,
       SUM( (region = region) << (customer_id - 1) ) AS bv
FROM customers_bitmap
GROUP BY region;

-- Populate loyalty bitmaps
INSERT INTO bitmap_loyalty(loyalty_value, bit_vector)
SELECT loyalty_status AS val,
       SUM( (loyalty_status = loyalty_status) << (customer_id - 1) ) AS bv
FROM customers_bitmap
GROUP BY loyalty_status;

SELECT * FROM bitmap_age;
SELECT * FROM bitmap_income;
SELECT * FROM bitmap_region;
SELECT * FROM bitmap_loyalty;

-- 4: 
SELECT b1.bit_vector AS bv_vip, b2.bit_vector AS bv_urban, b3.bit_vector AS bv_high
FROM bitmap_loyalty b1
JOIN bitmap_region b2 ON 1=1
JOIN bitmap_income b3 ON 1=1
WHERE b1.loyalty_value = 'VIP'
  AND b2.region_value = 'Urban'
  AND b3.income_value = 'High'
LIMIT 1;

-- Compute combined bitmap and return matching customer rows
-- We compute combined = bv_vip & bv_urban & bv_high, then select customers where (combined >> (customer_id-1)) & 1 = 1
SELECT cb.customer_id, cb.customer_name
FROM (
  SELECT ( (SELECT bit_vector FROM bitmap_loyalty WHERE loyalty_value='VIP')
         & (SELECT bit_vector FROM bitmap_region WHERE region_value='Urban')
         & (SELECT bit_vector FROM bitmap_income WHERE income_value='High')
        ) AS combined
) AS v
JOIN customers_bitmap cb
WHERE ( (v.combined >> (cb.customer_id - 1)) & 1 ) = 1;

-- 5:
SELECT ( (SELECT bit_vector FROM bitmap_age WHERE age_value='18-25')
       | (SELECT bit_vector FROM bitmap_age WHERE age_value='60+') ) AS combined_or;

SELECT cb.customer_id, cb.customer_name, cb.age_group
FROM (
  SELECT ( (SELECT bit_vector FROM bitmap_age WHERE age_value='18-25')
         | (SELECT bit_vector FROM bitmap_age WHERE age_value='60+') ) AS combined
) v
JOIN customers_bitmap cb
WHERE ( (v.combined >> (cb.customer_id - 1)) & 1 ) = 1
ORDER BY cb.customer_id;

-- 6: 
SELECT ( (SELECT bit_vector FROM bitmap_income WHERE income_value='Medium')
       & ~(SELECT bit_vector FROM bitmap_region WHERE region_value='Rural')
       ) AS combined_not;

SELECT cb.customer_id, cb.customer_name, cb.income_level, cb.region
FROM (
  SELECT ( (SELECT bit_vector FROM bitmap_income WHERE income_value='Medium')
         & ~(SELECT bit_vector FROM bitmap_region WHERE region_value='Rural')
         ) AS combined
) v
JOIN customers_bitmap cb
WHERE ( (v.combined >> (cb.customer_id - 1)) & 1 ) = 1
ORDER BY cb.customer_id;


