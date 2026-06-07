USE mysql_exercise;

INSERT INTO orders (
  id, order_no, customer_id, status, channel, total_amount, shipping_city, pay_time, created_at, updated_at, remark
)
SELECT
  n,
  CONCAT('ORD', DATE_FORMAT(TIMESTAMPADD(SECOND, n * 41 MOD 94608000, '2023-01-01 00:00:00'), '%Y%m%d'), LPAD(n, 9, '0')),
  n MOD 50000 + 1,
  CASE
    WHEN n MOD 100 < 5 THEN 'created'
    WHEN n MOD 100 < 72 THEN 'paid'
    WHEN n MOD 100 < 84 THEN 'shipped'
    WHEN n MOD 100 < 94 THEN 'finished'
    WHEN n MOD 100 < 98 THEN 'cancelled'
    ELSE 'refunded'
  END,
  ELT(n MOD 4 + 1, 'app', 'web', 'mini_program', 'offline'),
  ROUND(20 + (n MOD 50000) / 7, 2),
  ELT(n MOD 12 + 1, '上海', '北京', '深圳', '广州', '杭州', '成都', '武汉', '南京', '苏州', '重庆', '西安', '长沙'),
  CASE WHEN n MOD 100 < 5 OR n MOD 100 >= 98 THEN NULL
       ELSE TIMESTAMPADD(SECOND, n * 41 MOD 94608000 + 600, '2023-01-01 00:00:00')
  END,
  TIMESTAMPADD(SECOND, n * 41 MOD 94608000, '2023-01-01 00:00:00'),
  TIMESTAMPADD(SECOND, n * 41 MOD 94608000 + 3600, '2023-01-01 00:00:00'),
  IF(n MOD 200 = 0, CONCAT('VIP customer remark ', n), NULL)
FROM seed_numbers
WHERE n <= 300000;

INSERT INTO order_items (
  id, order_id, product_id, quantity, unit_price, amount, created_at
)
SELECT
  n,
  FLOOR((n - 1) / 3) + 1,
  n MOD 2000 + 1,
  n MOD 5 + 1,
  ROUND(9.90 + (n MOD 20000) / 10, 2),
  ROUND((n MOD 5 + 1) * (9.90 + (n MOD 20000) / 10), 2),
  TIMESTAMPADD(SECOND, FLOOR((n - 1) / 3) * 41 MOD 94608000, '2023-01-01 00:00:00')
FROM seed_numbers
WHERE n <= 900000;

INSERT INTO payments (
  id, pay_no, order_id, customer_id, method, status, paid_amount, paid_at, created_at
)
SELECT
  n,
  CONCAT('PAY', LPAD(n, 10, '0')),
  n,
  n MOD 50000 + 1,
  ELT(n MOD 4 + 1, 'wechat', 'alipay', 'card', 'balance'),
  CASE
    WHEN n MOD 100 < 5 THEN 'pending'
    WHEN n MOD 100 < 94 THEN 'success'
    WHEN n MOD 100 < 98 THEN 'failed'
    ELSE 'refunded'
  END,
  ROUND(20 + (n MOD 50000) / 7, 2),
  CASE WHEN n MOD 100 < 5 THEN NULL
       ELSE TIMESTAMPADD(SECOND, n * 41 MOD 94608000 + 650, '2023-01-01 00:00:00')
  END,
  TIMESTAMPADD(SECOND, n * 41 MOD 94608000 + 600, '2023-01-01 00:00:00')
FROM seed_numbers
WHERE n <= 300000;

INSERT INTO login_events (
  id, customer_id, event_type, ip, device, province, success, login_at
)
SELECT
  n,
  n MOD 50000 + 1,
  CASE
    WHEN n MOD 100 < 80 THEN 'login'
    WHEN n MOD 100 < 90 THEN 'logout'
    WHEN n MOD 100 < 97 THEN 'token_refresh'
    ELSE 'password_fail'
  END,
  CONCAT('10.', n MOD 255, '.', FLOOR(n / 255) MOD 255, '.', FLOOR(n / 65025) MOD 255),
  ELT(n MOD 4 + 1, 'ios', 'android', 'web', 'h5'),
  ELT(n MOD 12 + 1, '上海', '北京', '广东', '浙江', '四川', '湖北', '江苏', '重庆', '陕西', '湖南', '福建', '山东'),
  IF(n MOD 100 < 97, 1, 0),
  TIMESTAMPADD(SECOND, n * 23 MOD 31536000, '2024-01-01 00:00:00')
FROM seed_numbers
WHERE n <= 500000;
