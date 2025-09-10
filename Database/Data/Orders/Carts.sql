-- Tạo giỏ hàng mẫu
INSERT INTO carts (customer_id, session_id, created_at, updated_at, status)
VALUES
(
  (SELECT id FROM security.users WHERE username = 'customer'),
  'session-xyz-123',
  now() - interval '2 hours',
  now() - interval '30 minutes',
  'ACTIVE'
),
(
  NULL, -- Khách không đăng nhập
  'session-abc-456',
  now() - interval '1 day',
  now() - interval '1 day',
  'ABANDONED'
);

-- Thêm sản phẩm vào giỏ hàng
INSERT INTO cart_items (cart_id, product_id, variant_id, quantity, unit_price, created_at)
VALUES
(
  (SELECT id FROM carts WHERE session_id = 'session-xyz-123'),
  (SELECT id FROM products WHERE slug = 'bitis-hunter-x'),
  (SELECT id FROM product_variants WHERE sku = 'BTS-HTX-GRY'),
  1,
  899000,
  now() - interval '2 hours'
),
(
  (SELECT id FROM carts WHERE session_id = 'session-xyz-123'),
  (SELECT id FROM products WHERE slug = 'vans-old-skool'),
  (SELECT id FROM product_variants WHERE sku = 'VNS-OSBL-BW'),
  2,
  1500000,
  now() - interval '30 minutes'
),
(
  (SELECT id FROM carts WHERE session_id = 'session-abc-456'),
  (SELECT id FROM products WHERE slug = 'nike-air-max-270'),
  (SELECT id FROM product_variants WHERE sku = 'NKE-AM270-WHT'),
  1,
  2500000,
  now() - interval '1 day'
);