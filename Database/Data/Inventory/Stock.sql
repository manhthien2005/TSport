-- Thêm dữ liệu tồn kho
INSERT INTO inventory (
  product_id, variant_id, quantity, min_stock_level, 
  max_stock_level, reorder_point, location, last_counted_at
)
VALUES
(
  (SELECT id FROM products WHERE slug = 'nike-air-max-270'),
  (SELECT id FROM product_variants WHERE sku = 'NKE-AM270-BLK'),
  25, 5, 50, 10, 'SHELF-A1', now() - interval '5 days'
),
(
  (SELECT id FROM products WHERE slug = 'nike-air-max-270'),
  (SELECT id FROM product_variants WHERE sku = 'NKE-AM270-WHT'),
  18, 5, 50, 10, 'SHELF-A2', now() - interval '5 days'
),
(
  (SELECT id FROM products WHERE slug = 'adidas-ultraboost-21'),
  (SELECT id FROM product_variants WHERE sku = 'ADS-UB21-NVY'),
  12, 3, 30, 5, 'SHELF-B1', now() - interval '7 days'
),
(
  (SELECT id FROM products WHERE slug = 'vans-old-skool'),
  (SELECT id FROM product_variants WHERE sku = 'VNS-OSBL-BW'),
  20, 5, 40, 8, 'SHELF-C1', now() - interval '10 days'
),
(
  (SELECT id FROM products WHERE slug = 'bitis-hunter-x'),
  (SELECT id FROM product_variants WHERE sku = 'BTS-HTX-GRY'),
  30, 10, 60, 15, 'SHELF-D1', now() - interval '3 days'
);

-- Thêm chuyển động kho
INSERT INTO stock_movements (
  product_id, variant_id, quantity, type, reference, notes, created_at, created_by
)
VALUES
(
  (SELECT id FROM products WHERE slug = 'nike-air-max-270'),
  (SELECT id FROM product_variants WHERE sku = 'NKE-AM270-BLK'),
  30, 'PURCHASE', 'PO-2023001', 'Nhập kho từ Nike Vietnam',
  now() - interval '30 days',
  (SELECT id FROM security.users WHERE username = 'staff')
),
(
  (SELECT id FROM products WHERE slug = 'nike-air-max-270'),
  (SELECT id FROM product_variants WHERE sku = 'NKE-AM270-BLK'),
  -5, 'SALE', 'ORD-2023001', 'Bán hàng',
  now() - interval '10 days',
  (SELECT id FROM security.users WHERE username = 'staff')
),
(
  (SELECT id FROM products WHERE slug = 'adidas-ultraboost-21'),
  (SELECT id FROM product_variants WHERE sku = 'ADS-UB21-NVY'),
  15, 'PURCHASE', 'PO-2023002', 'Nhập kho từ Adidas Distribution',
  now() - interval '14 days',
  (SELECT id FROM security.users WHERE username = 'staff')
);