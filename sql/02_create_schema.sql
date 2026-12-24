USE SalesDataWarehouse;
GO

IF SCHEMA_ID(N'stg') IS NULL EXEC(N'CREATE SCHEMA stg');
IF SCHEMA_ID(N'dw') IS NULL EXEC(N'CREATE SCHEMA dw');
GO

IF OBJECT_ID(N'stg.Sales', N'U') IS NULL
BEGIN
    CREATE TABLE stg.Sales
    (
        SourceOrderID varchar(30) NOT NULL,
        SourceOrderLine int NOT NULL,
        OrderDate date NOT NULL,
        CustomerID varchar(30) NOT NULL,
        CustomerName nvarchar(200) NOT NULL,
        CustomerEmail nvarchar(320) NULL,
        ProductID varchar(30) NOT NULL,
        ProductName nvarchar(200) NOT NULL,
        Category nvarchar(100) NOT NULL,
        Quantity int NOT NULL,
        UnitPrice decimal(12, 2) NOT NULL,
        CONSTRAINT PK_stg_Sales PRIMARY KEY (SourceOrderID, SourceOrderLine)
    );
END;
GO

IF OBJECT_ID(N'dw.DimCustomer', N'U') IS NULL
BEGIN
    CREATE TABLE dw.DimCustomer
    (
        CustomerKey int IDENTITY(1, 1) NOT NULL
            CONSTRAINT PK_DimCustomer PRIMARY KEY,
        CustomerID varchar(30) NOT NULL
            CONSTRAINT UQ_DimCustomer_CustomerID UNIQUE,
        CustomerName nvarchar(200) NOT NULL,
        CustomerEmail nvarchar(320) NULL
    );
END;
GO

IF OBJECT_ID(N'dw.DimProduct', N'U') IS NULL
BEGIN
    CREATE TABLE dw.DimProduct
    (
        ProductKey int IDENTITY(1, 1) NOT NULL
            CONSTRAINT PK_DimProduct PRIMARY KEY,
        ProductID varchar(30) NOT NULL
            CONSTRAINT UQ_DimProduct_ProductID UNIQUE,
        ProductName nvarchar(200) NOT NULL,
        Category nvarchar(100) NOT NULL
    );
END;
GO

IF OBJECT_ID(N'dw.DimDate', N'U') IS NULL
BEGIN
    CREATE TABLE dw.DimDate
    (
        DateKey int NOT NULL CONSTRAINT PK_DimDate PRIMARY KEY,
        FullDate date NOT NULL CONSTRAINT UQ_DimDate_FullDate UNIQUE,
        CalendarYear smallint NOT NULL,
        CalendarMonth tinyint NOT NULL,
        CalendarDay tinyint NOT NULL
    );
END;
GO

IF OBJECT_ID(N'dw.FactSales', N'U') IS NULL
BEGIN
    CREATE TABLE dw.FactSales
    (
        SalesKey bigint IDENTITY(1, 1) NOT NULL
            CONSTRAINT PK_FactSales PRIMARY KEY,
        SourceOrderID varchar(30) NOT NULL,
        SourceOrderLine int NOT NULL,
        DateKey int NOT NULL,
        CustomerKey int NOT NULL,
        ProductKey int NOT NULL,
        Quantity int NOT NULL,
        UnitPrice decimal(12, 2) NOT NULL,
        SalesAmount AS CONVERT(decimal(23, 2), Quantity * UnitPrice) PERSISTED,
        CONSTRAINT UQ_FactSales_SourceOrderLine
            UNIQUE (SourceOrderID, SourceOrderLine),
        CONSTRAINT FK_FactSales_DimDate FOREIGN KEY (DateKey)
            REFERENCES dw.DimDate (DateKey),
        CONSTRAINT FK_FactSales_DimCustomer FOREIGN KEY (CustomerKey)
            REFERENCES dw.DimCustomer (CustomerKey),
        CONSTRAINT FK_FactSales_DimProduct FOREIGN KEY (ProductKey)
            REFERENCES dw.DimProduct (ProductKey),
        CONSTRAINT CK_FactSales_Quantity CHECK (Quantity > 0),
        CONSTRAINT CK_FactSales_UnitPrice CHECK (UnitPrice >= 0)
    );
END;
GO
