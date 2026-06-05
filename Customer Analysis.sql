Use bikerstores;

-- View - Count Total Customer --


-- Total Customer --
Select
	COUNT(*) as [Total Customer]
From sales.customers;

-- Order Per Customer --
SELECT
CAST(
 (SELECT COUNT(*) FROM sales.orders) * 1.0 /
 (SELECT COUNT(*) FROM sales.customers)
AS DECIMAL(10,2)) AS [Orders Per Customer];

-- Gross Revenue Per Customer Before Discount --
SELECT
CAST(
SUM(quantity * list_price) * 1.0 /
(SELECT COUNT(*) FROM sales.customers)
AS DECIMAL(10,2)) AS [Gross Revenue Per CX]
FROM sales.order_items;

-- Net Revenue Per Customer After Discount --
SELECT
CAST(
SUM(quantity * list_price * (1-discount)) * 1.0 /
(SELECT COUNT(*) FROM sales.customers)
AS DECIMAL(10,2)) AS [Net Revenue Per CX]
FROM sales.order_items;

-- Customer Without Orders --
SELECT
COUNT(*) -
(SELECT COUNT(DISTINCT customer_id) FROM sales.orders)
AS [Customers Without Orders]
FROM sales.customers;

-- Customer WIth Orders --
SELECT
COUNT(DISTINCT customer_id) AS [Customers With Orders]
FROM sales.orders;

-- Order Count Per Customer --
SELECT
c.customer_id,
COUNT(o.order_id) AS order_count
FROM sales.customers c
LEFT JOIN sales.orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id;

-- Top 10 Customer By Revenue --
Select
	TOP 10
	a.customer_id,concat(a.first_name,' ', a.last_name) as [Full Name],
	COUNT(b.order_id) as [Order Count],
	SUM(quantity * list_price) as [Gross Revenue],
	SUM(quantity * list_price * (1-discount)) as [Net Revenue]
From sales.customers a
	Left JOIN sales.orders b on a.customer_id = b.customer_id
	Left JOIN sales.order_items c on b.order_id = c.order_id
Group by a.customer_id, a.first_name, a.last_name
Order by [Net Revenue] Desc;

-- Top 10 Customer By Revenue With GR & NR Contribution --
Select
	a.customer_id,concat(a.first_name,' ', a.last_name) as [Full Name],
	SUM(quantity * list_price) as [Gross Revenue],
	SUM(quantity * list_price * (1-discount)) as [Net Revenue],
	SUM(quantity * list_price)/SUM(SUM(c.quantity * c.list_price)) OVER () as [GR - Contribution],
	SUM(quantity * list_price * (1-discount))/SUM(SUM(c.quantity * c.list_price * (1 - c.discount))) OVER () as [NR - Contribution]
From sales.customers a
	Left JOIN sales.orders b on a.customer_id = b.customer_id
	Left JOIN sales.order_items c on b.order_id = c.order_id
Group by a.customer_id, a.first_name, a.last_name
Order by [Gross Revenue] Desc;

-- Cumulative NR and Contribution --
WITH CX_Revenue_contribution AS (
    SELECT
        a.customer_id,
        CONCAT(a.first_name,' ', a.last_name) AS [Full Name],
        SUM(c.quantity * c.list_price) AS [Gross Revenue],
        SUM(c.quantity * c.list_price * (1 - c.discount)) AS [Net Revenue]
    FROM sales.customers a
    JOIN sales.orders b ON a.customer_id = b.customer_id
    JOIN sales.order_items c ON b.order_id = c.order_id
    GROUP BY a.customer_id, a.first_name, a.last_name
),
CX_ranking_by_NR AS (
    SELECT
        crc.customer_id,
        crc.[Net Revenue],
        RANK() OVER (ORDER BY [Net Revenue] DESC) AS [CX Rank By NR]
    FROM CX_Revenue_contribution crc
),
Totals AS (
    SELECT SUM([Net Revenue]) AS TotalNR FROM CX_Revenue_contribution
)
SELECT
    a.*,
    b.[CX Rank By NR],
    SUM(a.[Net Revenue]) OVER (
        ORDER BY b.[CX Rank By NR] 
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS [Cumulative NR],
    SUM(a.[Net Revenue]) OVER (
        ORDER BY b.[CX Rank By NR] 
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) * 1.0 / t.TotalNR AS [Cumulative NR Contribution %]
FROM CX_Revenue_contribution a
JOIN CX_ranking_by_NR b ON a.customer_id = b.customer_id
CROSS JOIN Totals t;
