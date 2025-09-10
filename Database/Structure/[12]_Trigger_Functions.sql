-- ===========================================
-- 12) TRIGGER FUNCTIONS
-- ===========================================

-- Function để tự động cập nhật updated_at
CREATE OR REPLACE FUNCTION trg_set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function để tính lại tổng tiền cho đơn hàng
CREATE OR REPLACE FUNCTION trg_recalc_order_totals()
RETURNS TRIGGER AS $$
DECLARE
  v_subtotal NUMERIC(12,2);
  v_shipping NUMERIC(12,2);
  v_discount NUMERIC(12,2);
  v_tax NUMERIC(12,2);
BEGIN
  -- Tính lại subtotal từ order_items
  SELECT COALESCE(SUM(total_price), 0) INTO v_subtotal
  FROM order_items
  WHERE order_id = NEW.order_id;
  
  -- Lấy giá trị shipping, discount và tax từ đơn hàng
  SELECT shipping_amount, discount_amount, tax_amount 
  INTO v_shipping, v_discount, v_tax
  FROM orders
  WHERE id = NEW.order_id;
  
  -- Cập nhật tổng tiền và subtotal
  UPDATE orders
  SET 
    subtotal_amount = v_subtotal,
    total_amount = v_subtotal + v_shipping + v_tax - v_discount
  WHERE id = NEW.order_id;
  
  RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Function để cập nhật số lượng tồn kho khi có stock movement
CREATE OR REPLACE FUNCTION trg_apply_stock_movement()
RETURNS TRIGGER AS $$
BEGIN
  -- Tạo bản ghi inventory nếu chưa tồn tại
  INSERT INTO inventory (product_id, variant_id, quantity)
  VALUES (NEW.product_id, NEW.variant_id, 0)
  ON CONFLICT (product_id, variant_id) DO NOTHING;
  
  -- Cập nhật số lượng
  UPDATE inventory
  SET 
    quantity = quantity + NEW.quantity,
    updated_at = now()
  WHERE product_id = NEW.product_id 
    AND (variant_id = NEW.variant_id OR (variant_id IS NULL AND NEW.variant_id IS NULL));
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function để đảm bảo chỉ một ngôn ngữ mặc định
CREATE OR REPLACE FUNCTION localization.ensure_single_default_language()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.is_default THEN
    UPDATE localization.languages 
    SET is_default = FALSE 
    WHERE id != NEW.id;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;
