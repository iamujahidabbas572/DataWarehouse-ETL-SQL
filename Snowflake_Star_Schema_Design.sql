CREATE DATABASE IF NOT EXISTS lab9_dwbi;
USE lab9_dwbi;

SET FOREIGN_KEY_CHECKS = 0;

-- Hospital Snowflake tables
DROP TABLE IF EXISTS treatment_fact;
DROP TABLE IF EXISTS room;
DROP TABLE IF EXISTS floor;
DROP TABLE IF EXISTS building;
DROP TABLE IF EXISTS date_dim;
DROP TABLE IF EXISTS month_dim;
DROP TABLE IF EXISTS quarter_dim;
DROP TABLE IF EXISTS year_dim;
DROP TABLE IF EXISTS doctor;
DROP TABLE IF EXISTS specialization;
DROP TABLE IF EXISTS certification_level;
DROP TABLE IF EXISTS procedure_dim;
DROP TABLE IF EXISTS service_category;
DROP TABLE IF EXISTS department;
DROP TABLE IF EXISTS patient;
DROP TABLE IF EXISTS age_group;
DROP TABLE IF EXISTS risk_category;

-- Hospital Star tables
DROP TABLE IF EXISTS treatment_fact_star;
DROP TABLE IF EXISTS location_dim_star;
DROP TABLE IF EXISTS time_dim_star;
DROP TABLE IF EXISTS doctor_dim_star;
DROP TABLE IF EXISTS treatment_dim_star;
DROP TABLE IF EXISTS patient_dim_star;

-- University Starflake tables
DROP TABLE IF EXISTS enrollment_fact;
DROP TABLE IF EXISTS classroom_dim;
DROP TABLE IF EXISTS time_dim_uni;
DROP TABLE IF EXISTS instructor_dim;
DROP TABLE IF EXISTS course_dim;
DROP TABLE IF EXISTS student;
DROP TABLE IF EXISTS major;
DROP TABLE IF EXISTS department_uni;
DROP TABLE IF EXISTS college;

SET FOREIGN_KEY_CHECKS = 1;

-- TASK 1.1: HOSPITAL - SNOWFLAKE SCHEMA (Normalized)

-- Patient hierarchy: risk_category -> age_group -> patient
CREATE TABLE risk_category (
    risk_id INT PRIMARY KEY,
    risk_name VARCHAR(50)
);

CREATE TABLE age_group (
    age_group_id INT PRIMARY KEY,
    age_range VARCHAR(50),
    risk_id INT,
    FOREIGN KEY (risk_id) REFERENCES risk_category(risk_id)
);

CREATE TABLE patient (
    patient_id INT PRIMARY KEY,
    patient_name VARCHAR(100),
    age INT,
    age_group_id INT,
    FOREIGN KEY (age_group_id) REFERENCES age_group(age_group_id)
);

-- Treatment hierarchy: department -> service_category -> procedure_dim
CREATE TABLE department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50)
);

CREATE TABLE service_category (
    service_id INT PRIMARY KEY,
    service_name VARCHAR(50),
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES department(dept_id)
);

CREATE TABLE procedure_dim (
    procedure_id INT PRIMARY KEY,
    procedure_name VARCHAR(100),
    service_id INT,
    FOREIGN KEY (service_id) REFERENCES service_category(service_id)
);

-- Doctor hierarchy: certification_level -> specialization -> doctor
CREATE TABLE certification_level (
    cert_id INT PRIMARY KEY,
    cert_level VARCHAR(50)
);

CREATE TABLE specialization (
    spec_id INT PRIMARY KEY,
    specialization_name VARCHAR(50),
    cert_id INT,
    FOREIGN KEY (cert_id) REFERENCES certification_level(cert_id)
);

CREATE TABLE doctor (
    doctor_id INT PRIMARY KEY,
    doctor_name VARCHAR(100),
    spec_id INT,
    FOREIGN KEY (spec_id) REFERENCES specialization(spec_id)
);

-- Time: year -> quarter -> month -> date
CREATE TABLE year_dim (
    year_id INT PRIMARY KEY,
    year_number INT
);

CREATE TABLE quarter_dim (
    quarter_id INT PRIMARY KEY,
    quarter_name VARCHAR(10),
    year_id INT,
    FOREIGN KEY (year_id) REFERENCES year_dim(year_id)
);

CREATE TABLE month_dim (
    month_id INT PRIMARY KEY,
    month_name VARCHAR(20),
    month_number INT,
    quarter_id INT,
    FOREIGN KEY (quarter_id) REFERENCES quarter_dim(quarter_id)
);

CREATE TABLE date_dim (
    date_id INT PRIMARY KEY,
    full_date DATE,
    day_name VARCHAR(10),
    month_id INT,
    FOREIGN KEY (month_id) REFERENCES month_dim(month_id)
);

-- Location: building -> floor -> room
CREATE TABLE building (
    building_id INT PRIMARY KEY,
    building_name VARCHAR(50)
);

CREATE TABLE floor (
    floor_id INT PRIMARY KEY,
    floor_number INT,
    building_id INT,
    FOREIGN KEY (building_id) REFERENCES building(building_id)
);

CREATE TABLE room (
    room_id INT PRIMARY KEY,
    room_number VARCHAR(20),
    floor_id INT,
    FOREIGN KEY (floor_id) REFERENCES floor(floor_id)
);

-- Fact table for snowflake
CREATE TABLE treatment_fact (
    fact_id INT PRIMARY KEY,
    patient_id INT,
    procedure_id INT,
    doctor_id INT,
    date_id INT,
    room_id INT,
    treatment_cost DECIMAL(12,2),
    duration_minutes INT,
    success_rate DECIMAL(5,2),
    FOREIGN KEY (patient_id) REFERENCES patient(patient_id),
    FOREIGN KEY (procedure_id) REFERENCES procedure_dim(procedure_id),
    FOREIGN KEY (doctor_id) REFERENCES doctor(doctor_id),
    FOREIGN KEY (date_id) REFERENCES date_dim(date_id),
    FOREIGN KEY (room_id) REFERENCES room(room_id)
);


-- INSERT: SMALL SAMPLE DATA FOR HOSPITAL (snowflake)

-- Risk, Age, Patient
INSERT INTO risk_category VALUES
(1,'Low'), (2,'Medium'), (3,'High');

INSERT INTO age_group VALUES
(1,'0-18',1), (2,'19-40',1), (3,'41-60',2), (4,'61+',3);

INSERT INTO patient VALUES
(1,'Ali Khan',25,2),
(2,'Sara Malik',35,2),
(3,'Rehan Ahmed',50,3),
(4,'Nimra Tariq',70,4),
(5,'Hamza Noor',15,1),
(6,'Fatima Iqbal',62,4);

-- Department, service, procedure
INSERT INTO department VALUES
(1,'Cardiology'), (2,'Orthopedics'), (3,'Neurology');

INSERT INTO service_category VALUES
(1,'Heart Procedures',1),
(2,'Bone Procedures',2),
(3,'Brain Procedures',3);

INSERT INTO procedure_dim VALUES
(1,'Angioplasty',1),
(2,'ECG',1),
(3,'Knee Surgery',2),
(4,'Bone Scan',2),
(5,'MRI Brain',3),
(6,'EEG',3);

-- Doctor/certification/specialization
INSERT INTO certification_level VALUES
(1,'Junior'), (2,'Senior'), (3,'Consultant');

INSERT INTO specialization VALUES
(1,'Cardiologist',3),
(2,'Orthopedic Surgeon',2),
(3,'Neurologist',3);

INSERT INTO doctor VALUES
(1,'Dr. Kamran',1),
(2,'Dr. Sana',2),
(3,'Dr. Imran',3);

-- Time (years/quarters/months/dates)
INSERT INTO year_dim VALUES (1,2023),(2,2024);

INSERT INTO quarter_dim VALUES
(1,'Q1',1),(2,'Q2',1),(3,'Q3',1),(4,'Q4',1),
(5,'Q1',2),(6,'Q2',2);

INSERT INTO month_dim VALUES
(1,'January',1,1),(2,'February',2,1),(3,'March',3,1),
(11,'November',11,4),(12,'December',12,4);

INSERT INTO date_dim VALUES
(1,'2023-01-05','Thursday',1),
(2,'2023-02-15','Wednesday',2),
(3,'2023-11-20','Monday',11),
(4,'2023-12-10','Sunday',12),
(5,'2024-03-22','Friday',3);

-- Location
INSERT INTO building VALUES (1,'Main Block'), (2,'Emergency');

INSERT INTO floor VALUES
(1,1,1),(2,2,1),(3,1,2);

INSERT INTO room VALUES
(1,'101',1),(2,'102',1),(3,'201',2),(4,'E-01',3);

-- Fact rows (20) - consistent with dimensions above
INSERT INTO treatment_fact VALUES
(1,1,1,1,1,1,50000,90,0.98),
(2,2,2,1,2,2,4000,20,0.95),
(3,3,3,2,3,3,150000,180,0.90),
(4,4,5,3,4,4,25000,60,0.85),
(5,5,2,1,1,1,3000,15,0.99),
(6,6,6,3,3,4,12000,45,0.92),
(7,1,3,2,2,2,160000,200,0.88),
(8,2,1,1,3,3,52000,80,0.96),
(9,3,4,2,4,4,7000,25,0.93),
(10,4,5,3,1,1,26000,55,0.84),
(11,5,6,3,3,3,11000,40,0.91),
(12,6,3,2,2,2,155000,175,0.89),
(13,1,4,2,4,4,8000,30,0.95),
(14,2,5,3,1,1,24000,65,0.87),
(15,3,2,1,2,2,4500,18,0.97),
(16,4,1,1,3,3,51000,85,0.92),
(17,5,3,2,4,4,152000,195,0.86),
(18,6,6,3,1,1,13000,50,0.94),
(19,1,2,1,3,3,4300,17,0.98),
(20,2,5,3,2,2,24500,60,0.90);

-- TASK 1.2: HOSPITAL - STAR SCHEMA (Denormalized)
-- We create denormalized dimension tables and a separate fact table

CREATE TABLE patient_dim_star (
    patient_id INT PRIMARY KEY,
    patient_name VARCHAR(100),
    age INT,
    age_range VARCHAR(50),
    risk_category VARCHAR(50)
);

CREATE TABLE treatment_dim_star (
    procedure_id INT PRIMARY KEY,
    procedure_name VARCHAR(100),
    service_category VARCHAR(50),
    department VARCHAR(50)
);

CREATE TABLE doctor_dim_star (
    doctor_id INT PRIMARY KEY,
    doctor_name VARCHAR(100),
    specialization VARCHAR(50),
    certification VARCHAR(50)
);

CREATE TABLE time_dim_star (
    time_id INT PRIMARY KEY,
    full_date DATE,
    month_name VARCHAR(20),
    quarter_name VARCHAR(10),
    year_number INT
);

CREATE TABLE location_dim_star (
    room_id INT PRIMARY KEY,
    room_number VARCHAR(20),
    floor_number INT,
    building_name VARCHAR(50)
);

CREATE TABLE treatment_fact_star (
    fact_id INT PRIMARY KEY,
    patient_id INT,
    procedure_id INT,
    doctor_id INT,
    time_id INT,
    room_id INT,
    treatment_cost DECIMAL(12,2),
    duration_minutes INT,
    success_rate DECIMAL(5,2)
);

-- Insert denormalized rows for star (mirrors snowflake small sample)

INSERT INTO patient_dim_star VALUES
(1,'Ali Khan',25,'19-40','Low'),
(2,'Sara Malik',35,'19-40','Low'),
(3,'Rehan Ahmed',50,'41-60','Medium'),
(4,'Nimra Tariq',70,'61+','High'),
(5,'Hamza Noor',15,'0-18','Low'),
(6,'Fatima Iqbal',62,'61+','High');

INSERT INTO treatment_dim_star VALUES
(1,'Angioplasty','Heart Procedures','Cardiology'),
(2,'ECG','Heart Procedures','Cardiology'),
(3,'Knee Surgery','Bone Procedures','Orthopedics'),
(4,'Bone Scan','Bone Procedures','Orthopedics'),
(5,'MRI Brain','Brain Procedures','Neurology'),
(6,'EEG','Brain Procedures','Neurology');

INSERT INTO doctor_dim_star VALUES
(1,'Dr. Kamran','Cardiologist','Consultant'),
(2,'Dr. Sana','Orthopedic Surgeon','Senior'),
(3,'Dr. Imran','Neurologist','Consultant');

INSERT INTO time_dim_star VALUES
(1,'2023-01-05','January','Q1',2023),
(2,'2023-02-15','February','Q1',2023),
(3,'2023-11-20','November','Q4',2023),
(4,'2023-12-10','December','Q4',2023),
(5,'2024-03-22','March','Q1',2024);

INSERT INTO location_dim_star VALUES
(1,'101',1,'Main Block'),
(2,'102',1,'Main Block'),
(3,'201',2,'Main Block'),
(4,'E-01',1,'Emergency');

-- Insert fact rows for star fact table (same as snowflake facts, but referencing denormalized dims/time)
INSERT INTO treatment_fact_star VALUES
(1,1,1,1,1,1,50000,90,0.98),
(2,2,2,1,2,2,4000,20,0.95),
(3,3,3,2,3,3,150000,180,0.90),
(4,4,5,3,4,4,25000,60,0.85),
(5,5,2,1,1,1,3000,15,0.99),
(6,6,6,3,3,4,12000,45,0.92),
(7,1,3,2,2,2,160000,200,0.88),
(8,2,1,1,3,3,52000,80,0.96),
(9,3,4,2,4,4,7000,25,0.93),
(10,4,5,3,1,1,26000,55,0.84),
(11,5,6,3,3,3,11000,40,0.91),
(12,6,3,2,2,2,155000,175,0.89),
(13,1,4,2,4,4,8000,30,0.95),
(14,2,5,3,1,1,24000,65,0.87),
(15,3,2,1,2,2,4500,18,0.97),
(16,4,1,1,3,3,51000,85,0.92),
(17,5,3,2,4,4,152000,195,0.86),
(18,6,6,3,1,1,13000,50,0.94),
(19,1,2,1,3,3,4300,17,0.98),
(20,2,5,3,2,2,24500,60,0.90);

-- TASK 1.3: QUERY COMPARISON (run these to compare snowflake vs star)

-- 1) Total cost by Risk Category and Department (Snowflake)
SELECT
    rc.risk_name AS risk_category,
    d.dept_name AS department,
    SUM(tf.treatment_cost) AS total_cost,
    COUNT(*) AS transaction_count
FROM treatment_fact tf
JOIN patient p ON tf.patient_id = p.patient_id
JOIN age_group ag ON p.age_group_id = ag.age_group_id
JOIN risk_category rc ON ag.risk_id = rc.risk_id
JOIN procedure_dim pr ON tf.procedure_id = pr.procedure_id
JOIN service_category sc ON pr.service_id = sc.service_id
JOIN department d ON sc.dept_id = d.dept_id
GROUP BY rc.risk_name, d.dept_name
ORDER BY rc.risk_name, d.dept_name;

-- 2) Average duration by Certification Level and Quarter (Snowflake)
SELECT
    cl.cert_level,
    q.quarter_name,
    ROUND(AVG(tf.duration_minutes),2) AS avg_duration_minutes
FROM treatment_fact tf
JOIN doctor doc ON tf.doctor_id = doc.doctor_id
JOIN specialization s ON doc.spec_id = s.spec_id
JOIN certification_level cl ON s.cert_id = cl.cert_id
JOIN date_dim dd ON tf.date_id = dd.date_id
JOIN month_dim m ON dd.month_id = m.month_id
JOIN quarter_dim q ON m.quarter_id = q.quarter_id
GROUP BY cl.cert_level, q.quarter_name
ORDER BY cl.cert_level, q.quarter_name;

-- 3) Success rate by Building and Service Category for 2024 (Snowflake)
SELECT
    b.building_name,
    sc.service_name,
    ROUND(AVG(tf.success_rate),3) AS avg_success_rate
FROM treatment_fact tf
JOIN room r ON tf.room_id = r.room_id
JOIN floor f ON r.floor_id = f.floor_id
JOIN building b ON f.building_id = b.building_id
JOIN procedure_dim p ON tf.procedure_id = p.procedure_id
JOIN service_category sc ON p.service_id = sc.service_id
JOIN date_dim d ON tf.date_id = d.date_id
JOIN month_dim m ON d.month_id = m.month_id
JOIN quarter_dim q ON m.quarter_id = q.quarter_id
JOIN year_dim y ON q.year_id = y.year_id
WHERE y.year_number = 2024
GROUP BY b.building_name, sc.service_name
ORDER BY b.building_name, sc.service_name;

-- (For star schema run the analogous queries against patient_dim_star, treatment_dim_star, doctor_dim_star, time_dim_star, location_dim_star & treatment_fact_star)

-- Example: Total cost by product (Risk / Department) using STAR:
SELECT
    pds.risk_category AS risk_category,
    tds.department AS department,
    SUM(tfs.treatment_cost) AS total_cost,
    COUNT(*) AS transaction_count
FROM treatment_fact_star tfs
JOIN patient_dim_star pds ON tfs.patient_id = pds.patient_id
JOIN treatment_dim_star tds ON tfs.procedure_id = tds.procedure_id
GROUP BY pds.risk_category, tds.department
ORDER BY pds.risk_category, tds.department;

-- TASK 2: UNIVERSITY SYSTEM (STARFLAKE / HYBRID) - MEDIUM DATASET

-- We will normalize student/major/department/college, denormalize course/instructor/classroom/time

CREATE TABLE college (
    college_id INT PRIMARY KEY,
    college_name VARCHAR(100)
);

CREATE TABLE department_uni (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(100),
    college_id INT,
    FOREIGN KEY (college_id) REFERENCES college(college_id)
);

CREATE TABLE major (
    major_id INT PRIMARY KEY,
    major_name VARCHAR(100),
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES department_uni(dept_id)
);

CREATE TABLE student (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(100),
    age INT,
    major_id INT,
    FOREIGN KEY (major_id) REFERENCES major(major_id)
);

CREATE TABLE course_dim (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(150),
    subject VARCHAR(100),
    program VARCHAR(100)
);

CREATE TABLE instructor_dim (
    instructor_id INT PRIMARY KEY,
    instructor_name VARCHAR(100),
    rank_name VARCHAR(50),
    faculty VARCHAR(100)
);

CREATE TABLE classroom_dim (
    room_id INT PRIMARY KEY,
    room_number VARCHAR(20),
    building VARCHAR(100),
    campus VARCHAR(100)
);

CREATE TABLE time_dim_uni (
    time_id INT PRIMARY KEY,
    date_value DATE,
    semester VARCHAR(50),
    academic_year INT
);

CREATE TABLE enrollment_fact (
    fact_id INT PRIMARY KEY,
    student_id INT,
    course_id INT,
    instructor_id INT,
    time_id INT,
    room_id INT,
    enrollment_count INT,
    grade_points DECIMAL(5,2),
    attendance_rate DECIMAL(5,2),
    FOREIGN KEY (student_id) REFERENCES student(student_id),
    FOREIGN KEY (course_id) REFERENCES course_dim(course_id),
    FOREIGN KEY (instructor_id) REFERENCES instructor_dim(instructor_id),
    FOREIGN KEY (time_id) REFERENCES time_dim_uni(time_id),
    FOREIGN KEY (room_id) REFERENCES classroom_dim(room_id)
);

-- INSERT: MEDIUM SAMPLE DATA FOR UNIVERSITY (normalize student/major/department/college)

-- Colleges
INSERT INTO college VALUES
(1,'Engineering & Technology'), (2,'Science & Mathematics'), (3,'Business & Social Sciences');

-- Departments
INSERT INTO department_uni VALUES
(1,'Computer Science Department',1),
(2,'Electrical Engineering Department',1),
(3,'Mathematics Department',2),
(4,'Management Sciences',3);

-- Majors
INSERT INTO major VALUES
(1,'BS Computer Science',1),
(2,'BS Software Engineering',1),
(3,'BS Electrical',2),
(4,'BS Mathematics',3),
(5,'BBA',4);

-- Students (15 students - medium)
INSERT INTO student VALUES
(1,'Aisha Khan',20,1),
(2,'Bilal Shah',21,1),
(3,'Chen Li',22,2),
(4,'Dina Noor',23,2),
(5,'Ehsan Ali',20,3),
(6,'Farah Siddiq',21,4),
(7,'Ghulam Rasool',24,1),
(8,'Hina Qureshi',22,5),
(9,'Irfan Malik',23,3),
(10,'Javed Khan',20,2),
(11,'Kiran Patel',21,4),
(12,'Laila Ahmed',22,1),
(13,'Muneeb Tariq',24,5),
(14,'Nadia Iqbal',23,1),
(15,'Omar Raza',22,2);

-- Courses (8 courses)
INSERT INTO course_dim VALUES
(1,'Data Structures','Computer Science','BS CS'),
(2,'Operating Systems','Computer Science','BS CS'),
(3,'Digital Logic','Electrical','BS Electrical'),
(4,'Calculus II','Mathematics','BS Mathematics'),
(5,'Database Systems','Computer Science','BS CS'),
(6,'Software Engineering','Computer Science','BS SE'),
(7,'Microeconomics','Economics','BBA'),
(8,'Statistics','Mathematics','BS Mathematics');

-- Instructors (6)
INSERT INTO instructor_dim VALUES
(1,'Dr. Ahmed','Professor','Computer Science Faculty'),
(2,'Dr. Samina','Associate Professor','Mathematics Faculty'),
(3,'Dr. Tariq','Assistant Professor','Electrical Faculty'),
(4,'Ms. Rida','Lecturer','Business Faculty'),
(5,'Dr. Noor','Professor','Software Faculty'),
(6,'Mr. Asad','Lecturer','Computer Science Faculty');

-- Classrooms (6)
INSERT INTO classroom_dim VALUES
(1,'C101','Comp Sci Building','Main Campus'),
(2,'C102','Comp Sci Building','Main Campus'),
(3,'E201','Engineering Block','Main Campus'),
(4,'M110','Maths Block','North Campus'),
(5,'B02','Business Block','Main Campus'),
(6,'S301','Software Lab','Main Campus');

-- Time entries (6)
INSERT INTO time_dim_uni VALUES
(1,'2024-01-15','Spring 2024',2024),
(2,'2024-02-20','Spring 2024',2024),
(3,'2024-03-25','Spring 2024',2024),
(4,'2024-08-20','Fall 2024',2024),
(5,'2024-09-15','Fall 2024',2024),
(6,'2025-01-10','Spring 2025',2025);

-- Enrollment fact rows (30 rows - medium)
INSERT INTO enrollment_fact VALUES
(1,1,1,1,1,1,1,3.50,95.00),
(2,2,1,1,1,1,1,3.30,92.00),
(3,3,2,5,2,6,1,3.70,90.00),
(4,4,6,5,2,6,1,3.40,88.00),
(5,5,3,3,3,3,1,3.10,85.00),
(6,6,4,2,3,4,1,3.80,96.00),
(7,7,1,6,1,2,1,3.20,89.00),
(8,8,7,4,4,5,1,3.00,91.00),
(9,9,3,3,3,3,1,2.90,84.00),
(10,10,2,1,2,1,1,3.60,94.00),
(11,11,4,2,3,4,1,3.85,97.00),
(12,12,5,1,3,6,1,3.55,93.00),
(13,13,7,4,5,5,1,2.95,88.00),
(14,14,1,6,1,1,1,3.25,90.00),
(15,15,2,6,2,2,1,3.45,92.00),
(16,1,5,1,3,6,1,3.70,95.00),
(17,2,6,5,3,6,1,3.60,93.00),
(18,3,8,2,3,4,1,3.20,89.00),
(19,4,8,2,3,4,1,3.10,87.00),
(20,5,3,3,4,3,1,3.00,86.00),
(21,6,4,2,5,4,1,3.90,98.00),
(22,7,1,1,5,1,1,3.35,91.00),
(23,8,7,4,5,5,1,3.05,90.00),
(24,9,3,3,4,3,1,2.85,82.00),
(25,10,2,1,6,1,1,3.55,94.00),
(26,11,4,2,6,4,1,3.95,99.00),
(27,12,5,5,6,6,1,3.65,95.00),
(28,13,7,4,5,5,1,2.80,80.00),
(29,14,1,6,1,2,1,3.30,90.00),
(30,15,2,6,2,2,1,3.40,92.00);

-- TASK 2.3: UNIVERSITY ANALYTICAL QUERIES (run these)

-- 1) Average grade by College and Semester
SELECT
    c.college_name,
    t.semester,
    ROUND(AVG(f.grade_points),2) AS avg_grade_points
FROM enrollment_fact f
JOIN student s ON f.student_id = s.student_id
JOIN major m ON s.major_id = m.major_id
JOIN department_uni d ON m.dept_id = d.dept_id
JOIN college c ON d.college_id = c.college_id
JOIN time_dim_uni t ON f.time_id = t.time_id
GROUP BY c.college_name, t.semester
ORDER BY c.college_name, t.semester;

-- 2) Enrollment trends by Program and Academic Year
SELECT
    course.program,
    t.academic_year,
    SUM(f.enrollment_count) AS total_enrollments
FROM enrollment_fact f
JOIN course_dim course ON f.course_id = course.course_id
JOIN time_dim_uni t ON f.time_id = t.time_id
GROUP BY course.program, t.academic_year
ORDER BY course.program, t.academic_year;

-- 3) Attendance analysis by Campus and Faculty
SELECT
    cr.campus,
    ins.faculty,
    ROUND(AVG(f.attendance_rate),2) AS avg_attendance
FROM enrollment_fact f
JOIN classroom_dim cr ON f.room_id = cr.room_id
JOIN instructor_dim ins ON f.instructor_id = ins.instructor_id
GROUP BY cr.campus, ins.faculty
ORDER BY cr.campus, ins.faculty;

