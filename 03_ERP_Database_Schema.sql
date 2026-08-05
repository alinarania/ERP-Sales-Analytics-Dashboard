USE ERP_Analytics;
GO

DROP TABLE IF EXISTS Returns;
DROP TABLE IF EXISTS Shipments;
DROP TABLE IF EXISTS Payments;
DROP TABLE IF EXISTS Inventory;
DROP TABLE IF EXISTS PurchaseOrders;
DROP TABLE IF EXISTS SalesOrders;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Suppliers;
DROP TABLE IF EXISTS Customers;

USE ERP_Analytics;
GO

-- ===========================
-- Customers
-- ===========================
CREATE TABLE Customers
(
    CustomerID INT PRIMARY KEY,
    CustomerName NVARCHAR(100) NOT NULL,
    CustomerEmail NVARCHAR(100),
    Phone NVARCHAR(20),
    City NVARCHAR(50),
    Country NVARCHAR(50)
);

-- ===========================
-- Suppliers
-- ===========================
CREATE TABLE Suppliers
(
    SupplierID INT PRIMARY KEY,
    SupplierName NVARCHAR(100) NOT NULL
);

-- ===========================
-- Products
-- ===========================
CREATE TABLE Products
(
    ProductID INT PRIMARY KEY,
    ProductName NVARCHAR(100) NOT NULL,
    Category NVARCHAR(50) NOT NULL
);

-- ===========================
-- Employees
-- ===========================
CREATE TABLE Employees
(
    EmployeeID INT PRIMARY KEY,
    EmployeeName NVARCHAR(100) NOT NULL
);

-- ===========================
-- Sales Orders
-- ===========================
CREATE TABLE SalesOrders
(
    SalesOrderID INT PRIMARY KEY,

    CustomerID INT NOT NULL,
    ProductID INT NOT NULL,
    EmployeeID INT NOT NULL,

    OrderDate DATE NOT NULL,
    Quantity INT CHECK (Quantity >= 0),
    UnitPrice DECIMAL(12,2) CHECK (UnitPrice > 0),
    Discount DECIMAL(5,2) DEFAULT 0 CHECK (Discount >= 0),

    CONSTRAINT FK_SalesOrders_Customers
        FOREIGN KEY(CustomerID)
        REFERENCES Customers(CustomerID),

    CONSTRAINT FK_SalesOrders_Products
        FOREIGN KEY(ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_SalesOrders_Employees
        FOREIGN KEY(EmployeeID)
        REFERENCES Employees(EmployeeID)
);

-- ===========================
-- Purchase Orders
-- ===========================
CREATE TABLE PurchaseOrders
(
    PurchaseOrderID INT PRIMARY KEY,

    SupplierID INT NOT NULL,

    CONSTRAINT FK_PurchaseOrders_Suppliers
        FOREIGN KEY(SupplierID)
        REFERENCES Suppliers(SupplierID)
);

-- ===========================
-- Inventory
-- ===========================
CREATE TABLE Inventory
(
    InventoryID INT PRIMARY KEY,

    ProductID INT NOT NULL,
    Warehouse NVARCHAR(50),

    CONSTRAINT FK_Inventory_Products
        FOREIGN KEY(ProductID)
        REFERENCES Products(ProductID)
);

-- ===========================
-- Payments
-- ===========================
CREATE TABLE Payments
(
    PaymentID INT PRIMARY KEY,

    SalesOrderID INT NOT NULL,

    PaymentMethod NVARCHAR(50),
    PaymentStatus NVARCHAR(50),

    CONSTRAINT FK_Payments_SalesOrders
        FOREIGN KEY(SalesOrderID)
        REFERENCES SalesOrders(SalesOrderID)
);

-- ===========================
-- Shipments
-- ===========================
CREATE TABLE Shipments
(
    ShipmentID INT PRIMARY KEY,

    SalesOrderID INT NOT NULL,

    ShipmentStatus NVARCHAR(50),

    CONSTRAINT FK_Shipments_SalesOrders
        FOREIGN KEY(SalesOrderID)
        REFERENCES SalesOrders(SalesOrderID)
);

-- ===========================
-- Returns
-- ===========================
CREATE TABLE Returns
(
    ReturnID INT PRIMARY KEY,

    SalesOrderID INT NOT NULL,

    CONSTRAINT FK_Returns_SalesOrders
        FOREIGN KEY(SalesOrderID)
        REFERENCES SalesOrders(SalesOrderID)
);
GO


INSERT INTO Customers
(
    CustomerID,
    CustomerName,
    CustomerEmail,
    Phone,
    City,
    Country
)
SELECT
    CustomerID,
    MAX(CustomerName),
    MAX(CustomerEmail),
    MAX(Phone),
    MAX(City),
    MAX(Country)
FROM ERP_Cleaned_Dataset
WHERE CustomerID IS NOT NULL
GROUP BY CustomerID;

INSERT INTO Suppliers
(
    SupplierID,
    SupplierName
)
SELECT
    SupplierID,
    MAX(SupplierName)
FROM ERP_Cleaned_Dataset
WHERE SupplierID IS NOT NULL
GROUP BY SupplierID;

INSERT INTO Products
(
    ProductID,
    ProductName,
    Category
)
SELECT
    ProductID,
    MAX(ProductName),
    MAX(Category)
FROM ERP_Cleaned_Dataset
WHERE ProductID IS NOT NULL
GROUP BY ProductID;

INSERT INTO Employees
(
    EmployeeID,
    EmployeeName
)
SELECT
    EmployeeID,
    MAX(EmployeeName)
FROM ERP_Cleaned_Dataset
WHERE EmployeeID IS NOT NULL
GROUP BY EmployeeID;

INSERT INTO SalesOrders
(
    SalesOrderID,
    CustomerID,
    ProductID,
    EmployeeID,
    OrderDate,
    Quantity,
    UnitPrice,
    Discount
)
SELECT
    SalesOrderID,
    MAX(CustomerID),
    MAX(ProductID),
    MAX(EmployeeID),
    MAX(OrderDate),
    MAX(Quantity),
    MAX(UnitPrice),
    MAX(Discount)
FROM ERP_Cleaned_Dataset
WHERE SalesOrderID IS NOT NULL
GROUP BY SalesOrderID;


INSERT INTO PurchaseOrders
(
    PurchaseOrderID,
    SupplierID
)
SELECT
    PurchaseOrderID,
    MAX(SupplierID)
FROM ERP_Cleaned_Dataset
WHERE PurchaseOrderID IS NOT NULL
GROUP BY PurchaseOrderID;

INSERT INTO Inventory
(
    InventoryID,
    ProductID,
    Warehouse
)
SELECT
    InventoryID,
    MAX(ProductID),
    MAX(Warehouse)
FROM ERP_Cleaned_Dataset
WHERE InventoryID IS NOT NULL
GROUP BY InventoryID;

INSERT INTO Payments
(
    PaymentID,
    SalesOrderID,
    PaymentMethod,
    PaymentStatus
)
SELECT
    PaymentID,
    MAX(SalesOrderID),
    MAX(PaymentMethod),
    MAX(PaymentStatus)
FROM ERP_Cleaned_Dataset
WHERE PaymentID IS NOT NULL
GROUP BY PaymentID;


INSERT INTO Shipments
(
    ShipmentID,
    SalesOrderID,
    ShipmentStatus
)
SELECT
    ShipmentID,
    MAX(SalesOrderID),
    MAX(ShipmentStatus)
FROM ERP_Cleaned_Dataset
WHERE ShipmentID IS NOT NULL
GROUP BY ShipmentID;

INSERT INTO Returns
(
    ReturnID,
    SalesOrderID
)
SELECT
    ReturnID,
    MAX(SalesOrderID)
FROM ERP_Cleaned_Dataset
WHERE ReturnID IS NOT NULL
GROUP BY ReturnID;

