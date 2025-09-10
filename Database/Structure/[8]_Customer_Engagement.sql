-- ===========================================
-- 8) CUSTOMER ENGAGEMENT (Wishlist, Reviews)
-- ===========================================

CREATE SCHEMA IF NOT EXISTS customer_engagement;

-- Danh sách yêu thích
CREATE TABLE customer_engagement.wishlists (
  id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id       BIGINT NOT NULL REFERENCES security.users(id) ON DELETE CASCADE,
  name          TEXT DEFAULT 'Default',
  is_public     BOOLEAN NOT NULL DEFAULT FALSE,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE customer_engagement.wishlist_items (
  id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  wishlist_id   BIGINT NOT NULL REFERENCES customer_engagement.wishlists(id) ON DELETE CASCADE,
  product_id    BIGINT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  variant_id    BIGINT REFERENCES product_variants(id) ON DELETE CASCADE,
  added_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  notes         TEXT,
  UNIQUE (wishlist_id, product_id, variant_id)
);

-- Đánh giá sản phẩm
CREATE TABLE customer_engagement.product_reviews (
  id                BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  product_id        BIGINT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  customer_id       BIGINT REFERENCES security.users(id) ON DELETE SET NULL,
  order_item_id     BIGINT REFERENCES order_items(id) ON DELETE SET NULL,
  rating            INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
  title             TEXT,
  review_text       TEXT,
  comfort_rating    INTEGER CHECK (comfort_rating BETWEEN 1 AND 5),
  durability_rating INTEGER CHECK (durability_rating BETWEEN 1 AND 5),
  fit_rating        INTEGER CHECK (fit_rating BETWEEN 1 AND 5),
  fit_feedback      TEXT,   -- 'Runs small', 'True to size', 'Runs large'
  verified_purchase BOOLEAN DEFAULT FALSE,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
  is_approved       BOOLEAN DEFAULT FALSE,
  is_featured       BOOLEAN DEFAULT FALSE,
  helpful_votes     INTEGER DEFAULT 0
);

-- Hình ảnh từ khách hàng
CREATE TABLE customer_engagement.review_images (
  id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  review_id     BIGINT NOT NULL REFERENCES customer_engagement.product_reviews(id) ON DELETE CASCADE,
  image_url     TEXT NOT NULL,
  caption       TEXT,
  is_approved   BOOLEAN DEFAULT FALSE,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Bình luận về đánh giá
CREATE TABLE customer_engagement.review_comments (
  id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  review_id     BIGINT NOT NULL REFERENCES customer_engagement.product_reviews(id) ON DELETE CASCADE,
  customer_id   BIGINT REFERENCES security.users(id) ON DELETE SET NULL,
  staff_id      BIGINT REFERENCES security.users(id) ON DELETE SET NULL,
  comment_text  TEXT NOT NULL,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  is_approved   BOOLEAN DEFAULT FALSE
);

-- Thông báo
CREATE TABLE customer_engagement.notifications (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id         BIGINT REFERENCES security.users(id) ON DELETE CASCADE,
  type            TEXT NOT NULL,     -- 'order_status', 'price_drop', 'back_in_stock', 'review_response', etc.
  title           TEXT NOT NULL,
  content         TEXT,
  link            TEXT,
  is_read         BOOLEAN DEFAULT FALSE,
  channel         notification_channel_enum DEFAULT 'inapp',
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  sent_at         TIMESTAMPTZ,
  read_at         TIMESTAMPTZ
);

-- Hỗ trợ khách hàng
CREATE TABLE customer_engagement.support_tickets (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_id     BIGINT REFERENCES security.users(id) ON DELETE SET NULL,
  email           TEXT,
  phone           TEXT,
  subject         TEXT NOT NULL,
  message         TEXT NOT NULL,
  order_id        BIGINT REFERENCES orders(id) ON DELETE SET NULL,
  status          TEXT DEFAULT 'open', -- 'open', 'in_progress', 'resolved', 'closed'
  priority        TEXT DEFAULT 'normal', -- 'low', 'normal', 'high', 'urgent'
  assigned_to     BIGINT REFERENCES security.users(id) ON DELETE SET NULL,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  resolved_at     TIMESTAMPTZ
);

-- Indexes
CREATE INDEX idx_wishlists_user ON customer_engagement.wishlists(user_id);
CREATE INDEX idx_wishlist_items_product ON customer_engagement.wishlist_items(product_id);
CREATE INDEX idx_reviews_product ON customer_engagement.product_reviews(product_id);
CREATE INDEX idx_reviews_customer ON customer_engagement.product_reviews(customer_id);
CREATE INDEX idx_reviews_rating ON customer_engagement.product_reviews(rating);
CREATE INDEX idx_review_images_review ON customer_engagement.review_images(review_id);
CREATE INDEX idx_notifications_user ON customer_engagement.notifications(user_id);
CREATE INDEX idx_notifications_read ON customer_engagement.notifications(is_read);
CREATE INDEX idx_support_tickets_customer ON customer_engagement.support_tickets(customer_id);
CREATE INDEX idx_support_tickets_status ON customer_engagement.support_tickets(status);
