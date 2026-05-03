SET SQL_SAFE_UPDATES = 0;
DROP DATABASE IF EXISTS rikkei_store;
CREATE DATABASE rikkei_store;
USE rikkei_store;

CREATE TABLE categories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL
);

CREATE TABLE products (
    id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    category_id INT NOT NULL,
    price DECIMAL(15,2) NOT NULL,
    stock INT NOT NULL,
    FOREIGN KEY(category_id) REFERENCES categories(id)
);

CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    address VARCHAR(255) NOT NULL
);

CREATE TABLE orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    order_date DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL CHECK(status IN ('Pending', 'Paid', 'Cancelled')),
    snapshot_address VARCHAR(255) NOT NULL,
    total_money DECIMAL(15,2) NOT NULL DEFAULT 0,
    FOREIGN KEY(user_id) REFERENCES users(id)
);

CREATE TABLE order_details (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    snapshot_price DECIMAL(15,2) NOT NULL,
    FOREIGN KEY(order_id) REFERENCES orders(id),
    FOREIGN KEY(product_id) REFERENCES products(id)
);

INSERT INTO categories (category_name) VALUES 
('Electronics'), ('Clothing'), ('Home Appliances');

INSERT INTO products (product_name, category_id, price, stock) VALUES
('iPhone 15 Pro', 1, 1000.00, 50),
('MacBook Pro M3', 1, 2000.00, 20),
('Mechanical Keyboard', 1, 150.00, 100),
('Cotton T-Shirt', 2, 25.00, 200),
('Air Conditioner', 3, 500.00, 30),
('Unsold Mouse', 1, 50.00, 100); -- Sản phẩm chưa ai mua

INSERT INTO users (full_name, email, address) VALUES
('Nguyen Van A', 'a@gmail.com', 'Hanoi'),
('Tran Thi B', 'b@gmail.com', 'HCMC'),
('Le Van C', 'c@gmail.com', 'Da Nang'),
('Hoang Thi D', 'd@gmail.com', 'Hue'),
('Ngo Van E', 'e@gmail.com', 'Hai Phong'),
('User F', 'f@gmail.com', 'Quang Ninh'); -- User chưa từng mua

INSERT INTO orders (user_id, order_date, status, snapshot_address, total_money) VALUES
(1, '2026-05-01 10:00:00', 'Paid', 'Hanoi', 3000.00),
(2, '2026-05-02 11:30:00', 'Pending', 'HCMC', 150.00),
(1, '2026-05-03 14:20:00', 'Paid', 'Hanoi', 50.00),
(3, '2026-05-04 09:15:00', 'Cancelled', 'Da Nang', 500.00),
(4, '2026-05-05 16:45:00', 'Paid', 'Hue', 2000.00);

INSERT INTO order_details (order_id, product_id, quantity, snapshot_price) VALUES
(1, 1, 1, 1000.00),
(1, 2, 1, 2000.00),
(2, 3, 1, 150.00),
(3, 4, 2, 25.00),
(4, 5, 1, 500.00),
(5, 2, 1, 2000.00);

-- Lấy danh sách tất cả đơn hàng
SELECT o.id AS order_id, o.order_date, u.full_name, o.total_money
FROM orders o
JOIN users u ON o.user_id = u.id;

-- Tìm tất cả sản phẩm thuộc category = 'Electronics'
SELECT p.* 
FROM products p
JOIN categories c ON p.category_id = c.id
WHERE c.category_name = 'Electronics';

-- Tìm danh sách users (user_id, full_name, email)
SELECT id AS user_id, full_name, email 
FROM users;

-- Tính tổng số tiền tất cả đơn hàng trong hệ thống.
SELECT SUM(total_money) AS total_system_revenue 
FROM orders;

-- Tính tổng số lượng sản phẩm đã bán theo từng product
SELECT p.id AS product_id, p.product_name, SUM(od.quantity) AS total_quantity
FROM products p
JOIN order_details od ON p.id = od.product_id
JOIN orders o ON od.order_id = o.id
WHERE o.status != 'Cancelled'
GROUP BY p.id, p.product_name;

-- Tìm sản phẩm có tổng số lượng bán lớn nhất.
SELECT p.id AS product_id, p.product_name, SUM(od.quantity) AS total_quantity
FROM products p
JOIN order_details od ON p.id = od.product_id
JOIN orders o ON od.order_id = o.id
WHERE o.status != 'Cancelled'
GROUP BY p.id, p.product_name
ORDER BY total_quantity DESC
LIMIT 1;

-- Lấy danh sách đơn hàng kèm số lượng sản phẩm trong đơn
SELECT o.id AS order_id, u.full_name, o.total_money, SUM(od.quantity) AS total_items
FROM orders o
JOIN users u ON o.user_id = u.id
JOIN order_details od ON o.id = od.order_id
GROUP BY o.id, u.full_name, o.total_money;

-- Tìm sản phẩm không xuất hiện trong bất kỳ Order_Details nào
SELECT p.*
FROM products p
LEFT JOIN order_details od ON p.id = od.product_id
WHERE od.id IS NULL;

-- Tìm danh sách users đã từng mua hàng, kèm số đơn hàng của mỗi user.
SELECT u.id AS user_id, u.full_name, COUNT(o.id) AS total_orders
FROM users u
JOIN orders o ON u.id = o.user_id
GROUP BY u.id, u.full_name;

-- Tìm sản phẩm có giá cao hơn giá trung bình của tất cả sản phẩm.
SELECT * FROM products 
WHERE price > (SELECT AVG(price) FROM products);

-- Tìm users có tổng chi tiêu lớn hơn mức trung bình của tất cả users.
SELECT u.id, u.full_name, SUM(o.total_money) AS total_spent
FROM users u
JOIN orders o ON u.id = o.user_id
WHERE o.status = 'Paid'
GROUP BY u.id, u.full_name
HAVING SUM(o.total_money) > (
    SELECT AVG(spent) 
    FROM (
        SELECT SUM(total_money) AS spent 
        FROM orders 
        WHERE status = 'Paid' 
        GROUP BY user_id
    ) AS user_spending
);

-- Tìm đơn hàng có giá trị lớn nhất trong hệ thống.
SELECT * FROM orders 
ORDER BY total_money DESC 
LIMIT 1;

-- Tìm category có tổng doanh thu cao nhất.
SELECT c.category_name, SUM(od.quantity * od.snapshot_price) AS total_revenue
FROM categories c
JOIN products p ON c.id = p.category_id
JOIN order_details od ON p.id = od.product_id
JOIN orders o ON od.order_id = o.id
WHERE o.status = 'Paid'
GROUP BY c.id, c.category_name
ORDER BY total_revenue DESC
LIMIT 1;

-- Tìm top 3 sản phẩm bán chạy nhất (theo quantity).
SELECT p.id AS product_id, p.product_name, SUM(od.quantity) AS total_quantity
FROM products p
JOIN order_details od ON p.id = od.product_id
JOIN orders o ON od.order_id = o.id
WHERE o.status != 'Cancelled'
GROUP BY p.id, p.product_name
ORDER BY total_quantity DESC, p.id ASC
LIMIT 3;

-- Tìm users chưa từng đặt bất kỳ đơn hàng nào.
SELECT u.* 
FROM users u
LEFT JOIN orders o ON u.id = o.user_id
WHERE o.id IS NULL;