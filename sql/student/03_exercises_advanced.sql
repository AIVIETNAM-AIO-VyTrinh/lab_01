-- Buổi 3
-- TODO 1: Refactor business report bằng CTE nhiều bước.
SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'core'
ORDER BY table_name, ordinal_position;

WITH order_base AS (
    SELECT
        order_date::date AS sales_date,
        order_total
    FROM core.orders
    WHERE order_date IS NOT NULL
),
daily_report AS (
    SELECT
        sales_date,
        COUNT(*) AS order_count,
        SUM(order_total) AS daily_revenue
    FROM order_base
    GROUP BY sales_date
)
SELECT sales_date, order_count, daily_revenue
FROM daily_report
ORDER BY sales_date;
-- TODO 2: Running revenue theo ngày.
WITH daily_sales AS (
    SELECT
        order_date::date AS sales_date,
        SUM(order_total) AS daily_revenue
    FROM core.orders
    WHERE order_date IS NOT NULL
    GROUP BY order_date::date
)
SELECT
    sales_date,
    daily_revenue,
    SUM(daily_revenue) OVER (
        ORDER BY sales_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_revenue
FROM daily_sales
ORDER BY sales_date;
-- TODO 3: DENSE_RANK product trong từng category.
SELECT
    category_id,
    product_id,
    product_name,
    unit_price,
    DENSE_RANK() OVER (
        PARTITION BY category_id
        ORDER BY unit_price DESC NULLS LAST
    ) AS product_rank
FROM core.products
ORDER BY category_id, product_rank, product_id;
-- TODO 4: first_purchase, recency, frequency, monetary.
WITH order_base AS (
    SELECT
        customer_id,
        order_date::date AS purchase_date,
        order_total
    FROM core.orders
    WHERE customer_id IS NOT NULL
      AND order_date IS NOT NULL
),
analysis_date AS (
    SELECT MAX(purchase_date) AS as_of_date
    FROM order_base
),
customer_summary AS (
    SELECT
        customer_id,
        MIN(purchase_date) AS first_purchase,
        MAX(purchase_date) AS last_purchase,
        COUNT(*) AS frequency,
        SUM(order_total) AS monetary
    FROM order_base
    GROUP BY customer_id
)
SELECT
    c.customer_id,
    c.first_purchase,
    c.last_purchase,
    a.as_of_date - c.last_purchase AS recency_days,
    c.frequency,
    c.monetary
FROM customer_summary AS c
CROSS JOIN analysis_date AS a
ORDER BY c.customer_id;
-- TODO 5: cohort_month × activity_month.
WITH monthly_activity AS (
    SELECT DISTINCT
        customer_id,
        DATE_TRUNC('month', order_date::date)::date AS activity_month
    FROM core.orders
    WHERE customer_id IS NOT NULL
      AND order_date IS NOT NULL
),
customer_cohorts AS (
    SELECT
        customer_id,
        MIN(activity_month) AS cohort_month
    FROM monthly_activity
    GROUP BY customer_id
)
SELECT
    c.cohort_month,
    a.activity_month,
    COUNT(*) AS active_customers
FROM customer_cohorts AS c
JOIN monthly_activity AS a ON a.customer_id = c.customer_id
GROUP BY c.cohort_month, a.activity_month
ORDER BY c.cohort_month, a.activity_month;
