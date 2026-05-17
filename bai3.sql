USE RikkeiClinicDB;

-- BẢNG MEDICINES
CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(18,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

-- DỮ LIỆU MẪU
INSERT INTO Medicines
(medicine_id, name, price, stock)
VALUES
(1, 'Amoxicillin 500mg', 15000, 100),
(2, 'Panadol Extra', 5000, 50);

-- BẢNG LOG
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

-- TẠO TRIGGER
DELIMITER //
CREATE TRIGGER Trigger_LogMedicinePriceChange
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    -- CHẶN GIÁ KHÔNG HỢP LỆ
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Gia thuoc moi khong hop le';
    END IF;
    -- TĂNG GIÁ
    IF NEW.price > OLD.price THEN
        INSERT INTO Price_Changes_Log
        (
            medicine_id,
            old_price,
            new_price,
            change_type,
            difference_amount
        )
        VALUES
        (
            OLD.medicine_id,
            OLD.price,
            NEW.price,
            'TANG GIA',
            NEW.price - OLD.price
        );
    END IF;

    -- GIẢM GIÁ
    IF NEW.price < OLD.price THEN
        INSERT INTO Price_Changes_Log
        (
            medicine_id,
            old_price,
            new_price,
            change_type,
            difference_amount
        )
        VALUES
        (
            OLD.medicine_id,
            OLD.price,
            NEW.price,
            'GIAM GIA',
            OLD.price - NEW.price
        );
    END IF;
END //

DELIMITER ;
-- KIỂM THỬ
-- 1. TĂNG GIÁ HỢP LỆ
UPDATE Medicines
SET price = 18000
WHERE medicine_id = 1;

-- 2. GIẢM GIÁ HỢP LỆ
UPDATE Medicines
SET price = 12000
WHERE medicine_id = 1;

-- 3. CẬP NHẬT TỒN KHO
-- KHÔNG SINH LOG
UPDATE Medicines
SET stock = 200
WHERE medicine_id = 1;

-- 4. GIÁ ÂM
-- BỊ CHẶN
UPDATE Medicines
SET price = -5000
WHERE medicine_id = 2;

-- XEM LOG
SELECT * FROM Price_Changes_Log;