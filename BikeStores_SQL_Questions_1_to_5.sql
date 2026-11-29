/*
    BikeStores SQL Assessment — Solutions for Questions 1–5
    SQL Server (T-SQL)

    Run this script in the BikeStores database.
    All table references are schema-qualified.
*/

-- =========================================================
-- SECTION A: BASIC
-- =========================================================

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

-- Explanation:
-- ORDER BY defines the row sequence used by OFFSET/FETCH.
-- product_id is a unique tie-breaker so pagination is deterministic
-- when two or more products have the same list_price.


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

-- Explanation:
-- The original condition is evaluated as:
-- order_status = 1 OR (order_status = 2 AND store_id = 1).
-- Therefore, it returns Pending orders from every store and
-- Processing orders from store 1 only.
-- Use IS NULL rather than = NULL because comparisons with NULL
-- evaluate to UNKNOWN under SQL Server's three-valued logic.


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

-- Explanation:
-- INNER JOIN would exclude products without a matching stock row;
-- LEFT JOIN preserves those products so they can be identified
-- by checking for NULL in the stock table's product_id.


-- =========================================================
-- SECTION B: INTERMEDIATE
-- =========================================================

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

-- Logical clause order (simplified):
-- FROM -> ON/JOIN -> WHERE -> GROUP BY -> HAVING
-- -> SELECT -> DISTINCT -> ORDER BY -> OFFSET/FETCH.
--
-- product_count cannot be referenced in HAVING because HAVING is
-- logically evaluated before the SELECT list creates that alias.
-- Repeat the aggregate expression in HAVING instead.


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

-- Explanation:
-- COUNT(o.order_id) would count an order once for every order-item
-- row and would therefore inflate the order count.
-- COUNT(DISTINCT o.order_id) counts each order only once.
