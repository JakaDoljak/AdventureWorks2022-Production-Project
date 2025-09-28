CREATE TABLE dimProduct(
ProductKey INT PRIMARY KEY identity(1,1),
ProductID INT,
Name nvarchar(50),
ProductNumber nvarchar(50),
Color nvarchar(100),
StandardCost MONEY,
ListPrice MONEY,
Size NVARCHAR(50),
Weight DECIMAL(8,2),
ProductSubcategoryID INT,
SizeUnitOfMeasureCode NVARCHAR(10),
WeightUnitOfMeasureCode NVARCHAR(10)
);

INSERT INTO dimProduct(
ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, Weight, ProductSubcategoryID, SizeUnitOfMeasureCode, WeightUnitOfMeasureCode)
SELECT
ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, Weight, ProductSubcategoryID, SizeUnitMeasureCode, WeightUnitMeasureCode
FROM AdventureWorks2022.Production.product;


CREATE TABLE dimUnitOfMeasure(
UnitMeasureID INT PRIMARY KEY IDENTITY(1,1),
UnitMeasureCode nchar(3),
Name nvarchar(50)
);

INSERT INTO dimUnitOfMeasure(
UnitMeasureCode, Name)
SELECT UnitmeasureCode, Name
FROM AdventureWorks2022.Production.UnitMeasure;

CREATE TABLE dimLocation (
LocationKey INT PRIMARY KEY IDENTITY(1,1),
LocationID INT,
Name NVARCHAR(100),
CostRate smallmoney,
Availability DECIMAL(8,2)
);

INSERT INTO dimLocation(
LocationID, Name, CostRate, Availability)
SELECT LocationID, Name,CostRate, Availability
FROM AdventureWorks2022.Production.Location;


CREATE TABLE dimDate (
DateKey INT PRIMARY KEY, -- Format: YYYYMMDD
Date DATE,
Day INT,
Month INT,
MonthName NVARCHAR(20),
Quarter INT,
Year INT
);

DECLARE @StartDate DATE = '2015-01-01';
DECLARE @EndDate DATE = '2030-12-31';

WHILE @StartDate <= @EndDate
BEGIN
    INSERT INTO DimDate (
        DateKey,
        Date,
        Day,
        Month,
        MonthName,
        Quarter,
        Year
    )
    VALUES (
        CONVERT(INT, FORMAT(@StartDate, 'yyyyMMdd')),  -- DateKey
        @StartDate,
        DAY(@StartDate),
        MONTH(@StartDate),
        DATENAME(MONTH, @StartDate),
        DATEPART(QUARTER, @StartDate),
        YEAR(@StartDate)
    );

    SET @StartDate = DATEADD(DAY, 1, @StartDate);
END;


CREATE TABLE dimProdCategory ( --include tables product.category and product.subcategory
ProductCategoryKey INT PRIMARY KEY IDENTITY(1,1),
ProductCategoryID INT,
ProductCategoryName NVARCHAR(100),
ProductSubcategoryID INT,
ProductSubcategoryName NVARCHAR(100)
);

INSERT INTO dimProdCategory (ProductCategoryID, ProductCategoryName, ProductSubcategoryID, ProductSubcategoryName)
SELECT 
pc.ProductCategoryID,
pc.Name AS ProductCategoryName,
psc.ProductSubcategoryID,
psc.Name AS ProductSubcategoryName
FROM AdventureWorks2022.Production.ProductSubcategory psc
JOIN AdventureWorks2022.Production.ProductCategory pc
    ON psc.ProductCategoryID = pc.ProductCategoryID;


CREATE TABLE dimProductDescription (
ProductDescriptionKey INT PRIMARY KEY IDENTITY(1,1),
ProductDescriptionID INT,
Description NVARCHAR(MAX),
Culture NVARCHAR(10) --language
);

INSERT INTO dimProductDescription (ProductDescriptionID, Description, Culture)
SELECT
pd.ProductDescriptionID,
pd.description,
pmc.CultureID
FROM AdventureWorks2022.Production.ProductDescription pd
JOIN AdventureWorks2022.Production.ProductModelProductDescriptionCulture pmc
on pd.ProductDescriptionID = pmc.ProductDescriptionID
WHERE CultureID = 'en'; -- only english description


CREATE TABLE FactProductInventory ( -- will use product.inventory table, it track inventory per product
InventoryKey INT PRIMARY KEY IDENTITY(1,1),
ProductKey INT,
LocationKey INT,
DateKey INT,  -- FK to DimDate 
Shelf NVARCHAR(10),
Bin TINYINT,
Quantity SMALLINT,

FOREIGN KEY (ProductKey) REFERENCES dimProduct(ProductKey),
FOREIGN KEY (LocationKey) REFERENCES dimLocation(LocationKey),
FOREIGN KEY (DateKey) REFERENCES dimDate(DateKey)
);
