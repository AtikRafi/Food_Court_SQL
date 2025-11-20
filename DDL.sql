/*
                            Project Name         : Food Court Management System
                            Project Authority    : MD.Atiqur Rahman Rafi
                            Trainee ID           : 1288140
                            Batch                : CS/USSL-A/65/01
                           
------------------------------------------------------------------------------------------------------------------------------
SEQUENCE OF DDL:
                =>STEP 1:Check Database Existence & Create Database with Attributes .
                =>STEP 2:Created Appropriate Tables with column definition related to the project
                =>STEP 3:Drop table,Alter table.
                =>STEP 4:CREATE INDEX  with a query.
                =>STEP 5:CREATE FUNCTION :Scalar Funtion:: Get Amount By Order ID.
				                          Table Function:: Get Orders Details By Date Range.
                =>STEP 6:CREATE VIEW:1 View 1::Order Payment Status .
                               View 2:: Full Order Details.
                =>STEP 7:CREATE Trigger 1::Auto Update OrderDetailsTable Price.
                                Trigger 2:: Updating Status On Orders Table.
							    Trigger 3:: Auto Update Total Amount on Orders table.	
				=>STEP 8:CREATE Trigger 4:: Prevent Zero				
                =>STEP 9:CREATE STORED PROCEDURE 1:: Get All Active Orders.
				               STORED PROCEDURE 2:: Get Today Orders With Total
                            
================================================================================================================================
*/
DROP DATABASE IF EXISTS[Food Court Management System]
GO
CREATE DATABASE [Food Court Management System]
ON
(
	Name = 'fcms_data',
	Filename = 'C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\DATA\fcms_data.mdf',
	Size = 5MB,
	Maxsize = 50MB,
	Filegrowth = 5%
)
LOG ON
(
	Name = 'fcms_log',
	Filename = 'C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\DATA\fcms_log.ldf',
	Size = 8MB,
	Maxsize = 40MB,
	Filegrowth = 5MB
)
GO

USE [Food Court Management System]
GO
--==================================================
--Food Stall Table
--==================================================
CREATE TABLE [FOOD STALL]
(
	Stall_ID INT PRIMARY KEY,
	Stall_Name NVARCHAR(100) NOT NULL
)
GO

--==================================================
--Owner table
--==================================================
CREATE TABLE [OWNERS DETAILS]
(	
	Stall_Owner_ID INT PRIMARY KEY,
	Stall_Owner NVARCHAR(250) NOT NULL,
	Phone_Num VARCHAR(30) NOT NULL,
	EMAIL NVARCHAR(255) NOT NULL,
	Address NVARCHAR(255) NOT NULL
)
GO


--==================================================
--Employee Table
--==================================================
CREATE TABLE Employee
(
	Employee_ID INT PRIMARY KEY,
	Employee_Name NVARCHAR(255),
	Stall_ID INT REFERENCES [FOOD STALL](Stall_ID)
)
GO

--==================================================
--MenuItems Table
--==================================================
CREATE TABLE [Menu Items]
(
	Item_ID INT PRIMARY KEY IDENTITY(101,1),
	Stall_ID INT REFERENCES [FOOD STALL](Stall_ID),
	Item_Name NVARCHAR(255) NOT NULL,
	Price Money NOT NULL,
	Category Nvarchar(100) NOT NULL,
	Available BIT DEFAULT 1
)
GO
--==================================================
--Customer Table
--==================================================
CREATE TABLE Customers
(
	Customer_ID INT PRIMARY KEY,
	Customer_Name NVARCHAR(255) NOT NULL,
	Phone_Num VARCHAR(30) NOT NULL
)
GO

--==================================================
--Orders
--==================================================
CREATE TABLE Orders (
    Order_ID INT PRIMARY KEY IDENTITY(1,1),
    Customer_ID INT FOREIGN KEY REFERENCES Customers(Customer_ID),
    Order_Time DATETIME DEFAULT GETDATE(),
    Total_Amount MONEY,
    Status NVARCHAR(50) DEFAULT 'Pending'
)
GO

--==================================================
--OrderDetailTable
--==================================================
CREATE TABLE [Order Details] (
    Order_Detail_ID INT PRIMARY KEY IDENTITY,
    Order_ID INT FOREIGN KEY REFERENCES Orders(Order_ID),
    Item_ID INT FOREIGN KEY REFERENCES [Menu Items](Item_ID),
    Quantity INT,
    Price Money
)
GO

--==================================================
--Payment Table
--==================================================
CREATE TABLE Payments 
(
    Payment_ID INT PRIMARY KEY IDENTITY(1,1),
    Order_ID INT REFERENCES Orders(Order_ID),
    Amount_Paid MONEY,
    Payment_Method NVARCHAR(15) CHECK(Payment_Method IN('Cash','Card')),
    Payment_Time DATETIME DEFAULT GETDATE()
)
GO
--==================================================
--FeedBack
--==================================================
CREATE TABLE Feedback 
(
    Feedback_ID INT PRIMARY KEY IDENTITY,
    Order_ID INT REFERENCES Orders(Order_ID),
    Rating INT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    Comment NVARCHAR(255),
    Feedback_Time DATETIME DEFAULT GETDATE()
)
GO

--==================================================
--FeedBack_BackUP
--==================================================
CREATE TABLE FeedBack_BackUP 
(
    Feedback_ID INT PRIMARY KEY IDENTITY,
    Order_ID INT REFERENCES Orders(Order_ID),
    Rating INT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    Comment NVARCHAR(255),
    Feedback_Time DATETIME DEFAULT GETDATE()
)
GO
--==================================================
--Order Table BackUP
--==================================================
CREATE TABLE Orders_BackUP (
    Order_ID INT,
    Customer_ID INT,
    Order_Time DATETIME,
    Total_Amount MONEY,
    Status NVARCHAR(50)
)
GO

--==================================================
--Drop Table
--==================================================
DROP TABLE Orders_BackUP;

--==================================================
--Alter Table
--==================================================
ALTER TABLE [FOOD STALL]
ADD Stall_Owner_ID INT FOREIGN KEY REFERENCES [OWNERS DETAILS](Stall_Owner_ID);
GO
--==================================================
--Index on OrderID in Order Details Table
--==================================================
CREATE NONCLUSTERED INDEX IX_OrderDetails_OrderID
ON [Order Details] (Order_ID)
GO

--==================================================
--Scalar Funtion:: Get Amount By Order ID
--==================================================

CREATE FUNCTION fn_GetOrderTotal (@orderId INT)
RETURNS MONEY
AS
BEGIN
    DECLARE @total MONEY

    SELECT @total = SUM(od.quantity * mi.price)
    FROM [Order Details] od
    JOIN [Menu Items] mi ON od.item_id = mi.item_id
    WHERE od.order_id = @orderId

    RETURN ISNULL(@total, 0)
END
GO

--==================================================
--Table Function:: Get Orders Details By Date Range
--==================================================

CREATE FUNCTION fn_GetOrdersByDateRange
(
    @StartDate DATE,
    @EndDate DATE
)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        o.Order_ID,
        o.Order_Time,
        o.Customer_ID,
        c.Customer_Name,
        mi.Item_Name,
        od.Quantity,
        od.Price AS LineTotal,
        o.Total_Amount,
        o.Status
    FROM Orders o
    JOIN [Order Details] od ON o.Order_ID = od.Order_ID
    JOIN [Menu Items] mi ON od.Item_ID = mi.Item_ID
    JOIN Customers c ON o.Customer_ID = c.Customer_ID
    WHERE CAST(o.Order_Time AS DATE) BETWEEN @StartDate AND @EndDate
);
GO

--==================================================
--View 1::Order Payment Status 
--==================================================
CREATE VIEW vw_OrderPaymentStatus
AS
SELECT 
    o.Order_ID,
    o.Customer_ID,
    o.Order_Time,
    o.Total_Amount,
    ISNULL(p.Amount_Paid, 0) AS AmountPaid,
    p.Payment_Method,
    p.Payment_Time,
    CASE 
        WHEN p.Payment_ID IS NOT NULL THEN 'Preparing'
        ELSE 'Pay First'
    END AS Status
FROM Orders o
LEFT JOIN Payments p ON o.Order_ID = p.Order_ID
GO

--==================================================
--View 2:: Full Order Details
--==================================================
CREATE VIEW vw_FullOrderDetails 
AS
SELECT 
    od.Order_Detail_ID,
    od.Order_ID,
    m.Item_Name,
    od.Quantity,
    m.Price AS 'Unit Price',
    od.Price AS 'Total Amount'
FROM [Order Details] od
JOIN [Menu Items] m ON od.Item_ID = m.Item_ID
GO

--==================================================
--Trigger 1::Auto Update OrderDetailsTable Price
--==================================================
CREATE TRIGGER tr_odPriceUpdate
ON [Order Details]
AFTER INSERT
AS
BEGIN
	SET NOCOUNT ON;

	UPDATE od
	SET od.Price=m.Price*od.Quantity
	FROM [Order Details] od
	JOIN inserted i ON i.Item_ID=od.Item_ID
	JOIN [Menu Items] m ON m.Item_ID=i.Item_ID
END
GO

--==================================================
--Trigger 2:: Updating Status On Orders Table
--==================================================
CREATE TRIGGER trg_UpdateOrderStatusAfterPayment
ON Payments
AFTER INSERT, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE o
    SET o.Status = 'Preparing'
    FROM Orders o
    WHERE o.Order_ID IN (SELECT Order_ID FROM inserted)
      AND EXISTS 
	  (
          SELECT 1 FROM Payments p WHERE p.Order_ID = o.Order_ID
      );

    UPDATE o
    SET o.Status = 'Pending'
    FROM Orders o
    WHERE o.Order_ID IN (SELECT Order_ID FROM deleted)
      AND NOT EXISTS 
	  (
          SELECT 1 FROM Payments p WHERE p.Order_ID = o.Order_ID
      );

	UPDATE o
	SET o.Status = 'Completed'
	FROM Orders o
	JOIN Feedback fb on fb.Order_ID=o.Order_ID
	WHERE fb.Rating IS NOT NULL
END
GO


--==================================================
--Trigger 3:: Auto Update Total Amount on Orders table
--==================================================


CREATE TRIGGER trg_UpdateTotalAmount
ON [Order Details]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE o
    SET o.Total_Amount = 
	(
        SELECT SUM(Price)
        FROM [Order Details] od
        WHERE od.Order_ID = o.Order_ID
    )
    FROM Orders o
    WHERE o.Order_ID IN (
        SELECT Order_ID FROM inserted
        UNION
        SELECT Order_ID FROM deleted
    );
END;
GO

--==================================================
--Trigger 4:: Prevent Zero
--==================================================

CREATE TRIGGER trg_PreventZeroTotalOrder
ON Orders
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE ISNULL(Total_Amount, 0) <= 0
    )
    BEGIN
        RAISERROR('Cannot insert an order with zero or negative total amount.', 16, 1);
        RETURN;
    END

    INSERT INTO Orders (Customer_ID, Order_Time, Total_Amount, Status)
    SELECT Customer_ID, Order_Time, Total_Amount, Status
    FROM inserted;
END
GO

--==================================================
--Store Procedure 1:: Get All Active Orders
--==================================================
CREATE PROCEDURE sp_GetAllActiveOrders
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        o.Order_ID,
        o.Order_Time,
        o.Customer_ID,
        c.Customer_Name,
        o.Total_Amount,
        o.Status
    FROM Orders o
    INNER JOIN Customers c ON o.Customer_ID = c.Customer_ID
    WHERE o.Status IN ('Pending', 'Preparing')
    ORDER BY o.Order_Time DESC;
END
GO

--==================================================
--Store Procedure 2:: Get Today Orders With Total
--==================================================

CREATE PROCEDURE sp_GetTodayOrdersWithTotal
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        o.Order_ID,
        o.Order_Time,
        o.Customer_ID,
        c.Customer_Name,
        o.Total_Amount,
        o.Status
    FROM Orders o
    INNER JOIN Customers c ON o.Customer_ID = c.Customer_ID
    WHERE CAST(o.Order_Time AS DATE) = CAST(GETDATE() AS DATE)
    ORDER BY o.Order_Time DESC;
END;
GO


