CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(50),
    price DECIMAL(10,2),
    stock INT NOT NULL
);
create database b2_ss14;
use b2_ss14;
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT,
    quantity INT NOT NULL,
    total_price DECIMAL(10,2),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO products (product_name, price, stock) VALUES
('Laptop Dell', 1500.00, 10),
('iPhone 13', 1200.00, 8),
('Samsung TV', 800.00, 5),
('AirPods Pro', 250.00, 20),
('MacBook Air', 1300.00, 7);

-- CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(50),
    price DECIMAL(10,2),
    stock INT NOT NULL
);
create database b2_ss14;
use b2_ss14;
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT,
    quantity INT NOT NULL,
    total_price DECIMAL(10,2),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO products (product_name, price, stock) VALUES
('Laptop Dell', 1500.00, 10),
('iPhone 13', 1200.00, 8),
('Samsung TV', 800.00, 5),
('AirPods Pro', 250.00, 20),
('MacBook Air', 1300.00, 7);

-- Stored Procedure đặt hàng: kiểm tra stock, tạo order, trừ kho, commit/rollback
DELIMITER $$

DROP PROCEDURE IF EXISTS PlaceOrder $$

CREATE PROCEDURE PlaceOrder(
    IN p_product_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);

    -- Nếu có lỗi SQL bất kỳ -> rollback
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Dat hang that bai - da rollback';
    END;

    -- Validate input
    IF p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'So luong mua phai > 0';
    END IF;

    START TRANSACTION;

    -- Khóa dòng sản phẩm để tránh 2 người mua cùng lúc vượt kho
    SELECT stock, price
    INTO v_stock, v_price
    FROM products
    WHERE product_id = p_product_id
    FOR UPDATE;

    -- Nếu sản phẩm không tồn tại
    IF v_stock IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'San pham khong ton tai';
    END IF;

    -- Nếu không đủ hàng
    IF v_stock < p_quantity THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Khong du hang trong kho';
    END IF;

    -- Tạo đơn hàng
    INSERT INTO orders (product_id, quantity, total_price)
    VALUES (p_product_id, p_quantity, v_price * p_quantity);

    -- Giảm tồn kho
    UPDATE products
    SET stock = stock - p_quantity
    WHERE product_id = p_product_id;

    COMMIT;
END $$

DELIMITER ;

-- Test gọi procedure
-- 1 Đặt hàng hợp lệ (ví dụ mua 3 iPhone 13 product_id=2)
CALL PlaceOrder(2, 3);

SELECT * FROM products WHERE product_id = 2;
SELECT * FROM orders ORDER BY order_id DESC;

-- Đặt hàng vượt kho
CALL PlaceOrder(3, 999);

SELECT * FROM products WHERE product_id = 3;
SELECT * FROM orders ORDER BY order_id DESC;


