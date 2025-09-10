-- ===========================================
-- 10) ANALYTICS & LOGGING
-- ===========================================

-- Nhật ký hoạt động người dùng
CREATE TABLE user_activity_logs (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id         BIGINT REFERENCES security.users(id) ON DELETE SET NULL,
  session_id      TEXT,
  action_type     TEXT NOT NULL,              -- 'PAGE_VIEW', 'PRODUCT_VIEW', 'ADD_TO_CART', etc.
  entity_type     TEXT,                       -- 'product', 'category', 'cart', etc.
  entity_id       TEXT,
  details         JSONB,
  user_agent      TEXT,
  ip_address      TEXT,
  referrer_url    TEXT,
  page_url        TEXT,
  timestamp       TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Lịch sử tìm kiếm
CREATE TABLE search_history (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id         BIGINT REFERENCES security.users(id) ON DELETE SET NULL,
  session_id      TEXT,
  query           TEXT NOT NULL,
  filters         JSONB,
  result_count    INTEGER,
  timestamp       TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Giỏ hàng bị bỏ quên
CREATE TABLE abandoned_carts (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  cart_id         BIGINT REFERENCES carts(id) ON DELETE SET NULL,
  user_id         BIGINT REFERENCES security.users(id) ON DELETE SET NULL,
  session_id      TEXT,
  total_value     NUMERIC(12,2),
  items_count     INTEGER,
  created_at      TIMESTAMPTZ NOT NULL,
  abandoned_at    TIMESTAMPTZ NOT NULL,
  reminder_sent   BOOLEAN DEFAULT FALSE,
  reminder_time   TIMESTAMPTZ,
  recovered       BOOLEAN DEFAULT FALSE,
  recovered_time  TIMESTAMPTZ,
  recovery_order  BIGINT REFERENCES orders(id) ON DELETE SET NULL
);

-- Nhật ký audit (ghi lại các thay đổi quan trọng)
CREATE TABLE audit_logs (
  id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id         BIGINT REFERENCES security.users(id) ON DELETE SET NULL,
  action_type     TEXT NOT NULL,              -- 'INSERT', 'UPDATE', 'DELETE', 'LOGIN', etc.
  table_name      TEXT,
  record_id       TEXT,
  old_values      JSONB,
  new_values      JSONB,
  ip_address      TEXT,
  user_agent      TEXT,
  timestamp       TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Thống kê hàng ngày
CREATE TABLE daily_statistics (
  date_key        DATE PRIMARY KEY,
  visits          INTEGER DEFAULT 0,
  unique_visitors INTEGER DEFAULT 0,
  page_views      INTEGER DEFAULT 0,
  orders_count    INTEGER DEFAULT 0,
  revenue         NUMERIC(12,2) DEFAULT 0,
  new_customers   INTEGER DEFAULT 0,
  cart_adds       INTEGER DEFAULT 0,
  abandoned_carts INTEGER DEFAULT 0,
  avg_order_value NUMERIC(12,2) DEFAULT 0,
  search_count    INTEGER DEFAULT 0
);

-- Indexes
CREATE INDEX idx_user_activity_user ON user_activity_logs(user_id);
CREATE INDEX idx_user_activity_session ON user_activity_logs(session_id);
CREATE INDEX idx_user_activity_action ON user_activity_logs(action_type);
CREATE INDEX idx_user_activity_entity ON user_activity_logs(entity_type, entity_id);
CREATE INDEX idx_user_activity_time ON user_activity_logs(timestamp);

CREATE INDEX idx_search_history_user ON search_history(user_id);
CREATE INDEX idx_search_history_session ON search_history(session_id);
CREATE INDEX idx_search_history_query ON search_history USING gin(to_tsvector('simple', query));
CREATE INDEX idx_search_history_time ON search_history(timestamp);

CREATE INDEX idx_abandoned_carts_user ON abandoned_carts(user_id);
CREATE INDEX idx_abandoned_carts_session ON abandoned_carts(session_id);
CREATE INDEX idx_abandoned_carts_time ON abandoned_carts(abandoned_at);
CREATE INDEX idx_abandoned_carts_reminder ON abandoned_carts(reminder_sent);

CREATE INDEX idx_audit_logs_user ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_action ON audit_logs(action_type);
CREATE INDEX idx_audit_logs_table ON audit_logs(table_name);
CREATE INDEX idx_audit_logs_time ON audit_logs(timestamp);
