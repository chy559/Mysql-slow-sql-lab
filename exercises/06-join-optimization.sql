USE mysql_exercise;

-- 目标：定位 JOIN 慢在驱动表、被驱动表和关联字段索引。

-- 慢 SQL：查某个用户的订单和明细。order_items.order_id 没索引时 JOIN 成本会很高。
EXPLAIN ANALYZE
SELECT o.id, o.order_no, o.customer_id, oi.product_id, oi.quantity, oi.amount
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
WHERE o.customer_id = 8888
  AND o.created_at >= '2024-01-01'
ORDER BY o.created_at DESC
LIMIT 100;

-- 优化：两个关联方向都补索引。
ALTER TABLE orders
  ADD INDEX idx_orders_customer_created (customer_id, created_at, id);

ALTER TABLE order_items
  ADD INDEX idx_order_items_order_product (order_id, product_id, quantity, amount);

EXPLAIN ANALYZE
SELECT o.id, o.order_no, o.customer_id, oi.product_id, oi.quantity, oi.amount
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
WHERE o.customer_id = 8888
  AND o.created_at >= '2024-01-01'
ORDER BY o.created_at DESC
LIMIT 100;

-- 观察点：
-- 1. orders 是否先通过 customer_id 缩小范围。
-- 2. order_items 是否用 order_id 做 ref 查询。
-- 3. rows 和 loops 是否明显下降。
