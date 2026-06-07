# 慢 SQL 排查固定流程

## 1. 确认 SQL 和参数

先拿到完整 SQL、绑定参数和执行场景。不要只看模板 SQL，因为同一条 SQL 在不同参数下可能走不同执行计划。

```sql
SELECT id, order_no, customer_id, created_at
FROM orders
WHERE customer_id = 12345
  AND created_at >= '2024-01-01'
ORDER BY created_at DESC
LIMIT 50;
```

## 2. 看慢查询日志

```powershell
docker exec -it mysql-slow-sql-lab sh -c "tail -n 120 /var/lib/mysql/slow.log"
```

重点看：

- `Query_time`：执行耗时
- `Rows_examined`：扫描行数
- `Rows_sent`：返回行数
- SQL 原文

如果 `Rows_examined` 很大但 `Rows_sent` 很小，通常说明过滤效率差或索引不合适。

## 3. 看执行计划

```sql
EXPLAIN
SELECT ...
```

MySQL 8.0 可以进一步看真实执行过程：

```sql
EXPLAIN ANALYZE
SELECT ...
```

先看这几列：

| 列 | 问题信号 |
| --- | --- |
| `type` | `ALL`、大表上的 `index` |
| `key` | `NULL` 或不是你预期的索引 |
| `rows` | 扫描行数远大于返回行数 |
| `Extra` | `Using filesort`、`Using temporary`、大量 `Using where` |

## 4. 判断扫描行数

常见判断：

- 返回几十行，却扫描几十万行：大概率缺索引或索引顺序不对。
- `LIMIT 20 OFFSET 200000`：即使有索引，也可能要跳过大量数据。
- `GROUP BY` / `ORDER BY` 前没有有效过滤：容易扫大量行再排序。

## 5. 判断索引是否命中

常见索引问题：

- 查询字段没有索引。
- 联合索引字段顺序不匹配。
- 跳过联合索引最左列。
- 在索引列上使用函数，比如 `DATE(created_at)`。
- 隐式类型转换，比如字符串列和数字参数比较。
- 左模糊匹配，比如 `LIKE '%abc'`。

## 6. 判断排序、临时表、回表

`Extra` 里的信号：

- `Using filesort`：MySQL 需要额外排序。
- `Using temporary`：分组或去重可能用了临时表。
- `Using index`：覆盖索引，不需要回表。
- `Using index condition`：用了索引条件下推，但仍可能回表。

排序优化优先思路：

- 等值过滤字段放联合索引前面。
- 排序字段跟在等值字段后面。
- 避免同时出现多个不同方向、不同字段的复杂排序。

## 7. 改 SQL 或加索引

索引设计口诀：

- 等值字段优先。
- 范围字段放后。
- 排序字段尽量接上。
- 高频查询可以考虑覆盖索引。
- 不要为了单条低频 SQL 无限加索引。

示例：

```sql
ALTER TABLE orders
  ADD INDEX idx_orders_customer_created (customer_id, created_at, id);
```

SQL 改写示例：

```sql
-- 不推荐
WHERE DATE(created_at) = '2024-01-01'

-- 推荐
WHERE created_at >= '2024-01-01'
  AND created_at < '2024-01-02'
```

## 8. 复测

优化后不要只相信直觉，必须复测：

```sql
EXPLAIN ANALYZE
SELECT ...
```

对比：

- `type` 是否从 `ALL` 变成 `range/ref`
- `key` 是否使用预期索引
- `rows` 是否下降
- `Extra` 是否减少 `Using filesort` / `Using temporary`
- 慢查询日志里是否还出现

## 常用命令

查看表结构：

```sql
SHOW CREATE TABLE orders\G
```

查看索引：

```sql
SHOW INDEX FROM orders;
```

查看表数据量：

```sql
SELECT table_name, table_rows
FROM information_schema.tables
WHERE table_schema = 'mysql_exercise';
```

查看累计高耗时 SQL：

```sql
SELECT
  DIGEST_TEXT,
  COUNT_STAR,
  ROUND(SUM_TIMER_WAIT / 1000000000000, 3) AS total_seconds,
  SUM_ROWS_EXAMINED
FROM performance_schema.events_statements_summary_by_digest
WHERE SCHEMA_NAME = 'mysql_exercise'
ORDER BY SUM_TIMER_WAIT DESC
LIMIT 10;
```
