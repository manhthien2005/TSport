-- ===========================================
-- 6) SHIPPING
-- ===========================================

CREATE TABLE shipping_addresses (
  id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id       BIGINT REFERENCES security.users(id) ON DELETE SET NULL,
  full_name     TEXT NOT NULL,
  phone         TEXT NOT NULL,
  line1         TEXT NOT NULL,
  line2         TEXT,
  ward          TEXT,
  district      TEXT,
  province      TEXT,
  country       TEXT NOT NULL DEFAULT 'VN',
  postal_code   TEXT,
  is_default    BOOLEAN NOT NULL DEFAULT FALSE,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_shipaddr_user ON shipping_addresses(user_id);

CREATE TABLE shipping_methods (
  id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  code          TEXT UNIQUE NOT NULL,      -- FAST, ECONOMY, EXPRESS
  name          TEXT NOT NULL,
  description   TEXT,
  base_fee      NUMERIC(12,2) NOT NULL DEFAULT 0,
  estimated_days TEXT,                     -- "2-3 ngày", "1-2 ngày"
  is_active     BOOLEAN NOT NULL DEFAULT TRUE,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE delivery_tracking (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id        BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  shipping_method BIGINT REFERENCES shipping_methods(id) ON DELETE SET NULL,
  tracking_code   TEXT UNIQUE,
  carrier         TEXT,                    -- GHTK, GHN, VNPost...
  status          shipment_status_enum NOT NULL DEFAULT 'packing',
  shipped_at      TIMESTAMPTZ,
  delivered_at    TIMESTAMPTZ,
  shipping_notes  TEXT,
  tracking_url    TEXT,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_delivery_order ON delivery_tracking(order_id);
