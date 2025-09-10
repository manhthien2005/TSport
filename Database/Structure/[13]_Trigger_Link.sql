-- ===========================================
-- 13) TRIGGER LINKS
-- ===========================================

-- Tự động cập nhật updated_at
CREATE TRIGGER set_updated_at
BEFORE UPDATE ON products
FOR EACH ROW
EXECUTE FUNCTION trg_set_updated_at();

CREATE TRIGGER set_updated_at
BEFORE UPDATE ON categories
FOR EACH ROW
EXECUTE FUNCTION trg_set_updated_at();

CREATE TRIGGER set_updated_at
BEFORE UPDATE ON product_variants
FOR EACH ROW
EXECUTE FUNCTION trg_set_updated_at();

CREATE TRIGGER set_updated_at
BEFORE UPDATE ON orders
FOR EACH ROW
EXECUTE FUNCTION trg_set_updated_at();

CREATE TRIGGER set_updated_at
BEFORE UPDATE ON order_items
FOR EACH ROW
EXECUTE FUNCTION trg_set_updated_at();

-- Tính lại tổng tiền đơn hàng
CREATE TRIGGER recalc_order_totals
AFTER INSERT OR UPDATE OR DELETE ON order_items
FOR EACH ROW
EXECUTE FUNCTION trg_recalc_order_totals();

-- Cập nhật tồn kho khi có stock movement
CREATE TRIGGER apply_stock_movement
AFTER INSERT ON stock_movements
FOR EACH ROW
EXECUTE FUNCTION trg_apply_stock_movement();

-- Cập nhật search vector khi product thay đổi
CREATE TRIGGER update_product_search
BEFORE INSERT OR UPDATE OF name, description, sku ON products
FOR EACH ROW
EXECUTE FUNCTION update_product_search_vector();

-- Đảm bảo chỉ một ngôn ngữ mặc định
CREATE TRIGGER ensure_single_default_language
BEFORE INSERT OR UPDATE OF is_default ON localization.languages
FOR EACH ROW
WHEN (NEW.is_default = TRUE)
EXECUTE FUNCTION localization.ensure_single_default_language();
