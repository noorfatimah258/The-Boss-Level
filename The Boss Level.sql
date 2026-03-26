DROP DATABASE IF EXISTS CorporateDB;
CREATE DATABASE CorporateDB;
USE CorporateDB;
DROP TABLE IF EXISTS Employees;
CREATE TABLE Employees (
    EmpID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(50),
    Region VARCHAR(50));
DROP TABLE IF EXISTS Sales;
CREATE TABLE Sales (
    SaleID INT AUTO_INCREMENT PRIMARY KEY,
    EmpID INT,
    Amount DECIMAL(10,2),
    SaleDate DATE,
    FOREIGN KEY (EmpID) REFERENCES Employees(EmpID));
INSERT INTO Employees (Name, Region) VALUES
('Alice', 'North'),
('Bob', 'North'),
('Charlie', 'South'),
('Diana', 'South'),
('Eve', 'East'),
('Frank', 'East');
INSERT INTO Sales (EmpID, Amount, SaleDate) VALUES
(1, 1000.00, '2023-01-15'),
(1, -200.00, '2023-02-10'), 
(2, 1500.00, '2023-03-20'),
(3, 2000.00, '2023-05-05'),
(3, 500.00, '2023-06-10'),
(4, 1200.00, '2023-07-22'),
(5, 1800.00, '2023-09-30'),
(6, 1600.00, '2023-11-11'),
(1, 2500.00, '2024-01-05'),
(2, 3000.00, '2024-02-15'),
(3, 2200.00, '2024-03-10'),
(4, -500.00, '2024-04-20'),  
(5, 2600.00, '2024-05-18'),
(6, 2400.00, '2024-06-30');
DROP VIEW IF EXISTS vw_ValidSales;
CREATE VIEW vw_ValidSales AS
SELECT 
    e.EmpID,
    e.Name,
    e.Region,
    s.SaleID,
    s.Amount,
    s.SaleDate
FROM Employees e
JOIN Sales s ON e.EmpID = s.EmpID
WHERE s.Amount >= 0;  -- Filter out refunds
DROP PROCEDURE IF EXISTS GenerateBonusReport;
DELIMITER $$
CREATE PROCEDURE GenerateBonusReport(IN TargetYear INT)
BEGIN
    SELECT 
        EmpID,
        Name,
        Region,
        SUM(Amount) AS TotalSales,
        RANK() OVER (PARTITION BY Region ORDER BY SUM(Amount) DESC) AS RankInRegion
    FROM vw_ValidSales
    WHERE YEAR(SaleDate) = TargetYear
    GROUP BY EmpID, Name, Region
    ORDER BY Region, RankInRegion;
END$$
DELIMITER ;
CALL GenerateBonusReport(2024);