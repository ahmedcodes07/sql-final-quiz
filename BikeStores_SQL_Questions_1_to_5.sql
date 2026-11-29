
-- Q1. Holiday catalog shortlist
SELECT
    p.product_name,
    p.model_year,
    p.list_price
FROM production.products AS p
WHERE p.model_year IN (2017, 2018)
  AND p.list_price BETWEEN 500 AND 2000
  AND p.product_name NOT LIKE '%Frame%'
ORDER BY
    p.list_price DESC,
    p.product_id ASC
OFFSET 10 ROWS
FETCH NEXT 10 ROWS ONLY;


-- Q2. Unshipped Pending and Processing orders
SELECT
    o.order_id,
    o.order_date,
    o.required_date,
    o.order_status
FROM sales.orders AS o
WHERE o.shipped_date IS NULL
  AND o.order_status IN (1, 2)
ORDER BY
    o.order_date ASC,
    o.order_id ASC;

-- Q2. Corrected query: Pending or Processing orders from store 1
SELECT
    o.order_id,
    o.store_id,
    o.order_status
FROM sales.orders AS o
WHERE o.order_status IN (1, 2)
  AND o.store_id = 1;



-- Q3. Orders placed in 2017 with customer, store and staff names
SELECT
    o.order_id,
    o.order_date,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    s.store_name,
    CONCAT(st.first_name, ' ', st.last_name) AS staff_name
FROM sales.orders AS o
INNER JOIN sales.customers AS c
    ON c.customer_id = o.customer_id
INNER JOIN sales.stores AS s
    ON s.store_id = o.store_id
INNER JOIN sales.staffs AS st
    ON st.staff_id = o.staff_id
WHERE o.order_date >= '20170101'
  AND o.order_date < '20180101'
ORDER BY
    o.order_date ASC,
    o.order_id ASC;

-- Q3. Products with no stock row in production.stocks
SELECT
    p.product_id,
    p.product_name,
    b.brand_name
FROM production.products AS p
INNER JOIN production.brands AS b
    ON b.brand_id = p.brand_id
LEFT JOIN production.stocks AS stk
    ON stk.product_id = p.product_id
WHERE stk.product_id IS NULL;

-- Q4. Brand portfolio summary
SELECT
    b.brand_name,
    COUNT(p.product_id) AS product_count,
    CAST(ROUND(AVG(p.list_price), 2) AS DECIMAL(12, 2)) AS avg_price,
    MAX(p.list_price) AS max_price
FROM production.brands AS b
INNER JOIN production.products AS p
    ON p.brand_id = b.brand_id
GROUP BY
    b.brand_id,
    b.brand_name
HAVING COUNT(p.product_id) >= 10
   AND AVG(p.list_price) > 1000
ORDER BY
    avg_price DESC,
    b.brand_name ASC;



-- Q5. Completed-order net revenue per store and year
SELECT
    s.store_name,
    YEAR(o.order_date) AS order_year,
    COUNT(DISTINCT o.order_id) AS order_count,
    CAST(
        ROUND(
            SUM(oi.quantity * oi.list_price * (1 - oi.discount)),
            2
        ) AS DECIMAL(18, 2)
    ) AS net_revenue
FROM sales.orders AS o
INNER JOIN sales.order_items AS oi
    ON oi.order_id = o.order_id
INNER JOIN sales.stores AS s
    ON s.store_id = o.store_id
WHERE o.order_status = 4
GROUP BY
    s.store_id,
    s.store_name,
    YEAR(o.order_date)
HAVING SUM(
    oi.quantity * oi.list_price * (1 - oi.discount)
) > 200000
ORDER BY
    s.store_name ASC,
    order_year ASC;

