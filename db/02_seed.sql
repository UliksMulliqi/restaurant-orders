USE RestaurantOrdersDB;
GO
INSERT dbo.[Tables](TableNumber) VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10);
INSERT dbo.Categories(Name) VALUES (N'Mains'),(N'Drinks'),(N'Desserts');
INSERT dbo.Waiters(Name,IsActive) VALUES (N'Waiter 1',1),(N'Waiter 2',1),(N'Waiter 3',1),(N'Waiter 4',1),(N'Waiter 5',1),(N'Waiter 6',1),(N'Waiter 7',1),(N'Waiter 8',1),(N'Waiter 9',1),(N'Waiter 10',0);
INSERT dbo.MenuItems(CategoryId,Name,Price,IsAvailable) VALUES
(1,N'Pizza',6,1),(1,N'Burger',5,1),(1,N'Pasta',7,1),(1,N'Salad',4,1),(2,N'Water',1,1),(2,N'Coffee',2,1),(2,N'Juice',2.5,1),(3,N'Cake',3,1),(3,N'Ice cream',2,1),(3,N'Pie',3.5,0);
INSERT dbo.Orders(TableId,WaiterId,Status) VALUES (1,1,N'Closed'),(2,2,N'Closed'),(3,3,N'Closed'),(4,4,N'Closed'),(5,5,N'Closed'),(6,6,N'Open'),(7,7,N'Open'),(8,8,N'Open'),(9,9,N'Open'),(10,9,N'Open');
INSERT dbo.OrderItems(OrderId,MenuItemId,Quantity,UnitPrice) VALUES (1,1,2,6),(2,1,2,6),(3,1,2,6),(4,1,2,6),(5,1,2,6),(6,1,2,6),(7,1,2,6),(8,1,2,6),(9,1,2,6),(1,5,1,1),(2,6,2,2);
