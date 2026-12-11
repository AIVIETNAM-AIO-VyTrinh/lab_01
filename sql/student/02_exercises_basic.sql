-- Buổi 2: 10 business questions
-- TODO 1: Tổng số khách hàng active theo city
SELECT city, COUNT(*) AS active_customers
FROM core.customers
WHERE status = 'active'
GROUP BY city
ORDER BY active_customers DESC, city;
-- TODO 2: Top 10 sản phẩm có unit_price cao nhất
SELECT product_id, product_name, unit_price
FROM core.products
ORDER BY unit_price DESC, product_id ASC
LIMIT 10;
-- TODO 3: Số đơn theo ngày và status
SELECT
    (order_date AT TIME ZONE 'Asia/Ho_Chi_Minh')::date AS order_day,
    status,
    COUNT(*) AS order_count
FROM core.orders
GROUP BY order_day, status
ORDER BY order_day, status;
-- TODO 4: Revenue/AOV của completed orders theo tháng
SELECT
    DATE_TRUNC('month', order_date AT TIME ZONE 'Asia/Ho_Chi_Minh')::date AS order_month,
    COUNT(*) AS completed_orders,
    SUM(order_total) AS revenue,
    ROUND(AVG(order_total), 2) AS aov
FROM core.orders
WHERE status = 'completed'
GROUP BY order_month
ORDER BY order_month;
-- TODO 5: Revenue theo category
SELECT
    c.category_id,
    c.category_name,
    SUM(oi.quantity * oi.unit_price - oi.discount_amount) AS revenue
FROM core.order_items AS oi
JOIN core.orders AS o ON o.order_id = oi.order_id
JOIN core.products AS p ON p.product_id = oi.product_id
JOIN core.categories AS c ON c.category_id = p.category_id
WHERE o.status = 'completed'
GROUP BY c.category_id, c.category_name
ORDER BY revenue DESC, c.category_id;
-- TODO 6: Top 10 customers theo revenue
SELECT
    c.customer_id,
    c.full_name,
    COUNT(*) AS completed_orders,
    SUM(o.order_total) AS revenue
FROM core.orders AS o
JOIN core.customers AS c ON c.customer_id = o.customer_id
WHERE o.status = 'completed'
GROUP BY c.customer_id, c.full_name
ORDER BY revenue DESC, c.customer_id
LIMIT 10;
-- TODO 7: Top 10 products theo quantity
SELECT
    p.product_id,
    p.product_name,
    SUM(oi.quantity) AS total_quantity
FROM core.order_items AS oi
JOIN core.orders AS o ON o.order_id = oi.order_id
JOIN core.products AS p ON p.product_id = oi.product_id
WHERE o.status = 'completed'
GROUP BY p.product_id, p.product_name
ORDER BY total_quantity DESC, p.product_id
LIMIT 10;
-- TODO 8: Payment success rate
SELECT
    COUNT(*) AS total_payments,
    COUNT(*) FILTER (WHERE payment_status = 'success') AS successful_payments,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE payment_status = 'success')
        / NULLIF(COUNT(*), 0),
        2
    ) AS success_rate_pct
FROM core.payments;
-- TODO 9: Revenue theo channel
SELECT
    channel,
    COUNT(*) AS completed_orders,
    SUM(order_total) AS revenue
FROM core.orders
WHERE status = 'completed'
GROUP BY channel
ORDER BY revenue DESC, channel;
-- TODO 10: Đối soát SUM(order_total) với tổng item net amount
WITH order_totals AS (
    SELECT SUM(order_total) AS total_from_orders
    FROM core.orders
),
item_totals AS (
    SELECT SUM(quantity * unit_price - discount_amount) AS total_from_items
    FROM core.order_items
)
SELECT
    total_from_orders,
    total_from_items,
    total_from_orders - total_from_items AS difference
FROM order_totals
CROSS JOIN item_totals;
