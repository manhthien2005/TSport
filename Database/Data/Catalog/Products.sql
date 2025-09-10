-- Thêm sản phẩm
INSERT INTO products (name, slug, description, price, category_id, brand_id, is_active) 
VALUES 
('Nike Air Max 270', 'nike-air-max-270', 
 'Giày Nike Air Max 270 với đệm khí Max Air 270 độc đáo mang lại cảm giác êm ái suốt cả ngày.', 
 2500000, 
 (SELECT id FROM categories WHERE slug = 'giay-the-thao'), 
 (SELECT id FROM catalog.brands WHERE slug = 'nike'),
 TRUE),
 
('Adidas Ultraboost 21', 'adidas-ultraboost-21', 
 'Giày chạy bộ Adidas Ultraboost 21 với công nghệ đệm Boost mang lại khả năng hoàn trả năng lượng tuyệt vời.', 
 3200000, 
 (SELECT id FROM categories WHERE slug = 'giay-chay-bo'), 
 (SELECT id FROM catalog.brands WHERE slug = 'adidas'),
 TRUE),
 
('Vans Old Skool', 'vans-old-skool', 
 'Giày Vans Old Skool mang tính biểu tượng với thiết kế cổ điển và dải sọc đặc trưng.', 
 1500000, 
 (SELECT id FROM categories WHERE slug = 'giay-sneaker'), 
 (SELECT id FROM catalog.brands WHERE slug = 'vans'),
 TRUE),
 
('Bitis Hunter X', 'bitis-hunter-x', 
 'Giày thể thao Bitis Hunter X - Sản phẩm "Made in Vietnam" chất lượng cao với thiết kế hiện đại.', 
 899000, 
 (SELECT id FROM categories WHERE slug = 'giay-the-thao'), 
 (SELECT id FROM catalog.brands WHERE slug = 'bitis'),
 TRUE);

-- Thêm biến thể sản phẩm (màu sắc)
INSERT INTO product_variants (product_id, color, color_code, sku)
VALUES
((SELECT id FROM products WHERE slug = 'nike-air-max-270'), 'Đen', '#000000', 'NKE-AM270-BLK'),
((SELECT id FROM products WHERE slug = 'nike-air-max-270'), 'Trắng', '#FFFFFF', 'NKE-AM270-WHT'),
((SELECT id FROM products WHERE slug = 'adidas-ultraboost-21'), 'Xanh Navy', '#000080', 'ADS-UB21-NVY'),
((SELECT id FROM products WHERE slug = 'vans-old-skool'), 'Đen Trắng', '#000000', 'VNS-OSBL-BW'),
((SELECT id FROM products WHERE slug = 'bitis-hunter-x'), 'Xám', '#808080', 'BTS-HTX-GRY');

-- Thêm hình ảnh sản phẩm
INSERT INTO product_images (product_id, url, alt_text, display_order, is_primary)
VALUES
((SELECT id FROM products WHERE slug = 'nike-air-max-270'), 
 '/images/products/nike-air-max-270-1.jpg', 'Nike Air Max 270 - Mặt bên', 1, TRUE),
((SELECT id FROM products WHERE slug = 'nike-air-max-270'), 
 '/images/products/nike-air-max-270-2.jpg', 'Nike Air Max 270 - Mặt trên', 2, FALSE),
((SELECT id FROM products WHERE slug = 'adidas-ultraboost-21'), 
 '/images/products/adidas-ultraboost-21-1.jpg', 'Adidas Ultraboost 21', 1, TRUE),
((SELECT id FROM products WHERE slug = 'vans-old-skool'), 
 '/images/products/vans-old-skool-1.jpg', 'Vans Old Skool Classic', 1, TRUE),
((SELECT id FROM products WHERE slug = 'bitis-hunter-x'), 
 '/images/products/bitis-hunter-x-1.jpg', 'Bitis Hunter X', 1, TRUE);

-- Liên kết sản phẩm với kích cỡ
INSERT INTO catalog.product_size_availability 
(product_id, size_id, width_id, additional_fit_info, is_available, stock_level)
VALUES
((SELECT id FROM products WHERE slug = 'nike-air-max-270'), 
 (SELECT id FROM catalog.sizes WHERE size_value = '8' AND size_system_id = (SELECT id FROM catalog.size_systems WHERE name = 'US')), 
 (SELECT id FROM catalog.width_types WHERE code = 'M'), 
 'True to size', TRUE, 25),
 
((SELECT id FROM products WHERE slug = 'nike-air-max-270'), 
 (SELECT id FROM catalog.sizes WHERE size_value = '9' AND size_system_id = (SELECT id FROM catalog.size_systems WHERE name = 'US')), 
 (SELECT id FROM catalog.width_types WHERE code = 'M'), 
 'True to size', TRUE, 18),
 
((SELECT id FROM products WHERE slug = 'adidas-ultraboost-21'), 
 (SELECT id FROM catalog.sizes WHERE size_value = '41' AND size_system_id = (SELECT id FROM catalog.size_systems WHERE name = 'EU')), 
 (SELECT id FROM catalog.width_types WHERE code = 'M'), 
 'Runs small, consider ordering half size up', TRUE, 12),
 
((SELECT id FROM products WHERE slug = 'vans-old-skool'), 
 (SELECT id FROM catalog.sizes WHERE size_value = '42' AND size_system_id = (SELECT id FROM catalog.size_systems WHERE name = 'EU')), 
 (SELECT id FROM catalog.width_types WHERE code = 'M'), 
 'True to size', TRUE, 20);