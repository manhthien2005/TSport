-- ===========================================
-- 14) ADDITIONAL INDEXES
-- ===========================================

-- Index cho truy vấn sản phẩm phổ biến
CREATE INDEX IF NOT EXISTS idx_products_popularity ON products(is_featured, is_active, created_at);
CREATE INDEX IF NOT EXISTS idx_products_price ON products(price, sale_price);
CREATE INDEX IF NOT EXISTS idx_products_date ON products(created_at);

-- Index cho hiệu suất tìm kiếm theo slug
CREATE INDEX IF NOT EXISTS idx_products_slug ON products(slug);
CREATE INDEX IF NOT EXISTS idx_categories_slug ON categories(slug);
CREATE INDEX IF NOT EXISTS idx_brands_slug ON catalog.brands(slug);

-- Index cho thống kê đơn hàng
CREATE INDEX IF NOT EXISTS idx_orders_date ON orders(created_at);
CREATE INDEX IF NOT EXISTS idx_orders_status_date ON orders(status, created_at);

-- Index cho báo cáo tồn kho
CREATE INDEX IF NOT EXISTS idx_inventory_stock ON inventory(quantity);
CREATE INDEX IF NOT EXISTS idx_inventory_reorder ON inventory(quantity, reorder_point);

-- Index cho truy vấn giỏ hàng
CREATE INDEX IF NOT EXISTS idx_carts_updated ON carts(updated_at);

-- Index cho tìm kiếm mã giảm giá
CREATE INDEX IF NOT EXISTS idx_discounts_valid ON discounts(is_active, start_date, end_date, code);

-- Index cho liên kết sản phẩm
CREATE INDEX IF NOT EXISTS idx_product_variants_sku ON product_variants(sku);

-- Index cho hiệu suất đánh giá sản phẩm
CREATE INDEX IF NOT EXISTS idx_product_reviews_approved ON customer_engagement.product_reviews(product_id, is_approved, rating);

-- Index cho tối ưu hóa thống kê
CREATE INDEX IF NOT EXISTS idx_orders_date_amount ON orders(created_at, total_amount);
CREATE INDEX IF NOT EXISTS idx_daily_statistics_date ON daily_statistics(date_key);
