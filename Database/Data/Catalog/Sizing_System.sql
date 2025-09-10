-- Thêm hệ thống kích cỡ
INSERT INTO catalog.size_systems (name, description) VALUES 
('US', 'Hệ thống kích cỡ Mỹ'),
('EU', 'Hệ thống kích cỡ Châu Âu'),
('UK', 'Hệ thống kích cỡ Anh'),
('VN', 'Hệ thống kích cỡ Việt Nam');

-- Thêm các kích cỡ
INSERT INTO catalog.sizes (size_system_id, size_value, display_order)
VALUES 
((SELECT id FROM catalog.size_systems WHERE name = 'US'), '7', 1),
((SELECT id FROM catalog.size_systems WHERE name = 'US'), '8', 2),
((SELECT id FROM catalog.size_systems WHERE name = 'US'), '9', 3),
((SELECT id FROM catalog.size_systems WHERE name = 'US'), '10', 4),
((SELECT id FROM catalog.size_systems WHERE name = 'EU'), '40', 1),
((SELECT id FROM catalog.size_systems WHERE name = 'EU'), '41', 2),
((SELECT id FROM catalog.size_systems WHERE name = 'EU'), '42', 3),
((SELECT id FROM catalog.size_systems WHERE name = 'EU'), '43', 4);