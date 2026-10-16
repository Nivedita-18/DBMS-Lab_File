USE EmployeeManagement;

-- 1. DEPARTMENT SALARY SUMMARY VIEW

CREATE OR REPLACE VIEW Department_Salary_Summary AS
SELECT
    d.dept_id,
    d.dept_name,
    COUNT(e.emp_id) AS total_employees,
    COALESCE(SUM(e.salary), 0) AS total_salary,
    AVG(e.salary) AS average_salary,
    MAX(e.salary) AS highest_salary,
    MIN(e.salary) AS lowest_salary
FROM Department d
LEFT JOIN Employee e
    ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name;

-- Display the view
SELECT * FROM Department_Salary_Summary;

-- 2. QUERY THE VIEW
-- Departments with average salary greater than 75000

SELECT dept_name, average_salary
FROM Department_Salary_Summary
WHERE average_salary > 75000;

-- 3. ADD MANAGER_ID COLUMN
-- Run this only once if the column does not already exist.

ALTER TABLE Employee
ADD COLUMN manager_id INT NULL;

-- 4. ADD SELF-REFERENCING FOREIGN KEY

ALTER TABLE Employee
ADD CONSTRAINT fk_employee_manager
FOREIGN KEY (manager_id) REFERENCES Employee(emp_id);

-- 5. SET UP EMPLOYEE HIERARCHY
-- Manager IDs are selected from existing employee IDs.

UPDATE Employee
SET manager_id = NULL
WHERE emp_id IN (105, 112, 114, 122, 125);

UPDATE Employee
SET manager_id = 105
WHERE emp_id IN (103, 104);

UPDATE Employee
SET manager_id = 103
WHERE emp_id IN (101, 102);

UPDATE Employee
SET manager_id = 104
WHERE emp_id = 106;

UPDATE Employee
SET manager_id = 112
WHERE emp_id IN (107, 108);

UPDATE Employee
SET manager_id = 107
WHERE emp_id = 109;

UPDATE Employee
SET manager_id = 108
WHERE emp_id IN (110, 111);

UPDATE Employee
SET manager_id = 122
WHERE emp_id IN (119, 120);

UPDATE Employee
SET manager_id = 119
WHERE emp_id = 121;

UPDATE Employee
SET manager_id = 120
WHERE emp_id IN (123, 124);

UPDATE Employee
SET manager_id = 125
WHERE emp_id IN (126, 127, 128);

UPDATE Employee
SET manager_id = 126
WHERE emp_id = 129;

UPDATE Employee
SET manager_id = 128
WHERE emp_id = 130;

-- 6. EMPLOYEE HIERARCHY VIEW

CREATE OR REPLACE VIEW Employee_Hierarchy AS
SELECT
    e.emp_id,
    e.emp_name AS employee_name,
    e.manager_id,
    m.emp_name AS manager_name,
    e.salary,
    e.dept_id
FROM Employee e
LEFT JOIN Employee m
    ON e.manager_id = m.emp_id;

SELECT * FROM Employee_Hierarchy;

-- 7. TEST A SIMPLE UPDATABLE VIEW

CREATE OR REPLACE VIEW Employee_Basic AS
SELECT emp_id, emp_name, salary
FROM Employee;

-- Update through the simple view
UPDATE Employee_Basic
SET salary = 78000
WHERE emp_id = 101;

SELECT * FROM Employee_Basic
WHERE emp_id = 101;

-- 8. TEST NON-UPDATABILITY OF AGGREGATE VIEW
-- This is expected to fail because the view uses aggregation.

-- UPDATE Department_Salary_Summary
-- SET average_salary = 80000
-- WHERE dept_id = 1;

-- 9. RECURSIVE CTE: COMPLETE REPORTING CHAIN

WITH RECURSIVE EmployeeChain AS (
    -- Anchor member: employees without managers
    SELECT
        emp_id,
        emp_name,
        manager_id,
        0 AS level,
        CAST(emp_name AS CHAR(1000)) AS reporting_chain
    FROM Employee
    WHERE manager_id IS NULL

    UNION ALL

    -- Recursive member: find employees under each manager
    SELECT
        e.emp_id,
        e.emp_name,
        e.manager_id,
        ec.level + 1,
        CONCAT(ec.reporting_chain, ' -> ', e.emp_name)
    FROM Employee e
    JOIN EmployeeChain ec
        ON e.manager_id = ec.emp_id
)
SELECT
    emp_id,
    emp_name,
    manager_id,
    level,
    reporting_chain
FROM EmployeeChain
ORDER BY reporting_chain;

-- 10. RECURSIVE CTE: REPORTING CHAIN FOR EMPLOYEE 101
-- This follows the employee's manager upward.

WITH RECURSIVE ReportingChain AS (
    SELECT
        emp_id,
        emp_name,
        manager_id,
        0 AS level
    FROM Employee
    WHERE emp_id = 101

    UNION ALL

    SELECT
        m.emp_id,
        m.emp_name,
        m.manager_id,
        rc.level + 1
    FROM Employee m
    JOIN ReportingChain rc
        ON m.emp_id = rc.manager_id
)
SELECT *
FROM ReportingChain;
