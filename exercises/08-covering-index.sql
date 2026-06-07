USE mysql_exercise;

-- 目标：理解覆盖索引如何减少回表。

ALTER TABLE order_items
  ADD INDEX idx_order_items_order_product (order_id, product_id, quantity, amount);

-- 覆盖索引查询：查询字段都在 idx_order_items_order_product 里。
EXPLAIN ANALYZE
SELECT order_id, product_id, quantity, amount
FROM order_items
WHERE order_id = 10086;

-- 非覆盖索引查询：unit_price 不在索引里，需要回表。
EXPLAIN ANALYZE
SELECT order_id, product_id, quantity, unit_price, amount
FROM order_items
WHERE order_id = 10086;

-- 对比执行。
EXPLAIN ANALYZE
SELECT order_id, product_id, quantity, amount
FROM order_items
WHERE order_id BETWEEN 10000 AND 30000;

EXPLAIN ANALYZE
SELECT order_id, product_id, quantity, unit_price, amount
FROM order_items
WHERE order_id BETWEEN 10000 AND 30000;

-- 观察点：
-- 1. 覆盖索引通常会出现 Using index。
-- 2. 回表不一定慢，但在返回大量行时成本会放大。
-- 3. 不要为了覆盖所有查询无限加宽索引，写入成本和空间也会上升。
