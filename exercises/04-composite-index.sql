USE mysql_exercise;

-- 目标：理解联合索引的顺序和最左前缀。

ALTER TABLE orders
  ADD INDEX idx_orders_status_created (status, created_at, id);

-- 命中联合索引：status 是最左列，created_at 是范围列。
EXPLAIN
SELECT id, order_no, status, created_at
FROM orders
WHERE status = 'paid'
  AND created_at >= '2024-01-01'
ORDER BY created_at DESC
LIMIT 50;

-- 不能很好使用这个联合索引：跳过了最左列 status。
EXPLAIN
SELECT id, order_no, status, created_at
FROM orders
WHERE created_at >= '2024-01-01'
ORDER BY created_at DESC
LIMIT 50;

-- 如果这类查询也很常见，需要另建以 created_at 开头的索引。
ALTER TABLE orders
  ADD INDEX idx_orders_created_id (created_at, id);

EXPLAIN
SELECT id, order_no, status, created_at
FROM orders
WHERE created_at >= '2024-01-01'
ORDER BY created_at DESC
LIMIT 50;

-- 复盘：联合索引不是“包含字段就行”，字段顺序要服务查询模式。
