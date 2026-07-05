
DROP DATABASE IF EXISTS ecommerce_db;
CREATE DATABASE ecommerce_db;

USE ecommerce_db;

CREATE TABLE users(
    user_id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    manager_id INT NULL
);

CREATE TABLE products(
    product_id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders(
    order_id INT PRIMARY KEY,
    user_id INT,
    order_date DATE,

    FOREIGN KEY(user_id)
    REFERENCES users(user_id)
);

CREATE TABLE order_items(
    order_item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,

    FOREIGN KEY(order_id)
    REFERENCES orders(order_id),

    FOREIGN KEY(product_id)
    REFERENCES products(product_id)
);


INSERT INTO users(user_id,name,email,manager_id) VALUES
(1,'Ellie','ellie@gmail.com',NULL),
(2,'John','john@gmail.com',1),
(3,'Sarah','sarah@gmail.com',1),
(4,'David','david@gmail.com',2),
(5,'Emma','emma@gmail.com',2),
(6,'Mike','mike@gmail.com',3),
(7,'Sophia','sophia@gmail.com',3);

INSERT INTO products VALUES
(101,'Laptop',70000),
(102,'Mouse',1000),
(103,'Keyboard',2500),
(104,'Monitor',15000),
(105,'Headphones',3000),
(106,'Webcam',4500),
(107,'SSD',6000),
(108,'Printer',12000);


INSERT INTO orders VALUES
(1001,1,'2025-01-10'),
(1002,2,'2025-01-11'),
(1003,1,'2025-01-15'),
(1004,3,'2025-01-20'),
(1005,4,'2025-01-22'),
(1006,2,'2025-01-25');



INSERT INTO order_items VALUES
(1,1001,101,1),
(2,1001,102,2),

(3,1002,104,1),

(4,1003,103,1),
(5,1003,105,2),

(6,1004,102,3),
(7,1004,106,1),

(8,1005,101,1),
(9,1005,107,2),

(10,1006,105,3);


SELECT * FROM users;

SELECT * FROM products;

SELECT * FROM orders;

SELECT * FROM order_items;


-- cross join - Combine every row from first table wih every row from second table
SELECT
u.name,
p.name AS product_name
FROM users u
CROSS JOIN products p;


-- A customer called asking about their order.
-- We need to know which customer placed which order.
-- Customer names are in customers table and orders are in diff table so we join both
SELECT
u.name,
o.order_id
FROM users u
INNER JOIN orders o
ON u.user_id=o.user_id;

-- Show us the customer name along with the order date."
SELECT
u.name,
o.order_id,
o.order_date
FROM users u
INNER JOIN orders o
ON u.user_id=o.user_id;


-- We have an Order ID, but we need to know which products belong to each order
-- and how many items need to be packed

SELECT
u.name,
o.order_id,
oi.product_id,
oi.quantity
FROM users u
JOIN orders o
ON u.user_id=o.user_id
JOIN order_items oi
ON o.order_id=oi.order_id;


-- We want a list of all registered customers and their orders,
-- including customers who have never placed an order."

SELECT
u.name,
o.order_id
FROM users u
LEFT JOIN orders o
ON u.user_id=o.user_id;


-- Give me customers who have never placed any order
SELECT
u.name
FROM users u
LEFT JOIN orders o
ON u.user_id=o.user_id
WHERE o.order_id IS NULL;

-- Verify that every order has a corresponding customer.
SELECT
u.name,
o.order_id
FROM users u
RIGHT JOIN orders o
ON u.user_id=o.user_id;


-- Generate a report containing every customer and every order,
-- even if there is no matching record.
SELECT
u.name,
o.order_id
FROM users u
LEFT JOIN orders o
ON u.user_id=o.user_id

UNION

SELECT
u.name,
o.order_id
FROM users u
RIGHT JOIN orders o
ON u.user_id=o.user_id;


ALTER TABLE users
ADD manager_id INT;
UPDATE users SET manager_id=NULL WHERE user_id=1;
UPDATE users SET manager_id=1 WHERE user_id=2;
UPDATE users SET manager_id=1 WHERE user_id=3;
UPDATE users SET manager_id=2 WHERE user_id=4;
UPDATE users SET manager_id=2 WHERE user_id=5;

-- Display every employee along with their manager
SELECT
e.name AS Employee,
m.name AS Manager
FROM users e
LEFT JOIN users m
ON e.manager_id=m.user_id;

-- Total amount spent by each customer
SELECT
u.name,
SUM(p.price * oi.quantity) AS Total_Spent
FROM users u
LEFT JOIN orders o
ON u.user_id=o.user_id
LEFT JOIN order_items oi
ON o.order_id=oi.order_id
LEFT JOIN products p
ON oi.product_id=p.product_id
GROUP BY u.name;
