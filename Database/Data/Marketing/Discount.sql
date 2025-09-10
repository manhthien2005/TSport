-- Thêm khuyến mãi
INSERT INTO discounts (
  code, name, description, discount_type, discount_value, 
  min_purchase, max_discount, start_date, end_date, 
  is_active, usage_limit, usage_count
)
VALUES
(
  'SUMMER2023', 'Khuyến mãi mùa hè', 'Giảm 10% cho tất cả sản phẩm',
  'PERCENTAGE', 10, 0, 500000, 
  now() - interval '30 days', now() + interval '60 days',
  TRUE, 100, 45
),
(
  'WELCOME100', 'Chào mừng thành viên mới', 'Giảm 100,000đ cho đơn hàng đầu tiên',
  'FIXED', 100000, 500000, 100000, 
  now() - interval '60 days', now() + interval '30 days',
  TRUE, 0, 120
),
(
  'NIKE15', 'Giảm giá Nike', 'Giảm 15% cho các sản phẩm Nike',
  'PERCENTAGE', 15, 0, 0, 
  now(), now() + interval '15 days',
  TRUE, 50, 0
);

-- Thêm lịch sử sử dụng khuyến mãi
INSERT INTO discount_usages (
  discount_id, order_id, customer_id, used_at, discount_amount
)
VALUES
(
  (SELECT id FROM discounts WHERE code = 'WELCOME100'),
  (SELECT id FROM orders WHERE order_number = 'ORD-2023001'),
  (SELECT id FROM security.users WHERE username = 'customer'),
  now() - interval '10 days',
  100000
);