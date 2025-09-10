-- =========================================================
-- 0) CLEANUP: LỆNH XÓA THEO THỨ TỰ (NHỎ -> LỚN) TRÁNH LỖI
-- =========================================================

-- 0.1 Drop TRIGGER FUNCTIONS (an toàn khi chạy nhiều lần)
DROP FUNCTION IF EXISTS trg_set_updated_at() CASCADE;
DROP FUNCTION IF EXISTS trg_recalc_order_totals() CASCADE;
DROP FUNCTION IF EXISTS trg_apply_stock_movement() CASCADE;
DROP FUNCTION IF EXISTS localization.ensure_single_default_language() CASCADE;

-- 0.2 Drop VIEWs
DROP VIEW IF EXISTS v_product_search;

-- 0.3 Drop TABLEs (con -> cha)
-- Localization schema
DROP TABLE IF EXISTS localization.localized_urls;
DROP TABLE IF EXISTS localization.static_translations;
DROP TABLE IF EXISTS localization.translations;
DROP TABLE IF EXISTS localization.languages;

-- Customer Engagement schema
DROP TABLE IF EXISTS customer_engagement.review_comments;
DROP TABLE IF EXISTS customer_engagement.review_images;
DROP TABLE IF EXISTS customer_engagement.product_reviews;

-- Returns and exchanges
DROP TABLE IF EXISTS orders.return_items;
DROP TABLE IF EXISTS orders.returns;
DROP TABLE IF EXISTS orders.return_reasons;
DROP TABLE IF EXISTS orders.return_policies;

-- Logging & Analytics
DROP TABLE IF EXISTS abandoned_carts;
DROP TABLE IF EXISTS audit_logs;
DROP TABLE IF EXISTS user_activity_logs;
DROP TABLE IF EXISTS search_history;

-- Marketing
DROP TABLE IF EXISTS recommendations;
DROP TABLE IF EXISTS banners;
DROP TABLE IF EXISTS promotions;
DROP TABLE IF EXISTS discount_usages;
DROP TABLE IF EXISTS discounts;

-- Customer Features
DROP TABLE IF EXISTS support_tickets;
DROP TABLE IF EXISTS notifications;
DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS wishlists;

-- Shipping
DROP TABLE IF EXISTS delivery_tracking;
DROP TABLE IF EXISTS shipping_methods;
DROP TABLE IF EXISTS shipping_addresses;

-- Orders & Payments
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;

-- Cart
DROP TABLE IF EXISTS cart_items;
DROP TABLE IF EXISTS carts;

-- Inventory & Procurement
DROP TABLE IF EXISTS stock_movements;
DROP TABLE IF EXISTS purchase_orders;
DROP TABLE IF EXISTS suppliers;
DROP TABLE IF EXISTS inventory;

-- Catalog
DROP TABLE IF EXISTS catalog.product_size_availability;
DROP TABLE IF EXISTS catalog.sizes;
DROP TABLE IF EXISTS catalog.width_types;
DROP TABLE IF EXISTS catalog.size_systems;
DROP TABLE IF EXISTS catalog.brand_stories;
DROP TABLE IF EXISTS product_images;
DROP TABLE IF EXISTS product_variants;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS catalog.brands;
DROP TABLE IF EXISTS brands;

-- Security schema
DROP TABLE IF EXISTS security.role_permissions;
DROP TABLE IF EXISTS security.permissions;
DROP TABLE IF EXISTS security.user_roles;
DROP TABLE IF EXISTS security.access_tokens;
DROP TABLE IF EXISTS security.audit_log;
DROP TABLE IF EXISTS security.roles;
DROP TABLE IF EXISTS security.users;

-- Legacy tables (có thể đã được thay thế bằng security schema)
DROP TABLE IF EXISTS user_roles;
DROP TABLE IF EXISTS roles;
DROP TABLE IF EXISTS users;

-- 0.4 Drop TYPEs
DROP TYPE IF EXISTS orders.return_status;
DROP TYPE IF EXISTS order_status_enum;
DROP TYPE IF EXISTS payment_status_enum;
DROP TYPE IF EXISTS shipment_status_enum;
DROP TYPE IF EXISTS notification_channel_enum;

-- 0.5 Drop SCHEMAs
DROP SCHEMA IF EXISTS security CASCADE;
DROP SCHEMA IF EXISTS catalog CASCADE;
DROP SCHEMA IF EXISTS customer_engagement CASCADE;
DROP SCHEMA IF EXISTS localization CASCADE;
