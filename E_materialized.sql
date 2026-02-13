CREATE TABLE dbo.Products (
    Product  VARCHAR(20),
    [Year]   INT,
    Sale     DECIMAL(18,2)
);

INSERT INTO dbo.Products (Product, [Year], Sale) VALUES
('Prod1', 2017, 999999),
('Prod2', 2016,  99999),
('Prod3', 2018,   9999),
('Prod1', 2016, 100000),
('Prod1', 2018, 200000),
('Prod2', 2017, 150000),
('Prod2', 2018, 250000),
('Prod3', 2016,  50000),
('Prod3', 2017,  75000);

SELECT * FROM dbo.Products ORDER BY Product, [Year];

-----Build a list of years like: [2016],[2017],[2018]
DECLARE @columns NVARCHAR(MAX);
DECLARE @sql      NVARCHAR(MAX);
SELECT @columns = STRING_AGG(QUOTENAME(CAST([Year] AS VARCHAR(4))), ',')
FROM (SELECT DISTINCT [Year] FROM dbo.Products) AS Years;



-------- Build the CREATE VIEW statement with PIVOT
SET @sql = N'
DROP TABLE IF EXISTS dbo.mv_view1;

SELECT Product, ' + @columns + N'
INTO dbo.mv_view1
FROM
(
    SELECT Product, [Year], Sale
    FROM dbo.Products
) AS SourceData
PIVOT
(
    SUM(Sale) FOR [Year] IN (' + @columns + N')
) AS PivotTable;
';


-- 4) Actually create the view
EXEC sp_executesql @sql;

---- Quary the view ----------------
SELECT * FROM dbo.mv_view1;


----- test with new data -----------

INSERT INTO dbo.Products (Product, [Year], Sale)
VALUES ('Prod1', 2019, 123456);

--------Summary for the Hierarchy-------

CREATE TABLE ProductSales (
    ProductType    VARCHAR(50),
    ProductCat     VARCHAR(50),
    Product        VARCHAR(50),
    Year           INT,
    SalesAmount    DECIMAL(18,2)
);

INSERT INTO ProductSales (ProductType, ProductCat, Product, Year, SalesAmount)
VALUES
('Electronics', 'Mobile Phones', 'iPhone 14', 2016, 120000.50),
('Electronics', 'Mobile Phones', 'iPhone 14', 2017, 135000.00),
('Electronics', 'Mobile Phones', 'iPhone 14', 2018, 150000.75),
('Electronics', 'Mobile Phones', 'Samsung Galaxy S22', 2016, 95000.00),
('Electronics', 'Mobile Phones', 'Samsung Galaxy S22', 2017, 98000.00),
('Electronics', 'Mobile Phones', 'Samsung Galaxy S22', 2018, 102000.00),
('Electronics', 'Laptops', 'Dell XPS 13', 2017, 185000.00),
('Electronics', 'Laptops', 'Dell XPS 13', 2018, 189000.00),
('Electronics', 'Laptops', 'MacBook Air M2', 2016, 210000.75),
('Electronics', 'Laptops', 'MacBook Air M2', 2018, 220500.00),
('Home Appliances', 'Refrigerators', 'LG Double Door 260L', 2016, 76000.00),
('Home Appliances', 'Refrigerators', 'LG Double Door 260L', 2017, 80000.00),
('Home Appliances', 'Refrigerators', 'Samsung 275L Inverter', 2016, 82000.50),
('Home Appliances', 'Refrigerators', 'Samsung 275L Inverter', 2018, 90000.00),
('Furniture', 'Chairs', 'Ergonomic Office Chair', 2016, 23000.00),
('Furniture', 'Chairs', 'Ergonomic Office Chair', 2017, 24500.00),
('Furniture', 'Chairs', 'Ergonomic Office Chair', 2018, 26000.00),
('Furniture', 'Chairs', 'Executive Mesh Chair', 2017, 27000.00),
('Furniture', 'Chairs', 'Executive Mesh Chair', 2018, 29000.00),
('Furniture', 'Tables', 'Wooden Dining Table 6-Seater', 2016, 45000.75),
('Furniture', 'Tables', 'Wooden Dining Table 6-Seater', 2018, 48000.00),
('Furniture', 'Tables', 'Office Workstation Table', 2017, 38000.00),
('Furniture', 'Tables', 'Office Workstation Table', 2018, 40000.00);

select * from ProductSales;

---------- 03 -------------------------------------------------------------
SELECT
    ProductType,
    ProductCat,
    Product,
    SUM(SalesAmount) AS TotalSales
FROM ProductSales
GROUP BY ProductType, ProductCat, Product;
-------------- 04 -------------------------------------------------------------
SELECT
    ProductType,
    ProductCat,
    Product,
    SUM(SalesAmount) AS TotalSales
FROM ProductSales
GROUP BY ROLLUP (ProductType, ProductCat, Product);

------------- 05 ------------------------------------------------------------

CREATE TABLE Employees (
    Id         INT,
    Name       VARCHAR(50),
    ManagerId  INT NULL
);

INSERT INTO Employees VALUES (1,'Silva' , 0);
INSERT INTO Employees VALUES (2,'Perera' , 1);
INSERT INTO Employees VALUES (3,'Sandun' , 1);
INSERT INTO Employees VALUES (4,'Mathan' , 2);
INSERT INTO Employees VALUES (5,'Abdul' , 2);
INSERT INTO Employees VALUES (6,'Mihindu' , 3);

SELECT
    e.Name AS [Employee Name],
    m.Name AS [Manager Name]
FROM Employees AS e
JOIN Employees AS m
    ON e.ManagerId = m.Id
ORDER BY e.Name;
