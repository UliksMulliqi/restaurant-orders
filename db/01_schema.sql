USE master;
GO
IF DB_ID(N'RestaurantOrdersDB') IS NOT NULL
BEGIN
 ALTER DATABASE RestaurantOrdersDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
 DROP DATABASE RestaurantOrdersDB;
END;
GO
CREATE DATABASE RestaurantOrdersDB;
GO
USE RestaurantOrdersDB;
GO
CREATE TABLE dbo.[Tables] (
    TableId INT IDENTITY(1,1) NOT NULL,
    TableNumber INT NOT NULL,
    CONSTRAINT UQ_Tables_TableNumber UNIQUE (TableNumber),
    CONSTRAINT CK_Tables_TableNumber CHECK (TableNumber > 0),
    CONSTRAINT PK_Tables PRIMARY KEY (TableId)
);
GO
CREATE TABLE dbo.[Categories] (
    CategoryId INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(60) NOT NULL,
    CONSTRAINT UQ_Categories_Name UNIQUE (Name),
    CONSTRAINT PK_Categories PRIMARY KEY (CategoryId)
);
GO
CREATE TABLE dbo.[Waiters] (
    WaiterId INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(80) NOT NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Waiters_IsActive DEFAULT 1,
    CONSTRAINT PK_Waiters PRIMARY KEY (WaiterId)
);
GO
CREATE TABLE dbo.[MenuItems] (
    MenuItemId INT IDENTITY(1,1) NOT NULL,
    CategoryId INT NOT NULL,
    CONSTRAINT FK_MenuItems_Categories FOREIGN KEY (CategoryId) REFERENCES dbo.[Categories] (CategoryId),
    Name NVARCHAR(80) NOT NULL,
    CONSTRAINT UQ_MenuItems_Name UNIQUE (Name),
    Price DECIMAL(10,2) NOT NULL,
    CONSTRAINT CK_MenuItems_Price CHECK (Price > 0),
    IsAvailable BIT NOT NULL CONSTRAINT DF_MenuItems_IsAvailable DEFAULT 1,
    CONSTRAINT PK_MenuItems PRIMARY KEY (MenuItemId)
);
GO
CREATE TABLE dbo.[Orders] (
    OrderId INT IDENTITY(1,1) NOT NULL,
    TableId INT NOT NULL,
    CONSTRAINT FK_Orders_Tables FOREIGN KEY (TableId) REFERENCES dbo.[Tables] (TableId),
    WaiterId INT NOT NULL,
    CONSTRAINT FK_Orders_Waiters FOREIGN KEY (WaiterId) REFERENCES dbo.[Waiters] (WaiterId),
    OrderedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Orders_OrderedAt DEFAULT SYSDATETIME(),
    Status NVARCHAR(10) NOT NULL CONSTRAINT DF_Orders_Status DEFAULT N'Open',
    CONSTRAINT CK_Orders_Status CHECK (Status IN (N'Open', N'Closed')),
    CONSTRAINT PK_Orders PRIMARY KEY (OrderId)
);
GO
CREATE TABLE dbo.[OrderItems] (
    OrderId INT NOT NULL,
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderId) REFERENCES dbo.[Orders] (OrderId),
    MenuItemId INT NOT NULL,
    CONSTRAINT FK_OrderItems_MenuItems FOREIGN KEY (MenuItemId) REFERENCES dbo.[MenuItems] (MenuItemId),
    Quantity INT NOT NULL,
    CONSTRAINT CK_OrderItems_Quantity CHECK (Quantity > 0),
    UnitPrice DECIMAL(10,2) NOT NULL,
    CONSTRAINT CK_OrderItems_UnitPrice CHECK (UnitPrice > 0),
    CONSTRAINT PK_OrderItems PRIMARY KEY (OrderId, MenuItemId)
);
GO
