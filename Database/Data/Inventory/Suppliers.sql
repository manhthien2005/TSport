-- Thêm nhà cung cấp
INSERT INTO suppliers (
  name, contact_person, email, phone, address, 
  website, payment_terms, is_active, notes
)
VALUES
(
  'Nike Vietnam', 'Nguyễn Văn A', 'contact@nikevietnam.com', '0901234567',
  'Tòa nhà A, Quận 1, TP. HCM', 'https://www.nike.com.vn',
  'Net 30', TRUE, 'Nhà phân phối chính thức Nike tại Việt Nam'
),
(
  'Adidas Distribution', 'Trần Thị B', 'sales@adidasvn.com', '0909876543',
  'Tòa nhà B, Quận 7, TP. HCM', 'https://www.adidas.com.vn',
  'Net 45', TRUE, 'Nhà phân phối chính thức Adidas tại Việt Nam'
),
(
  'Biti\'s Official', 'Lê Văn C', 'wholesale@bitis.com.vn', '0977665544',
  'KCN Tân Tạo, TP. HCM', 'https://www.bitis.com.vn',
  'COD', TRUE, 'Nhà sản xuất Biti\'s'
);