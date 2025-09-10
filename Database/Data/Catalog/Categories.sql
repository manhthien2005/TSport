-- Thêm danh mục sản phẩm
INSERT INTO categories (name, slug, description, parent_id, display_order) 
VALUES 
('Giày Thể Thao', 'giay-the-thao', 'Các loại giày dành cho hoạt động thể thao', NULL, 1),
('Giày Chạy Bộ', 'giay-chay-bo', 'Giày chuyên dụng cho chạy bộ', 1, 1),
('Giày Bóng Đá', 'giay-bong-da', 'Giày chuyên dụng cho bóng đá', 1, 2),
('Giày Thời Trang', 'giay-thoi-trang', 'Các loại giày dành cho mục đích thời trang', NULL, 2),
('Giày Sneaker', 'giay-sneaker', 'Giày sneaker thời trang', 4, 1),
('Giày Sandal', 'giay-sandal', 'Các loại giày sandal', NULL, 3);