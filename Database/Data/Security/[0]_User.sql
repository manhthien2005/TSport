-- Thêm người dùng mẫu
INSERT INTO security.users (email, username, password_hash, salt, full_name, phone, email_verified) 
VALUES 
('admin@shoestore.com', 'admin', 
 '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', -- 'admin' hashed with SHA-256
 'aBc123XyZ', 'Admin User', '0901234567', TRUE),
('staff@shoestore.com', 'staff', 
 '1562206543da764123c21bd524674f0a8aaf49c8a89744c97352fe677f7e4006', -- 'staff' hashed with SHA-256
 'zYx987AbC', 'Staff Member', '0909876543', TRUE),
('customer@example.com', 'customer', 
 'cd2eb0837c9b4c962c22d2ff8b5441b7b45805887f051d39bf133b583baf6860', -- 'customer' hashed with SHA-256
 'Qwe456Rty', 'Example Customer', '0987654321', TRUE);

-- Lưu ý: Trong môi trường thực tế, hãy sử dụng hàm bcrypt hoặc Argon2 thay vì SHA-256

-- Gán vai trò cho người dùng
INSERT INTO security.user_roles (user_id, role_id)
VALUES
((SELECT id FROM security.users WHERE username = 'admin'), 
 (SELECT id FROM security.roles WHERE name = 'admin')),
((SELECT id FROM security.users WHERE username = 'staff'), 
 (SELECT id FROM security.roles WHERE name = 'staff')),
((SELECT id FROM security.users WHERE username = 'customer'), 
 (SELECT id FROM security.roles WHERE name = 'customer'));

-- Gán quyền cho vai trò
INSERT INTO security.role_permissions (role_id, permission_id)
VALUES
-- Admin có tất cả quyền
((SELECT id FROM security.roles WHERE name = 'admin'), 
 (SELECT id FROM security.permissions WHERE name = 'view_products')),
((SELECT id FROM security.roles WHERE name = 'admin'), 
 (SELECT id FROM security.permissions WHERE name = 'manage_products')),
((SELECT id FROM security.roles WHERE name = 'admin'), 
 (SELECT id FROM security.permissions WHERE name = 'view_orders')),
((SELECT id FROM security.roles WHERE name = 'admin'), 
 (SELECT id FROM security.permissions WHERE name = 'manage_orders')),
((SELECT id FROM security.roles WHERE name = 'admin'), 
 (SELECT id FROM security.permissions WHERE name = 'manage_customers')),
((SELECT id FROM security.roles WHERE name = 'admin'), 
 (SELECT id FROM security.permissions WHERE name = 'view_analytics')),

-- Staff có quyền xem sản phẩm, quản lý sản phẩm, xem đơn hàng
((SELECT id FROM security.roles WHERE name = 'staff'), 
 (SELECT id FROM security.permissions WHERE name = 'view_products')),
((SELECT id FROM security.roles WHERE name = 'staff'), 
 (SELECT id FROM security.permissions WHERE name = 'manage_products')),
((SELECT id FROM security.roles WHERE name = 'staff'), 
 (SELECT id FROM security.permissions WHERE name = 'view_orders')),

-- Customer chỉ có quyền xem sản phẩm
((SELECT id FROM security.roles WHERE name = 'customer'), 
 (SELECT id FROM security.permissions WHERE name = 'view_products'));