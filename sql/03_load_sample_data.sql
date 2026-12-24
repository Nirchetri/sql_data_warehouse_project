USE SalesDataWarehouse;
GO

DELETE FROM stg.Sales
WHERE SourceOrderID LIKE 'SAMPLE-%';

INSERT INTO stg.Sales
(
    SourceOrderID, SourceOrderLine, OrderDate, CustomerID, CustomerName,
    CustomerEmail, ProductID, ProductName, Category, Quantity, UnitPrice
)
VALUES
    ('SAMPLE-1001', 1, '2025-01-15', 'C001', N'Avery Chen', N'avery@example.com',
     'P100', N'Wireless Mouse', N'Accessories', 2, 24.99),
    ('SAMPLE-1001', 2, '2025-01-15', 'C001', N'Avery Chen', N'avery@example.com',
     'P200', N'USB-C Hub', N'Accessories', 1, 49.50),
    ('SAMPLE-1002', 1, '2025-02-02', 'C002', N'Jordan Lee', N'jordan@example.com',
     'P300', N'Laptop Stand', N'Office', 1, 39.00),
    ('SAMPLE-1003', 1, '2025-02-18', 'C002', N'Jordan Lee', N'jordan@example.com',
     'P100', N'Wireless Mouse', N'Accessories', 3, 22.50),
    ('SAMPLE-1004', 1, '2025-03-05', 'C003', N'Taylor Morgan', NULL,
     'P200', N'USB-C Hub', N'Accessories', 2, 47.00);
GO
