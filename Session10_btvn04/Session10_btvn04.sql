CREATE DATABASE SS10_btvn04;
USE SS10_btvn04;

CREATE TABLE Pharmacy_Inventory (
Inventory_ID INT AUTO_INCREMENT PRIMARY KEY,
Drug_Name VARCHAR(255),
Batch_Number VARCHAR(50),
Expiry_Date DATE,
Quantity INT
);
-- dữ liệu
INSERT INTO Pharmacy_Inventory (Drug_Name, Batch_Number, Expiry_Date, Quantity) VALUES
('Paracetamol', 'B001', '2025-06-15', 50),
('Paracetamol', 'B002', '2025-06-15', 30),
('Paracetamol', 'B003', '2025-07-20', 20),
('Aspirin','B004', '2025-06-15', 40),
('Aspirin','B005', '2025-08-10', 60),
('Ibuprofen','B006', '2025-06-15', 25),
('Ibuprofen','B007', '2025-09-01', 35),
('Amoxicillin','B008', '2025-07-20', 45),
('VitaminC','B009', '2025-06-15', 55),
('VitaminC','B010', '2025-08-10', 65);

-- Triển khai Index: So sánh hiệu năng giữa việc đánh 2 Index đơn độc lập và 1 Composite Index trên cả 2 cột (Drug_Name, Expiry_Date).
CREATE INDEX index_Drug_Name
ON Pharmacy_Inventory(Drug_Name);

CREATE INDEX idx_expiry_date 
ON Pharmacy_Inventory(Expiry_Date);
-- test 
EXPLAIN ANALYZE
SELECT *
FROM Pharmacy_Inventory
WHERE Drug_Name = 'Paracetamol'
AND Expiry_Date = '2026-12-31';

DROP INDEX index_Drug_Name ON Pharmacy_Inventory;
DROP INDEX idx_expiry_date ON Pharmacy_Inventory;
-- 
CREATE INDEX index_Drug_Expiry
ON Pharmacy_Inventory(Drug_Name, Expiry_Date);
-- test 
EXPLAIN ANALYZE
SELECT *
FROM Pharmacy_Inventory
WHERE Drug_Name = 'Paracetamol'
AND Expiry_Date = '2026-12-31';

/*
Từ 2 cách trên em thấy  Composite Index truy vấn nhanh hơn việc đánh 2 Index đơn độc lập 
- nguyên nhân là Composite Index lọc theo cả 2 cột, do database có thể tìm kiếm trực tiếp thay vì phải kết hợp nhiều index như trong trường hợp sử dụng hai index đơn. 
- Tuy nhiên, hiệu quả phụ thuộc vào thứ tự cột trong index, Việc lựa chọn loại index cần dựa vào mãu truy vấn thực tế để đạt hiệu năng tối ưu.
*/

-- Phân tích kỹ thuật: * Sử dụng EXPLAIN để chứng minh hiệu quả của Composite Index.
-- Giải thích hiện tượng Index bị "vô hiệu hóa" khi sử dụng LIKE '%keyword%'.
-- Đề xuất giải pháp khắc phục để tối ưu tìm kiếm theo tên (Ví dụ: Full-text Search hoặc tối ưu lại cấu trúc LIKE).

/*
Trả lời :
- khi sử dụng LIKE '%keyword%', không dùng index vì dấu % ở đầu bắt phải đọc từng dòng ví dụ tìm chữ cái theo tên. dẫn đến rất chậm.
- cách khắc phục:
bỏ % đầu đỉ chỉ keyword% thì sẽ dùng index và sẽ nhanh hơn. nhưng chỉ tìm được đầu chuỗi.
*/