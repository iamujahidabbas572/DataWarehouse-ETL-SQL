# Data Warehouse & ETL — SQL Implementations

A collection of SQL scripts and Python notebooks implementing core **Data Warehousing**, **ETL**, and **OLAP** concepts using MySQL. Each file covers a specific topic with schema design, data insertion, and analytical queries.

---

## 📁 Repository Contents

| File | Topic | Description |
|------|-------|-------------|
| `Basic_SQL_Queries.sql` | SQL Fundamentals | Employee table creation, CRUD operations, aggregations, subqueries |
| `Star_Schema_ETL.sql` | Star Schema & ETL Pipeline | Dimension/fact table design, extraction, transformation, and monitoring queries |
| `Python_ETL_Profiling.ipynb` | Python + MySQL ETL | Data profiling, validation, performance monitoring, snapshots, and replication using Python |
| `OLAP_Cube_Operations.sql` | OLAP & Data Cubes | Cuboid generation, drill-down, roll-up, slice/dice, and time hierarchy validity |
| `SCD_Slowly_Changing_Dimensions.sql` | Slowly Changing Dimensions | SCD Type 1 (overwrite), Type 2 (history tracking), Type 3 (previous value columns) |
| `Snowflake_Star_Schema_Design.sql` | Snowflake vs Star Schema | Hospital & university systems — normalized snowflake, denormalized star, and hybrid starflake designs |
| `Spatial_Data_RTree_Indexing.sql` | Spatial Data & R-Tree Indexes | Warehouse-customer proximity, spatial queries, MBR computation, R-Tree performance analysis |
| `Bitmap_ZOrder_Spatial_Indexing.sql` | Bitmap & Z-Order Indexing | UB-Tree (Z-order curves), bitmap indexes for multi-dimensional queries, bitwise operations |
| `Partitioning_Mini_Dimensions.sql` | Table Partitioning & Mini-Dimensions | Range, list, and hash partitioning; vertical partitioning; mini-dimension design patterns |
| `ROLLUP_Pivot_StarJoin_Optimization.sql` | ROLLUP, Pivot & Star-Join | GROUP BY WITH ROLLUP, pivot tables, star-join optimization, materialized views |

---

## 🛠️ Technologies

- **Database:** MySQL 8.0+
- **Language:** SQL, Python 3
- **Libraries:** `mysql-connector-python`

---

## 🚀 How to Run

1. Install MySQL 8.0+ and create a local server
2. Execute each `.sql` file in MySQL Workbench or any SQL client
3. For the Python notebook, install dependencies:
   ```bash
   pip install mysql-connector-python
   ```
4. Update database credentials in the notebook before running

---

## 📊 Topics Covered

- **Schema Design:** Star, Snowflake, Starflake (Hybrid)
- **ETL Processes:** Extract, Transform, Load pipelines
- **OLAP Operations:** Roll-up, Drill-down, Slice, Dice, Pivot
- **Indexing:** B-Tree, R-Tree (Spatial), Bitmap, Z-Order (UB-Tree)
- **Partitioning:** Range, List, Hash, Vertical
- **SCD:** Type 1, Type 2, Type 3
- **Optimization:** Materialized Views, Star-Join, Index Tuning
- **Spatial Analysis:** ST_Distance_Sphere, MBR, ST_Intersects, ST_Contains

---

## 📝 License

This project is for educational purposes.
