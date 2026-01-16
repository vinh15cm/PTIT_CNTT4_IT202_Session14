USE social_network;

CREATE TABLE IF NOT EXISTS likes (
    like_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT NOT NULL,
    user_id INT NOT NULL,

    CONSTRAINT fk_likes_post
        FOREIGN KEY (post_id) REFERENCES posts(post_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_likes_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT unique_like UNIQUE (post_id, user_id)
);

SET @col_exists := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = 'social_network'
      AND TABLE_NAME = 'posts'
      AND COLUMN_NAME = 'likes_count'
);

SET @sql := IF(@col_exists = 0,
               'ALTER TABLE posts ADD COLUMN likes_count INT DEFAULT 0;',
               'SELECT ''likes_count already exists'';');

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- tạo 1 bài post cho user_id = 1 (alice)
INSERT INTO posts (user_id, content)
VALUES (1, 'Post de test like');

START TRANSACTION;

INSERT INTO likes (post_id, user_id)
VALUES (1, 2);

UPDATE posts
SET likes_count = likes_count + 1
WHERE post_id = 1;

COMMIT;

SELECT post_id, likes_count FROM posts WHERE post_id = 1;
SELECT * FROM likes WHERE post_id = 1 AND user_id = 2;
