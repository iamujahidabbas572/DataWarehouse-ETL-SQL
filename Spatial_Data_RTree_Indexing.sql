drop database lab11;
create database lab11;
use lab11;

-- Warehouses
CREATE TABLE warehouses_t1 (
  warehouse_id INT PRIMARY KEY,
  warehouse_name VARCHAR(100),
  location POINT NOT NULL,
  SPATIAL INDEX idx_location (location)
);

-- Customers
CREATE TABLE customers_t1 (
  customer_id INT PRIMARY KEY,
  customer_name VARCHAR(100),
  location POINT NOT NULL,
  SPATIAL INDEX idx_location (location)
);

-- 1.1
INSERT INTO warehouses_t1 (warehouse_id, warehouse_name, location) VALUES
(1, 'East Warehouse', ST_GeomFromText('POINT(-74.00597 40.71278)')),    -- New York
(2, 'West Warehouse', ST_GeomFromText('POINT(-118.24368 34.05223)')),   -- Los Angeles
(3, 'Midwest Warehouse', ST_GeomFromText('POINT(-87.62980 41.87811)')), -- Chicago
(4, 'South Warehouse', ST_GeomFromText('POINT(-95.36980 29.76043)')),   -- Houston
(5, 'Northwest Warehouse', ST_GeomFromText('POINT(-122.33207 47.60621)')) -- Seattle
;

INSERT INTO customers_t1 (customer_id, customer_name, location) VALUES
(1,  'Alice NY',      ST_GeomFromText('POINT(-73.99 40.75)')),
(2,  'Bob NY',        ST_GeomFromText('POINT(-74.02 40.70)')),
(3,  'Carol NY',      ST_GeomFromText('POINT(-73.95 40.73)')),
(4,  'Dave LA',       ST_GeomFromText('POINT(-118.25 34.05)')),
(5,  'Eve LA',        ST_GeomFromText('POINT(-118.24 34.06)')),
(6,  'Frank LA',      ST_GeomFromText('POINT(-118.26 34.04)')),
(7,  'Grace CHI',     ST_GeomFromText('POINT(-87.63 41.88)')),
(8,  'Heidi CHI',     ST_GeomFromText('POINT(-87.60 41.85)')),
(9,  'Ivan HOU',      ST_GeomFromText('POINT(-95.36 29.76)')),
(10, 'Judy HOU',      ST_GeomFromText('POINT(-95.40 29.75)')),
(11, 'Mallory SEA',   ST_GeomFromText('POINT(-122.33 47.61)')),
(12, 'Niaj SEA',      ST_GeomFromText('POINT(-122.30 47.60)')),
(13, 'Olivia PHX',    ST_GeomFromText('POINT(-112.07 33.45)')),
(14, 'Peggy DEN',     ST_GeomFromText('POINT(-104.99 39.74)')),
(15, 'Rupert BOS',    ST_GeomFromText('POINT(-71.06 42.36)')),
(16, 'Sybil PHI',     ST_GeomFromText('POINT(-75.16 39.95)')),
(17, 'Trent SD',      ST_GeomFromText('POINT(-117.16 32.72)')),
(18, 'Uma MIA',       ST_GeomFromText('POINT(-80.19 25.77)')),
(19, 'Victor ATL',    ST_GeomFromText('POINT(-84.39 33.75)')),
(20, 'Wendy MIN',     ST_GeomFromText('POINT(-93.27 44.98)'));


-- 1.2
SELECT
  w.warehouse_id,
  w.warehouse_name,
  c.customer_id,
  c.customer_name,
  ST_Distance_Sphere(w.location, c.location) AS distance_m
FROM warehouses_t1 w
JOIN customers_t1 c
  ON ST_Distance_Sphere(w.location, c.location) <= 100000
ORDER BY w.warehouse_id, distance_m;


-- 1.3
-- Option A: correlated subquery (clear & portable)
SELECT
  c.customer_id,
  c.customer_name,
  w.warehouse_id,
  w.warehouse_name,
  ST_Distance_Sphere(c.location, w.location) AS distance_m
FROM customers_t1 c
JOIN warehouses_t1 w
  ON w.warehouse_id = (
    SELECT w2.warehouse_id
    FROM warehouses_t1 w2
    ORDER BY ST_Distance_Sphere(c.location, w2.location) ASC
    LIMIT 1
  );

-- 1.4
SELECT
  w.warehouse_id,
  w.warehouse_name,
  ST_AsText(ST_Envelope(ST_Collect(c.location))) AS mbr_wkt,
  ST_AsText(ST_Envelope(ST_Collect(c.location))) AS mbr_wkt -- duplicate to show
FROM warehouses_t1 w
JOIN customers_t1 c ON ST_Distance_Sphere(w.location, c.location) <= 100000
GROUP BY w.warehouse_id, w.warehouse_name;

-- drop table warehouse_mbr;
-- 1.5
DROP TABLE IF EXISTS warehouse_mbr;
CREATE TABLE warehouse_mbr AS
SELECT
  w.warehouse_id,
  w.warehouse_name,
  ST_Envelope(ST_Collect(c.location)) AS mbr_geom
FROM warehouses_t1 w
LEFT JOIN customers_t1 c 
    ON ST_Distance_Sphere(w.location, c.location) <= 100000
GROUP BY w.warehouse_id, w.warehouse_name;

-- 
SELECT 
    a.warehouse_id AS w1_id,
    a.warehouse_name AS w1,
    b.warehouse_id AS w2_id,
    b.warehouse_name AS w2
FROM 
    (SELECT * FROM warehouse_mbr) AS a
JOIN 
    (SELECT * FROM warehouse_mbr) AS b
    ON a.warehouse_id < b.warehouse_id
WHERE 
    a.mbr_geom IS NOT NULL
    AND b.mbr_geom IS NOT NULL
    AND ST_Intersects(a.mbr_geom, b.mbr_geom);
    
-- 1.6
-- Show index in use
EXPLAIN SELECT * FROM customers_t1
WHERE MBRContains(ST_GeomFromText('POLYGON((-120 30, -70 30, -70 45, -120 45, -120 30))'), location);

-- Remove spatial index (if you want to test without index)
ALTER TABLE customers_t1 DROP INDEX idx_location;

-- Run EXPLAIN ANALYZE (MySQL 8.0.18+)
EXPLAIN ANALYZE
SELECT c.customer_id
FROM customers_t1 c
WHERE MBRContains(
  ST_GeomFromText('POLYGON((-120 30, -70 30, -70 45, -120 45, -120 30))'),
  c.location
);

-- Recreate index and run EXPLAIN ANALYZE again
ALTER TABLE customers_t1 ADD SPATIAL INDEX idx_location (location);

EXPLAIN ANALYZE
SELECT c.customer_id
FROM customers_t1 c
WHERE MBRContains(
  ST_GeomFromText('POLYGON((-120 30, -70 30, -70 45, -120 45, -120 30))'),
  c.location
);

-- Task 2:

CREATE TABLE products_t2 (
  product_id INT PRIMARY KEY,
  product_name VARCHAR(100),
  category VARCHAR(50),
  price DECIMAL(10,2),
  rating DECIMAL(3,2),
  product_position POINT NOT NULL, -- (price, rating)
  SPATIAL INDEX idx_position (product_position)
);

-- 2.1:
INSERT INTO products_t2 (product_id, product_name, category, price, rating, product_position) VALUES
(1001,'iPhone 14','Electronics',999.00,4.7, ST_GeomFromText('POINT(999 4.70)')),
(1002,'Galaxy S23','Electronics',849.00,4.5, ST_GeomFromText('POINT(849 4.50)')),
(1003,'Pixel 7','Electronics',599.00,4.3, ST_GeomFromText('POINT(599 4.30)')),
(1004,'MacBook Pro','Electronics',2399.00,4.8, ST_GeomFromText('POINT(2399 4.80)')),
(1005,'Dell XPS','Electronics',1499.00,4.2, ST_GeomFromText('POINT(1499 4.20)')),
(1006,'Bose QC45','Electronics',329.00,4.6, ST_GeomFromText('POINT(329 4.60)')),
(1007,'Sony WH-1000XM5','Electronics',399.00,4.7, ST_GeomFromText('POINT(399 4.70)')),
(2001,'Leather Jacket','Clothing',350.00,4.4, ST_GeomFromText('POINT(350 4.40)')),
(2002,'T-Shirt Basic','Clothing',19.99,4.1, ST_GeomFromText('POINT(19.99 4.10)')),
(2003,'Running Shoes','Clothing',120.00,4.5, ST_GeomFromText('POINT(120 4.50)')),
(2004,'Designer Dress','Clothing',799.00,4.6, ST_GeomFromText('POINT(799 4.60)')),
(2005,'Jeans','Clothing',79.00,4.0, ST_GeomFromText('POINT(79 4.00)')),
(2006,'Hoodie','Clothing',59.99,4.3, ST_GeomFromText('POINT(59.99 4.30)')),
(3001,'Blender','Home',89.99,4.2, ST_GeomFromText('POINT(89.99 4.20)')),
(3002,'Air Purifier','Home',199.00,4.5, ST_GeomFromText('POINT(199 4.50)')),
(3003,'Vacuum X','Home',499.00,4.6, ST_GeomFromText('POINT(499 4.60)')),
(3004,'Coffee Maker','Home',129.00,4.4, ST_GeomFromText('POINT(129 4.40)')),
(3005,'Dishwasher','Home',699.00,4.1, ST_GeomFromText('POINT(699 4.10)')),
(3006,'Smart Light','Home',29.99,4.3, ST_GeomFromText('POINT(29.99 4.30)')),
(3007,'Air Fryer','Home',149.00,4.7, ST_GeomFromText('POINT(149 4.70)')),
(1008,'Earbuds A','Electronics',49.99,4.0, ST_GeomFromText('POINT(49.99 4.00)')),
(1009,'Smartwatch','Electronics',249.00,4.1, ST_GeomFromText('POINT(249 4.10)')),
(1010,'Monitor 27"','Electronics',279.00,4.2, ST_GeomFromText('POINT(279 4.20)')),
(2010,'Sunglasses','Clothing',129.00,4.5, ST_GeomFromText('POINT(129 4.50)')),
(2011,'Coat Winter','Clothing',219.00,4.6, ST_GeomFromText('POINT(219 4.60)')),
(3010,'Kitchen Knife Set','Home',89.00,4.8, ST_GeomFromText('POINT(89 4.80)')),
(3011,'Mattress A','Home',1199.00,4.4, ST_GeomFromText('POINT(1199 4.40)')),
(3012,'Curtains','Home',49.99,4.1, ST_GeomFromText('POINT(49.99 4.10)'));

-- 2.2:
SELECT product_id, product_name, category, price, rating
FROM products_t2
WHERE MBRContains(
  ST_GeomFromText('POLYGON((500 4.00, 500 5.00, 5000 5.00, 5000 4.00, 500 4.00))'),
  product_position
);

-- 2.3
SELECT product_id, product_name, category, price, rating
FROM products_t2
WHERE price < 100 AND rating > 4.0
ORDER BY rating DESC, price ASC;

-- 2.4:
SELECT category,
       ST_AsText(ST_Envelope(ST_Collect(product_position))) AS category_mbr_wkt,
       ST_AsText(ST_Centroid(ST_Envelope(ST_Collect(product_position)))) AS mbr_centroid
FROM products_t2
GROUP BY category;

-- 2.5
DROP TABLE IF EXISTS category_mbr;
CREATE TABLE category_mbr AS
SELECT
    category,
    ST_Envelope(ST_Collect(product_position)) AS mbr_geom
FROM products_t2
GROUP BY category;


SELECT 
    a.category AS cat1,
    b.category AS cat2
FROM 
    (SELECT * FROM category_mbr) a
JOIN 
    (SELECT * FROM category_mbr) b
    ON a.category < b.category
WHERE 
    a.mbr_geom IS NOT NULL
    AND b.mbr_geom IS NOT NULL
    AND ST_Intersects(a.mbr_geom, b.mbr_geom);
    
-- 2.6
-- When inserting the 5th product (M = 4):
-- Insert P5 into the leaf node
-- Leaf node overflows (5 entries > 4)
-- R-Tree performs ChooseSplitAxis and ChooseSplitIndex
-- Original leaf splits into two leaf nodes
-- Parent is updated with 2 new MBRs
-- Tree height may increase if parent overflows

-- Assume M=4 leaf node
INSERT INTO products_t2 (product_id, product_name, category, price, rating, product_position) VALUES
(3013, 'Smart Lamp', 'Home', 150.00, 4.5, ST_GeomFromText('POINT(150 4.50)')),
(3014, 'Smart Plug', 'Home', 151.00, 4.6, ST_GeomFromText('POINT(151 4.60)')),
(3015, 'Smart Speaker', 'Home', 149.50, 4.55, ST_GeomFromText('POINT(149.5 4.55)')),
(3016, 'Smart Thermostat', 'Home', 150.50, 4.52, ST_GeomFromText('POINT(150.5 4.52)')),
(3017, 'Smart Camera', 'Home', 151.20, 4.53, ST_GeomFromText('POINT(151.2 4.53)'));

-- MBR of all 5 points
SELECT ST_AsText(ST_Envelope(ST_Collect(product_position))) AS total_mbr
FROM products_t2
WHERE product_id BETWEEN 3013 AND 3017;

-- MBR of first 4 (before overflow)
SELECT ST_AsText(ST_Envelope(ST_Collect(product_position))) AS mbr_before_split
FROM products_t2
WHERE product_id BETWEEN 3013 AND 3016;

-- MBR of split groups (simulate Leaf A / Leaf B)
SELECT ST_AsText(ST_Envelope(ST_Collect(product_position))) AS mbr_leaf_a
FROM products_t2
WHERE product_id IN (3013,3015,3016);

SELECT ST_AsText(ST_Envelope(ST_Collect(product_position))) AS mbr_leaf_b
FROM products_t2
WHERE product_id IN (3014,3017);

-- Task 3:
CREATE TABLE hospitals_t3 (
  hospital_id INT PRIMARY KEY,
  hospital_name VARCHAR(100),
  location POINT NOT NULL,
  service_radius_km INT,
  SPATIAL INDEX idx_location (location)
);

CREATE TABLE emergency_calls_t3 (
  call_id INT PRIMARY KEY AUTO_INCREMENT,
  patient_location POINT NOT NULL,
  severity VARCHAR(20),
  SPATIAL INDEX idx_location (patient_location)
);

INSERT INTO hospitals_t3 (hospital_id, hospital_name, location, service_radius_km) VALUES
(1, 'Central Hospital', ST_GeomFromText('POINT(-74.0060 40.7128)'), 30),   -- NYC 30 km
(2, 'Westside Medical', ST_GeomFromText('POINT(-118.2437 34.0522)'), 40),  -- LA 40 km
(3, 'Lakeside Hospital', ST_GeomFromText('POINT(-87.6298 41.8781)'), 30),  -- Chicago 30 km
(4, 'Bay Area Hospital', ST_GeomFromText('POINT(-122.4194 37.7749)'), 25), -- SF 25 km
(5, 'Desert Hospital', ST_GeomFromText('POINT(-112.0740 33.4484)'), 35),   -- Phoenix 35 km
(6, 'Gulf Medical', ST_GeomFromText('POINT(-95.3698 29.7604)'), 30);       -- Houston 30 km

INSERT INTO emergency_calls_t3 (patient_location, severity) VALUES
-- New York cluster (8)
(ST_GeomFromText('POINT(-74.01 40.71)'), 'high'),
(ST_GeomFromText('POINT(-73.98 40.74)'), 'medium'),
(ST_GeomFromText('POINT(-74.02 40.70)'), 'critical'),
(ST_GeomFromText('POINT(-74.00 40.72)'), 'low'),
(ST_GeomFromText('POINT(-73.96 40.75)'), 'high'),
(ST_GeomFromText('POINT(-74.05 40.69)'), 'medium'),
(ST_GeomFromText('POINT(-73.99 40.73)'), 'critical'),
(ST_GeomFromText('POINT(-74.03 40.71)'), 'medium'),

-- Los Angeles cluster (8)
(ST_GeomFromText('POINT(-118.24 34.05)'), 'high'),
(ST_GeomFromText('POINT(-118.26 34.04)'), 'critical'),
(ST_GeomFromText('POINT(-118.25 34.06)'), 'medium'),
(ST_GeomFromText('POINT(-118.20 34.08)'), 'low'),
(ST_GeomFromText('POINT(-118.28 34.03)'), 'high'),
(ST_GeomFromText('POINT(-118.22 34.07)'), 'medium'),
(ST_GeomFromText('POINT(-118.21 34.06)'), 'high'),
(ST_GeomFromText('POINT(-118.29 34.02)'), 'critical'),

-- Chicago cluster (6)
(ST_GeomFromText('POINT(-87.63 41.88)'), 'high'),
(ST_GeomFromText('POINT(-87.62 41.87)'), 'medium'),
(ST_GeomFromText('POINT(-87.61 41.86)'), 'low'),
(ST_GeomFromText('POINT(-87.60 41.85)'), 'critical'),
(ST_GeomFromText('POINT(-87.65 41.89)'), 'medium'),
(ST_GeomFromText('POINT(-87.64 41.90)'), 'high'),

-- San Francisco cluster (6)
(ST_GeomFromText('POINT(-122.42 37.77)'), 'critical'),
(ST_GeomFromText('POINT(-122.41 37.78)'), 'high'),
(ST_GeomFromText('POINT(-122.43 37.76)'), 'medium'),
(ST_GeomFromText('POINT(-122.40 37.79)'), 'low'),
(ST_GeomFromText('POINT(-122.44 37.75)'), 'medium'),
(ST_GeomFromText('POINT(-122.39 37.80)'), 'high'),

-- Phoenix cluster (6)
(ST_GeomFromText('POINT(-112.07 33.45)'), 'high'),
(ST_GeomFromText('POINT(-112.06 33.46)'), 'medium'),
(ST_GeomFromText('POINT(-112.08 33.44)'), 'low'),
(ST_GeomFromText('POINT(-112.05 33.47)'), 'critical'),
(ST_GeomFromText('POINT(-112.10 33.43)'), 'medium'),
(ST_GeomFromText('POINT(-112.09 33.42)'), 'high'),

-- Houston & other (10)
(ST_GeomFromText('POINT(-95.37 29.76)'), 'critical'),
(ST_GeomFromText('POINT(-95.36 29.75)'), 'high'),
(ST_GeomFromText('POINT(-95.35 29.77)'), 'medium'),
(ST_GeomFromText('POINT(-95.40 29.74)'), 'low'),
(ST_GeomFromText('POINT(-80.19 25.77)'), 'critical'),   -- Miami (out of some hospital radii)
(ST_GeomFromText('POINT(-71.06 42.36)'), 'medium'),     -- Boston
(ST_GeomFromText('POINT(-84.39 33.75)'), 'low'),        -- Atlanta
(ST_GeomFromText('POINT(-93.27 44.98)'), 'medium'),    -- Minneapolis
(ST_GeomFromText('POINT(-104.99 39.74)'), 'high'),     -- Denver
(ST_GeomFromText('POINT(-117.16 32.72)'), 'medium');   -- San Diego


-- 3.2:
SELECT
  e.call_id,
  e.severity,
  h.hospital_id,
  h.hospital_name,
  ST_Distance_Sphere(e.patient_location, h.location) AS distance_m
FROM emergency_calls_t3 e
JOIN hospitals_t3 h
  ON h.hospital_id = (
    SELECT h2.hospital_id
    FROM hospitals_t3 h2
    ORDER BY ST_Distance_Sphere(e.patient_location, h2.location) ASC
    LIMIT 1
  );
  
  -- 3.3
  SELECT h.hospital_id, h.hospital_name, COUNT(*) AS calls_covered
FROM hospitals_t3 h
LEFT JOIN emergency_calls_t3 e
  ON ST_Distance_Sphere(h.location, e.patient_location) <= (h.service_radius_km * 1000)
GROUP BY h.hospital_id, h.hospital_name;

-- 3.4
SELECT e.call_id, e.severity
FROM emergency_calls_t3 e
WHERE NOT EXISTS (
  SELECT 1 FROM hospitals_t3 h
  WHERE ST_Distance_Sphere(h.location, e.patient_location) <= (h.service_radius_km * 1000)
);

-- 3.5
-- calls covered before deletion (store in temp table)
CREATE TEMPORARY TABLE covered_before AS
SELECT e.call_id, MIN(ST_Distance_Sphere(h.location, e.patient_location)) AS min_dist_m
FROM emergency_calls_t3 e
JOIN hospitals_t3 h
  ON ST_Distance_Sphere(h.location, e.patient_location) <= (h.service_radius_km * 1000)
GROUP BY e.call_id;

-- Now delete hospitals 2 & 5
DELETE FROM hospitals_t3 WHERE hospital_id IN (2, 5);

-- calls covered after deletion
CREATE TEMPORARY TABLE covered_after AS
SELECT e.call_id, MIN(ST_Distance_Sphere(h.location, e.patient_location)) AS min_dist_m
FROM emergency_calls_t3 e
LEFT JOIN hospitals_t3 h
  ON ST_Distance_Sphere(h.location, e.patient_location) <= (h.service_radius_km * 1000)
GROUP BY e.call_id;

-- calls that lost coverage (were in before, not in after)
SELECT b.call_id
FROM covered_before b
LEFT JOIN covered_after a ON a.call_id = b.call_id
WHERE a.call_id IS NULL;

-- 3.6
-- When you delete an object in an R-Tree:
-- FindLeaf: locate the leaf node that contains the deleted object and remove its entry.
-- CondenseTree:
-- 		If a node has fewer than the minimum number m entries after deletion, the node is removed and its remaining entries are reinserted into the tree (to avoid underflow).
-- 		Climb back up to the root, adjusting parent MBRs to reflect removals and reinserts.
-- 		Reinsertion can cause further splits and reinsertions; final structure remains balanced and compact.
-- Root adjustment: If the root has only one child after condense, the tree height is decreased (root replaced by its child).

-- Task 4:
CREATE TABLE random_locations (
  id INT PRIMARY KEY,
  pt POINT NOT NULL,
  SPATIAL INDEX idx_pt (pt)
) ENGINE=InnoDB;

INSERT INTO random_locations (id, pt)
SELECT n, ST_GeomFromText(CONCAT('POINT(', CAST((-125 + (RAND()*59)) AS CHAR), ' ', CAST((24 + (RAND()*25)) AS CHAR), ')'))
FROM (
  WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 1000
  )
  SELECT n FROM seq
) AS batch;

-- 4.2
-- Example query 1: range query (MBR polygon)
EXPLAIN ANALYZE
SELECT COUNT(*) FROM random_locations
WHERE MBRContains(ST_GeomFromText('POLYGON((-120 30, -80 30, -80 45, -120 45, -120 30))'), pt);

-- Query 2: nearest neighbors to a point (-87.63, 41.87)
EXPLAIN ANALYZE
SELECT id, ST_Distance_Sphere(pt, ST_GeomFromText('POINT(-87.63 41.87)')) AS dist_m
FROM random_locations
ORDER BY dist_m
LIMIT 10;

-- Query 3: count within radius 50 km of a point
EXPLAIN ANALYZE
SELECT COUNT(*) FROM random_locations
WHERE ST_Distance_Sphere(pt, ST_GeomFromText('POINT(-74.0 40.75)')) <= 50000;

-- Query 4: axis-aligned box via ST_X/ST_Y (should not use R-tree unless wrapped in MBRContains)
EXPLAIN ANALYZE
SELECT COUNT(*) FROM random_locations
WHERE ST_X(pt) BETWEEN -100 AND -80
  AND ST_Y(pt) BETWEEN 35 AND 40;

-- Query 5: random circle query
EXPLAIN ANALYZE
SELECT COUNT(*) FROM random_locations
WHERE ST_Distance_Sphere(pt, ST_GeomFromText('POINT(-118.24 34.05)')) <= 75000;

-- 4.3
-- 4.4
CREATE TABLE random_clusters (
  id INT PRIMARY KEY,
  pt POINT NOT NULL,
  SPATIAL INDEX idx_pt (pt)
) ENGINE=InnoDB;

-- Insert 5 clusters (1,000 points each) in different regions
INSERT INTO random_clusters (id, pt)
SELECT n,
       ST_GeomFromText(CONCAT(
           'POINT(',
           CAST(x AS CHAR),' ',
           CAST(y AS CHAR),
           ')'))
FROM (
  SELECT n,
         -- 5 clusters with small variance
         CASE 
           WHEN n <= 1000 THEN -120 + RAND()*0.5
           WHEN n <= 2000 THEN -90 + RAND()*0.5
           WHEN n <= 3000 THEN -75 + RAND()*0.5
           WHEN n <= 4000 THEN -100 + RAND()*0.5
           ELSE -85 + RAND()*0.5
         END AS x,
         CASE
           WHEN n <= 1000 THEN 35 + RAND()*0.5
           WHEN n <= 2000 THEN 40 + RAND()*0.5
           WHEN n <= 3000 THEN 30 + RAND()*0.5
           WHEN n <= 4000 THEN 45 + RAND()*0.5
           ELSE 38 + RAND()*0.5
         END AS y
  FROM (SELECT @row := @row + 1 AS n FROM (SELECT 0 UNION ALL SELECT 1) t1 CROSS JOIN (SELECT 0 UNION ALL SELECT 1) t2, (SELECT @row := 0) t3 LIMIT 5000) seq
) coords;

CREATE TABLE random_uniform (
  id INT PRIMARY KEY,
  pt POINT NOT NULL,
  SPATIAL INDEX idx_pt (pt)
) ENGINE=InnoDB;

-- Insert 5,000 uniformly distributed points over US bounding box
INSERT INTO random_uniform (id, pt)
SELECT n,
       ST_GeomFromText(CONCAT('POINT(', CAST(-125 + RAND()*59 AS CHAR), ' ', CAST(24 + RAND()*25 AS CHAR), ')'))
FROM (SELECT @row := @row + 1 AS n FROM (SELECT 0 UNION ALL SELECT 1) t1 CROSS JOIN (SELECT 0 UNION ALL SELECT 1) t2, (SELECT @row := 0) t3 LIMIT 5000) seq;

-- 4.5

-- For clustered
ALTER TABLE random_clusters DROP INDEX idx_pt;

-- For uniform
ALTER TABLE random_uniform DROP INDEX idx_pt;

-- Example: range query in US bounding box for clustered
SET @start := NOW(3);
SELECT COUNT(*) AS cnt
FROM random_clusters
WHERE MBRContains(
  ST_GeomFromText('POLYGON((-120 30, -80 30, -80 45, -120 45, -120 30))'),
  pt
);
SELECT TIMEDIFF(NOW(3), @start) AS elapsed_time;

-- Repeat for uniform table
SET @start := NOW(3);
SELECT COUNT(*) AS cnt
FROM random_uniform
WHERE MBRContains(
  ST_GeomFromText('POLYGON((-120 30, -80 30, -80 45, -120 45, -120 30))'),
  pt
);
SELECT TIMEDIFF(NOW(3), @start) AS elapsed_time;

-- with index
-- Clustered
SET @start := NOW(3);
SELECT COUNT(*) AS cnt
FROM random_clusters
WHERE MBRContains(
  ST_GeomFromText('POLYGON((-120 30, -80 30, -80 45, -120 45, -120 30))'),
  pt
);
SELECT TIMEDIFF(NOW(3), @start) AS elapsed_time;

-- Uniform
SET @start := NOW(3);
SELECT COUNT(*) AS cnt
FROM random_uniform
WHERE MBRContains(
  ST_GeomFromText('POLYGON((-120 30, -80 30, -80 45, -120 45, -120 30))'),
  pt
);
SELECT TIMEDIFF(NOW(3), @start) AS elapsed_time;

-- 
SELECT id,
       ST_Distance_Sphere(pt, ST_GeomFromText('POINT(-90 40)')) AS dist_m
FROM random_clusters
ORDER BY dist_m
LIMIT 1;

SELECT COUNT(*) AS cnt
FROM random_clusters
WHERE ST_Distance_Sphere(pt, ST_GeomFromText('POINT(-90 40)')) <= 50000;


-- 4.6
-- Recommendation:
-- 		Use R-Tree when spatial queries involve:
-- 		Range searches (MBRContains / ST_Within / ST_Intersects)
-- 		Nearest-neighbor or radius searches
-- 		Multi-dimensional data (Price × Rating, geographic points)

-- B-Tree is better for:
-- 		Exact-match lookups
-- 		Ordering / filtering on scalar columns with high selectivity (ID, date)

-- Clustered vs random:
-- 		R-Trees excel with clustered spatial data (tight MBRs, few overlaps)
-- 		Performance decreases when MBRs overlap heavily, but still outperforms full scan
-- 		Data Warehouse tip: Combine R-Tree for spatial filters and B-Tree for join/filtering on dimensions for maximum efficiency.