USE mysql_exercise;

DROP PROCEDURE IF EXISTS add_index_if_missing;

DELIMITER //
CREATE PROCEDURE add_index_if_missing(
  IN p_table_name VARCHAR(64),
  IN p_index_name VARCHAR(64),
  IN p_ddl TEXT
)
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.statistics
    WHERE table_schema = DATABASE()
      AND table_name = p_table_name
      AND index_name = p_index_name
  ) THEN
    SET @ddl = p_ddl;
    PREPARE stmt FROM @ddl;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
  END IF;
END//
DELIMITER ;

CALL add_index_if_missing('customers', 'idx_customers_city_status_created', 'ALTER TABLE customers ADD INDEX idx_customers_city_status_created (city, status, created_at, id)');
CALL add_index_if_missing('customers', 'idx_customers_created', 'ALTER TABLE customers ADD INDEX idx_customers_created (created_at, id)');
CALL add_index_if_missing('customers', 'idx_customers_email', 'ALTER TABLE customers ADD INDEX idx_customers_email (email)');

CALL add_index_if_missing('orders', 'idx_orders_customer_created', 'ALTER TABLE orders ADD INDEX idx_orders_customer_created (customer_id, created_at, id)');
CALL add_index_if_missing('orders', 'idx_orders_status_created', 'ALTER TABLE orders ADD INDEX idx_orders_status_created (status, created_at, id)');
CALL add_index_if_missing('orders', 'idx_orders_created_id', 'ALTER TABLE orders ADD INDEX idx_orders_created_id (created_at, id)');
CALL add_index_if_missing('orders', 'idx_orders_city_status_created', 'ALTER TABLE orders ADD INDEX idx_orders_city_status_created (shipping_city, status, created_at)');

CALL add_index_if_missing('order_items', 'idx_order_items_order_product', 'ALTER TABLE order_items ADD INDEX idx_order_items_order_product (order_id, product_id, quantity, amount)');
CALL add_index_if_missing('order_items', 'idx_order_items_product_order', 'ALTER TABLE order_items ADD INDEX idx_order_items_product_order (product_id, order_id)');

CALL add_index_if_missing('payments', 'idx_payments_order_status', 'ALTER TABLE payments ADD INDEX idx_payments_order_status (order_id, status)');
CALL add_index_if_missing('payments', 'idx_payments_customer_paid', 'ALTER TABLE payments ADD INDEX idx_payments_customer_paid (customer_id, paid_at, status)');

CALL add_index_if_missing('login_events', 'idx_login_customer_time', 'ALTER TABLE login_events ADD INDEX idx_login_customer_time (customer_id, login_at)');
CALL add_index_if_missing('login_events', 'idx_login_type_time', 'ALTER TABLE login_events ADD INDEX idx_login_type_time (event_type, login_at)');
CALL add_index_if_missing('login_events', 'idx_login_province_success_time', 'ALTER TABLE login_events ADD INDEX idx_login_province_success_time (province, success, login_at)');

DROP PROCEDURE add_index_if_missing;
