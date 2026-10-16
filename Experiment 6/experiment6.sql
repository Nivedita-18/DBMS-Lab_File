USE EmployeeManagement;

-- 1. STORED PROCEDURE: TRANSFER EMPLOYEE
-- Checks employee and department before transfer.

DROP PROCEDURE IF EXISTS transfer_employee;

DELIMITER //

CREATE PROCEDURE transfer_employee(
    IN p_emp_id INT,
    IN p_new_dept_id INT
)
BEGIN
    DECLARE v_employee_count INT DEFAULT 0;
    DECLARE v_department_count INT DEFAULT 0;
    DECLARE v_current_dept INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_employee_count
    FROM Employee
    WHERE emp_id = p_emp_id;

    IF v_employee_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Employee does not exist';
    END IF;

    SELECT COUNT(*)
    INTO v_department_count
    FROM Department
    WHERE dept_id = p_new_dept_id;

    IF v_department_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Department does not exist';
    END IF;

    SELECT dept_id
    INTO v_current_dept
    FROM Employee
    WHERE emp_id = p_emp_id;

    IF v_current_dept = p_new_dept_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Employee is already in this department';
    END IF;

    UPDATE Employee
    SET dept_id = p_new_dept_id
    WHERE emp_id = p_emp_id;

    COMMIT;
END //

DELIMITER ;

-- 2. TEST EMPLOYEE TRANSFER PROCEDURE

SELECT emp_id, emp_name, dept_id
FROM Employee
WHERE emp_id = 101;

CALL transfer_employee(101, 3);

SELECT emp_id, emp_name, dept_id
FROM Employee
WHERE emp_id = 101;

-- Test invalid employee or department separately:
-- CALL transfer_employee(999, 3);
-- CALL transfer_employee(101, 99);

-- 3. SALARY VALIDATION TRIGGER: BEFORE INSERT

DROP TRIGGER IF EXISTS validate_employee_salary;

DELIMITER //

CREATE TRIGGER validate_employee_salary
BEFORE INSERT ON Employee
FOR EACH ROW
BEGIN
    IF NEW.salary IS NULL OR NEW.salary < 15000 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Salary cannot be NULL and must be at least 15000';
    END IF;
END //

DELIMITER ;

-- Test invalid salary separately; expected error:
-- INSERT INTO Employee
-- (emp_id, emp_name, gender, salary, hire_date, dept_id)
-- VALUES (131, 'Test Employee', 'M', 10000, '2026-09-25', 1);

-- Test valid salary:
INSERT INTO Employee
(emp_id, emp_name, gender, salary, hire_date, dept_id)
VALUES
(131, 'Test Employee', 'M', 30000, '2026-09-25', 1);

SELECT emp_id, emp_name, salary
FROM Employee
WHERE emp_id = 131;

-- 4. SALARY VALIDATION TRIGGER: BEFORE UPDATE

DROP TRIGGER IF EXISTS validate_employee_salary_update;

DELIMITER //

CREATE TRIGGER validate_employee_salary_update
BEFORE UPDATE ON Employee
FOR EACH ROW
BEGIN
    IF NEW.salary IS NULL OR NEW.salary < 15000 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Salary cannot be NULL and must be at least 15000';
    END IF;
END //

DELIMITER ;

-- Invalid update test; expected error:
-- UPDATE Employee SET salary = 5000 WHERE emp_id = 131;

-- 5. CREATE SALARY AUDIT TABLE

CREATE TABLE IF NOT EXISTS Salary_Audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    emp_id INT,
    old_salary DECIMAL(10,2),
    new_salary DECIMAL(10,2),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    action VARCHAR(30)
);

-- 6. AUDIT LOGGING TRIGGER

DROP TRIGGER IF EXISTS salary_audit_trigger;

DELIMITER //

CREATE TRIGGER salary_audit_trigger
AFTER UPDATE ON Employee
FOR EACH ROW
BEGIN
    IF NOT (OLD.salary <=> NEW.salary) THEN
        INSERT INTO Salary_Audit
        (emp_id, old_salary, new_salary, action)
        VALUES
        (NEW.emp_id, OLD.salary, NEW.salary, 'SALARY UPDATED');
    END IF;
END //

DELIMITER ;

-- 7. TEST AUDIT TRIGGER

UPDATE Employee
SET salary = 35000
WHERE emp_id = 131;

SELECT *
FROM Salary_Audit
WHERE emp_id = 131;

-- 8. TEST MULTIPLE SALARY CHANGES

UPDATE Employee
SET salary = 40000
WHERE emp_id = 131;

UPDATE Employee
SET salary = 45000
WHERE emp_id = 131;

SELECT
    audit_id,
    emp_id,
    old_salary,
    new_salary,
    changed_at,
    action
FROM Salary_Audit
WHERE emp_id = 131;

-- 9. DISPLAY ALL TRIGGERS

SHOW TRIGGERS;

-- 10. VERIFY STORED PROCEDURE

SHOW PROCEDURE STATUS
WHERE Db = 'EmployeeManagement';
