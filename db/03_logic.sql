USE RestaurantOrdersDB;
GO
CREATE VIEW dbo.vOrderTotals AS
SELECT o.OrderId,o.TableId,o.WaiterId,o.Status,COALESCE(SUM(i.Quantity*i.UnitPrice),0) AS Total
FROM dbo.Orders o LEFT JOIN dbo.OrderItems i ON o.OrderId=i.OrderId
GROUP BY o.OrderId,o.TableId,o.WaiterId,o.Status;
GO
CREATE VIEW dbo.vAvailableMenu AS
SELECT m.MenuItemId,m.Name,m.Price,c.Name AS Category
FROM dbo.MenuItems m JOIN dbo.Categories c ON m.CategoryId=c.CategoryId WHERE m.IsAvailable=1;
GO
CREATE PROCEDURE dbo.CreateMenuItem @CategoryId INT,@Name NVARCHAR(80),@Price DECIMAL(10,2) AS
BEGIN SET NOCOUNT ON; INSERT dbo.MenuItems(CategoryId,Name,Price) VALUES(@CategoryId,@Name,@Price); END;
GO
CREATE PROCEDURE dbo.ReadMenuItem @MenuItemId INT AS
BEGIN SET NOCOUNT ON; SELECT * FROM dbo.MenuItems WHERE MenuItemId=@MenuItemId; END;
GO
CREATE PROCEDURE dbo.UpdateMenuItem @MenuItemId INT,@Price DECIMAL(10,2),@IsAvailable BIT AS
BEGIN SET NOCOUNT ON; UPDATE dbo.MenuItems SET Price=@Price,IsAvailable=@IsAvailable WHERE MenuItemId=@MenuItemId; END;
GO
CREATE PROCEDURE dbo.DeleteMenuItem @MenuItemId INT AS
BEGIN SET NOCOUNT ON; DELETE dbo.MenuItems WHERE MenuItemId=@MenuItemId; END;
GO
CREATE PROCEDURE dbo.AddOrderItem @OrderId INT,@MenuItemId INT,@Quantity INT AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
  BEGIN TRANSACTION;
  IF @Quantity IS NULL OR @Quantity<=0 THROW 50001,'Quantity must be positive',1;
  IF NOT EXISTS(SELECT 1 FROM dbo.Orders WITH (UPDLOCK,HOLDLOCK) WHERE OrderId=@OrderId AND Status=N'Open') THROW 50002,'Order is not open',1;
  DECLARE @Price DECIMAL(10,2);
  SELECT @Price=Price FROM dbo.MenuItems WITH (UPDLOCK,HOLDLOCK) WHERE MenuItemId=@MenuItemId AND IsAvailable=1;
  IF @Price IS NULL THROW 50003,'Item unavailable',1;
  IF EXISTS(SELECT 1 FROM dbo.OrderItems WHERE OrderId=@OrderId AND MenuItemId=@MenuItemId)
   THROW 50004,'Item already exists in order',1;
  INSERT dbo.OrderItems(OrderId,MenuItemId,Quantity,UnitPrice) VALUES(@OrderId,@MenuItemId,@Quantity,@Price);
  COMMIT TRANSACTION;
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
  THROW;
 END CATCH
END;
GO
-- 1. Which items belong to each category?
SELECT * FROM dbo.vAvailableMenu;
-- 2. What is the total for each order, including empty orders?
SELECT * FROM dbo.vOrderTotals;
-- 3. Which items have sold more than two units?
SELECT m.Name,SUM(i.Quantity) AS Units FROM dbo.MenuItems m JOIN dbo.OrderItems i ON m.MenuItemId=i.MenuItemId GROUP BY m.Name HAVING SUM(i.Quantity)>2;
-- 4. Which orders have above-average totals?
SELECT * FROM dbo.vOrderTotals WHERE Total>(SELECT AVG(Total) FROM dbo.vOrderTotals);
-- 5. How do waiters rank by closed-order revenue?
WITH Revenue AS (SELECT w.WaiterId,w.Name,SUM(v.Total) AS Revenue FROM dbo.Waiters w LEFT JOIN dbo.vOrderTotals v ON w.WaiterId=v.WaiterId AND v.Status=N'Closed' GROUP BY w.WaiterId,w.Name)
SELECT Name,COALESCE(Revenue,0) AS Revenue,DENSE_RANK() OVER(ORDER BY COALESCE(Revenue,0) DESC) AS RevenueRank FROM Revenue;
GO
EXEC dbo.CreateMenuItem 2,N'Demo tea',2;
DECLARE @DemoId INT=(SELECT MenuItemId FROM dbo.MenuItems WHERE Name=N'Demo tea');
EXEC dbo.ReadMenuItem @DemoId;
EXEC dbo.UpdateMenuItem @DemoId,2.50,1;
EXEC dbo.DeleteMenuItem @DemoId;
EXEC dbo.AddOrderItem 10,2,1;
BEGIN TRY
 EXEC dbo.AddOrderItem 1,2,1; -- Expected failure: closed order.
END TRY
BEGIN CATCH
 SELECT ERROR_NUMBER() AS ExpectedError,ERROR_MESSAGE() AS ExpectedMessage;
END CATCH;
GO
