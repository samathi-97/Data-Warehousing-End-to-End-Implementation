IF OBJECT_ID('Customer_Raw', 'U') IS NOT NULL
    DROP TABLE Customer_Raw;
GO

CREATE TABLE Customer_Raw (
    CustomerID  INT PRIMARY KEY,
    FirstName   VARCHAR(100),
    LastName    VARCHAR(100)
);

INSERT INTO Customer_Raw (CustomerID, FirstName, LastName) VALUES
(1,  'Nishan',   'Perera'),
(2,  'Nishaan',  'Perera'),      -- typo: extra 'a'
(3,  'Nishan',   'Perea'),       -- typo in last name
(4,  'Dilani',   'Silva'),
(5,  'Dillani',  'Silva'),       -- typo: extra 'l'
(6,  'Kavindu',  'Fernando'),
(7,  'Kavindhu', 'Fernando'),    -- typo: 'dh' instead of 'd'
(8,  'Sajini',   'Jayasinghe'),
(9,  'Sajini',   'Jayasighe'),   -- typo in last name
(10, 'Tharindo', 'Bandara');     -- typo: 'o' instead of 'u'

select * from Customer_Raw;

CREATE TABLE Customer_Reference (
    RefID     INT PRIMARY KEY,
    FirstName VARCHAR(100),
    LastName  VARCHAR(100)
);

INSERT INTO Customer_Reference (RefID, FirstName, LastName) VALUES
(1, 'Nishan',   'Perera'),
(2, 'Dilani',   'Silva'),
(3, 'Kavindu',  'Fernando'),
(4, 'Sajini',   'Jayasinghe'),
(5, 'Tharindu', 'Bandara');

select * from Customer_Reference;

--- Create the Levenshtein Distance UDF
GO
CREATE FUNCTION dbo.Levenshtein (@s NVARCHAR(100), @t NVARCHAR(100))
RETURNS INT
AS
BEGIN
    DECLARE @sLen INT = LEN(@s), 
            @tLen INT = LEN(@t),
            @i INT, @j INT,
            @cost INT;

    IF @sLen = 0 RETURN @tLen;
    IF @tLen = 0 RETURN @sLen;

    DECLARE @d TABLE (i INT, j INT, cost INT);

    -- Initialize matrix
    SET @i = 0;
    WHILE @i <= @sLen
    BEGIN
        INSERT INTO @d VALUES (@i, 0, @i);
        SET @i = @i + 1;
    END

    SET @j = 1;
    WHILE @j <= @tLen
    BEGIN
        INSERT INTO @d VALUES (0, @j, @j);
        SET @j = @j + 1;
    END

    -- Fill matrix
    SET @i = 1;
    WHILE @i <= @sLen
    BEGIN
        SET @j = 1;
        WHILE @j <= @tLen
        BEGIN
            IF SUBSTRING(@s, @i, 1) = SUBSTRING(@t, @j, 1)
                SET @cost = 0;
            ELSE 
                SET @cost = 1;

            DECLARE @above INT = (SELECT cost FROM @d WHERE i = @i - 1 AND j = @j);
            DECLARE @left  INT = (SELECT cost FROM @d WHERE i = @i AND j = @j - 1);
            DECLARE @diag  INT = (SELECT cost FROM @d WHERE i = @i - 1 AND j = @j - 1);

            DECLARE @minCost INT = 
                CASE 
                    WHEN @above < @left AND @above < @diag THEN @above
                    WHEN @left < @diag THEN @left
                    ELSE @diag
                END;

            INSERT INTO @d VALUES (@i, @j, @minCost + @cost);

            SET @j = @j + 1;
        END
        SET @i = @i + 1;
    END

    RETURN (SELECT TOP 1 cost FROM @d WHERE i = @sLen AND j = @tLen);
END;
GO

--- cross join 

SELECT 
    R.CustomerID,
    R.FirstName AS RawFirstName,
    R.LastName AS RawLastName,
    M.RefID,
    M.FirstName AS RefFirstName,
    M.LastName AS RefLastName,
    dbo.Levenshtein(
        R.FirstName + ' ' + R.LastName,
        M.FirstName + ' ' + M.LastName
    ) AS NameDistance
FROM Customer_Raw R
CROSS JOIN Customer_Reference M
ORDER BY R.CustomerID, NameDistance;
--------------------------------------------------
;WITH RankedMatches AS (
    SELECT
        R.CustomerID,
        R.FirstName AS RawFirstName,
        R.LastName  AS RawLastName,
        M.RefID,
        M.FirstName AS CorrectFirstName,
        M.LastName  AS CorrectLastName,
        dbo.Levenshtein(R.FirstName + ' ' + R.LastName,
                        M.FirstName + ' ' + M.LastName) AS Distance,
        ROW_NUMBER() OVER (
            PARTITION BY R.CustomerID
            ORDER BY dbo.Levenshtein(R.FirstName + ' ' + R.LastName,
                                     M.FirstName + ' ' + M.LastName)
        ) AS rn
    FROM Customer_Raw R
    CROSS JOIN Customer_Reference M
)
SELECT
    CustomerID,
    RawFirstName,
    RawLastName,
    RefID,
    CorrectFirstName AS CleanFirstName,
    CorrectLastName  AS CleanLastName,
    Distance
INTO Customer_Clean
FROM RankedMatches
WHERE rn = 1
  AND Distance <= 3;

select * from Customer_Raw;
SELECT * FROM Customer_Clean;
select * from Customer_Reference;
   --------------
 

