USE mysql_exercise;

-- 目标：体验“字段没有索引”导致的全表扫描。

-- 慢 SQL：查询某个用户在一段时间内的订单。
EXPLAIN
SELECT id, order_no, customer_id, status, total_amount, created_at
FROM orders
WHERE customer_id = 12345
  AND created_at >= '2024-01-01'
ORDER BY created_at DESC
LIMIT 50;

EXPLAIN ANALYZE
SELECT id, order_no, customer_id, status, total_amount, created_at
FROM orders
WHERE customer_id = 12345
  AND created_at >= '2024-01-01'
ORDER BY created_at DESC
LIMIT 50;

-- 观察点：
-- 1. orders 有 300000 行，但 customer_id 没有索引。
-- 2. EXPLAIN 的 key 大概率是 NULL。
-- 3. rows 越大，说明 MySQL 需要检查的候选行越多。

-- 优化：等值字段 customer_id 放前面，范围和排序字段 created_at 放后面。
ALTER TABLE orders
  ADD INDEX idx_orders_customer_created (customer_id, created_at, id);

EXPLAIN
SELECT id, order_no, customer_id, status, total_amount, created_at
FROM orders
WHERE customer_id = 12345
  AND created_at >= '2024-01-01'
ORDER BY created_at DESC
LIMIT 50;

EXPLAIN ANALYZE
SELECT id, order_no, customer_id, status, total_amount, created_at
FROM orders
WHERE customer_id = 12345
  AND created_at >= '2024-01-01'
ORDER BY created_at DESC
LIMIT 50;

-- 复盘：这是业务里最常见的一类慢 SQL：where 条件合理，但索引缺失。
-- 此时按需求建立索引即可

-- 110ms VS  0.71ms
