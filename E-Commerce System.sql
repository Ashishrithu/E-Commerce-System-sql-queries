

-- Creating the database
CREATE DATABASE ecommerce;
USE ecommerce;



-- Customers table
CREATE TABLE customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    address VARCHAR(255)
);

-- Orders table
CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- Products table
CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    description TEXT
);


--Inserting the data

INSERT INTO customers (name, email, address) VALUES
('Arun Kumar', 'arun.kumar@example.com', 'Chennai, Tamil Nadu'),
('Meena Lakshmi', 'meena.lakshmi@example.com', 'Coimbatore, Tamil Nadu'),
('Ravi Shankar', 'ravi.shankar@example.com', 'Madurai, Tamil Nadu');

INSERT INTO products (name, price, description) VALUES
('Product A', 30.00, 'High quality product A'),
('Product B', 55.00, 'Premium product B'),
('Product C', 40.00, 'Affordable product C'),
('Product D', 70.00, 'Exclusive product D');

INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(1, CURDATE() - INTERVAL 10 DAY, 120.00),
(2, CURDATE() - INTERVAL 5 DAY, 200.00),
(3, CURDATE() - INTERVAL 40 DAY, 90.00),
(1, CURDATE() - INTERVAL 2 DAY, 180.00);


-- sql queries


-- 1. Customers who placed an order in the last 30 days
SELECT DISTINCT c.id, c.name, c.email
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE o.order_date >= CURDATE() - INTERVAL 30 DAY;

-- 2. Total order amount per customer
SELECT c.name, SUM(o.total_amount) AS total_spent
FROM customers c
JOIN orders o ON c.id = o.customer_id
GROUP BY c.name;

-- 3. Updating Product C price to 45
UPDATE products
SET price = 45.00
WHERE name = 'Product C';

-- 4. Adding discount column to products
ALTER TABLE products
ADD COLUMN discount DECIMAL(5,2) DEFAULT 0.00;

-- 5. Top 3 most expensive products
SELECT name, price
FROM products
ORDER BY price DESC
LIMIT 3;

-- 6. Customers who ordered Product A (requires order_items table)
CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- Inserting the order_items
INSERT INTO order_items (order_id, product_id, quantity) VALUES
(1, 1, 2),   -- Arun Kumar ordered 2 x Product A
(2, 2, 1),   -- Meena Lakshmi ordered Product B
(2, 1, 1),   -- Meena Lakshmi also ordered Product A
(4, 3, 1);   -- Arun Kumar ordered Product C

-- Customers who bought Product A
SELECT DISTINCT c.name
FROM customers c
JOIN orders o ON c.id = o.customer_id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
WHERE p.name = 'Product A';

-- Join orders with customers (name + order date)
SELECT o.id AS order_id, c.name AS customer_name, o.order_date
FROM orders o
JOIN customers c ON o.customer_id = c.id;

--Orders with amount > 150
SELECT id AS order_id, customer_id, total_amount
FROM orders
WHERE total_amount > 150.00;

-- Calculating the total from order_items instead of storing
SELECT o.id AS order_id, c.name AS customer, 
       SUM(p.price * oi.quantity) AS total_amount
FROM orders o
JOIN customers c ON o.customer_id = c.id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
GROUP BY o.id, c.name;

--Average total of all orders
SELECT AVG(total_amount) AS average_order_total
FROM orders;

-- using normalized model
SELECT AVG(order_totals.total_amount) AS average_order_total
FROM (
    SELECT o.id, SUM(p.price * oi.quantity) AS total_amount
    FROM orders o
    JOIN order_items oi ON o.id = oi.order_id
    JOIN products p ON oi.product_id = p.id
    GROUP BY o.id
) AS order_totals;
