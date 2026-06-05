Use bikerstores;

-- Top 5 Products By Revenue --
Select
	TOP 5
	a.product_id,
	a.product_name,
	COUNT(distinct(b.order_id)) as [Order Count],
	SUM(b.quantity * b.list_price) as [Gross Revenue],
	SUM(b.quantity * b.list_price * (1 - Discount)) as [Net Revenue]
From production.products a
	Left Join sales.order_items b on a.product_id = b.product_id
Group by a.product_id, a.product_name
Order by [Net Revenue] Desc;

-- Top 3 Category By Revenue --
Select
	TOP 3
	c.category_id,
	c.category_name,
	COUNT(distinct(b.order_id)) as [Order Count],
	SUM(b.quantity * b.list_price) as [Gross Revenue],
	SUM(b.quantity * b.list_price * (1 - Discount)) as [Net Revenue]
From production.categories c
	left JOIN production.products a on c.category_id = a.category_id
	Left JOIN sales.order_items b on a.product_id = b.product_id
Group by c.category_id, c.category_name
Order by [Net Revenue] Desc;

-- Revenue By Categories --
Select
	c.category_id,
	c.category_name,
	-- COUNT(distinct(b.order_id)) as [Order Count], OPtional --
	SUM(b.quantity * b.list_price) as [Gross Revenue],
	SUM(b.quantity * b.list_price * (1 - Discount)) as [Net Revenue]
From production.categories c
	left JOIN production.products a on c.category_id = a.category_id
	Left JOIN sales.order_items b on a.product_id = b.product_id
Group by c.category_id, c.category_name
Order by [Net Revenue] Desc;

-- Order By Product --
Select
	a.product_id,
	a.product_name,
	COUNT(Distinct b.order_id) as [Order Count]
From production.products a
	Left Join sales.order_items b on a.product_id = b.product_id
Group By a.product_id, a.product_name
Order By [Order Count] desc;

-- Fulfilled VS Unfulfilled Orders By Product --
Select
	a.product_id,
	a.product_name,
	SUM(Case WHEN shipped_date is not null then 1 else 0 end) as [Fulfilled Order Count],
	SUM(Case WHEN shipped_date is null then 1 else 0 end) as [UnFulfilled Order Count]
From production.products a
	Left JOIN sales.order_items b on a.product_id = b.product_id
	Left JOIN sales.orders c on b.order_id = c.order_id
Group By a.product_id, a.product_name
Order By [Fulfilled Order Count] Desc;
 
-- Brand Performance --
Select
	a.brand_id,
	a.brand_name,
	COUNT(distinct(c.order_id)) as [Order Count],
	Count(Distinct (case when d.shipped_date is not null then c.order_id end)) as [Fulfilled Order Count],
	Count(Distinct (case when d.shipped_date is null then c.order_id end)) as [UnFulfilled Order Count],
	SUM(c.quantity * c.list_price) as [Gross Revenue],
	SUM(c.quantity * c.list_price * (1 - c.discount)) as [Net Revenue]
From production.brands a
	Left Join production.products b on a.brand_id = b.brand_id
	Left Join sales.order_items c on b.product_id = c.product_id
	Left Join sales.orders d on c.order_id = d.order_id
Group By a.brand_id, a.brand_name;

-- Few SKU Generate Majority of Revenue --
-- CTE to calculate Net Revenue, Rank, and Totals by Product --
WITH ProductRevenue AS (
    SELECT 
        a.product_id,
        a.product_name,
        CAST(SUM(b.quantity * b.list_price * (1 - b.discount)) AS decimal(10,2)) AS Net_Revenue, 
        -- Net Revenue by product

        ROW_NUMBER() OVER (ORDER BY SUM(b.quantity * b.list_price * (1 - b.discount)) DESC) AS Revenue_Rank, 
        -- Rank products by Net Revenue, highest revenue = rank 1

        COUNT(a.product_id) OVER() AS Total_Products, 
        -- Total number of products (OVER() ensures no grouping loss)

        CAST(SUM(SUM(b.quantity * b.list_price * (1 - b.discount))) OVER() AS decimal(10,2)) AS Total_Revenue 
        -- Overall Net Revenue across all products
    FROM production.products a
    Left JOIN sales.order_items b 
        ON a.product_id = b.product_id
    GROUP BY a.product_id, a.product_name
),

-- CTE to calculate contribution metrics
RevenueContribution AS (
    SELECT
        product_id,
        product_name,
        Net_Revenue,
        Revenue_Rank,
        Net_Revenue / Total_Revenue AS Revenue_Share, 
        -- Share of total revenue contributed by this product

        Revenue_Rank * 1.0 / Total_Products AS Product_Share 
        -- Position of product relative to total count (normalized rank)
    FROM ProductRevenue
)

-- Final output with cumulative contribution
SELECT
    product_id,
    product_name,
    Net_Revenue,
    SUM(Revenue_Share) OVER (
        ORDER BY Revenue_Rank 
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS Cumulative_Revenue_Share, 
    -- Running contribution: current + previous product’s share

    Product_Share
FROM RevenueContribution;

-- Order By Category --
Select
	c.category_id,c.category_name,
	COUNT(Distinct b.order_id) as [Order Count]
From production.categories c
	Left Join production.products a on c.category_id = a.category_id
	Left Join sales.order_items b on a.product_id = b.product_id
Group By c.category_id, c.category_name
Order By [Order Count] desc;

-- ProductFulfillmentPerformanceAndContribution --

WITH ProductOrders AS (
    SELECT 
        a.product_id,
        a.product_name,
        COUNT(b.product_id) AS Total_Orders_For_Product, -- All orders (fulfilled + unfulfilled) for this product
        SUM(CASE WHEN c.shipped_date IS NOT NULL THEN 1 ELSE 0 END) AS Fulfilled_Orders_For_Product,
        SUM(CASE WHEN c.shipped_date IS NULL THEN 1 ELSE 0 END) AS Unfulfilled_Orders_For_Product
    FROM production.products a
        LEFT JOIN sales.order_items b ON a.product_id = b.product_id
        LEFT JOIN sales.orders c ON b.order_id = c.order_id
    GROUP BY a.product_id, a.product_name
),
AllProductTotals AS (
    SELECT
        SUM(CASE WHEN c.shipped_date IS NOT NULL THEN 1 ELSE 0 END) AS Total_Fulfilled_Items,
        SUM(CASE WHEN c.shipped_date IS NULL THEN 1 ELSE 0 END) AS Total_Unfulfilled_Items
    FROM production.products a
        LEFT JOIN sales.order_items b ON a.product_id = b.product_id
        LEFT JOIN sales.orders c ON b.order_id = c.order_id
)

SELECT
    a.product_id,
    a.product_name,
    a.Total_Orders_For_Product,
    a.Fulfilled_Orders_For_Product,
    a.Unfulfilled_Orders_For_Product,

    -- Operational KPI: product’s own fulfillment reliability
    CASE 
        WHEN a.Total_Orders_For_Product = 0 THEN 0 
        ELSE (a.Fulfilled_Orders_For_Product * 1.0) / a.Total_Orders_For_Product 
    END AS Product_Fulfillment_Rate,

    CASE 
        WHEN a.Total_Orders_For_Product = 0 THEN 0 
        ELSE (a.Unfulfilled_Orders_For_Product * 1.0) / a.Total_Orders_For_Product 
    END AS Product_Unfulfillment_Rate,

    -- Supply Chain KPI: product’s contribution to total fulfilled items
    CASE 
        WHEN c.Total_Fulfilled_Items = 0 THEN 0 
        ELSE (a.Fulfilled_Orders_For_Product * 1.0) / c.Total_Fulfilled_Items 
    END AS Contribution_To_Fulfilled_Items,

    -- Supply Chain KPI: product’s contribution to total unfulfilled items
    CASE 
        WHEN c.Total_Unfulfilled_Items = 0 THEN 0 
        ELSE (a.Unfulfilled_Orders_For_Product * 1.0) / c.Total_Unfulfilled_Items 
    END AS Contribution_To_Unfulfilled_Items

FROM ProductOrders a
CROSS JOIN AllProductTotals c
ORDER BY a.Fulfilled_Orders_For_Product DESC;
