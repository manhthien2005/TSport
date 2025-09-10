-- ===========================================
-- 4) CARTS
-- ===========================================

CREATE TABLE carts (
  id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_id   BIGINT REFERENCES security.users(id) ON DELETE SET NULL,
  session_id    VARCHAR(255), -- Cho khách không đăng nhập
  status        VARCHAR(20) NOT NULL DEFAULT 'ACTIVE', -- 'ACTIVE', 'ABANDONED', 'CONVERTED'
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (customer_id),
  CHECK (customer_id IS NOT NULL OR session_id IS NOT NULL) -- Phải có một trong hai
);

CREATE TABLE cart_items (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  cart_id         BIGINT NOT NULL REFERENCES carts(id) ON DELETE CASCADE,
  product_id      BIGINT NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
  variant_id      BIGINT REFERENCES product_variants(id) ON DELETE RESTRICT,
  quantity        INT NOT NULL CHECK (quantity > 0),
  unit_price      NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0), -- giá tại thời điểm thêm
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (cart_id, variant_id)
);

-- Indexes cho hiệu suất truy vấn
CREATE INDEX idx_cart_items_cart     ON cart_items(cart_id);
CREATE INDEX idx_cart_items_variant  ON cart_items(variant_id);
CREATE INDEX idx_cart_items_product  ON cart_items(product_id);
CREATE INDEX idx_carts_customer      ON carts(customer_id);
CREATE INDEX idx_carts_session       ON carts(session_id);
