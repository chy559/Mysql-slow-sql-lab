USE mysql_exercise;

-- 目标：看懂 EXPLAIN 里最常用的 type、key、rows、Extra。
-- 先保证没有优化索引时执行，效果最明显；如果已经执行过优化索引，可先跑 sql/99_reset.sql。

-- 慢 SQL：按城市、状态、时间筛选用户。当前 customers 只有主键，通常会全表扫描。
EXPLAIN
SELECT id, name, city, level, created_at
FROM customers
WHERE city = '上海'
  AND status = 1
  AND created_at >= '2023-01-01'
ORDER BY created_at DESC
LIMIT 20;

EXPLAIN ANALYZE
SELECT id, name, city, level, created_at
FROM customers
WHERE city = '上海'
  AND status = 1
  AND created_at >= '2023-01-01'
ORDER BY created_at DESC
LIMIT 20;

-- 观察点：
-- 1. type 是否为 ALL。
-- 2. key 是否为 NULL。
-- 3. rows 是否接近 customers 总行数。
-- 4. Extra 是否出现 Using where、Using filesort。

-- 优化：建立匹配过滤和排序的联合索引。
ALTER TABLE customers
  ADD INDEX idx_customers_city_status_created (city, status, created_at, id);

EXPLAIN
SELECT id, name, city, level, created_at
FROM customers
WHERE city = '上海'
  AND status = 1
  AND created_at >= '2023-01-01'
ORDER BY created_at DESC
LIMIT 20;

EXPLAIN ANALYZE
SELECT id, name, city, level, created_at
FROM customers
WHERE city = '上海'
  AND status = 1
  AND created_at >= '2023-01-01'
ORDER BY created_at DESC
LIMIT 20;

-- 复盘：重点对比 type、key、rows、Extra 和 actual time。

-- 建立索引前:16.7ms 后：0.0446ms 建立联合索引(city,status,created_at)
