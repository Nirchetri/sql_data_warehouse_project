USE SalesDataWarehouse;
GO

CREATE OR ALTER PROCEDURE dw.LoadSales
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            SourceOrderID,
            SourceOrderLine,
            OrderDate,
            CustomerID,
            CustomerName,
            CustomerEmail,
            ProductID,
            ProductName,
            Category,
            Quantity,
            UnitPrice
        INTO #ValidSales
        FROM stg.Sales
        WHERE NULLIF(LTRIM(RTRIM(CustomerID)), '') IS NOT NULL
          AND NULLIF(LTRIM(RTRIM(CustomerName)), '') IS NOT NULL
          AND NULLIF(LTRIM(RTRIM(ProductID)), '') IS NOT NULL
          AND NULLIF(LTRIM(RTRIM(ProductName)), '') IS NOT NULL
          AND NULLIF(LTRIM(RTRIM(Category)), '') IS NOT NULL
          AND Quantity > 0
          AND UnitPrice >= 0;

        ;WITH ValidSales AS
        (
            SELECT *
            FROM #ValidSales
        ),
        LatestCustomer AS
        (
            SELECT *, ROW_NUMBER() OVER
                (PARTITION BY CustomerID ORDER BY OrderDate DESC, SourceOrderID DESC, SourceOrderLine DESC) AS RowNum
            FROM ValidSales
        )
        UPDATE customer
        SET CustomerName = source.CustomerName,
            CustomerEmail = source.CustomerEmail
        FROM dw.DimCustomer AS customer
        INNER JOIN LatestCustomer AS source
            ON source.CustomerID = customer.CustomerID
           AND source.RowNum = 1;

        ;WITH ValidSales AS
        (
            SELECT *
            FROM #ValidSales
        ),
        LatestCustomer AS
        (
            SELECT *, ROW_NUMBER() OVER
                (PARTITION BY CustomerID ORDER BY OrderDate DESC, SourceOrderID DESC, SourceOrderLine DESC) AS RowNum
            FROM ValidSales
        )
        INSERT INTO dw.DimCustomer (CustomerID, CustomerName, CustomerEmail)
        SELECT source.CustomerID, source.CustomerName, source.CustomerEmail
        FROM LatestCustomer AS source
        WHERE source.RowNum = 1
          AND NOT EXISTS
          (
              SELECT 1
              FROM dw.DimCustomer AS target
              WHERE target.CustomerID = source.CustomerID
          );

        ;WITH ValidSales AS
        (
            SELECT *
            FROM #ValidSales
        ),
        LatestProduct AS
        (
            SELECT *, ROW_NUMBER() OVER
                (PARTITION BY ProductID ORDER BY OrderDate DESC, SourceOrderID DESC, SourceOrderLine DESC) AS RowNum
            FROM ValidSales
        )
        UPDATE product
        SET ProductName = source.ProductName,
            Category = source.Category
        FROM dw.DimProduct AS product
        INNER JOIN LatestProduct AS source
            ON source.ProductID = product.ProductID
           AND source.RowNum = 1;

        ;WITH ValidSales AS
        (
            SELECT *
            FROM #ValidSales
        ),
        LatestProduct AS
        (
            SELECT *, ROW_NUMBER() OVER
                (PARTITION BY ProductID ORDER BY OrderDate DESC, SourceOrderID DESC, SourceOrderLine DESC) AS RowNum
            FROM ValidSales
        )
        INSERT INTO dw.DimProduct (ProductID, ProductName, Category)
        SELECT source.ProductID, source.ProductName, source.Category
        FROM LatestProduct AS source
        WHERE source.RowNum = 1
          AND NOT EXISTS
          (
              SELECT 1
              FROM dw.DimProduct AS target
              WHERE target.ProductID = source.ProductID
          );

        INSERT INTO dw.DimDate
            (DateKey, FullDate, CalendarYear, CalendarMonth, CalendarDay)
        SELECT DISTINCT
            CONVERT(int, CONVERT(char(8), source.OrderDate, 112)),
            source.OrderDate,
            DATEPART(year, source.OrderDate),
            DATEPART(month, source.OrderDate),
            DATEPART(day, source.OrderDate)
        FROM #ValidSales AS source
        WHERE NOT EXISTS
          (
              SELECT 1
              FROM dw.DimDate AS target
              WHERE target.FullDate = source.OrderDate
          );

        UPDATE fact
        SET DateKey = CONVERT(int, CONVERT(char(8), source.OrderDate, 112)),
            CustomerKey = customer.CustomerKey,
            ProductKey = product.ProductKey,
            Quantity = source.Quantity,
            UnitPrice = source.UnitPrice
        FROM dw.FactSales AS fact
        INNER JOIN #ValidSales AS source
            ON source.SourceOrderID = fact.SourceOrderID
           AND source.SourceOrderLine = fact.SourceOrderLine
        INNER JOIN dw.DimCustomer AS customer
            ON customer.CustomerID = source.CustomerID
        INNER JOIN dw.DimProduct AS product
            ON product.ProductID = source.ProductID;

        INSERT INTO dw.FactSales
            (SourceOrderID, SourceOrderLine, DateKey, CustomerKey,
             ProductKey, Quantity, UnitPrice)
        SELECT
            source.SourceOrderID,
            source.SourceOrderLine,
            CONVERT(int, CONVERT(char(8), source.OrderDate, 112)),
            customer.CustomerKey,
            product.ProductKey,
            source.Quantity,
            source.UnitPrice
        FROM #ValidSales AS source
        INNER JOIN dw.DimCustomer AS customer
            ON customer.CustomerID = source.CustomerID
        INNER JOIN dw.DimProduct AS product
            ON product.ProductID = source.ProductID
        WHERE NOT EXISTS
          (
              SELECT 1
              FROM dw.FactSales AS target
              WHERE target.SourceOrderID = source.SourceOrderID
                AND target.SourceOrderLine = source.SourceOrderLine
          );

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

EXEC dw.LoadSales;
GO
