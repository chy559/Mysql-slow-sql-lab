# MySQL 慢 SQL 实战学习仓库

这个项目用于练习 MySQL 慢 SQL 排查。它不是纯笔记，而是一套可以在 Docker 里直接跑的实验环境：有真实业务表、约 205 万行实验数据、慢查询日志、`EXPLAIN` / `EXPLAIN ANALYZE` 示例，以及优化前后的对比 SQL。

## 1. 启动 MySQL

```powershell
docker compose up -d
```

默认连接信息：

```text
host: 127.0.0.1
port: 3307
database: mysql_exercise
user: root
password: root123456
```

如果你本机也装了 MySQL，请注意：Docker 容器映射到宿主机的端口是 `3307`，容器内部仍然是 `3306`。也就是说，Navicat、DataGrip、DBeaver 等客户端连接这个实验库时应该使用 `127.0.0.1:3307`，不要用本机 MySQL 常用的 `3306`。

进入容器里的 MySQL：

```powershell
docker exec -it mysql-slow-sql-lab mysql -uroot -proot123456
```

## 2. 初始化表和数据

在项目根目录执行。注意：Windows PowerShell 不支持 Bash 风格的 `< sql/xxx.sql` 输入重定向，所以这里使用容器内挂载目录 `/sql` 和 MySQL 客户端的 `SOURCE` 命令。

```powershell
docker exec -i mysql-slow-sql-lab mysql -uroot -proot123456 -e "SOURCE /sql/00_schema.sql"
docker exec -i mysql-slow-sql-lab mysql -uroot -proot123456 -e "SOURCE /sql/01_seed_base_data.sql"
docker exec -i mysql-slow-sql-lab mysql -uroot -proot123456 -e "SOURCE /sql/02_seed_order_data.sql"
```

数据量：

| 表 | 说明 | 行数 |
| --- | --- | ---: |
| `customers` | 用户 | 50,000 |
| `products` | 商品 | 2,000 |
| `orders` | 订单 | 300,000 |
| `order_items` | 订单明细 | 900,000 |
| `payments` | 支付 | 300,000 |
| `login_events` | 登录日志 | 500,000 |

验证数据：

```sql
USE mysql_exercise;
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM order_items;
SELECT COUNT(*) FROM payments;
SELECT COUNT(*) FROM login_events;
```

## 3. 重置实验环境

如果你反复练习时已经加了很多索引，想回到初始状态：

```powershell
docker exec -i mysql-slow-sql-lab mysql -uroot -proot123456 -e "SOURCE /sql/99_reset.sql"
```

`sql/99_reset.sql` 使用容器内的 `/sql` 只读挂载目录，所以需要通过本项目的 `docker-compose.yml` 启动容器。

## 4. 慢查询日志

`docker-compose.yml` 已开启：

```text
slow_query_log=ON
long_query_time=0.2
log_queries_not_using_indexes=ON
performance_schema=ON
```

查看慢查询日志：

```powershell
docker exec -it mysql-slow-sql-lab sh -c "tail -n 120 /var/lib/mysql/slow.log"
```

清空慢查询日志，方便重新观察：

```powershell
docker exec -it mysql-slow-sql-lab sh -c "truncate -s 0 /var/lib/mysql/slow.log"
```

## 5. 推荐学习顺序

建议每次做一个练习。练习文件里的 `ALTER TABLE ADD INDEX` 如果提示 `Duplicate key name`，说明你之前已经加过这个索引，可以继续执行后面的 `EXPLAIN`。

1. `exercises/01-explain-basic.sql`：先学会看 `EXPLAIN`
2. `exercises/02-missing-index.sql`：无索引导致全表扫描
3. `exercises/03-index-failure.sql`：函数、隐式转换、左模糊导致索引失效
4. `exercises/04-composite-index.sql`：联合索引和最左前缀
5. `exercises/05-deep-pagination.sql`：深分页优化
6. `exercises/06-join-optimization.sql`：JOIN 优化
7. `exercises/07-order-group-by.sql`：排序、分组、临时表和 filesort
8. `exercises/08-covering-index.sql`：覆盖索引和回表
9. `exercises/09-slow-log-analysis.sql`：慢查询日志定位
10. `exercises/10-performance-schema.sql`：用 `performance_schema` 看累计高耗时 SQL

## 6. 一次性添加所有优化索引

如果你想直接进入“优化后效果”阶段：

```powershell
docker exec -i mysql-slow-sql-lab mysql -uroot -proot123456 -e "SOURCE /sql/03_indexes_after_optimization.sql"
```

这个脚本是幂等的，重复执行不会重复创建同名索引。

## 7. 实战观察重点

看 `EXPLAIN` 时优先盯这些列：

| 列 | 怎么看 |
| --- | --- |
| `type` | `ALL` 通常最差，`range/ref/const` 通常更好 |
| `key` | 实际使用的索引，`NULL` 表示没用上索引 |
| `rows` | MySQL 估算要扫描多少行 |
| `filtered` | 条件过滤后的比例估算 |
| `Extra` | 重点看 `Using filesort`、`Using temporary`、`Using index` |

慢 SQL 排查流程见 [docs/slow-sql-checklist.md](docs/slow-sql-checklist.md)。
