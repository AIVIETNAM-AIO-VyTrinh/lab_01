-- Kiểm tra khách hàng chưa có thành phố
SELECT customer_id, full_name, city
FROM core.customers
WHERE city IS NULL
ORDER BY customer_id;

-- Tìm các thành phố có ít nhất 100 khách hàng active
SELECT city, COUNT(*) AS active_customers
FROM core.customers
WHERE status = 'active'
GROUP BY city
HAVING COUNT(*) >= 100
ORDER BY active_customers DESC, city;