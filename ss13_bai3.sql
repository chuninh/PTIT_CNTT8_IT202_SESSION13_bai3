USE RikkeiClinicDB;

-- PHẦN A: PHÂN TÍCH & GIẢI PHÁP

CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18,2) NOT NULL,
    new_price DECIMAL(18,2) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    difference_amount DECIMAL(18,2) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (medicine_id)
    REFERENCES Medicines(medicine_id)
);

-- GIẢI THÍCH LOGIC

-- Trigger nên dùng:
-- BEFORE UPDATE ON Medicines
-- Vì:
-- 1. Có thể chặn dữ liệu sai trước khi ghi xuống DB
-- 2. Có thể dùng OLD và NEW để so sánh giá cũ/mới
-- OLD.price  = giá hiện tại trong DB
-- NEW.price  = giá mới nhân viên nhập vào
-- Luồng xử lý:
-- - Nếu NEW.price <= 0:
--  => SIGNAL báo lỗi và chặn UPDATE
-- - Nếu NEW.price > OLD.price:
--  => Ghi log "TĂNG GIÁ"
-- - Nếu NEW.price < OLD.price:
-- => Ghi log "GIẢM GIÁ"
-- - Nếu NEW.price = OLD.price:
-- => Không ghi log

-- PHẦN B: TRIỂN KHAI TRIGGER
DROP TRIGGER IF EXISTS trg_LogMedicinePriceChanges;

DELIMITER //
CREATE TRIGGER trg_LogMedicinePriceChanges
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Gia thuoc moi khong hop le';
    END IF;

    IF NEW.price > OLD.price THEN
        INSERT INTO Price_Changes_Log (
            medicine_id,
            old_price,
            new_price,
            change_type,
            difference_amount
        )
        VALUES (
            OLD.medicine_id,
            OLD.price,
            NEW.price,
            'TANG GIA',
            NEW.price - OLD.price
        );

    END IF;

    IF NEW.price < OLD.price THEN

        INSERT INTO Price_Changes_Log (
            medicine_id,
            old_price,
            new_price,
            change_type,
            difference_amount
        )
        VALUES (
            OLD.medicine_id,
            OLD.price,
            NEW.price,
            'GIAM GIA',
            OLD.price - NEW.price
        );
    END IF;
END //
DELIMITER ;


-- PHẦN C: KIỂM THỬ

-- 1: TĂNG GIÁ
UPDATE Medicines
SET price = 20000
WHERE medicine_id = 1;


-- 2: GIẢM GIÁ 
UPDATE Medicines
SET price = 12000
WHERE medicine_id = 1;
