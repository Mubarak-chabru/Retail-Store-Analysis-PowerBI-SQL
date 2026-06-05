Use bikerstores;

-- Number of Stores --
Select COUNT(*) as [No. Of Stores] from sales.stores;

-- Revenue By Store --
Select
	a.store_id, a.store_name,
	CAST(SUM(c.quantity * c.list_price) as decimal(10,2)) as [Gross Revenue],
	CAST(SUM(c.quantity * c.list_price * (1 - discount)) as decimal(10,2)) as [Net Revenue]
From sales.stores a
	Left JOIN sales.orders b on a.store_id = b.store_id
	Left JOIN sales.order_items c on b.order_id = c.order_id
Group By a.store_id, a.store_name
Order By [Net Revenue] desc;

-- Order By Store --
Select
	a.store_id, a.store_name,
	COUNT(b.order_id) as [Order Count]
From sales.stores a
	Left Join sales.orders b on a.store_id = b.store_id
Group By a.store_id, a.store_name
Order by [Order Count] desc;

-- Order By Store in details (Fulfilled and Unfulfilled Orders) --
Select
	a.store_id, a.store_name,
	SUM(Case when shipped_date is not null then 1 else 0 end) as [Fulfilled Order Count],
	SUM(Case when shipped_date is null then 1 else 0 end) as [Unfulfilled Order Count]
From sales.stores a
	Left JOIN sales.orders b on a.store_id = b.store_id
Group by a.store_id, a.store_name
Order By [Fulfilled Order Count] desc;

-- Revenue Per Employee --
Select
	a.staff_id, CONCAT(a.first_name, ' ' , a.last_name) as [Employee Name],
	CAST(SUM(c.quantity * c.list_price) as decimal(10,2)) as [Gross Revenue],
	CAST(SUM(c.quantity * c.list_price * (1 - discount)) as decimal(10,2)) as [Net Revenue]
From sales.staffs a
	Left JOIN sales.orders b on a.staff_id = b.staff_id
	Left JOIN sales.order_items c on b.order_id = c.order_id
Group By a.staff_id, a.first_name, a.last_name
Order By [Net Revenue] Desc;

-- Order Per Employee --
Select
	a.staff_id, CONCAT(a.first_name, ' ' , a.last_name) as [Employee Name],
	COUNT(b.order_id) as [Order Count]
From sales.staffs a
	Left Join sales.orders b on a.staff_id = b.staff_id
Group By a.staff_id, a.first_name, a.last_name
Order by [Order Count] desc;

-- Order Per Employee in details (Fulfilled and Unfulfilled Orders) --
Select
	a.staff_id,CONCAT(a.first_name, ' ' , a.last_name) as [Employee Name],
	SUM(Case when shipped_date is not null then 1 else 0 end) as [Fulfilled Order Count],
	SUM(Case when shipped_date is null then 1 else 0 end) as [Unfulfilled Order Count]
From sales.staffs a
	Left JOIN sales.orders b on a.staff_id = b.staff_id
Group by a.staff_id, a.first_name, a.last_name
Order By [Fulfilled Order Count] desc;

-- Fulfillment Rate by Employee --
WITH Order_details_per_Employee as (Select
	a.staff_id,CONCAT(a.first_name, ' ' , a.last_name) as [Employee Name],
	SUM(Case when shipped_date is not null then 1 else 0 end) as [Fulfilled Order Count],
	SUM(Case when shipped_date is null then 1 else 0 end) as [Unfulfilled Order Count],
	COUNT(b.order_id) as [Order Per Employee]
From sales.staffs a
	Left JOIN sales.orders b on a.staff_id = b.staff_id
Group by a.staff_id, a.first_name, a.last_name)
Select
	staff_id, [Employee Name],
	Case WHEN [Fulfilled Order Count] = 0 THEN 0 Else 
	[Fulfilled Order Count] * 1.0/[Order Per Employee] End as [Fulfillment rate]
From Order_details_per_Employee
Order By [Fulfillment rate] desc;

-- Which Store perform best and why --
-- Answer is store 1 perform best as it has Generated Highest Net Revenue $21212816.01 --