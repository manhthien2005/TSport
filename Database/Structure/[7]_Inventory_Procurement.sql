-- ===========================================
-- 7) INVENTORY & PROCUREMENT
-- ===========================================

CREATE TABLE suppliers (
  id                  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name                TEXT NOT NULL,
  contact_person      TEXT,
  email               TEXT,
  phone               TEXT,
  address             TEXT,
  website             TEXT,
  tax_id              TEXT,
  payment_terms       TEXT,
  is_active           BOOLEAN DEFAULT TRUE,
  notes               TEXT,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE inventory (
  id                  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  product_id          BIGINT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  variant_id          BIGINT REFERENCES product_variants(id) ON DELETE CASCADE,
  quantity            INTEGER NOT NULL DEFAULT 0,
  min_stock_level     INTEGER DEFAULT 0,
  max_stock_level     INTEGER,
  reorder_point       INTEGER,
  location            TEXT,
  last_counted_at     TIMESTAMPTZ,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(product_id, variant_id)
);

CREATE TABLE purchase_orders (
  id                  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  supplier_id         BIGINT REFERENCES suppliers(id) ON DELETE RESTRICT,
  po_number           TEXT UNIQUE,
  status              TEXT DEFAULT 'draft',  -- 'draft', 'submitted', 'received', 'cancelled'
  order_date          DATE,
  expected_date       DATE,
  received_date       DATE,
  total_amount        NUMERIC(12,2) NOT NULL DEFAULT 0,
  payment_status      TEXT DEFAULT 'unpaid', -- 'unpaid', 'partial', 'paid'
  created_by          BIGINT REFERENCES security.users(id) ON DELETE SET NULL,
  notes               TEXT,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE purchase_order_items (
  id                  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  po_id               BIGINT NOT NULL REFERENCES purchase_orders(id) ON DELETE CASCADE,
  product_id          BIGINT NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
  variant_id          BIGINT REFERENCES product_variants(id) ON DELETE RESTRICT,
  quantity            INTEGER NOT NULL,
  unit_price          NUMERIC(12,2) NOT NULL,
  received_quantity   INTEGER DEFAULT 0,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE stock_movements (
  id                  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  product_id          BIGINT NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
  variant_id          BIGINT REFERENCES product_variants(id) ON DELETE RESTRICT,
  quantity            INTEGER NOT NULL,  -- Dương: nhập; Âm: xuất
  type                TEXT NOT NULL,     -- 'PURCHASE', 'SALE', 'RETURN', 'ADJUSTMENT', 'TRANSFER'
  reference           TEXT,              -- Mã tham chiếu (đơn hàng, PO...)
  notes               TEXT,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_by          BIGINT REFERENCES security.users(id) ON DELETE SET NULL
);

-- Indexes
CREATE INDEX idx_inventory_product ON inventory(product_id);
CREATE INDEX idx_inventory_variant ON inventory(variant_id);
CREATE INDEX idx_po_supplier ON purchase_orders(supplier_id);
CREATE INDEX idx_po_status ON purchase_orders(status);
CREATE INDEX idx_po_items_po ON purchase_order_items(po_id);
CREATE INDEX idx_po_items_product ON purchase_order_items(product_id);
CREATE INDEX idx_stock_movements_product ON stock_movements(product_id);
CREATE INDEX idx_stock_movements_variant ON stock_movements(variant_id);
CREATE INDEX idx_stock_movements_type ON stock_movements(type);
CREATE INDEX idx_stock_movements_date ON stock_movements(created_at);
