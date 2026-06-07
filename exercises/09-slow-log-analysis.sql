USE mysql_exercise;

-- 目标：结合慢查询日志定位 SQL。
-- docker-compose.yml 已开启：
-- slow_query_log=ON
-- long_query_time=0.2
-- log_queries_not_using_indexes=ON

-- 查看当前慢日志配置。
SHOW VARIABLES LIKE 'slow_query_log%';
SHOW VARIABLES LIKE 'long_query_time';
SHOW VARIABLES LIKE 'log_queries_not_using_indexes';

-- 制造几条适合观察的慢 SQL。
SELECT COUNT(*)
FROM order_items
WHERE product_id = 1999
  AND created_at >= '2024-01-01';

SELECT customer_id, COUNT(*) AS login_count
FROM login_events
WHERE event_type = 'login'
  AND login_at >= '2024-01-01'
GROUP BY customer_id
ORDER BY login_count DESC
LIMIT 20;

SELECT COUNT(*)
FROM orders
WHERE shipping_city = '上海'
  AND remark LIKE '%VIP%';

-- 保底演示：这条一定超过 long_query_time，但它不是业务慢 SQL，只用于确认慢日志生效。
SELECT SLEEP(0.25);

-- 在宿主机查看慢日志：
-- docker exec -it mysql-slow-sql-lab sh -c "tail -n 120 /var/lib/mysql/slow.log"

-- 复盘：
-- 1. 慢日志先告诉你“哪条 SQL 慢”。
-- 2. EXPLAIN 再告诉你“为什么慢”。
-- 3. 优化后要重新执行 SQL，再看慢日志是否还出现。
