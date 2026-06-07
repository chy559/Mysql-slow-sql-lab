USE mysql_exercise;

-- 目标：用 performance_schema 找累计耗时高、扫描行数多的 SQL。

-- 确认 performance_schema 已开启。
SHOW VARIABLES LIKE 'performance_schema';

-- 执行几条查询，让 performance_schema 有样本。
SELECT COUNT(*)
FROM login_events
WHERE province = '上海'
  AND success = 1
  AND login_at >= '2024-03-01';

SELECT status, COUNT(*) AS order_count, SUM(total_amount) AS amount_sum
FROM orders
WHERE created_at >= '2024-01-01'
GROUP BY status
ORDER BY amount_sum DESC;

SELECT o.customer_id, COUNT(*) AS item_count, SUM(oi.amount) AS item_amount
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
WHERE o.created_at >= '2024-01-01'
GROUP BY o.customer_id
ORDER BY item_amount DESC
LIMIT 20;

-- 查看累计耗时最高的 SQL 摘要。
SELECT
  DIGEST_TEXT,
  COUNT_STAR,
  ROUND(SUM_TIMER_WAIT / 1000000000000, 3) AS total_seconds,
  ROUND(AVG_TIMER_WAIT / 1000000000000, 3) AS avg_seconds,
  SUM_ROWS_EXAMINED,
  SUM_ROWS_SENT
FROM performance_schema.events_statements_summary_by_digest
WHERE SCHEMA_NAME = 'mysql_exercise'
ORDER BY SUM_TIMER_WAIT DESC
LIMIT 10;

-- 查看扫描行数最高的 SQL 摘要。
SELECT
  DIGEST_TEXT,
  COUNT_STAR,
  SUM_ROWS_EXAMINED,
  SUM_ROWS_SENT,
  ROUND(SUM_TIMER_WAIT / 1000000000000, 3) AS total_seconds
FROM performance_schema.events_statements_summary_by_digest
WHERE SCHEMA_NAME = 'mysql_exercise'
ORDER BY SUM_ROWS_EXAMINED DESC
LIMIT 10;

-- 复盘：慢日志适合看单次慢 SQL，performance_schema 适合看一段时间内累计最费资源的 SQL 类型。
