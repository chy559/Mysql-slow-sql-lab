USE mysql_exercise;

DROP TABLE IF EXISTS seed_digits;
DROP TABLE IF EXISTS seed_numbers;
CREATE TABLE seed_numbers (
  n INT NOT NULL,
  PRIMARY KEY (n)
) ENGINE=InnoDB;

CREATE TABLE seed_digits (
  d INT NOT NULL,
  PRIMARY KEY (d)
) ENGINE=InnoDB;

INSERT INTO seed_digits (d) VALUES
  (0), (1), (2), (3), (4), (5), (6), (7), (8), (9);

INSERT INTO seed_numbers (n)
SELECT
  a.d
  + b.d * 10
  + c.d * 100
  + d.d * 1000
  + e.d * 10000
  + f.d * 100000
  + 1 AS n
FROM seed_digits a
CROSS JOIN seed_digits b
CROSS JOIN seed_digits c
CROSS JOIN seed_digits d
CROSS JOIN seed_digits e
CROSS JOIN seed_digits f
ORDER BY n;

INSERT INTO customers (
  id, name, email, phone, city, level, status, birth_date, credit_score, created_at, last_login_at
)
SELECT
  n,
  CONCAT('customer_', LPAD(n, 6, '0')),
  CONCAT('customer_', LPAD(n, 6, '0'), '@example.com'),
  CONCAT('13', LPAD(n MOD 1000000000, 9, '0')),
  ELT(n MOD 12 + 1, '上海', '北京', '深圳', '广州', '杭州', '成都', '武汉', '南京', '苏州', '重庆', '西安', '长沙'),
  ELT(n MOD 4 + 1, 'bronze', 'silver', 'gold', 'platinum'),
  IF(n MOD 20 = 0, 0, 1),
  DATE_ADD('1975-01-01', INTERVAL (n MOD 12000) DAY),
  500 + (n MOD 351),
  TIMESTAMPADD(SECOND, n * 37 MOD 94608000, '2021-01-01 00:00:00'),
  TIMESTAMPADD(SECOND, n * 97 MOD 31536000, '2024-01-01 00:00:00')
FROM seed_numbers
WHERE n <= 50000;

INSERT INTO products (
  id, sku, name, category, brand, price, status, stock, created_at
)
SELECT
  n,
  CONCAT('SKU', LPAD(n, 6, '0')),
  CONCAT('product_', LPAD(n, 5, '0')),
  ELT(n MOD 10 + 1, '手机数码', '电脑办公', '家用电器', '食品生鲜', '服饰鞋包', '美妆个护', '运动户外', '母婴玩具', '家居家装', '图书文娱'),
  CONCAT('brand_', LPAD(n MOD 80 + 1, 2, '0')),
  ROUND(9.90 + (n MOD 20000) / 10, 2),
  IF(n MOD 25 = 0, 0, 1),
  10 + (n MOD 5000),
  TIMESTAMPADD(DAY, n MOD 1000, '2022-01-01 00:00:00')
FROM seed_numbers
WHERE n <= 2000;

DROP TABLE seed_digits;
