-- ===========================================
-- 1) ENUM TYPES (trạng thái, kênh thông báo)
-- ===========================================
CREATE TYPE order_status_enum     AS ENUM ('pending', 'confirmed', 'paid', 'fulfilled', 'cancelled', 'refunded');
CREATE TYPE payment_status_enum   AS ENUM ('unpaid', 'paid', 'refunded', 'failed');
CREATE TYPE shipment_status_enum  AS ENUM ('not_required', 'packing', 'shipped', 'delivered', 'lost', 'returned');
CREATE TYPE notification_channel_enum AS ENUM ('email', 'sms', 'push', 'inapp');
