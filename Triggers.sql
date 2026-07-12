create database triggers;
use triggers;
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer VARCHAR(50),
    amount INT,
    order_date DATE
);

INSERT INTO orders VALUES
(1, 'Alice', 100, '2023-01-01'),
(2, 'Alice', 200, '2023-01-02'),
(3, 'Alice', 200, '2023-01-03'),
(4, 'Bob', 150, '2023-01-01'),
(5, 'Bob', 300, '2023-01-02'),
(6, 'Charlie', 250, '2023-01-01');

CREATE TABLE audit_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    action_type VARCHAR(20),
    order_id INT,
    message VARCHAR(100)
);
DELIMITER $$

CREATE TRIGGER trg_after_insert
AFTER INSERT
ON orders
FOR EACH ROW
BEGIN
    INSERT INTO audit_log(action_type, order_id, message)
    VALUES ('INSERT', NEW.order_id, 'New order added');
END $$

DELIMITER ;



SHOW TRIGGERS FROM triggers;

INSERT INTO orders VALUES
(7, 'David', 400, '2023-01-05');
DELIMITER $$
CREATE TRIGGER trg_after_update
AFTER UPDATE
ON orders
FOR EACH ROW
BEGIN
   INSERT INTO audit_log(action_type, order_id, message)
   VALUES ('UPDATE', NEW.order_id, 'Order updated');
END$$
DELIMITER ;

update orders set amount=1040
where order_id=3;


DELIMITER $$

CREATE TRIGGER trg_amount_change
AFTER UPDATE
ON orders
FOR EACH ROW
BEGIN
   INSERT INTO audit_log(action_type, order_id, message)
   VALUES (
      'UPDATE',
      NEW.order_id,
      CONCAT('Changed from ', OLD.amount, ' to ', NEW.amount)
   );
END$$
DELIMITER ;

update orders set amount=1200
where order_id=3;

DELIMITER $$
CREATE TRIGGER trg_before_delete
BEFORE DELETE
ON orders
FOR EACH ROW
BEGIN
   IF OLD.amount > 500 THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Cannot delete expensive order';
   END IF;
END$$
DELIMITER ;

DELETE FROM orders
WHERE order_id = 7;

DELIMITER $$
CREATE TRIGGER trg_before_update
BEFORE UPDATE
ON orders
FOR EACH ROW
BEGIN
   IF OLD.amount <0 THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Price cannot be negative';
   END IF;
END$$
DELIMITER ;

UPDATE ORDERS
SET amount = -100
WHERE order_id = 1;


