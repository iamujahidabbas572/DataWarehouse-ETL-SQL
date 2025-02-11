drop database Lab2;
create database Lab2;
use Lab2;

CREATE TABLE Employee (
    EmpID INT PRIMARY KEY,
    F_Name VARCHAR(50),
    L_Name VARCHAR(50),
    Department VARCHAR(50),
    Salary INT,
    HireDate DATE
);

INSERT INTO Employee (EmpID, F_Name, L_Name, Department, Salary, HireDate)
VALUES
(1, 'Alice',   'Johnson',  'IT',        60000, '2018-03-12'),
(2, 'Bob',     'Smith',    'HR',        48000, '2019-07-23'),
(3, 'Charlie', 'Brown',    'Finance',   72000, '2017-01-15'),
(4, 'David',   'Wilson',   'IT',        55000, '2021-06-10'),
(5, 'Emma',    'Davis',    'Marketing', 50000, '2016-11-05'),
(6, 'Frank',   'Miller',   'Finance',   65000, '2015-08-30'),
(7, 'Grace',   'Taylor',   'HR',        53000, '2020-02-18'),
(8, 'Henry',   'Anderson', 'IT',        40000, '2022-09-01'),
(9, 'Isabella','Moore',    'Marketing', 58000, '2019-12-19'),
(10,'Adam',    'Thomas',   'Finance',   75000, '2014-05-11');


SELECT * FROM Employee;
SELECT F_Name, Salary FROM Employee;
SELECT * FROM Employee WHERE Department = 'IT';
SELECT * FROM Employee WHERE Salary > 50000;
SELECT * FROM Employee ORDER BY HireDate DESC;


SELECT DISTINCT Department FROM Employee;
SELECT * FROM Employee ORDER BY Salary DESC LIMIT 3;
SELECT COUNT(*) AS HR_Count FROM Employee WHERE Department = 'HR';
SELECT AVG(Salary) AS Avg_IT_Salary FROM Employee WHERE Department = 'IT';
SELECT * FROM Employee WHERE F_Name LIKE 'A%';


SELECT Department, MAX(Salary) AS Highest_Salary
FROM Employee
GROUP BY Department;
SELECT * FROM Employee WHERE Salary BETWEEN 45000 AND 60000;
SELECT Department, AVG(Salary) AS Avg_Salary
FROM Employee
GROUP BY Department
HAVING AVG(Salary) > 55000;
SELECT * FROM Employee WHERE HireDate < '2020-01-01';

SELECT CONCAT(F_Name, ' ', L_Name) AS Full_Name FROM Employee;
SELECT MAX(Salary) AS Second_Highest
FROM Employee
WHERE Salary < (SELECT MAX(Salary) FROM Employee);
SELECT * FROM Employee WHERE Department NOT IN ('IT', 'HR');
SELECT * FROM Employee
WHERE HireDate = (SELECT MIN(HireDate) FROM Employee);

SELECT Department, COUNT(*) AS Emp_Count
FROM Employee
GROUP BY Department
ORDER BY Emp_Count DESC;
SELECT * FROM Employee
WHERE Salary > (SELECT AVG(Salary) FROM Employee);
