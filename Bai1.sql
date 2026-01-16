drop database b1_ss14;
create database b1_ss14;
use b1_ss14;
DROP TABLE IF EXISTS accounts;

CREATE TABLE accounts (
  account_id INT AUTO_INCREMENT PRIMARY KEY,
  account_name VARCHAR(50) NOT NULL,
  balance DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (balance >= 0)
);
INSERT INTO accounts (account_name, balance) VALUES 
('Nguyễn Văn An', 1000.00),
('Trần Thị Bảy', 500.00);

SELECT * FROM accounts;

-- Stored Procedure chuyển tiền dùng TRANSACTION
DELIMITER $$

DROP PROCEDURE IF EXISTS TransferMoney $$

CREATE PROCEDURE TransferMoney(
  IN from_account INT,
  IN to_account INT,
  IN amount DECIMAL(10,2)
)
BEGIN
  DECLARE v_from_balance DECIMAL(10,2);

  -- Nếu có bất kỳ lỗi SQL nào xảy ra => rollback
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    SIGNAL SQLSTATE '45000' 
      SET MESSAGE_TEXT = 'Giao dich that bai, da rollback';
  END;

  -- Validate input cơ bản
  IF amount <= 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'So tien chuyen phai > 0';
  END IF;

  IF from_account = to_account THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Khong the chuyen tien cho chinh minh';
  END IF;

  START TRANSACTION;

  -- Khóa dòng tài khoản gửi để tránh race condition
  SELECT balance
  INTO v_from_balance
  FROM accounts
  WHERE account_id = from_account
  FOR UPDATE;

  -- Kiểm tra tài khoản gửi tồn tại
  IF v_from_balance IS NULL THEN
    ROLLBACK;
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Tai khoan gui khong ton tai';
  END IF;

  -- Kiểm tra tài khoản nhận tồn tại (khóa luôn để cập nhật an toàn)
  IF NOT EXISTS (SELECT 1 FROM accounts WHERE account_id = to_account FOR UPDATE) THEN
    ROLLBACK;
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Tai khoan nhan khong ton tai';
  END IF;

  -- Kiểm tra đủ số dư
  IF v_from_balance < amount THEN
    ROLLBACK;
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'So du khong du';
  END IF;

  -- Trừ tiền tài khoản gửi
  UPDATE accounts
  SET balance = balance - amount
  WHERE account_id = from_account;

  -- Cộng tiền tài khoản nhận
  UPDATE accounts
  SET balance = balance + amount
  WHERE account_id = to_account;

  COMMIT;
END $$

DELIMITER ;

-- Gọi procedure để chuyển tiền
CALL TransferMoney(1, 2, 200.00);
SELECT * FROM accounts;


