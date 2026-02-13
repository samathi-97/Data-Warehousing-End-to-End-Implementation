-- database creation
CREATE DATABASE ABC_Vendor_OLTP;

GO
-- Schema Creation
USE ABC_Vendor_OLTP;
GO

CREATE SCHEMA oltp;
GO

--- Vendor
CREATE TABLE oltp.Vendor (
  Vendor_ID INT IDENTITY(1,1) PRIMARY KEY,
  Vendor_Name VARCHAR(200) NOT NULL,
  Is_Approved_Vendor BIT NOT NULL,
  Lead_Time_Days INT NULL
);
GO

INSERT INTO oltp.Vendor (Vendor_Name, Is_Approved_Vendor, Lead_Time_Days)
VALUES
('John Keells Logistics (JKL)', 1, 5),
('ACL Cables PLC', 1, 10),
('Kelani Cables PLC', 1, 12),
('Hayleys Agriculture', 1, 7),
('Ceylon Petroleum Corporation (CPC)', 1, 3),
('Ceylon Electricity Board (CEB) Supplies', 1, 14),
('Lanka IOC', 0, 4),
('Singer (Sri Lanka) PLC', 0, 9),
('Abans PLC', 1, 8),
('Atlas Axillia Co. (Pvt) Ltd', 1, 6);
GO

INSERT INTO oltp.Vendor (Vendor_Name, Is_Approved_Vendor, Lead_Time_Days)
VALUES
('Singer', 1, 5),
('Arpico super', 1, 10);
GO

SELECT * FROM oltp.Vendor ORDER BY Vendor_ID;

--- Location

CREATE TABLE oltp.Location (
  Location_ID INT IDENTITY(1,1) PRIMARY KEY,
  Location_Name VARCHAR(200) NOT NULL,
  Address VARCHAR(300)
);
GO

INSERT INTO oltp.Location (Location_Name, Address)
VALUES
('Head Office – Colombo', 'No. 100, Galle Road, Colombo 03'),
('Colombo Warehouse', 'Orugodawatta, Colombo 09'),
('Gampaha Branch', 'Yakkala Road, Gampaha'),
('Kandy Branch', 'Peradeniya Road, Kandy'),
('Kurunegala Branch', 'Negombo Road, Kurunegala'),
('Galle Branch', 'Wakwella Road, Galle'),
('Matara Branch', 'Akuressa Road, Matara'),
('Anuradhapura Branch', 'New Town, Anuradhapura'),
('Jaffna Branch', 'Hospital Road, Jaffna'),
('Ratnapura Branch', 'Main Street, Ratnapura');
GO

SELECT * FROM oltp.Location ORDER BY Location_ID;

--- Employee

CREATE TABLE oltp.Employee (
  Employee_ID INT IDENTITY(1,1) PRIMARY KEY,
  Employee_Name VARCHAR(200) NOT NULL,
  Role VARCHAR(100),
  Department VARCHAR(100),
  Status VARCHAR(50)
);
GO

INSERT INTO oltp.Employee (Employee_Name, Role, Department, Status)
VALUES
('Nimal Perera', 'Procurement Officer', 'Procurement', 'Active'),
('Kamal Fernando', 'Senior Buyer', 'Procurement', 'Active'),
('Saman Jayasinghe', 'Procurement Manager', 'Procurement', 'Active'),
('Tharindu Silva', 'Stores Officer', 'Stores', 'Active'),
('Lakshmi Wijeratne', 'Quality Inspector', 'Quality Assurance', 'Active'),
('Ruwan Dias', 'Warehouse Supervisor', 'Operations', 'Active'),
('Ishara Gunasekara', 'Finance Officer', 'Finance', 'Active'),
('Dilani Abeysekera', 'Accounts Executive', 'Finance', 'Active'),
('Chamara Wickramasinghe', 'Branch Administrator', 'Administration', 'Active'),
('Pradeep Kumara', 'Quality Inspector', 'Quality Assurance', 'Active');
GO

SELECT * FROM oltp.Employee ORDER BY Employee_ID;

--- Product

CREATE TABLE oltp.Product (
  Product_ID INT IDENTITY(1,1) PRIMARY KEY,
  Product_Name VARCHAR(200) NOT NULL,
  Unit_Of_Measure VARCHAR(50) NOT NULL,
  Is_Active BIT NOT NULL
);
GO

INSERT INTO oltp.Product (Product_Name, Unit_Of_Measure, Is_Active)
VALUES
('Cement – OPC 50kg', 'Bag', 1),
('Steel Rods 12mm', 'Kg', 1),
('Electrical Cable 2.5mm', 'Meter', 1),
('Diesel Fuel', 'Liter', 1),
('Office Paper A4', 'Ream', 1),
('Printer Toner Cartridge', 'Each', 1),
('Safety Helmets', 'Each', 1),
('Cleaning Chemicals', 'Liter', 1),
('LED Light Bulbs 18W', 'Each', 1),
('Water Pump 1HP', 'Each', 1);
GO

SELECT * FROM oltp.Product ORDER BY Product_ID;

--- Approved_Supplier

CREATE TABLE oltp.Approved_Supplier (
  Approved_ID INT IDENTITY(1,1) PRIMARY KEY,
  Vendor_ID INT NOT NULL,
  Product_ID INT NOT NULL,
  Approval_Type VARCHAR(50) NOT NULL,
  Effective_From DATE NOT NULL,
  Effective_To DATE NULL,
  CONSTRAINT FK_ApprovedSupplier_Vendor
      FOREIGN KEY (Vendor_ID) REFERENCES oltp.Vendor(Vendor_ID),
  CONSTRAINT FK_ApprovedSupplier_Product
      FOREIGN KEY (Product_ID) REFERENCES oltp.Product(Product_ID)
);
GO

INSERT INTO oltp.Approved_Supplier
(Vendor_ID, Product_ID, Approval_Type, Effective_From, Effective_To)
VALUES
(1, 3, 'Preferred', '2024-01-01', NULL),   -- JKL → Electrical Cable
(2, 2, 'Preferred', '2024-01-01', NULL),   -- ACL → Steel Rods
(3, 3, 'Approved',  '2024-01-01', NULL),   -- Kelani → Electrical Cable
(4, 1, 'Approved',  '2024-01-01', NULL),   -- Hayleys → Cement
(5, 4, 'Strategic', '2024-01-01', NULL),   -- CPC → Diesel
(6, 9, 'Approved',  '2024-01-01', NULL),   -- CEB → LED Bulbs
(9, 5, 'Approved',  '2024-01-01', NULL),   -- Abans → A4 Paper
(10,7, 'Approved',  '2024-01-01', NULL),   -- Atlas → Safety Helmets
(1, 8, 'Approved',  '2024-06-01', NULL),   -- JKL → Cleaning Chemicals
(4,10, 'Approved',  '2024-01-01', NULL);   -- Hayleys → Water Pump
GO

SELECT * FROM oltp.Approved_Supplier ORDER BY Approved_ID;

--- Supplier_Contract

CREATE TABLE oltp.Supplier_Contract (
  Price_Agreement_ID INT IDENTITY(1,1) PRIMARY KEY,
  Vendor_ID INT NOT NULL,
  Product_ID INT NOT NULL,
  Unit_Price DECIMAL(18,4) NOT NULL,
  Currency VARCHAR(10) NOT NULL,
  Price_Basis_UOM VARCHAR(50) NOT NULL,
  Valid_From DATE NOT NULL,
  Valid_To DATE NULL,
  CONSTRAINT FK_Contract_Vendor
      FOREIGN KEY (Vendor_ID) REFERENCES oltp.Vendor(Vendor_ID),
  CONSTRAINT FK_Contract_Product
      FOREIGN KEY (Product_ID) REFERENCES oltp.Product(Product_ID)
);
GO

INSERT INTO oltp.Supplier_Contract
(Vendor_ID, Product_ID, Unit_Price, Currency, Price_Basis_UOM, Valid_From, Valid_To)
VALUES
(4, 1, 1850.0000, 'LKR', 'Bag',   '2024-01-01', NULL),  -- Hayleys → Cement (Bag)
(2, 2, 1280.0000, 'LKR', 'Kg',    '2024-01-01', NULL),  -- ACL → Steel Rods (Kg)
(3, 3,   95.0000, 'LKR', 'Meter', '2024-01-01', NULL),  -- Kelani → Cable (Meter)
(1, 3,   98.0000, 'LKR', 'Meter', '2024-01-01', NULL),  -- JKL → Cable (Meter)
(5, 4,  325.0000, 'LKR', 'Liter', '2024-01-01', NULL),  -- CPC → Diesel (Liter)
(9, 5, 1650.0000, 'LKR', 'Ream',  '2024-01-01', NULL),  -- Abans → A4 Paper (Ream)
(10,7,  780.0000, 'LKR', 'Each',  '2024-01-01', NULL),  -- Atlas → Safety Helmets
(6, 9,  920.0000, 'LKR', 'Each',  '2024-01-01', NULL),  -- CEB → LED Bulb
(1, 8,  690.0000, 'LKR', 'Liter', '2024-06-01', NULL),  -- JKL → Cleaning Chemicals
(4,10, 24500.0000,'LKR', 'Each',  '2024-01-01', NULL);  -- Hayleys → Water Pump
GO

SELECT * FROM oltp.Supplier_Contract ORDER BY Price_Agreement_ID;

--- .Purchase_Order

CREATE TABLE oltp.Purchase_Order (
  PO_ID INT IDENTITY(1,1) PRIMARY KEY,
  PO_Date DATE NOT NULL,
  Vendor_ID INT NOT NULL,
  Org_Loc_ID INT NOT NULL,
  Emp_ID INT NOT NULL,
  Currency VARCHAR(10) NOT NULL,
  Status VARCHAR(50) NOT NULL,
  CONSTRAINT FK_PO_Vendor  FOREIGN KEY (Vendor_ID) REFERENCES oltp.Vendor(Vendor_ID),
  CONSTRAINT FK_PO_Loc     FOREIGN KEY (Org_Loc_ID) REFERENCES oltp.Location(Location_ID),
  CONSTRAINT FK_PO_Emp     FOREIGN KEY (Emp_ID) REFERENCES oltp.Employee(Employee_ID)
);
GO

INSERT INTO oltp.Purchase_Order (PO_Date, Vendor_ID, Org_Loc_ID, Emp_ID, Currency, Status)
VALUES
('2024-07-01', 4,  1, 1, 'LKR', 'Approved'),     -- HO → Hayleys
('2024-07-02', 2,  2, 2, 'LKR', 'Approved'),     -- Colombo WH → ACL
('2024-07-03', 5,  2, 3, 'LKR', 'Approved'),     -- Colombo WH → CPC
('2024-07-05', 1,  3, 1, 'LKR', 'Approved'),     -- Gampaha → JKL
('2024-07-06', 10, 4, 2, 'LKR', 'Approved'),     -- Kandy → Atlas
('2024-07-08', 9,  5, 7, 'LKR', 'Approved'),     -- Kurunegala → Abans
('2024-07-10', 6,  6, 2, 'LKR', 'Approved'),     -- Galle → CEB Supplies
('2024-07-12', 7,  7, 1, 'LKR', 'Approved'),     -- Matara → Lanka IOC (not-approved vendor)
('2024-07-15', 8,  8, 3, 'LKR', 'Pending'),      -- Anuradhapura → Singer (not-approved vendor)
('2024-07-18', 3,  9, 2, 'LKR', 'Closed');       -- Jaffna → Kelani
GO

SELECT * FROM oltp.Purchase_Order ORDER BY PO_ID;

--- Purchase_Order_Detail

CREATE TABLE oltp.Purchase_Order_Detail (
  PO_Line_ID INT IDENTITY(1,1) PRIMARY KEY,
  PO_ID INT NOT NULL,
  Line_No INT NOT NULL,
  Product_ID INT NOT NULL,
  Ordered_Qty DECIMAL(18,4) NOT NULL,
  Unit_Price DECIMAL(18,4) NOT NULL,
  Currency VARCHAR(10) NOT NULL,
  Promised_Delivery_Date DATE NULL,
  Status VARCHAR(50) NOT NULL,
  CONSTRAINT FK_POL_PO      FOREIGN KEY (PO_ID) REFERENCES oltp.Purchase_Order(PO_ID),
  CONSTRAINT FK_POL_Product FOREIGN KEY (Product_ID) REFERENCES oltp.Product(Product_ID),
  CONSTRAINT UQ_OLTP_POLine UNIQUE (PO_ID, Line_No)
);
GO

INSERT INTO oltp.Purchase_Order_Detail
(PO_ID, Line_No, Product_ID, Ordered_Qty, Unit_Price, Currency, Promised_Delivery_Date, Status)
VALUES
-- PO 1 (Hayleys, HO)
(1, 1, 1, 120, 1850.00, 'LKR', '2024-07-08', 'Open'),       -- Cement @ contract
(1, 2,10,   2, 25500.00,'LKR', '2024-07-12', 'Open'),       -- Water Pump above contract (24500)

-- PO 2 (ACL, Colombo WH)
(2, 1, 2, 500, 1280.00, 'LKR', '2024-07-15', 'Open'),       -- Steel @ contract
(2, 2, 7,  50,  820.00, 'LKR', '2024-07-12', 'Open'),       -- Helmets (not in ACL contract/approval) -> maverick by product

-- PO 3 (CPC, Colombo WH)
(3, 1, 4, 800, 330.00,  'LKR', '2024-07-06', 'Open'),       -- Diesel above contract (325)

-- PO 4 (JKL, Gampaha)
(4, 1, 3,1500,  98.00,  'LKR', '2024-07-11', 'Open'),       -- Cable @ JKL contract
(4, 2, 8, 200, 710.00,  'LKR', '2024-07-14', 'Open'),       -- Cleaning chemicals above contract (690)

-- PO 5 (Atlas, Kandy)
(5, 1, 7,  80, 780.00,  'LKR', '2024-07-13', 'Open'),       -- Helmets @ contract
(5, 2, 5,  30,1650.00,  'LKR', '2024-07-14', 'Open'),       -- Paper (not Atlas contract/approval) -> maverick by product

-- PO 6 (Abans, Kurunegala)
(6, 1, 5, 120,1700.00,  'LKR', '2024-07-18', 'Open'),       -- Paper above contract (1650)
(6, 2, 6,  10,14500.00, 'LKR', '2024-07-20', 'Open'),       -- Toner (no contract in sample) -> variance unknown

-- PO 7 (CEB Supplies, Galle)
(7, 1, 9, 200, 920.00,  'LKR', '2024-07-16', 'Open'),       -- LED @ contract
(7, 2, 3, 600,  96.00,  'LKR', '2024-07-17', 'Open'),       -- Cable (not CEB approval) -> maverick by product

-- PO 8 (Lanka IOC, Matara) - not-approved vendor (maverick vendor)
(8, 1, 4, 500, 335.00,  'LKR', '2024-07-10', 'Open'),       -- Diesel from unapproved vendor
(8, 2, 8, 100, 720.00,  'LKR', '2024-07-12', 'Open'),       -- Cleaning chemicals from unapproved vendor

-- PO 9 (Singer, Anuradhapura) - pending, not-approved vendor
(9, 1, 6,   6,15000.00, 'LKR', '2024-07-25', 'Open'),       -- Toner from unapproved vendor
(9, 2, 9,  50, 980.00,  'LKR', '2024-07-26', 'Open'),       -- LED above contract and wrong vendor

-- PO 10 (Kelani, Jaffna)
(10,1, 3,1000,  95.00,  'LKR', '2024-07-22', 'Closed');     -- Cable @ contract
GO

SELECT * FROM oltp.Purchase_Order_Detail ORDER BY PO_Line_ID;

--- Receipt_Line

CREATE TABLE oltp.Receipt_Line (
  Receipt_Line_ID INT IDENTITY(1,1) PRIMARY KEY,
  PO_Line_ID INT NOT NULL,
  Org_Loc_ID INT NOT NULL,
  Line_Receipt_Date DATE NOT NULL,
  Received_Qty DECIMAL(18,4) NOT NULL,
  Inspected_Qty DECIMAL(18,4) NOT NULL,
  Accepted_Qty DECIMAL(18,4) NOT NULL,
  Rejected_Qty DECIMAL(18,4) NOT NULL,
  Inspector_ID INT NULL,
  CONSTRAINT FK_Receipt_POLine FOREIGN KEY (PO_Line_ID) REFERENCES oltp.Purchase_Order_Detail(PO_Line_ID),
  CONSTRAINT FK_Receipt_Loc    FOREIGN KEY (Org_Loc_ID) REFERENCES oltp.Location(Location_ID),
  CONSTRAINT FK_Receipt_Inspector FOREIGN KEY (Inspector_ID) REFERENCES oltp.Employee(Employee_ID),
  CONSTRAINT CK_Receipt_QtyCheck CHECK (
      Received_Qty >= 0 AND Inspected_Qty >= 0 AND Accepted_Qty >= 0 AND Rejected_Qty >= 0
      AND Inspected_Qty <= Received_Qty
      AND Accepted_Qty + Rejected_Qty = Inspected_Qty
  )
);
GO

INSERT INTO oltp.Receipt_Line
(PO_Line_ID, Org_Loc_ID, Line_Receipt_Date, Received_Qty, Inspected_Qty, Accepted_Qty, Rejected_Qty, Inspector_ID)
VALUES
-- PO1 Line1 Cement (PO_Line_ID 1): partial, final late
(1, 1, '2024-07-08', 70, 70, 68, 2, 5),   -- on promised date, small rejection
(1, 1, '2024-07-10', 50, 50, 49, 1, 10),  -- late (promised 2024-07-08)

-- PO1 Line2 Pump (PO_Line_ID 2): on-time, no rejection
(2, 1, '2024-07-12', 2,  2,  2, 0, 5),

-- PO2 Line1 Steel (PO_Line_ID 3): late, some rejection
(3, 2, '2024-07-18', 500, 500, 490, 10, 10), -- promised 2024-07-15 (late)

-- PO3 Line1 Diesel (PO_Line_ID 5): on-time
(5, 2, '2024-07-06', 800, 100, 100, 0, 5),   -- inspected sample 100 only

-- PO4 Line1 Cable (PO_Line_ID 6): partial deliveries, second late
(6, 3, '2024-07-11', 900, 200, 198, 2, 10),  -- on-time
(6, 3, '2024-07-13', 600, 200, 200, 0, 5),   -- late (promised 2024-07-11)

-- PO4 Line2 Cleaning chemicals (PO_Line_ID 7): on-time with rejection
(7, 3, '2024-07-14', 200, 200, 190, 10, 10),

-- PO5 Line1 Helmets (PO_Line_ID 8): on-time
(8, 4, '2024-07-13', 80, 80, 80, 0, 5),

-- PO6 Line1 Paper (PO_Line_ID 10): on-time
(10,5, '2024-07-18', 120, 60, 60, 0, 10),    -- inspected sample 60

-- PO7 Line1 LED bulbs (PO_Line_ID 12): late + rejections
(12,6, '2024-07-20', 200, 200, 185, 15, 5),  -- promised 2024-07-16 (late)

-- PO8 Line1 Diesel from Lanka IOC (PO_Line_ID 14): partial only, unfinished (still open)
(14,7, '2024-07-11', 300, 100, 98, 2, 10),   -- promised 2024-07-10 (late), not fully received

-- PO9 Line1 Toner (PO_Line_ID 16): not received yet -> no receipt (unfinished)  [intentionally none]

-- PO10 Line1 Cable (PO_Line_ID 18): on-time
(18,9, '2024-07-22', 1000, 300, 300, 0, 5);
GO

SELECT * FROM oltp.Receipt_Line ORDER BY Receipt_Line_ID;

--- DW database

CREATE DATABASE ABC_Vendor_DW;
GO

USE ABC_Vendor_DW;
GO

-- Schema
USE ABC_Vendor_DW;
GO

--- date 

CREATE TABLE dw.DimDate (
    DateKey INT NOT NULL PRIMARY KEY,      -- YYYYMMDD
    FullDate DATE NOT NULL UNIQUE,
    [Year] INT NOT NULL,
    [Month] INT NOT NULL,
    [Quarter] INT NOT NULL
);
GO

--- vendor

CREATE TABLE dw.DimVendor (
    VendorKey INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Vendor_ID INT NOT NULL,                 -- business key from OLTP
    Vendor_Name VARCHAR(200) NOT NULL,
    Is_Approved_Vendor BIT NOT NULL,
    Lead_Time_Days INT NULL,
    RowEffectiveFrom DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
GO
CREATE UNIQUE INDEX UX_DimVendor_BK ON dw.DimVendor(Vendor_ID);
GO

SELECT * FROM dw.DimVendor;

--- product

CREATE TABLE dw.DimProduct (
    ProductKey INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Product_ID INT NOT NULL,                 -- business key from OLTP
    Product_Name VARCHAR(200) NOT NULL,
    Unit_Of_Measure VARCHAR(50) NOT NULL,
    Is_Active BIT NOT NULL,
    RowEffectiveFrom DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
GO

-- Prevent duplicates + speed SSIS Lookup
CREATE UNIQUE INDEX UX_DimProduct_BK
ON dw.DimProduct(Product_ID);
GO

SELECT * FROM dw.DimProduct;

--- Location

CREATE TABLE dw.DimLocation (
    LocationKey INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Location_ID INT NOT NULL,                -- business key from OLTP
    Location_Name VARCHAR(200) NOT NULL,
    Address VARCHAR(300) NULL,
    RowEffectiveFrom DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
GO

-- Prevent duplicates + speed SSIS Lookup
CREATE UNIQUE INDEX UX_DimLocation_BK
ON dw.DimLocation(Location_ID);
GO

SELECT * FROM dw.DimLocation;


--- Employee

CREATE TABLE dw.DimEmployee (
    EmployeeKey INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Employee_ID INT NOT NULL,                -- business key from OLTP
    Employee_Name VARCHAR(200) NOT NULL,
    Department VARCHAR(100) NULL,
    Role VARCHAR(100) NULL,
    Status VARCHAR(50) NULL,
    RowEffectiveFrom DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
GO

CREATE UNIQUE INDEX UX_DimEmployee_BK
ON dw.DimEmployee(Employee_ID);
GO

SELECT * FROM dw.DimEmployee;

-- fact table 

CREATE TABLE dw.Fact_PurchaseLine (
    FactKey BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,

    -- Date foreign keys
    DateKey_Order   INT NOT NULL,
    DateKey_Promise INT NULL,
    DateKey_Receipt INT NULL,

    -- Dimension surrogate keys
    VendorKey INT NOT NULL,
    ProductKey INT NOT NULL,
    LocationKey INT NOT NULL,
    EmployeeKey_Buyer INT NOT NULL,

    -- Degenerate order identifiers
    PO_ID INT NOT NULL,
    PO_Line_ID INT NOT NULL,
    Line_No INT NOT NULL,
    Currency VARCHAR(10) NOT NULL,
    PO_Status VARCHAR(50) NULL,
    Line_Status VARCHAR(50) NULL,

    -- Measures
    Ordered_Qty DECIMAL(18,4) NOT NULL,
    Unit_Price  DECIMAL(18,4) NOT NULL,
    Ordered_Amount AS (Ordered_Qty * Unit_Price) PERSISTED,

    Received_Qty_Total  DECIMAL(18,4) NULL,
    Inspected_Qty_Total DECIMAL(18,4) NULL,
    Accepted_Qty_Total  DECIMAL(18,4) NULL,
    Rejected_Qty_Total  DECIMAL(18,4) NULL,

    IsDelayed BIT NULL,
    DaysLate INT NULL,
    IsFullyReceived BIT NULL
);
GO
ALTER TABLE dw.Fact_PurchaseLine
ADD CONSTRAINT FK_Fact_Date_Order
FOREIGN KEY (DateKey_Order) REFERENCES dw.DimDate(DateKey);

ALTER TABLE dw.Fact_PurchaseLine
ADD CONSTRAINT FK_Fact_Date_Promise
FOREIGN KEY (DateKey_Promise) REFERENCES dw.DimDate(DateKey);

ALTER TABLE dw.Fact_PurchaseLine
ADD CONSTRAINT FK_Fact_Date_Receipt
FOREIGN KEY (DateKey_Receipt) REFERENCES dw.DimDate(DateKey);

ALTER TABLE dw.Fact_PurchaseLine
ADD CONSTRAINT FK_Fact_Vendor
FOREIGN KEY (VendorKey) REFERENCES dw.DimVendor(VendorKey);

ALTER TABLE dw.Fact_PurchaseLine
ADD CONSTRAINT FK_Fact_Product
FOREIGN KEY (ProductKey) REFERENCES dw.DimProduct(ProductKey);

ALTER TABLE dw.Fact_PurchaseLine
ADD CONSTRAINT FK_Fact_Location
FOREIGN KEY (LocationKey) REFERENCES dw.DimLocation(LocationKey);

ALTER TABLE dw.Fact_PurchaseLine
ADD CONSTRAINT FK_Fact_Employee
FOREIGN KEY (EmployeeKey_Buyer) REFERENCES dw.DimEmployee(EmployeeKey);
GO

CREATE UNIQUE INDEX UX_Fact_POLineID ON dw.Fact_PurchaseLine(PO_Line_ID);

-- Common reporting filters
CREATE INDEX IX_Fact_Product_OrderDate  ON dw.Fact_PurchaseLine(ProductKey, DateKey_Order);
CREATE INDEX IX_Fact_Vendor_OrderDate   ON dw.Fact_PurchaseLine(VendorKey, DateKey_Order);
CREATE INDEX IX_Fact_Location_OrderDate ON dw.Fact_PurchaseLine(LocationKey, DateKey_Order);

-- Analytics speed 
--- CREATE NONCLUSTERED COLUMNSTORE INDEX NCCI_Fact_PurchaseLine
--- ON dw.Fact_PurchaseLine;
GO

 
SELECT * FROM dw.Fact_PurchaseLine;
  
--- TRUNCATE TABLE dw.Fact_PurchaseLine;
--- DROP TABLE IF EXISTS dw.Fact_PurchaseLine;
GO
---- dimDate Script----------------------------------------------------------

DECLARE @StartDate DATE = '2024-01-01';
DECLARE @EndDate   DATE = '2025-12-31';


---TRUNCATE TABLE dw.DimDate;

DECLARE @StartDate2 DATE = '2024-01-01';
DECLARE @EndDate2   DATE = '2025-12-31';

;WITH d AS (
    SELECT @StartDate2 AS FullDate
    UNION ALL
    SELECT DATEADD(DAY, 1, FullDate)
    FROM d
    WHERE FullDate < @EndDate2
)
INSERT INTO dw.DimDate (DateKey, FullDate, [Year], [Month], [Quarter])
SELECT
    CONVERT(INT, CONVERT(CHAR(8), FullDate, 112)) AS DateKey,
    FullDate,
    YEAR(FullDate)  AS [Year],
    MONTH(FullDate) AS [Month],
    DATEPART(QUARTER, FullDate) AS [Quarter]
FROM d
OPTION (MAXRECURSION 0);

SELECT COUNT(*) AS DimDateRows, MIN(FullDate) AS MinDate, MAX(FullDate) AS MaxDate
FROM dw.DimDate;

Select * from dw.DimDate;

SELECT COUNT(*) AS RowsInFact
FROM dw.Fact_PurchaseLine;

-------------------- section D - CDC -------------------------------------


USE ABC_Vendor_DW;
GO

EXEC sys.sp_cdc_enable_db;
GO

SELECT name, is_cdc_enabled
FROM sys.databases
WHERE name = 'ABC_Vendor_DW';
GO

USE ABC_Vendor_DW;
GO

EXEC sys.sp_cdc_enable_table
    @source_schema = N'dw',
    @source_name   = N'DimVendor',
    @role_name     = NULL;   -- NULL = any user can query CDC tables
GO

SELECT s.name AS schema_name, t.name AS table_name, t.is_tracked_by_cdc
FROM sys.tables t
JOIN sys.schemas s ON t.schema_id = s.schema_id
WHERE t.is_tracked_by_cdc = 1;
GO

INSERT INTO dw.DimVendor (Vendor_ID, Vendor_Name, Is_Approved_Vendor, Lead_Time_Days)
VALUES (3002, 'CDC Test Vendor 2', 1, 7);

UPDATE dw.DimVendor
SET Lead_Time_Days = 8
WHERE Vendor_Name = 'EcoHardware Traders';

SELECT *
FROM cdc.dw_DimVendor_CT;

--- q 2 ---

CREATE TABLE dw.DimProduct_Audit (
    Audit_ID INT IDENTITY PRIMARY KEY,
    ProductKey INT,
    Product_ID INT,
    Product_Name VARCHAR(200),
    Unit_Of_Measure VARCHAR(50),
    Operation_Type VARCHAR(10),     -- INSERT, UPDATE, DELETE
    Change_Timestamp DATETIME DEFAULT GETDATE(),
    Changed_By SYSNAME NULL         
);
GO
-------------------INSERT -----------------------
CREATE TRIGGER dw.trg_DimProduct_Insert
ON dw.DimProduct
AFTER INSERT
AS
BEGIN
    INSERT INTO dw.DimProduct_Audit (ProductKey, Product_ID, Product_Name, Unit_Of_Measure, Operation_Type, Changed_By)
    SELECT 
        i.ProductKey,
        i.Product_ID,
        i.Product_Name,
        i.Unit_Of_Measure,
        'INSERT',
        SUSER_SNAME()
    FROM inserted i;
END;
GO
------------- update --------------------
CREATE TRIGGER dw.trg_DimProduct_Update
ON dw.DimProduct
AFTER UPDATE
AS
BEGIN
    INSERT INTO dw.DimProduct_Audit (ProductKey, Product_ID, Product_Name, Unit_Of_Measure, Operation_Type, Changed_By)
    SELECT 
        i.ProductKey,
        i.Product_ID,
        i.Product_Name,
        i.Unit_Of_Measure,
        'UPDATE',
        SUSER_SNAME()
    FROM inserted i;
END;
GO

INSERT INTO dw.DimProduct (Product_ID, Product_Name, Unit_Of_Measure)
VALUES (2001, 'Stapler', 'Unit');

UPDATE dw.DimProduct
SET Product_Name = 'Office Table'
WHERE Product_ID = 4;


SELECT * FROM dw.DimProduct;
SELECT * FROM dw.DimProduct_Audit;


-------------------- section F -------------------------------------------
SELECT DB_NAME() AS CurrentDB;
;

CREATE TABLE Customer_Dim_Azure (
    CustomerKey INT,
    CustomerID INT,
    CustomerName VARCHAR(100),
    Address VARCHAR(200),
    Email VARCHAR(100),
    StartDate DATE,
    EndDate DATE,
    IsCurrent BIT
);

SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME = 'Customer_Dim_Azure';

SELECT * FROM dbo.ExecutiveEmployee;
--- DELETE FROM dbo.ExecutiveEmployee;
SELECT * FROM dbo.Employee; 

SELECT * FROM dbo.NonExecutiveEmployee;
--- DELETE FROM dbo.NonExecutiveEmployee;

---------------------------------------------------------------------


IF OBJECT_ID('dbo.DimVendor_Azure', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.DimVendor_Azure (
        VendorKey INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        Vendor_ID INT NOT NULL,
        Vendor_Name VARCHAR(200) NOT NULL,
        Is_Approved_Vendor BIT NOT NULL,
        Lead_Time_Days INT NULL,
        RowEffectiveFrom DATETIME2 NOT NULL
    );
END;
GO

SELECT * from dbo.DimVendor_Azure


IF OBJECT_ID('dbo.Employee', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Employee (
        EmpID INT NOT NULL PRIMARY KEY,
        FullName VARCHAR(200) NOT NULL,
        JobTitle VARCHAR(200) NOT NULL,
        Department VARCHAR(100) NULL,
        IsExecutive BIT NOT NULL,
        HireDate DATE NULL,
        BasicSalary DECIMAL(12,2) NULL
    );
END;
GO

IF OBJECT_ID('dbo.ExecutiveEmployee', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.ExecutiveEmployee (
        EmpID INT NOT NULL PRIMARY KEY,
        FullName VARCHAR(200) NOT NULL,
        JobTitle VARCHAR(200) NOT NULL,
        Department VARCHAR(100) NULL,
        IsExecutive BIT NOT NULL,
        HireDate DATE NULL,
        BasicSalary DECIMAL(12,2) NULL
    );
END;
GO
