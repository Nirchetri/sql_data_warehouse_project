USE SalesDataWarehouse;
GO

DECLARE @ExpectedRows int;
DECLARE @InitialFactRows int;
DECLARE @FinalFactRows int;

SELECT @ExpectedRows = COUNT(*)
FROM stg.Sales
WHERE NULLIF(LTRIM(RTRIM(CustomerID)), '') IS NOT NULL
  AND NULLIF(LTRIM(RTRIM(CustomerName)), '') IS NOT NULL
  AND NULLIF(LTRIM(RTRIM(ProductID)), '') IS NOT NULL
  AND NULLIF(LTRIM(RTRIM(ProductName)), '') IS NOT NULL
  AND NULLIF(LTRIM(RTRIM(Category)), '') IS NOT NULL
  AND Quantity > 0
  AND UnitPrice >= 0;

IF (SELECT COUNT(*) FROM dw.FactSales) <> @ExpectedRows
    THROW 51000, 'Fact row count does not match valid staging rows.', 1;

SELECT @InitialFactRows = COUNT(*) FROM dw.FactSales;
EXEC dw.LoadSales;
SELECT @FinalFactRows = COUNT(*) FROM dw.FactSales;

IF @InitialFactRows <> @FinalFactRows
    THROW 51001, 'Rerunning ETL created duplicate fact rows.', 1;

IF EXISTS
(
    SELECT SourceOrderID, SourceOrderLine
    FROM dw.FactSales
    GROUP BY SourceOrderID, SourceOrderLine
    HAVING COUNT(*) > 1
)
    THROW 51002, 'Duplicate source order lines exist in the fact table.', 1;

PRINT 'Warehouse validation passed.';
GO
