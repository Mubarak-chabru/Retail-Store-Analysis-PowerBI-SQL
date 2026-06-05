Use bikerstores;
-- Total Orders --
Select [Total Orders] = COUNT(order_id)
From sales.orders;

-- Net Revenue (Includes Fulfilled and Unfulfilled orders) And After Discount --
Select SUM(quantity * list_price * (1-discount)) as [Total Net Revenue]
From sales.order_items;

-- Gross Revenue (Includes Fulfilled and Unfulfilled orders) Before Discount --
Select SUM(quantity * list_price) as [Total Gross Revenue]
From sales.order_items;

-- Total Number of CX --
Select COUNT(*) as [Number Of CX] From sales.customers;

-- Number of Order Fulfilled --
Select COUNT(*) [Number Of Order Fulfilled] From sales.orders Where shipped_date is not null;

-- Number of Order Un-fulfilled --
Select COUNT(*) [Number Of Order Un-Fulfilled] From sales.orders Where shipped_date is null;

-- Average Order Value (Net)--
SELECT 
SUM(quantity * list_price * (1-discount)) / COUNT(DISTINCT order_id) AS AvgOrderValue
FROM sales.order_items;

-- Percentage of Order Fulfilled --
SELECT 
    CAST(COUNT(CASE WHEN shipped_date IS NOT NULL THEN 1 END) AS DECIMAL(10,2)) 
    / CAST(COUNT(*) AS DECIMAL(10,2))*100 AS FulfilledPercentage
FROM sales.orders;

-- Percentage of Order Unfulfilled --
SELECT 
    CAST(COUNT(CASE WHEN shipped_date IS NULL THEN 1 END) AS DECIMAL(10,2)) 
    / CAST(COUNT(*) AS DECIMAL(10,2))*100 AS UnfulfilledPercentage
FROM sales.orders;

-- Revenue Trend (Month) (Overall not byfucated by years --
Select
	MONTH(a.order_date) as [Month],
	SUM(b.quantity * list_price) as [Gross Revenue],
	SUM(b.quantity * list_price * (1-discount)) as [Net Revenue]
From sales.orders a 
	Join sales.order_items b on a.order_id = b.order_id
Group By MONTH(a.order_date)
Order by [Month];

-- Revenue Trend (Month & Year) --
Select
	YEAR(a.order_date) as [Year],
	MONTH(a.order_date) as [Month],
	SUM(b.quantity * list_price) as [Gross Revenue],
	SUM(b.quantity * list_price * (1-discount)) as [Net Revenue]
From sales.orders a 
	Join sales.order_items b on a.order_id = b.order_id
Group By  YEAR(a.order_date),MONTH(a.order_date)
Order by [year], [Month];

-- Order Trend (Month & Year) --
Select
	YEAR(a.order_date) as [Year],
	MONTH(a.order_date) as [Month],
	COUNT(*) as [Order Count]
From sales.orders a
Group By  YEAR(a.order_date),MONTH(a.order_date)
Order by [year], [Month];

-- Revenue By Category --
Select
	d.category_name as Category,
	SUM(b.quantity * b.list_price) as [Gross Revenue],
	SUM(b.quantity * b.list_price * (1-discount)) as [Net Revenue]
From sales.orders a 
	Join sales.order_items b on a.order_id = b.order_id
	Join production.products c on b.product_id = c.product_id
	Join production.categories d on c.category_id = d.category_id
Group By  category_name
Order by [Net Revenue];

-- Top 5 Product (By Revenue)
Select
	Top 5
	c.product_id [Product ID],
	c.product_name as [Product Name],
	SUM(b.quantity * b.list_price) as [Gross Revenue],
	SUM(b.quantity * b.list_price * (1-discount)) as [Net Revenue]
From sales.orders a 
	Join sales.order_items b on a.order_id = b.order_id
	Join production.products c on b.product_id = c.product_id
Group By   c.product_id,c.product_name
Order by [Gross Revenue] desc,[Net Revenue] desc;

-- Bottom 5 Product (By Revenue)
Select
	Top 5
	c.product_id [Product ID],
	c.product_name as [Product Name],
	SUM(b.quantity * b.list_price) as [Gross Revenue],
	SUM(b.quantity * b.list_price * (1-discount)) as [Net Revenue]
From sales.orders a 
	Join sales.order_items b on a.order_id = b.order_id
	Join production.products c on b.product_id = c.product_id
Group By   c.product_id,c.product_name
Order by [Gross Revenue] ,[Net Revenue] desc;

-- Revenue By Stores --
Select
	c.store_id [Store ID],
	c.store_name as [Store Name],
	SUM(b.quantity * b.list_price) as [Gross Revenue],
	SUM(b.quantity * b.list_price * (1-discount)) as [Net Revenue]
From sales.orders a 
	Join sales.order_items b on a.order_id = b.order_id
	Join sales.stores c on a.store_id = c.store_id
Group By c.store_id,c.store_name
Order by [Gross Revenue] desc,[Net Revenue] desc;

-- Order By Stores --
Select
	c.store_id [Store ID],
	c.store_name as [Store Name],
	COUNT(a.order_id) as [Order Count]
	
From sales.orders a 
	Join sales.stores c on a.store_id = c.store_id
Group By c.store_id,c.store_name
Order by [Order Count] desc;

-- Revenue by Month and Contribution Percentage --
SELECT
    YEAR(a.order_date) AS [Year],
    MONTH(a.order_date) AS [Month],
    SUM(b.quantity * b.list_price * (1 - b.discount)) AS [Net Revenue],
    SUM(b.quantity * b.list_price * (1 - b.discount))
        / SUM(SUM(b.quantity * b.list_price * (1 - b.discount))) OVER () AS [Revenue Contributor by Month]
FROM sales.orders a
JOIN sales.order_items b ON a.order_id = b.order_id
-- Where YEAR(a.order_date) = '2016' (Optional) --
GROUP BY YEAR(a.order_date), MONTH(a.order_date)
ORDER BY [Revenue Contributor by Month] desc;