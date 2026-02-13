CREATE DATABASE MarketBasket_SourceDB;
GO
USE MarketBasket_SourceDB;

---- Source Transaction Table
CREATE TABLE Sales_Transactions (
    TransactionID INT IDENTITY PRIMARY KEY,
    TransactionDate DATE,
    StoreCode VARCHAR(10),
    ProductCode VARCHAR(10),
    Quantity INT,
    SalesAmount DECIMAL(10,2)
);
---Sample Data
INSERT INTO Sales_Transactions
(TransactionDate, StoreCode, ProductCode, Quantity, SalesAmount)
VALUES
('2024-01-01','S001','P001',2,200),
('2024-01-01','S001','P002',1,150),
('2024-01-01','S001','P003',1,100),
('2024-01-02','S001','P001',1,100),
('2024-01-02','S001','P002',2,300);

---Customer Source Table for SCD
CREATE TABLE Customer_Source (
    CustomerID INT,
    CustomerName VARCHAR(50),
    City VARCHAR(50),
    Email VARCHAR(50)
);

INSERT INTO Customer_Source VALUES
(1,'Nimal','Colombo','nimal@gmail.com');

--- DATA WAREHOUSE DATABASE

CREATE DATABASE MarketBasket_DW;
GO
USE MarketBasket_DW;

--- DimDate
CREATE TABLE DimDate (
    DateKey INT PRIMARY KEY,
    FullDate DATE
);
INSERT INTO DimDate VALUES
(20240101,'2024-01-01'),
(20240102,'2024-01-02');

--- DimProduct
CREATE TABLE DimProduct (
    ProductKey INT IDENTITY PRIMARY KEY,
    ProductCode VARCHAR(10),
    ProductName VARCHAR(50)
);
INSERT INTO DimProduct VALUES
('P001','Milk'),
('P002','Bread'),
('P003','Butter');

--- DimStore
CREATE TABLE DimStore (
    StoreKey INT IDENTITY PRIMARY KEY,
    StoreCode VARCHAR(10),
    StoreName VARCHAR(50)
);
INSERT INTO DimStore VALUES
('S001','Colombo Store');

--- Fact Table – Market Basket
CREATE TABLE FactMarketBasket (
    DateKey DATE,
    ProductAKey VARCHAR(10),
    ProductBKey VARCHAR(10),
    StoreKey VARCHAR(10),
    ProductA_SalesQty INT,
    ProductB_SalesQty INT,
    ProductA_SalesAmt DECIMAL(10,2),
    ProductB_SalesAmt DECIMAL(10,2)
);
select * from FactMarketBasket 
drop table FactMarketBasket

--- Customer Dimension (for SCD)

CREATE TABLE DimCustomer (
    CustomerKey INT IDENTITY PRIMARY KEY,
    CustomerID INT,
    CustomerName VARCHAR(50),
    City VARCHAR(50),
    PreviousCity VARCHAR(50),
    Email VARCHAR(50),
    StartDate DATE,
    EndDate DATE,
    IsCurrent BIT
);
ALTER TABLE DimCustomer
ADD CONSTRAINT DF_DimCustomer_StartDate DEFAULT (CAST(GETDATE() AS DATE)) FOR StartDate;

ALTER TABLE DimCustomer
ADD CONSTRAINT DF_DimCustomer_IsCurrent DEFAULT (1) FOR IsCurrent;


TRUNCATE TABLE DimCustomer;


select * from Customer_Source;

select * from DimCustomer ;

UPDATE Customer_Source
SET City = 'wattala'
WHERE CustomerID = 1;



SELECT @@SERVERNAME AS ServerName;

