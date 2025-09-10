-- Tạo đơn hàng mẫu
INSERT INTO orders (
  customer_id, order_number, status, total_amount, 
  shipping_address, shipping_city, shipping_country, shipping_postal_code,
  billing_address, billing_city, billing_country, billing_postal_code,
  contact_phone, contact_email, notes, created_at
)
VALUES
(
  (SELECT id FROM security.users WHERE username = 'customer'), 
  'ORD-2023001', 'COMPLETED', 2500000,
  '123 Đường Nguyễn Huệ', 'TP. Hồ Chí Minh', 'Việt Nam', '700000',
  '123 Đường Nguyễn Huệ', 'TP. Hồ Chí Minh', 'Việt Nam', '700000',
  '0987654321', 'customer@example.com', 'Giao hàng giờ hành chính', 
  now() - interval '10 days'
),
(
  (SELECT id FROM security.users WHERE username = 'customer'), 
  'ORD-2023002', 'PROCESSING', 3200000,
  '456 Đường Lê Lợi', 'TP. Hồ Chí Minh', 'Việt Nam', '700000',
  '456 Đường Lê Lợi', 'TP. Hồ Chí Minh', 'Việt Nam', '700000',
  '0987654321', 'customer@example.com', 'Gọi điện trước khi giao',
  now() - interval '2 days'
);

-- Tạo chi tiết đơn hàng
INSERT INTO order_items (
  order_id, product_id, variant_id, quantity, unit_price, total_price
)
VALUES
(
  (SELECT id FROM orders WHERE order_number = 'ORD-2023001'),
  (SELECT id FROM products WHERE slug = 'nike-air-max-270'),
  (SELECT id FROM product_variants WHERE sku = 'NKE-AM270-BLK'),
  1, 2500000, 2500000
),
(
  (SELECT id FROM orders WHERE order_number = 'ORD-2023002'),
  (SELECT id FROM products WHERE slug = 'adidas-ultraboost-21'),
  (SELECT id FROM product_variants WHERE sku = 'ADS-UB21-NVY'),
  1, 3200000, 3200000
);

-- Tạo thanh toán
INSERT INTO payments (
  order_id, payment_method, amount, status, transaction_id, 
  payment_date, gateway_response
)
VALUES
(
  (SELECT id FROM orders WHERE order_number = 'ORD-2023001'),
  'CREDIT_CARD', 2500000, 'COMPLETED',
  'TXN-2023001ABC',
  now() - interval '10 days',
  '{"status": "success", "card_last4": "1234", "authorization_code": "AUTH123"}'
),
(
  (SELECT id FROM orders WHERE order_number = 'ORD-2023002'),
  'PAYPAL', 3200000, 'PENDING',
  'TXN-2023002DEF',
  now() - interval '2 days',
  '{"status": "pending", "paypal_id": "PAY-2023XYZ"}'
);