USE mysql_exercise;

-- 目标：理解深分页为什么慢，以及如何改成延迟关联或游标分页。

-- 慢 SQL：OFFSET 越大，MySQL 需要跳过的记录越多。
EXPLAIN ANALYZE
SELECT id, order_no, customer_id, status, total_amount, created_at
FROM orders
ORDER BY created_at DESC, id DESC
LIMIT 20 OFFSET 200000;

-- 优化准备：为排序字段建立索引。
ALTER TABLE orders
  ADD INDEX idx_orders_created_id (created_at, id);

-- 优化 1：延迟关联。先在索引里拿 id，再回表拿完整字段。
EXPLAIN ANALYZE
SELECT o.id, o.order_no, o.customer_id, o.status, o.total_amount, o.created_at
FROM orders o
JOIN (
  SELECT id
  FROM orders
  ORDER BY created_at DESC, id DESC
  LIMIT 20 OFFSET 200000
) page ON page.id = o.id
ORDER BY o.created_at DESC, o.id DESC;

-- 优化 2：游标分页。上一页最后一条记录作为下一页入口。
-- 先找一个游标位置。
SELECT @cursor_created_at := created_at, @cursor_id := id
FROM orders
ORDER BY created_at DESC, id DESC
LIMIT 1 OFFSET 200000;

EXPLAIN ANALYZE
SELECT id, order_no, customer_id, status, total_amount, created_at
FROM orders
WHERE (created_at, id) < (@cursor_created_at, @cursor_id)
ORDER BY created_at DESC, id DESC
LIMIT 20;

-- 复盘：后台管理页可用延迟关联；无限滚动、时间线类页面优先用游标分页。
