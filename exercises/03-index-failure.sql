USE mysql_exercise;

-- 目标：理解“有索引也可能不用”的常见场景。
-- 建议先执行这个索引，或执行 sql/03_indexes_after_optimization.sql。
ALTER TABLE customers
  ADD INDEX idx_customers_email (email);

-- 场景 1：函数包裹索引列，容易导致索引失效。
EXPLAIN
SELECT id, name, email
FROM customers
WHERE LOWER(email) = 'customer_001000@example.com';

-- 改写：不要在列上套函数，把右侧参数处理好。
EXPLAIN
SELECT id, name, email
FROM customers
WHERE email = 'customer_001000@example.com';

-- 场景 2：左模糊 LIKE 不能使用普通 B+Tree 索引快速定位。
EXPLAIN
SELECT id, name, email
FROM customers
WHERE email LIKE '%1000@example.com';

-- 改写：右模糊可以使用索引范围扫描。
EXPLAIN
SELECT id, name, email
FROM customers
WHERE email LIKE 'customer_0010%';

-- 场景 3：隐式转换。email 是字符串，参数也应该写字符串。
EXPLAIN
SELECT id, name, email
FROM customers
WHERE email = 1000;

EXPLAIN
SELECT id, name, email
FROM customers
WHERE email = '1000';

-- 观察点：
-- 1. 同样有 idx_customers_email，key 是否真的命中。
-- 2. rows 是否突然变大。
-- 3. Extra 是否仍然需要大量 Using where。
