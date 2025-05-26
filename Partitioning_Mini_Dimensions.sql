DROP DATABASE IF EXISTS lab13;
create database lab13;
use lab13;

-- drop database lab13;

-- ////////////// TASK 1


CREATE TABLE sales_dw (
    sale_id INT NOT NULL AUTO_INCREMENT,
    product_id INT NOT NULL,
    store_id INT NOT NULL,
    sale_date DATE NOT NULL,
    sale_amount DECIMAL(10,2),
    units_sold INT,
    discount_percent DECIMAL(5,2),
    PRIMARY KEY (sale_id, sale_date)
)
PARTITION BY RANGE (YEAR(sale_date)) (
    PARTITION p2020 VALUES LESS THAN (2021),
    PARTITION p2021 VALUES LESS THAN (2022),
    PARTITION p2022 VALUES LESS THAN (2023),
    PARTITION p2023 VALUES LESS THAN (2024),
    PARTITION p2024 VALUES LESS THAN (2025),
    PARTITION pfuture VALUES LESS THAN MAXVALUE
);

INSERT INTO sales_dw (product_id, store_id, sale_date, sale_amount, units_sold, discount_percent)
VALUES
-- 2020
(1,1,'2020-03-15',100,2,5),(2,1,'2020-06-10',80,1,0),(3,1,'2020-07-20',120,3,10),
(4,1,'2020-09-11',95,2,0),(5,1,'2020-11-05',60,1,15),(6,1,'2020-12-22',200,4,5),
(7,1,'2020-01-19',150,2,10),(8,1,'2020-04-27',90,1,0),(9,1,'2020-08-13',130,3,5),
(10,1,'2020-10-30',75,1,20),

-- 2021
(1,1,'2021-02-10',110,2,0),(2,1,'2021-05-14',85,1,10),(3,1,'2021-08-16',140,3,5),
(4,1,'2021-01-05',100,2,0),(5,1,'2021-03-25',70,1,5),(6,1,'2021-06-30',220,4,5),
(7,1,'2021-09-22',155,2,0),(8,1,'2021-10-19',95,1,15),(9,1,'2021-11-02',135,3,0),
(10,1,'2021-12-18',80,1,10),

-- 2022
(1,1,'2022-01-12',115,2,0),(2,1,'2022-03-09',88,1,5),(3,1,'2022-07-14',145,3,10),
(4,1,'2022-04-03',105,2,5),(5,1,'2022-05-20',72,1,0),(6,1,'2022-08-30',230,4,5),
(7,1,'2022-09-10',160,2,10),(8,1,'2022-10-28',98,1,0),(9,1,'2022-12-11',140,3,5),
(10,1,'2022-02-23',82,1,0),

-- 2023
(1,1,'2023-01-08',120,2,0),(2,1,'2023-04-12',90,1,0),(3,1,'2023-06-18',150,3,10),
(4,1,'2023-07-21',110,2,5),(5,1,'2023-08-30',75,1,5),(6,1,'2023-10-05',240,4,0),
(7,1,'2023-11-14',165,2,10),(8,1,'2023-12-28',100,1,0),(9,1,'2023-02-17',145,3,5),
(10,1,'2023-03-29',85,1,0),

-- 2024
(1,1,'2024-01-10',125,2,5),(2,1,'2024-02-24',92,1,0),(3,1,'2024-05-08',155,3,5),
(4,1,'2024-07-23',115,2,10),(5,1,'2024-09-19',78,1,0),(6,1,'2024-10-30',250,4,5),
(7,1,'2024-11-11',170,2,15),(8,1,'2024-12-20',105,1,0),(9,1,'2024-03-14',150,3,0),
(10,1,'2024-06-27',90,1,5);

ALTER TABLE sales_dw
REORGANIZE PARTITION pfuture INTO (
    PARTITION p2025 VALUES LESS THAN (2026),
    PARTITION pfuture VALUES LESS THAN MAXVALUE
);

-- task 4:
SELECT *
FROM sales_dw
WHERE sale_date BETWEEN '2023-10-01' AND '2023-12-31';

EXPLAIN SELECT *
FROM sales_dw
WHERE sale_date BETWEEN '2023-10-01' AND '2023-12-31';


-- task 5:
SELECT
    CASE
        WHEN YEAR(sale_date)=2020 THEN 'p2020'
        WHEN YEAR(sale_date)=2021 THEN 'p2021'
        WHEN YEAR(sale_date)=2022 THEN 'p2022'
        WHEN YEAR(sale_date)=2023 THEN 'p2023'
        WHEN YEAR(sale_date)=2024 THEN 'p2024'
        WHEN YEAR(sale_date)=2025 THEN 'p2025'
        ELSE 'pfuture'
    END AS partition_name,
    SUM(sale_amount) AS total_sales
FROM sales_dw
GROUP BY partition_name
ORDER BY partition_name;

-- ////////////// TASK 2

create table customers_regional (
    customer_id int not null auto_increment,
    customer_name varchar(100),
    country varchar(50) not null,
    city varchar(50),
    industry varchar(50),
    annual_revenue decimal(15,2),
    primary key (customer_id, country)
)
partition by list columns(country) (
    partition p_north_america values in ('usa', 'canada', 'mexico'),
    partition p_europe values in ('germany', 'france', 'uk', 'italy'),
    partition p_asia values in ('china', 'japan', 'india'),
    partition p_other values in ('australia','south africa','argentina','uae','brazil')
);

insert into customers_regional
(customer_name, country, city, industry, annual_revenue)
values
-- north america
('alpha corp','usa','new york','finance',5000000),
('beta llc','canada','toronto','retail',2000000),
('gamma inc','mexico','mexico city','manufacturing',1500000),
('delta systems','usa','chicago','tech',8000000),
('eagle foods','canada','vancouver','food',1200000),
('horizon ltd','mexico','guadalajara','export',900000),
('nova labs','usa','san francisco','tech',9500000),
('aurora group','canada','montreal','logistics',1700000),
('zenith corp','mexico','monterrey','energy',2100000),
('quantum llc','usa','boston','biotech',7200000),

-- europe
('eurotech gmbh','germany','berlin','tech',6000000),
('paris retail','france','paris','retail',2200000),
('london finance','uk','london','finance',7500000),
('roma foods','italy','rome','food',1300000),
('munich steel','germany','munich','manufacturing',4300000),
('brit innovators','uk','manchester','tech',9000000),
('lyon logistics','france','lyon','logistics',1800000),
('milan design','italy','milan','fashion',2500000),
('hamburg shipping','germany','hamburg','transport',3800000),
('turin auto','italy','turin','automotive',4900000),

-- asia
('shanghai corp','china','shanghai','tech',8000000),
('tokyo imports','japan','tokyo','trade',5000000),
('mumbai finance','india','mumbai','finance',3000000),
('beijing motors','china','beijing','automotive',7000000),
('osaka foods','japan','osaka','food',2200000),
('delhi exports','india','delhi','export',1500000),
('guangzhou manufacturing','china','guangzhou','manufacturing',8500000),
('nagoya steel','japan','nagoya','steel',4500000),
('bangalore tech','india','bangalore','tech',6000000),
('shenzhen electronics','china','shenzhen','electronics',9000000),

-- other
('sydney retail','australia','sydney','retail',2400000),
('cape town goods','south africa','cape town','wholesale',1300000),
('buenos aires trade','argentina','buenos aires','trade',2100000),
('dubai finance','uae','dubai','finance',6500000),
('rio logistics','brazil','rio de janeiro','logistics',2800000);

-- task 3:
select *
from customers_regional
where country in ('germany','france','uk','italy');

-- task 4:
select
    partition_name,
    table_rows
from information_schema.partitions
where table_name = 'customers_regional'
order by partition_name;

-- task 5:
select *
from customers_regional
where country in ('usa','canada','mexico','china','japan','india');

-- task 6:
select
    case
        when country in ('usa','canada','mexico') then 'p_north_america'
        when country in ('germany','france','uk','italy') then 'p_europe'
        when country in ('china','japan','india') then 'p_asia'
        else 'p_other'
    end as partition_name,
    avg(annual_revenue) as avg_revenue
from customers_regional
group by partition_name
order by partition_name;

-- ///////////////// TASK 3

CREATE TABLE orders_distributed ( 
	order_id INT NOT NULL AUTO_INCREMENT, 
	customer_id INT NOT NULL, 
	order_date DATETIME, 
	status ENUM('Pending', 'Processing', 'Shipped', 'Delivered'), 
	total_amount DECIMAL(10,2), 
	PRIMARY KEY (order_id, customer_id, order_date) ) 
PARTITION BY HASH(customer_id) 
PARTITIONS 6;

insert into orders_distributed
(customer_id, order_date, status, total_amount)
values
(1000, now(), 'pending', 120.50),
(1001, now(), 'processing', 85.00),
(1002, now(), 'shipped', 210.00),
(1003, now(), 'delivered', 99.99),
(1004, now(), 'pending', 45.00),
(1005, now(), 'processing', 78.50),
(1006, now(), 'shipped', 300.00),
(1007, now(), 'delivered', 65.75),
(1008, now(), 'pending', 200.00),
(1009, now(), 'processing', 50.00),

(1010, now(), 'shipped', 140.00),
(1011, now(), 'delivered', 220.00),
(1012, now(), 'pending', 33.50),
(1013, now(), 'processing', 410.00),
(1014, now(), 'shipped', 90.00),
(1015, now(), 'delivered', 130.50),
(1016, now(), 'pending', 60.00),
(1017, now(), 'processing', 72.50),
(1018, now(), 'shipped', 188.00),
(1019, now(), 'delivered', 99.00),

(1020, now(), 'pending', 75.25),
(1021, now(), 'processing', 49.99),
(1022, now(), 'shipped', 350.00),
(1023, now(), 'delivered', 210.00),
(1024, now(), 'pending', 125.00),
(1025, now(), 'processing', 190.00),
(1026, now(), 'shipped', 300.00),
(1027, now(), 'delivered', 55.00),
(1028, now(), 'pending', 99.00),
(1029, now(), 'processing', 140.00),

(1030, now(), 'shipped', 88.00),
(1031, now(), 'delivered', 345.00),
(1032, now(), 'pending', 45.00),
(1033, now(), 'processing', 125.75),
(1034, now(), 'shipped', 520.00),
(1035, now(), 'delivered', 230.00),
(1036, now(), 'pending', 77.00),
(1037, now(), 'processing', 68.25),
(1038, now(), 'shipped', 180.00),
(1039, now(), 'delivered', 155.00),

(1040, now(), 'pending', 130.00),
(1041, now(), 'processing', 90.00),
(1042, now(), 'shipped', 160.00),
(1043, now(), 'delivered', 205.00),
(1044, now(), 'pending', 110.25),
(1045, now(), 'processing', 135.00),
(1046, now(), 'shipped', 260.00),
(1047, now(), 'delivered', 310.00),
(1048, now(), 'pending', 100.00),
(1049, now(), 'processing', 175.00),

(1050, now(), 'shipped', 240.00),
(1051, now(), 'delivered', 280.00),
(1052, now(), 'pending', 33.00),
(1053, now(), 'processing', 75.00),
(1054, now(), 'shipped', 410.00),
(1055, now(), 'delivered', 299.00),
(1056, now(), 'pending', 56.00),
(1057, now(), 'processing', 89.00),
(1058, now(), 'shipped', 180.00),
(1059, now(), 'delivered', 310.00);

-- 2:
select
    partition_name,
    table_rows
from information_schema.partitions
where table_name = 'orders_distributed'
order by partition_name;

-- 3:
select *
from orders_distributed
where customer_id = 1025;

explain select *
from orders_distributed
where customer_id = 1025;

-- 4:
select
    concat('p', mod(customer_id, 6)) as partition_name, sum(total_amount) as total_amount
from orders_distributed
group by partition_name
order by partition_name;

-- ////////////////////////// Task 4

CREATE TABLE product_core (
product_id INT PRIMARY KEY,
product_name VARCHAR(100),
category VARCHAR(50),
price DECIMAL(10,2),
stock_quantity INT,
INDEX idx_category (category)
);
CREATE TABLE product_details (
product_id INT PRIMARY KEY,
description TEXT,
specifications TEXT,
manufacturer VARCHAR(100),
warranty_info VARCHAR(200),
FOREIGN KEY (product_id) REFERENCES product_core(product_id)
);

CREATE TABLE product_media (
product_id INT PRIMARY KEY,
image_url VARCHAR(255),
video_url VARCHAR(255),
manual_pdf_url VARCHAR(255),
FOREIGN KEY (product_id) REFERENCES product_core(product_id)
);

-- 1:
-- insert into product_core
insert into product_core
(product_id, product_name, category, price, stock_quantity)
values
(1,'alpha laptop','electronics',899.99,50),
(2,'beta phone','electronics',499.99,120),
(3,'gamma headphones','audio',129.99,200),
(4,'delta monitor','electronics',199.99,80),
(5,'eagle keyboard','peripherals',59.99,300),
(6,'falcon mouse','peripherals',39.99,500),
(7,'horizon chair','furniture',149.99,40),
(8,'aurora desk','furniture',249.99,25),
(9,'zenith backpack','accessories',79.99,90),
(10,'quantum router','networking',129.99,60),
(11,'nova tablet','electronics',299.99,70),
(12,'orion camera','photography',799.99,30),
(13,'vertex tripod','photography',119.99,60),
(14,'apex speaker','audio',159.99,100),
(15,'echo microphone','audio',89.99,140),
(16,'titan smartwatch','wearables',199.99,55),
(17,'luna drone','gadgets',499.99,20),
(18,'stellar projector','home',349.99,33),
(19,'matrix ssd','storage',149.99,80),
(20,'neon hdd','storage',89.99,120),
(21,'phoenix tv','electronics',999.99,18),
(22,'inferno grill','outdoor',299.99,14),
(23,'crystal purifier','home',129.99,55),
(24,'tornado fan','home',59.99,110),
(25,'blizzard ac','home',399.99,12);

-- insert into product_details
insert into product_details
(product_id, description, specifications, manufacturer, warranty_info) values
(1,'high-performance laptop','16gb ram,512gb ssd','alpha inc','2 years'),
(2,'smartphone with hd display','6gb ram,128gb storage','beta corp','1 year'),
(3,'noise-canceling headphones','40mm drivers','gamma audio','1 year'),
(4,'24-inch monitor','1080p led','delta tech','2 years'),
(5,'ergonomic keyboard','mechanical switches','eagle gear','1 year'),
(6,'wireless mouse','2400 dpi','falcon gear','1 year'),
(7,'ergonomic office chair','adjustable height','horizon furniture','3 years'),
(8,'wooden office desk','120cm width','aurora furniture','3 years'),
(9,'durable backpack','waterproof','zenith bags','1 year'),
(10,'dual-band router','wifi 6 support','quantum networks','2 years'),
(11,'lightweight tablet','10-inch display','nova electronics','1 year'),
(12,'dslr camera','24mp sensor','orion optics','2 years'),
(13,'premium tripod','aluminum build','vertex photo','2 years'),
(14,'bluetooth speaker','stereo sound','apex audio','1 year'),
(15,'usb microphone','studio quality','echo audio','1 year'),
(16,'fitness smartwatch','heart-rate monitor','titan tech','1 year'),
(17,'compact drone','4k camera','luna robotics','1 year'),
(18,'portable projector','1080p','stellar home','1 year'),
(19,'1tb solid state drive','nvme m.2','matrix storage','3 years'),
(20,'2tb hard drive','7200 rpm','neon storage','2 years'),
(21,'4k smart tv','55-inch','phoenix vision','2 years'),
(22,'outdoor grill','gas powered','inferno outdoor','1 year'),
(23,'air purifier','hepa filter','crystal home','1 year'),
(24,'oscillating fan','3-speed','tornado home','1 year'),
(25,'air conditioner','1.5 ton inverter','blizzard climate','2 years');

-- insert into product_media
insert into product_media (product_id, image_url, video_url, manual_pdf_url) values
(1,'img/p1.jpg','vid/p1.mp4','pdf/p1.pdf'),
(2,'img/p2.jpg','vid/p2.mp4','pdf/p2.pdf'),
(3,'img/p3.jpg','vid/p3.mp4','pdf/p3.pdf'),
(4,'img/p4.jpg','vid/p4.mp4','pdf/p4.pdf'),
(5,'img/p5.jpg','vid/p5.mp4','pdf/p5.pdf'),
(6,'img/p6.jpg','vid/p6.mp4','pdf/p6.pdf'),
(7,'img/p7.jpg','vid/p7.mp4','pdf/p7.pdf'),
(8,'img/p8.jpg','vid/p8.mp4','pdf/p8.pdf'),
(9,'img/p9.jpg','vid/p9.mp4','pdf/p9.pdf'),
(10,'img/p10.jpg','vid/p10.mp4','pdf/p10.pdf'),
(11,'img/p11.jpg','vid/p11.mp4','pdf/p11.pdf'),
(12,'img/p12.jpg','vid/p12.mp4','pdf/p12.pdf'),
(13,'img/p13.jpg','vid/p13.mp4','pdf/p13.pdf'),
(14,'img/p14.jpg','vid/p14.mp4','pdf/p14.pdf'),
(15,'img/p15.jpg','vid/p15.mp4','pdf/p15.pdf'),
(16,'img/p16.jpg','vid/p16.mp4','pdf/p16.pdf'),
(17,'img/p17.jpg','vid/p17.mp4','pdf/p17.pdf'),
(18,'img/p18.jpg','vid/p18.mp4','pdf/p18.pdf'),
(19,'img/p19.jpg','vid/p19.mp4','pdf/p19.pdf'),
(20,'img/p20.jpg','vid/p20.mp4','pdf/p20.pdf'),
(21,'img/p21.jpg','vid/p21.mp4','pdf/p21.pdf'),
(22,'img/p22.jpg','vid/p22.mp4','pdf/p22.pdf'),
(23,'img/p23.jpg','vid/p23.mp4','pdf/p23.pdf'),
(24,'img/p24.jpg','vid/p24.mp4','pdf/p24.pdf'),
(25,'img/p25.jpg','vid/p25.mp4','pdf/p25.pdf');

-- 2:
create view product_full as
select
    c.product_id, c.product_name, c.category, c.price, c.stock_quantity,
    d.description, d.specifications, d.manufacturer, d.warranty_info,
    m.image_url, m.video_url, m.manual_pdf_url
from product_core c
join product_details d on c.product_id = d.product_id
join product_media m on c.product_id = m.product_id;

-- 3:
explain analyze
select product_name, price, category
from product_core
where category = 'electronics';

-- full join:
explain analyze
select *
from product_full
where category = 'electronics';

-- 4:
-- total stock by categ
select category, sum(stock_quantity)
from product_core
group by category;

-- ang price by categ
select category, avg(price)
from product_core
group by category;

-- 5:
-- product_details use case:
select product_name, specifications, manufacturer
from product_core c
join product_details d on c.product_id = d.product_id
where c.product_id = 12;

-- /////////////////// task 6:

-- Create mini-dimension for demographics
CREATE TABLE customer_demographics (
demo_id INT PRIMARY KEY AUTO_INCREMENT,
age_bracket VARCHAR(20),
income_bracket VARCHAR(20),
location_type VARCHAR(20),
INDEX idx_brackets (age_bracket, income_bracket),
UNIQUE KEY unique_demo (age_bracket, income_bracket, location_type)
);
-- Create simplified customer dimension
CREATE TABLE customer_dim (
customer_id INT PRIMARY KEY AUTO_INCREMENT,
demo_id INT,
customer_name VARCHAR(100),
email VARCHAR(100),
registration_date DATE,
FOREIGN KEY (demo_id) REFERENCES customer_demographics(demo_id)
);

-- Create fact table linking to mini-dimension
CREATE TABLE purchase_fact (
purchase_id INT PRIMARY KEY AUTO_INCREMENT,
customer_id INT,
demo_id INT,
purchase_date DATE,
product_category VARCHAR(50),
amount DECIMAL(10,2),
FOREIGN KEY (customer_id) REFERENCES customer_dim(customer_id),
FOREIGN KEY (demo_id) REFERENCES customer_demographics(demo_id),
INDEX idx_demo (demo_id),
INDEX idx_date (purchase_date)
);

-- 1:
insert into customer_demographics (age_bracket, income_bracket, location_type) values
('18-25', 'low', 'urban'),
('18-25', 'medium', 'suburban'),
('26-35', 'medium', 'urban'),
('26-35', 'high', 'rural'),
('36-45', 'low', 'urban'),
('36-45', 'medium', 'rural'),
('46-55', 'medium', 'suburban'),
('46-55', 'high', 'urban'),
('56-65', 'low', 'rural'),
('65+', 'medium', 'urban');


-- 2:
insert into customer_dim (demo_id, customer_name, email, registration_date) values
(1, 'alice', 'alice@example.com', '2022-01-10'),
(1, 'bob', 'bob@example.com', '2022-03-15'),
(1, 'carol', 'carol@example.com', '2022-05-22'),
(1, 'dave', 'dave@example.com', '2022-06-11'),

(2, 'erin', 'erin@example.com', '2022-02-01'),
(2, 'frank', 'frank@example.com', '2022-04-19'),
(2, 'grace', 'grace@example.com', '2022-07-03'),
(2, 'henry', 'henry@example.com', '2022-09-12'),

(3, 'isabel', 'isabel@example.com', '2022-03-10'),
(3, 'jack', 'jack@example.com', '2022-05-25'),
(3, 'kate', 'kate@example.com', '2022-08-04'),
(3, 'leo', 'leo@example.com', '2022-09-30'),

(4, 'maya', 'maya@example.com', '2022-01-14'),
(4, 'nick', 'nick@example.com', '2022-03-17'),
(4, 'olivia', 'olivia@example.com', '2022-06-28'),
(4, 'paul', 'paul@example.com', '2022-10-04'),

(5, 'quinn', 'quinn@example.com', '2022-02-09'),
(5, 'ryan', 'ryan@example.com', '2022-04-13'),
(5, 'sara', 'sara@example.com', '2022-06-02'),
(5, 'tom', 'tom@example.com', '2022-11-18'),

(6, 'ursula', 'ursula@example.com', '2022-01-21'),
(6, 'victor', 'victor@example.com', '2022-04-27'),
(6, 'wendy', 'wendy@example.com', '2022-09-14'),
(6, 'xavier', 'xavier@example.com', '2022-12-01'),

(7, 'yara', 'yara@example.com', '2022-02-20'),
(7, 'zane', 'zane@example.com', '2022-05-11'),
(7, 'adam', 'adam@example.com', '2022-08-27'),
(7, 'bella', 'bella@example.com', '2022-10-22'),

(8, 'chris', 'chris@example.com', '2022-01-18'),
(8, 'diana', 'diana@example.com', '2022-03-29'),
(8, 'edward', 'edward@example.com', '2022-07-06'),
(8, 'fiona', 'fiona@example.com', '2022-09-09'),

(9, 'george', 'george@example.com', '2022-03-01'),
(9, 'harriet', 'harriet@example.com', '2022-05-22'),
(9, 'ian', 'ian@example.com', '2022-08-18'),
(9, 'jade', 'jade@example.com', '2022-12-05'),

(10, 'kevin', 'kevin@example.com', '2022-02-17'),
(10, 'lisa', 'lisa@example.com', '2022-06-09'),
(10, 'matt', 'matt@example.com', '2022-09-20'),
(10, 'nina', 'nina@example.com', '2022-11-30');


-- 3:
insert into purchase_fact (customer_id, demo_id, purchase_date, product_category, amount) values
(1, 1, '2023-01-05', 'electronics', 199.99),
(2, 1, '2023-01-10', 'books', 29.99),
(3, 1, '2023-01-15', 'clothing', 59.99),
(4, 1, '2023-01-18', 'home', 89.99),
(1, 1, '2023-02-03', 'electronics', 149.99),
(2, 1, '2023-02-11', 'sports', 34.99),
(3, 1, '2023-03-02', 'books', 19.99),
(4, 1, '2023-03-20', 'toys', 24.99),
(5, 2, '2023-01-04', 'clothing', 49.99),
(6, 2, '2023-01-09', 'electronics', 299.99),
(7, 2, '2023-01-14', 'home', 129.99),
(8, 2, '2023-01-19', 'beauty', 39.99),
(5, 2, '2023-02-06', 'clothing', 59.99),
(6, 2, '2023-02-12', 'sports', 79.99),
(7, 2, '2023-03-01', 'electronics', 399.99),
(8, 2, '2023-03-15', 'books', 14.99),
(9, 3, '2023-01-03', 'electronics', 249.99),
(10, 3, '2023-01-08', 'clothing', 69.99),
(11, 3, '2023-01-13', 'books', 22.99),
(12, 3, '2023-01-22', 'home', 99.99),
(9, 3, '2023-02-05', 'electronics', 279.99),
(10, 3, '2023-02-10', 'sports', 44.99),
(11, 3, '2023-03-04', 'beauty', 19.99),
(12, 3, '2023-03-18', 'electronics', 199.99),
(13, 4, '2023-01-07', 'electronics', 349.99),
(14, 4, '2023-01-11', 'clothing', 79.99),
(15, 4, '2023-01-16', 'books', 18.99),
(16, 4, '2023-01-24', 'sports', 89.99),
(13, 4, '2023-02-02', 'electronics', 399.99),
(14, 4, '2023-02-15', 'home', 59.99),
(15, 4, '2023-03-06', 'toys', 29.99),
(16, 4, '2023-03-21', 'beauty', 24.99),
(17, 5, '2023-01-02', 'electronics', 149.99),
(18, 5, '2023-01-12', 'clothing', 49.99),
(19, 5, '2023-01-17', 'home', 119.99),
(20, 5, '2023-01-26', 'beauty', 34.99),
(17, 5, '2023-02-07', 'sports', 64.99),
(18, 5, '2023-02-16', 'electronics', 249.99),
(19, 5, '2023-03-08', 'books', 15.99),
(20, 5, '2023-03-19', 'electronics', 199.99),
(21, 6, '2023-01-01', 'electronics', 299.99),
(22, 6, '2023-01-06', 'clothing', 55.99),
(23, 6, '2023-01-21', 'books', 32.99),
(24, 6, '2023-01-27', 'sports', 74.99),
(21, 6, '2023-02-04', 'electronics', 349.99),
(22, 6, '2023-02-14', 'home', 89.99),
(23, 6, '2023-03-03', 'beauty', 22.99),
(24, 6, '2023-03-22', 'electronics', 199.99),
(25, 7, '2023-01-05', 'home', 109.99),
(26, 7, '2023-01-09', 'electronics', 399.99),
(27, 7, '2023-01-20', 'sports', 89.99),
(28, 7, '2023-01-28', 'clothing', 45.99),
(25, 7, '2023-02-08', 'clothing', 59.99),
(26, 7, '2023-02-13', 'electronics', 249.99),
(27, 7, '2023-03-05', 'beauty', 19.99),
(28, 7, '2023-03-23', 'books', 17.99),
(29, 8, '2023-01-04', 'electronics', 229.99),
(30, 8, '2023-01-10', 'home', 139.99),
(31, 8, '2023-01-18', 'clothing', 39.99),
(32, 8, '2023-01-29', 'toys', 24.99),
(29, 8, '2023-02-09', 'electronics', 199.99),
(30, 8, '2023-02-18', 'sports', 69.99),
(31, 8, '2023-03-09', 'beauty', 21.99),
(32, 8, '2023-03-24', 'electronics', 299.99),
(33, 9, '2023-01-03', 'books', 19.99),
(34, 9, '2023-01-11', 'electronics', 249.99),
(35, 9, '2023-01-19', 'clothing', 55.99),
(36, 9, '2023-01-30', 'sports', 89.99),
(33, 9, '2023-02-06', 'electronics', 279.99),
(34, 9, '2023-02-17', 'home', 109.99),
(35, 9, '2023-03-10', 'beauty', 18.99),
(36, 9, '2023-03-25', 'toys', 29.99),
(37, 10, '2023-01-08', 'electronics', 329.99),
(38, 10, '2023-01-14', 'clothing', 69.99),
(39, 10, '2023-01-23', 'home', 159.99),
(40, 10, '2023-01-31', 'books', 21.99),
(37, 10, '2023-02-03', 'electronics', 299.99),
(38, 10, '2023-02-15', 'beauty', 24.99),
(39, 10, '2023-03-11', 'sports', 79.99),
(40, 10, '2023-03-26', 'electronics', 199.99);


-- 4:
select
    d.age_bracket,
    d.income_bracket,
    sum(f.amount) as total_purchases
from purchase_fact f
join customer_demographics d
    on f.demo_id = d.demo_id
group by d.age_bracket, d.income_bracket
order by d.age_bracket, d.income_bracket;


-- 5:
select
    d.location_type,
    avg(f.amount) as avg_amount
from purchase_fact f
join customer_demographics d
    on f.demo_id = d.demo_id
group by d.location_type;
