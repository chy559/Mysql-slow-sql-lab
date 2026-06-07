USE mysql_exercise;

-- 目标：观察 ORDER BY / GROUP BY 是否触发 Using filesort、Using temporary。

-- 慢 SQL：按城市、状态过滤订单后再排序。
EXPLAIN
SELECT id, order_no, shipping_city, status, created_at
FROM orders
WHERE shipping_city = '上海'
  AND status = 'paid'
ORDER BY created_at DESC
LIMIT 100;

-- 聚合 SQL：统计各城市成功登录次数。
EXPLAIN
SELECT province, COUNT(*) AS login_count
FROM login_events
WHERE event_type = 'login'
  AND success = 1
  AND login_at >= '2024-06-01'
GROUP BY province
ORDER BY login_count DESC;

-- 优化：让过滤字段和排序字段尽量进入同一个索引。
ALTER TABLE orders
  ADD INDEX idx_orders_city_status_created (shipping_city, status, created_at);

ALTER TABLE login_events
  ADD INDEX idx_login_type_time (event_type, login_at);

ALTER TABLE login_events
  ADD INDEX idx_login_province_success_time (province, success, login_at);

EXPLAIN
SELECT id, order_no, shipping_city, status, created_at
FROM orders
WHERE shipping_city = '上海'
  AND status = 'paid'
ORDER BY created_at DESC
LIMIT 100;

EXPLAIN
SELECT province, COUNT(*) AS login_count
FROM login_events
WHERE event_type = 'login'
  AND success = 1
  AND login_at >= '2024-06-01'
GROUP BY province
ORDER BY login_count DESC;

-- 复盘：ORDER BY COUNT(*) DESC 通常仍需要排序；优化重点是先减少参与聚合的数据量。
