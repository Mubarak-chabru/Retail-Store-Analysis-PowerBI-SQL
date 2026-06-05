Use bikerstores;
-- MCHABRU\MCHABRU -- Bikerstores --
-- Order by Days --
Select
	CAST(order_date as date) as [Date],
	COUNT(*) as [Order Count]
From sales.orders
Group by CAST(order_date as date)
Order by [Date];

-- Order By Week --
Select
	YEAR(order_date) as [Year],
	DATEPART(week,order_date) as [Week Number],
	COUNT(*) as [Order Count]
From sales.orders
Group By YEAR(order_date), DATEPART(week,order_date)
Order By [Year],[Week Number];

-- Order Status (Fulfilled VS Unfulfilled Order) --
Select
	order_id,
	Case When shipped_date > required_date Then 'Late'
		When shipped_date = required_date Then 'On-Time'
		when shipped_date is null Then 'Not Shipped'
		Else 'Before Time' end As [Order Tracking],
	Case when shipped_date IS NULL Then 'Unfulfilled' Else 'Fulfilled' end as [Order Status]
From sales.orders;

-- Fulfilled VS Unfulfilled Count--
Select
SUM(Case When shipped_date is not null THEN 1 else 0 end) as [Fulfilled Order Count],
SUM(case When Shipped_date is null THEN 1 else 0 end) as [Unfulfilled Order Count]
From sales.orders;

-- Fulfilled VS Unfulfilled Ratio --
WIth [Order_Status_Count] as (Select
Count(*) as [Total Order],
COUNT(Case When shipped_date is not null THEN 1 end) as [Fulfilled],
COUNT(case When Shipped_date is null THEN 1 end) as [Unfulfilled]
From sales.orders)
Select
	CAST(Fulfilled*100.0 /[Total Order]as decimal(10,2)) as [Fulfilled Order ratio],
	CAST(Unfulfilled*100.0 /[Total Order] as decimal(10,2)) as [Unfulfilled Order ratio]
From Order_Status_Count;

-- Order By Store --
Select
	b.store_id,
	b.store_name,
	COUNT(a.order_id) as [Order Count]
From sales.orders a
	Join sales.stores b on a.store_id = b.store_id
Group By b.store_id, b.store_name
Order By [Order Count] Desc;

-- Order By Customer --
Select
	b.customer_id,
	CONCAT(b.first_name,' ',b.last_name) as Full_name,
	COUNT(a.order_id) as [Order Count]
From sales.orders a
	Join sales.customers b on a.customer_id = b.customer_id
Group By b.customer_id, b.first_name, b.last_name
Order By [Order Count] desc;

-- Order By Employee --
Select
	b.staff_id,
	CONCAT(b.first_name,' ',b.last_name) as Full_name,
	COUNT(a.order_id) as [Order Count],
	COUNT(a.order_id)*1.0/(Select COUNT(*) from sales.orders) as [Order Contribution]
From sales.orders a
	Join sales.staffs b on a.staff_id = b.staff_id
Group By b.staff_id, b.first_name, b.last_name
Order By [Order Count] desc;

-- Revenue Per Order --
Select
	a.order_id,
	SUM(quantity * list_price) as [Gross Revenue], -- Before Discount --
	SUM(quantity * list_price * (1-discount)) as [Net Revenue] -- After Discount --
From sales.orders a
	Join sales.order_items b on a.order_id = b.order_id
Group By a.order_id
Order By [Net Revenue];

-- Avg GR & NR Value By Order (Fulfilled & Unfulfilled) --
WITH Order_count AS (
    SELECT COUNT(order_id) AS [Total Orders]
    FROM sales.orders
),
Revenue AS (
    SELECT
        SUM(quantity * list_price) AS [Gross Revenue],
        SUM(quantity * list_price * (1 - discount)) AS [Net Revenue]
    FROM sales.order_items
)
SELECT 
    CAST([Gross Revenue] * 1.0 / [Total Orders] AS DECIMAL(10,2)) AS [GR per Order],
    CAST([Net Revenue] * 1.0 / [Total Orders] AS DECIMAL(10,2)) AS [NR per Order]
FROM Order_count, Revenue;


-- Net Average Order Value (AOV) (ONLY Fulfilled Orders) --
WITH Order_count AS (
    SELECT COUNT(order_id) AS [Total Orders]
    FROM sales.orders where shipped_date is not null
),
Revenue AS (
    SELECT
        SUM(quantity * list_price) AS [Gross Revenue],
        SUM(quantity * list_price * (1 - discount)) AS [Net Revenue]
    FROM sales.order_items a join sales.orders b on a.order_id = b.order_id
	where b.shipped_date is not null
)
SELECT 
    CAST([Gross Revenue] * 1.0 / [Total Orders] AS DECIMAL(10,2)) AS [GR per Order],
    CAST([Net Revenue] * 1.0 / [Total Orders] AS DECIMAL(10,2)) AS [NR per Order]
FROM Order_count, Revenue;

-- Average Order Value (AOV) (Only Unfulfilled orders) Loss per order due to not delivered --
WITH Order_count AS (
    SELECT COUNT(order_id) AS [Total Orders]
    FROM sales.orders where shipped_date is null
),
Revenue AS (
    SELECT
        SUM(quantity * list_price) AS [Gross Revenue],
        SUM(quantity * list_price * (1 - discount)) AS [Net Revenue]
    FROM sales.order_items a join sales.orders b on a.order_id = b.order_id
	where b.shipped_date is null
)
SELECT 
    CAST([Gross Revenue] * 1.0 / [Total Orders] AS DECIMAL(10,2)) AS [GR per Order],
    CAST([Net Revenue] * 1.0 / [Total Orders] AS DECIMAL(10,2)) AS [NR per Order]
FROM Order_count, Revenue;

-- Total Orders --
Select COUNT(*) as [Total Orders] From sales.orders;
