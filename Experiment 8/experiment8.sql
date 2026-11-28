-- EXPERIMENT 8
-- Transactions: COMMIT, ROLLBACK, SAVEPOINT, isolation levels and concurrency

CREATE TABLE Accounts (
    Account_ID INT PRIMARY KEY,
    Holder_Name VARCHAR(50),
    Balance DECIMAL(10,2)
);

INSERT INTO Accounts VALUES
(101, 'Amit', 10000),
(102, 'Rahul', 8000);

SELECT * FROM Accounts;

-- BEGIN and COMMIT
START TRANSACTION;
UPDATE Accounts SET Balance = Balance - 2000 WHERE Account_ID = 101;
UPDATE Accounts SET Balance = Balance + 2000 WHERE Account_ID = 102;
COMMIT;

-- ROLLBACK
START TRANSACTION;
UPDATE Accounts SET Balance = Balance - 5000 WHERE Account_ID = 101;
ROLLBACK;

-- SAVEPOINT
START TRANSACTION;
UPDATE Accounts SET Balance = Balance - 1000 WHERE Account_ID = 101;
SAVEPOINT sp1;
UPDATE Accounts SET Balance = Balance - 20000 WHERE Account_ID = 102;
ROLLBACK TO SAVEPOINT sp1;
COMMIT;

-- Partial failure simulation
START TRANSACTION;
UPDATE Accounts SET Balance = Balance - 500 WHERE Account_ID = 101;
UPDATE Accounts SET Balance = Balance + 500 WHERE Account_ID = 999;
ROLLBACK;

-- Isolation levels
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT * FROM Accounts;
COMMIT;

SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
SELECT * FROM Accounts;
COMMIT;

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
START TRANSACTION;
SELECT * FROM Accounts;
COMMIT;

-- Concurrency demonstration: run SESSION 2 statements in another SQL session
-- SESSION 1
START TRANSACTION;
SELECT Balance FROM Accounts WHERE Account_ID = 101;

-- SESSION 2
-- START TRANSACTION;
-- UPDATE Accounts SET Balance = Balance - 500 WHERE Account_ID = 101;
-- COMMIT;

-- SESSION 1 (continue)
SELECT Balance FROM Accounts WHERE Account_ID = 101;
COMMIT;
