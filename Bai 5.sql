USE social_network;

CREATE TABLE IF NOT EXISTS delete_log (
    log_id     INT PRIMARY KEY AUTO_INCREMENT,
    post_id    INT NOT NULL,
    deleted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_by INT NOT NULL,
    INDEX idx_delete_log_post_id (post_id),
    INDEX idx_delete_log_deleted_by (deleted_by)
);

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_delete_post $$
CREATE PROCEDURE sp_delete_post(
    IN p_post_id INT,
    IN p_user_id INT
)
BEGIN
    DECLARE v_owner_id INT DEFAULT NULL;

    -- Nếu có bất kỳ lỗi SQL nào -> rollback & trả lỗi ra ngoài
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- 1) Kiểm tra bài viết tồn tại + lấy chủ bài viết (lock để tránh race condition)
    SELECT user_id
    INTO v_owner_id
    FROM posts
    WHERE post_id = p_post_id
    FOR UPDATE;

    -- Không tồn tại bài viết
    IF v_owner_id IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Post not found';
    END IF;

    -- Không phải chủ bài viết
    IF v_owner_id <> p_user_id THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Not allowed: only post owner can delete';
    END IF;

    -- 2) Xóa likes của bài viết
    DELETE FROM likes
    WHERE post_id = p_post_id;

    -- 3) Xóa comments của bài viết
    DELETE FROM comments
    WHERE post_id = p_post_id;

    -- 4) Xóa bài viết
    DELETE FROM posts
    WHERE post_id = p_post_id;

    -- 5) Giảm posts_count của chủ bài viết (tránh âm)
    UPDATE users
    SET posts_count = GREATEST(posts_count - 1, 0)
    WHERE user_id = v_owner_id;

    -- 6) Ghi log xóa thành công
    INSERT INTO delete_log (post_id, deleted_by)
    VALUES (p_post_id, p_user_id);

    COMMIT;
END $$

DELIMITER ;

SELECT post_id, user_id, content
FROM posts
ORDER BY post_id DESC
LIMIT 5;

CALL sp_delete_post(10, 1);

SELECT * FROM posts WHERE post_id = 10;
SELECT * FROM likes WHERE post_id = 10;
SELECT * FROM comments WHERE post_id = 10;

SELECT user_id, posts_count FROM users WHERE user_id = 1;
SELECT * FROM delete_log WHERE post_id = 10 ORDER BY deleted_at DESC;

