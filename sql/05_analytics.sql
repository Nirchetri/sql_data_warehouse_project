USE SalesDataWarehouse;
GO

SELECT
    d.CalendarYear,
    d.CalendarMonth,
    product.Category,
    SUM(fact.Quantity) AS UnitsSold,
    SUM(fact.SalesAmount) AS Revenue
FROM dw.FactSales AS fact
INNER JOIN dw.DimDate AS d
    ON d.DateKey = fact.DateKey
INNER JOIN dw.DimProduct AS product
    ON product.ProductKey = fact.ProductKey
GROUP BY d.CalendarYear, d.CalendarMonth, product.Category
ORDER BY d.CalendarYear, d.CalendarMonth, product.Category;
GO
