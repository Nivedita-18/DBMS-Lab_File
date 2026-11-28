-- EXPERIMENT 10
-- Generate 10000 employee records, analyze queries using EXPLAIN,
-- and optimize using indexes and query rewriting.

CREATE TABLE Employees (
    Emp_ID INT PRIMARY KEY,
    Emp_Name VARCHAR(50),
    Department VARCHAR(30),
    City VARCHAR(30),
    Salary DECIMAL(10,2),
    Joining_Date DATE
);

DELIMITER //
CREATE PROCEDURE GenerateEmployees()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 10000 DO
        INSERT INTO Employees VALUES (
            i,
            CONCAT('Employee_', i),
            ELT((i % 5) + 1, 'IT', 'HR', 'Sales', 'Finance', 'Marketing'),
            ELT((i % 4) + 1, 'Delhi', 'Mumbai', 'Lucknow', 'Pune'),
            20000 + (i % 50000),
            DATE_ADD('2020-01-01', INTERVAL (i % 2000) DAY)
        );
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

CALL GenerateEmployees();
SELECT * FROM Employees;

-- Five queries before optimization
EXPLAIN SELECT * FROM Employees WHERE Department = 'IT';
EXPLAIN SELECT * FROM Employees WHERE City = 'Delhi';
EXPLAIN SELECT * FROM Employees WHERE Salary > 50000;
EXPLAIN SELECT * FROM Employees
WHERE Department = 'Sales' AND City = 'Mumbai';
EXPLAIN SELECT * FROM Employees
WHERE Department = 'HR' ORDER BY Salary DESC;

-- Indexes
CREATE INDEX idx_department ON Employees(Department);
CREATE INDEX idx_city ON Employees(City);
CREATE INDEX idx_salary ON Employees(Salary);
CREATE INDEX idx_dept_city ON Employees(Department, City);
CREATE INDEX idx_dept_salary ON Employees(Department, Salary);

-- Five queries after indexing
EXPLAIN SELECT * FROM Employees WHERE Department = 'IT';
EXPLAIN SELECT * FROM Employees WHERE City = 'Delhi';
EXPLAIN SELECT * FROM Employees WHERE Salary > 50000;
EXPLAIN SELECT * FROM Employees
WHERE Department = 'Sales' AND City = 'Mumbai';
EXPLAIN SELECT * FROM Employees
WHERE Department = 'HR' ORDER BY Salary DESC;

-- Query rewriting
-- Before optimization
SELECT * FROM Employees WHERE YEAR(Joining_Date) = 2022;

-- After optimization
SELECT * FROM Employees
WHERE Joining_Date >= '2022-01-01'
  AND Joining_Date < '2023-01-01';

CREATE INDEX idx_joining_date ON Employees(Joining_Date);

SELECT COUNT(*) AS Total_Records FROM Employees;
