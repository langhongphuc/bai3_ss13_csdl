-- Bài 3

-- Phân tích & Giải pháp: Đề xuất cấu trúc bảng Price_Changes_Log.
-- Trả lời: bảng Price_Changes_Log gồm Mã thuốc, Giá cũ, Giá mới, Trạng thái (Tăng/Giảm), Số tiền chênh lệch

-- Xác định thời điểm kích hoạt Trigger 
-- Trả lời: trước khi cập nhật giá mới

-- và mô tả luồng logic xử lý (OLD/NEW) cho các trường hợp.
-- 1. Giá mới <= 0 thì báo lỗi
-- 2. Giá mới > giá cũ thì lưu trạng thái là 'TĂNG GIÁ' kèm theo số tiền chênh lệch (Giá mới - Giá cũ)
-- 3. Giá mới < giá cũ lưu trạng thái là 'GIẢM GIÁ' kèm theo số tiền chênh lệch (Giá cũ - Giá mới)

-- Triển khai: Viết lệnh tạo bảng Log và tạo Trigger rào chắn theo giải pháp đã đề xuất.
CREATE TABLE Price_Changes_Log (
	medicine_id INT PRIMARY KEY AUTO_INCREMENT,
    old_price DECIMAL(10,2) NOT NULL,
    new_price DECIMAL(10,2) NOT NULL,
    status_price ENUM('Tăng','Giảm') NOT NULL,
    difference_amount DECIMAL(10,2) NOT NULL
);

DELIMITER //

CREATE TRIGGER before_medicines_update
BEFORE UPDATE ON Medicines
FOR EACH ROW

BEGIN
	IF NEW.price <= 0 THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = "Lỗi: Giá thuốc mới không hợp lệ";
        
	ELSEIF NEW.price > OLD.price THEN
		INSERT INTO Price_Changes_Log (old_price, new_price, status_price, difference_amount) VALUES
        (OLD.price, NEW.price, 'Tăng', NEW.price - OLD.price);
        
	ELSEIF NEW.price < OLD.price THEN
		INSERT INTO Price_Changes_Log (old_price, new_price, status_price, difference_amount) VALUES
        (OLD.price, NEW.price, 'Giảm', OLD.price - NEW.price);
        
	END IF;
END //

DELIMITER ;

-- Kiểm thử: Sử dụng 4 câu lệnh UPDATE trên bảng Medicines để kiểm thử cho các trường hợp: 
-- Tăng giá hợp lệ
UPDATE Medicines
SET price = 150000
WHERE medicine_id = 1;

-- Giảm giá hợp lệ
UPDATE Medicines
SET price = 100000
WHERE medicine_id = 1;

-- Cập nhật tồn kho (giá không đổi - không sinh log)
UPDATE Medicines
SET quantity = 100
WHERE medicine_id = 1;

-- và chặn + thông báo lỗi đúng khi gõ giá mới là số âm.
UPDATE Medicines
SET price = -100000
WHERE medicine_id = 1;