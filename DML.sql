/*
                            Project Name         : Food Court Management System
                            Project Authority    : MD.Atiqur Rahman Rafi
                            Trainee ID           : 1288140
                            Batch                : CS/USSL-A/65/01
                           
------------------------------------------------------------------------------------------------------------------------------
SEQUENCE OF DML:
				=>STEP 1: INSERT ALL TABLE  DATA
                =>STEP 2: CREATE JOIN QUERY Each Stall Sells IN DML.
                =>STEP 3:Varible:: Total sales by date IN DML. 
				=>STEP 4: UPDATE TABLE
				=>STEP 5: DELETE FROM RABLE
                =>STEP 6:JOIN QUERY IN DML.
                        >INNER JOIN
                        >OUTER JOIN
                        >LEFT JOIN
						>RIGHT JOIN
                        >CROSS JOIN
						>SELF JOIN
                =>STEP 7:MERGE TABLE IN DML.
				=>STEP 8:EXCUTE STORE PROCEDURE
				=>STEP 9:EXCUTE FUNCTIONS
				=>STEP 10:EXCUTE VIEW
				
                            
================================================================================================================================
*/

USE [Food Court Management System]
GO

--==================================================
--[FOOD STALL]
--==================================================
INSERT INTO [FOOD STALL] (Stall_ID, Stall_Name)
VALUES
(1, N'Chattogram Biryani'),
(2, N'Dhaka Street Snacks'),
(3, N'Sylhet Tea Corner'),
(4, N'Rajshahi Pitha Ghar')
GO
--==================================================
--[OWNERS DETAILS]
--==================================================
INSERT INTO [OWNERS DETAILS] (Stall_Owner_ID, Stall_Owner, Phone_Num, EMAIL, Address)
VALUES
(1, N'Md. Rakib Hasan', N'01711000001', 'rakib.bd@example.com', N'Gulshan, Dhaka'),
(2, N'Sabina Yasmin', N'01722000002', 'sabina.bd@example.com', N'Agrabad, Chattogram'),
(3, N'Masud Rana', N'01833000003', 'masud.bd@example.com', N'Zindabazar, Sylhet'),
(4, N'Ayesha Khatun', N'01744000004', 'ayesha.bd@example.com', N'Shodor, Rajshahi')
GO
--==================================================
--Employee
--==================================================
INSERT INTO Employee (Employee_ID, Employee_Name, Stall_ID)
VALUES
(101, N'Shamim Hossain', 1),
(102, N'Farzana Rahman', 2),
(103, N'Hasan Uddin', 3),
(104, N'Mehedi Hasan', 4)
GO

--==================================================
--[Menu Items]
--==================================================
INSERT INTO [Menu Items] (Stall_ID, Item_Name, Price, Category, Available)
VALUES
(1, N'Kacchi Biryani', 250.00, N'Main Course', 1),
(1, N'Beef Tehari', 220.00, N'Main Course', 1),
(2, N'Fuchka', 50.00, N'Snacks', 1),
(2, N'Chotpoti', 45.00, N'Snacks', 1),
(3, N'Malai Cha', 30.00, N'Drinks', 1),
(3, N'Tea with Lemon', 20.00, N'Drinks', 1),
(4, N'Narkel Pitha', 40.00, N'Sweets', 1),
(4, N'Chitoy Pitha with Molasses', 50.00, N'Sweets', 1)
GO
--==================================================
--Customers
--==================================================
INSERT INTO Customers (Customer_ID, Customer_Name, Phone_Num)
VALUES
(201, N'Tamanna Ahmed', '01999000001'),
(202, N'Nayeem Islam', '01688000002'),
(203, N'Afreen Sultana', '01777000003'),
(204, N'Rafiq Hossain', '01888000004'),
(205, N'Shafiq Rahman', '01700000001'),
(206, N'Mehjabin Islam', '01700000002'),
(207, N'Rafiq Hossain', '01700000003'),
(208, N'Nusrat Chowdhury', '01700000004'),
(209, N'Mehjabin Islam', '01700000002')
GO
--==================================================
--Orders
--==================================================
INSERT INTO Orders (Customer_ID, Total_Amount, Status)
VALUES
(201, 250.00, N'Completed'),
(202, 95.00, N'Pending'),
(203, 30.00, N'Completed'),
(204, 90.00, N'Completed'),
(205, 200.00, N'Pending')
GO
--==================================================
--[Order Details]
--==================================================
INSERT INTO [Order Details] (Order_ID, Item_ID, Quantity, Price)
VALUES
(1, 101, 1, 250.00),  
(2, 103, 1, 50.00),   
(2, 104, 1, 45.00),   
(3, 105, 1, 30.00),   
(4, 107, 1, 40.00),   
(4, 108, 1, 50.00),
(5, 108, 4, 200.00)
GO

--==================================================
--Payments
--==================================================
INSERT INTO Payments (Order_ID, Amount_Paid, Payment_Method)
VALUES
(1, 250.00, 'Cash'),
(3, 30.00, 'Card'),
(4, 90.00, 'Cash'),
(5, 200.00, 'Card')
Go

--==================================================
--Feedback
--==================================================
INSERT INTO Feedback (Order_ID, Rating, Comment)
VALUES
(1, 5, N'Best kacchi I ever had!'),
(3, 4, N'Tea was great!'),
(4, 5, N'Authentic taste of Rajshahi.')
GO

--==================================================
--Feedback_BackUP
--==================================================
INSERT INTO Feedback_BackUP (Order_ID, Rating, Comment)
VALUES
(1, 4, N'Best kacchi I ever had!')
GO

--==================================================
--Each Stall Sells
--==================================================
SELECT s.Stall_Name,SUM(od.Price*od.Quantity) [Total Sells]
FROM [Order Details] od
JOIN [Menu Items] m ON m.Item_ID=od.Item_ID
JOIN [FOOD STALL] s ON s.Stall_ID=m.Stall_ID
GROUP BY s.Stall_Name
GO

--==================================================
--Varible:: Total sales by date
--==================================================
DECLARE @OrderDate Date ='2025-05-17'
SELECT 
	m.Stall_ID,
	SUM(o.Total_Amount)   
FROM [Order Details] od
JOIN [Menu Items] m ON od.Item_ID = m.Item_ID
JOIN Orders o on o.Order_ID=od.Order_ID 
WHERE CAST(o.Order_Time AS DATE)=@OrderDate
GROUP BY m.Stall_ID
GO

--==================================================
--Update
--==================================================
UPDATE [FOOD STALL]
SET Stall_Owner_ID=1
WHERE Stall_ID=1
GO

UPDATE [FOOD STALL]
SET Stall_Owner_ID=2
WHERE Stall_ID=2
GO

UPDATE [FOOD STALL]
SET Stall_Owner_ID=3
WHERE Stall_ID=3
GO

UPDATE [FOOD STALL]
SET Stall_Owner_ID=4
WHERE Stall_ID=4
GO
--==================================================
--Delete
--==================================================
DELETE FROM Customers
WHERE Customer_ID=209
--==================================================
--Join
--==================================================
---------------------------------------------------Inner Join-------------------------------------------------------
SELECT FS.Stall_ID, FS.Stall_Name, OD.Stall_Owner, OD.Phone_Num
FROM [FOOD STALL] FS
INNER JOIN [OWNERS DETAILS] OD
  ON FS.Stall_Owner_ID = OD.Stall_Owner_ID;

---------------------------------------------------Left Join-------------------------------------------------
  SELECT FS.Stall_ID, FS.Stall_Name, OD.Stall_Owner, OD.Phone_Num
FROM [FOOD STALL] FS
LEFT JOIN [OWNERS DETAILS] OD
  ON FS.Stall_Owner_ID = OD.Stall_Owner_ID;

---------------------------------------------------Right Join-------------------------------------------------
SELECT FS.Stall_ID, FS.Stall_Name, OD.Stall_Owner, OD.Phone_Num
FROM [FOOD STALL] FS
RIGHT JOIN [OWNERS DETAILS] OD
  ON FS.Stall_Owner_ID = OD.Stall_Owner_ID;

---------------------------------------------------Outer Join-------------------------------------------------
SELECT FS.Stall_ID, FS.Stall_Name, OD.Stall_Owner, OD.Phone_Num
FROM [FOOD STALL] FS
FULL OUTER JOIN [OWNERS DETAILS] OD
  ON FS.Stall_Owner_ID = OD.Stall_Owner_ID;

---------------------------------------------------Cross Join-------------------------------------------------
SELECT FS.Stall_Name, OD.Stall_Owner
FROM [FOOD STALL] FS
CROSS JOIN [OWNERS DETAILS] OD;

---------------------------------------------------Self Join-------------------------------------------------
SELECT A.Stall_Owner AS Owner1, B.Stall_Owner AS Owner2, A.Address
FROM [OWNERS DETAILS] A
JOIN [OWNERS DETAILS] B
  ON A.Address = B.Address
  GO

 --==================================================
 --Merge
 --==================================================
MERGE FeedBack  AS Target
USING FeedBack_BackUP AS Source
ON Target.Feedback_ID = Source.Feedback_ID

WHEN MATCHED THEN
    UPDATE SET
        Order_ID = Source.Order_ID,
        Rating = Source.Rating,
        Comment = Source.Comment,
        Feedback_Time = Source.Feedback_Time

WHEN NOT MATCHED BY TARGET THEN
    INSERT (Order_ID, Rating, Comment, Feedback_Time)
    VALUES (Source.Order_ID, Source.Rating, Source.Comment, Source.Feedback_Time);
GO

 --==================================================
--EXCUTE STORE PROCEDURE
 --==================================================
Exec sp_GetTodayOrdersWithTotal


Exec sp_GetAllActiveOrders

 --==================================================
--EXCUTE FUNCTIONS
 --==================================================
SELECT dbo.fn_GetOrderTotal(1)

SELECT * FROM dbo.fn_GetOrdersByDateRange('2025-05-17','2025-05-17')

 --==================================================
--EXCUTE VIEW
 --==================================================
SELECT * FROM vw_OrderPaymentStatus

SELECT * FROM vw_FullOrderDetails