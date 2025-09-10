-- Thêm đánh giá sản phẩm
INSERT INTO customer_engagement.product_reviews (
  product_id, customer_id, order_item_id, rating, title, review_text,
  comfort_rating, durability_rating, fit_rating, fit_feedback,
  verified_purchase, created_at
)
VALUES
(
  (SELECT id FROM products WHERE slug = 'nike-air-max-270'),
  (SELECT id FROM security.users WHERE username = 'customer'),
  (SELECT id FROM order_items WHERE order_id = (SELECT id FROM orders WHERE order_number = 'ORD-2023001')),
  5, 'Giày cực kỳ êm ái', 'Tôi rất hài lòng với đôi giày Nike Air Max 270. Đệm Air rất êm, thiết kế đẹp và chất lượng tuyệt vời!',
  5, 4, 5, 'True to size',
  TRUE, now() - interval '5 days'
),
(
  (SELECT id FROM products WHERE slug = 'adidas-ultraboost-21'),
  (SELECT id FROM security.users WHERE username = 'customer'),
  NULL,
  4, 'Êm nhưng hơi chật', 'Đôi giày rất êm nhưng tôi khuyên nên mua tăng nửa size vì nó hơi chật.',
  5, 4, 3, 'Runs small',
  TRUE, now() - interval '20 days'
);

-- Thêm hình ảnh đánh giá
INSERT INTO customer_engagement.review_images (
  review_id, image_url, caption, is_approved
)
VALUES
(
  (SELECT id FROM customer_engagement.product_reviews WHERE title = 'Giày cực kỳ êm ái'),
  '/images/reviews/customer-nike-air-max-1.jpg',
  'Hình ảnh chi tiết đế giày',
  TRUE
);

-- Thêm bình luận về đánh giá
INSERT INTO customer_engagement.review_comments (
  review_id, customer_id, staff_id, comment_text, is_approved
)
VALUES
(
  (SELECT id FROM customer_engagement.product_reviews WHERE title = 'Giày cực kỳ êm ái'),
  NULL,
  (SELECT id FROM security.users WHERE username = 'staff'),
  'Cảm ơn bạn đã đánh giá chi tiết! Chúng tôi rất vui khi bạn hài lòng với sản phẩm.',
  TRUE
);