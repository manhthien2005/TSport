-- ===========================================
-- 5) ORDERS & PAYMENTS
-- ===========================================

CREATE TABLE orders (
  id                BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_id       BIGINT REFERENCES security.users(id) ON DELETE SET NULL,
  order_number      VARCHAR(50) UNIQUE,  -- Mã đơn hàng hiển thị cho khách hàng
  status            order_status_enum NOT NULL DEFAULT 'pending',
  payment_status    payment_status_enum NOT NULL DEFAULT 'unpaid',
  shipment_status   shipment_status_enum NOT NULL DEFAULT 'not_required',
  
  -- Thông tin giá trị đơn hàng
  subtotal_amount   NUMERIC(12,2) NOT NULL DEFAULT 0,
  discount_amount   NUMERIC(12,2) NOT NULL DEFAULT 0,
  shipping_amount   NUMERIC(12,2) NOT NULL DEFAULT 0,
  tax_amount        NUMERIC(12,2) NOT NULL DEFAULT 0,
  total_amount      NUMERIC(12,2) NOT NULL DEFAULT 0,
  currency          TEXT NOT NULL DEFAULT 'VND',
  
  -- Thông tin giao hàng
  shipping_address  TEXT,
  shipping_city     TEXT,
  shipping_region   TEXT,
  shipping_country  TEXT,
  shipping_postal_code TEXT,
  
  -- Thông tin thanh toán
  billing_address   TEXT,
  billing_city      TEXT,
  billing_region    TEXT,
  billing_country   TEXT,
  billing_postal_code TEXT,
  
  -- Thông tin liên hệ
  contact_phone     TEXT,
  contact_email     TEXT,
  
  -- Thông tin khác
  notes             TEXT,
  coupon_code       TEXT,
  source_channel    TEXT,  -- 'web', 'app', 'phone', 'store', etc.
  
  -- Thông tin thời gian
  created_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at      TIMESTAMPTZ,
  cancelled_at      TIMESTAMPTZ,
  
  -- Constraints
  CHECK (subtotal_amount >= 0 AND discount_amount >= 0 AND shipping_amount >= 0 AND tax_amount >= 0 AND total_amount >= 0)
);

CREATE INDEX idx_orders_customer       ON orders(customer_id);
CREATE INDEX idx_orders_status         ON orders(status);
CREATE INDEX idx_orders_payment_status ON orders(payment_status);
CREATE INDEX idx_orders_order_number   ON orders(order_number);
CREATE INDEX idx_orders_created_at     ON orders(created_at);

CREATE TABLE order_items (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id        BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  product_id      BIGINT NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
  variant_id      BIGINT REFERENCES product_variants(id) ON DELETE RESTRICT,
  quantity        INT NOT NULL CHECK (quantity > 0),
  unit_price      NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0),
  line_discount   NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (line_discount >= 0),
  total_price     NUMERIC(12,2) NOT NULL CHECK (total_price >= 0),
  sku             TEXT,
  product_name    TEXT,  -- Lưu tên sản phẩm tại thời điểm đặt hàng
  variant_details JSONB, -- Lưu thông tin chi tiết như màu sắc, kích cỡ
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_order_items_order   ON order_items(order_id);
CREATE INDEX idx_order_items_variant ON order_items(variant_id);
CREATE INDEX idx_order_items_product ON order_items(product_id);

CREATE TABLE payments (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id        BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  payment_method  TEXT NOT NULL,                 -- 'CREDIT_CARD', 'PAYPAL', 'MOMO', 'COD', etc.
  amount          NUMERIC(12,2) NOT NULL CHECK (amount >= 0),
  status          payment_status_enum NOT NULL DEFAULT 'unpaid',
  transaction_id  TEXT,                          -- mã giao dịch từ cổng thanh toán
  payment_date    TIMESTAMPTZ,                   -- thời điểm thanh toán
  gateway_response JSONB,                        -- phản hồi từ cổng thanh toán
  refund_id       TEXT,                          -- mã giao dịch hoàn tiền (nếu có)
  refund_amount   NUMERIC(12,2) DEFAULT 0,
  refund_date     TIMESTAMPTZ,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_payments_order ON payments(order_id);
CREATE INDEX idx_payments_status ON payments(status);
CREATE INDEX idx_payments_transaction_id ON payments(transaction_id);
CREATE INDEX idx_payments_payment_date ON payments(payment_date);
