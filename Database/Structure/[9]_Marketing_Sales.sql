-- ===========================================
-- 9) MARKETING & SALES
-- ===========================================

-- Mã giảm giá & Khuyến mãi
CREATE TABLE discounts (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  code            TEXT UNIQUE,                -- Mã giảm giá (nếu là voucher)
  name            TEXT NOT NULL,
  description     TEXT,
  discount_type   TEXT NOT NULL,              -- 'PERCENTAGE', 'FIXED', 'FREE_SHIPPING'
  discount_value  NUMERIC(12,2) NOT NULL,     -- Số % hoặc số tiền cố định
  min_purchase    NUMERIC(12,2) DEFAULT 0,    -- Giá trị đơn hàng tối thiểu
  max_discount    NUMERIC(12,2) DEFAULT 0,    -- Giảm tối đa (cho loại %)
  start_date      TIMESTAMPTZ,                -- Ngày bắt đầu
  end_date        TIMESTAMPTZ,                -- Ngày kết thúc
  is_active       BOOLEAN DEFAULT TRUE,
  is_public       BOOLEAN DEFAULT TRUE,       -- Hiển thị công khai
  usage_limit     INTEGER DEFAULT 0,          -- Giới hạn sử dụng (0: không giới hạn)
  usage_count     INTEGER DEFAULT 0,          -- Số lần đã sử dụng
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Lịch sử sử dụng mã giảm giá
CREATE TABLE discount_usages (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  discount_id     BIGINT REFERENCES discounts(id) ON DELETE SET NULL,
  order_id        BIGINT REFERENCES orders(id) ON DELETE SET NULL,
  customer_id     BIGINT REFERENCES security.users(id) ON DELETE SET NULL,
  used_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
  discount_amount NUMERIC(12,2) NOT NULL     -- Số tiền được giảm thực tế
);

-- Chiến dịch khuyến mãi
CREATE TABLE promotions (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name            TEXT NOT NULL,
  description     TEXT,
  type            TEXT NOT NULL,              -- 'FLASH_SALE', 'SEASONAL', 'CLEARANCE', etc.
  start_date      TIMESTAMPTZ NOT NULL,
  end_date        TIMESTAMPTZ NOT NULL,
  is_active       BOOLEAN DEFAULT TRUE,
  discount_type   TEXT NOT NULL,              -- 'PERCENTAGE', 'FIXED', 'FREE_SHIPPING'
  discount_value  NUMERIC(12,2) NOT NULL,
  min_purchase    NUMERIC(12,2) DEFAULT 0,
  max_discount    NUMERIC(12,2) DEFAULT 0,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Liên kết sản phẩm với khuyến mãi
CREATE TABLE promotion_products (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  promotion_id    BIGINT NOT NULL REFERENCES promotions(id) ON DELETE CASCADE,
  product_id      BIGINT REFERENCES products(id) ON DELETE CASCADE,
  category_id     BIGINT REFERENCES categories(id) ON DELETE CASCADE,
  CHECK (product_id IS NOT NULL OR category_id IS NOT NULL)
);

-- Banners
CREATE TABLE banners (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name            TEXT NOT NULL,
  image_url       TEXT NOT NULL,
  target_url      TEXT,
  position        TEXT NOT NULL,              -- 'HOME_TOP', 'CATEGORY_PAGE', etc.
  start_date      TIMESTAMPTZ,
  end_date        TIMESTAMPTZ,
  is_active       BOOLEAN DEFAULT TRUE,
  display_order   INTEGER DEFAULT 0,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Đề xuất sản phẩm
CREATE TABLE recommendations (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  source_product_id BIGINT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  target_product_id BIGINT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  type            TEXT NOT NULL,              -- 'FREQUENTLY_BOUGHT_TOGETHER', 'SIMILAR', 'ACCESSORY'
  strength        NUMERIC(5,4) DEFAULT 1,     -- 0-1 measure of recommendation strength
  is_manual       BOOLEAN DEFAULT FALSE,      -- TRUE: nhân viên thiết lập, FALSE: tự động
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (source_product_id, target_product_id, type),
  CHECK (source_product_id != target_product_id)
);

-- Indexes
CREATE INDEX idx_discounts_code ON discounts(code);
CREATE INDEX idx_discounts_active ON discounts(is_active);
CREATE INDEX idx_discounts_dates ON discounts(start_date, end_date);
CREATE INDEX idx_promotions_active_dates ON promotions(is_active, start_date, end_date);
CREATE INDEX idx_promotion_products_promo ON promotion_products(promotion_id);
CREATE INDEX idx_promotion_products_product ON promotion_products(product_id);
CREATE INDEX idx_banners_active_dates ON banners(is_active, start_date, end_date);
CREATE INDEX idx_recommendations_source ON recommendations(source_product_id);
CREATE INDEX idx_discount_usages_discount ON discount_usages(discount_id);
CREATE INDEX idx_discount_usages_order ON discount_usages(order_id);
