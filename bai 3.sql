DROP DATABASE IF EXISTS social_network;
CREATE DATABASE social_network CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE social_network;

-- Bảng users
CREATE TABLE users (
    user_id     INT PRIMARY KEY AUTO_INCREMENT,
    username    VARCHAR(50) NOT NULL,
    posts_count INT DEFAULT 0
) ENGINE=InnoDB;

-- Bảng posts
CREATE TABLE posts (
    post_id     INT PRIMARY KEY AUTO_INCREMENT,
    user_id     INT NOT NULL,
    content     TEXT NOT NULL,
    created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_posts_users
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- Dữ liệu mẫu users (để test)
INSERT INTO users (username) VALUES
('alice'),
('bob');
START TRANSACTION;

-- Chọn user_id tồn tại (ví dụ user_id = 1)
INSERT INTO posts (user_id, content)
VALUES (1, 'Bai viet dau tien cua Alice!');

UPDATE users
SET posts_count = posts_count + 1
WHERE user_id = 1;

COMMIT;

