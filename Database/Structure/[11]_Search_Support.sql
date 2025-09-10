-- ===========================================
-- 11) SEARCH SUPPORT (VIEW & FTS)
-- ===========================================

-- Hỗ trợ tìm kiếm toàn văn
ALTER TABLE products ADD COLUMN IF NOT EXISTS search_vector tsvector;
ALTER TABLE categories ADD COLUMN IF NOT EXISTS search_vector tsvector;
ALTER TABLE catalog.brands ADD COLUMN IF NOT EXISTS search_vector tsvector;

-- Tạo view sản phẩm cho tìm kiếm
CREATE OR REPLACE VIEW v_product_search AS
SELECT 
  p.id,
  p.name,
  p.description,
  p.slug,
  p.price,
  p.sale_price,
  p.is_active,
  c.id as category_id,
  c.name as category_name,
  c.slug as category_slug,
  b.id as brand_id,
  b.name as brand_name,
  b.slug as brand_slug,
  COALESCE(
    (SELECT json_agg(json_build_object('id', s.id, 'size_value', s.size_value, 'system', ss.name))
     FROM catalog.product_size_availability psa
     JOIN catalog.sizes s ON psa.size_id = s.id
     JOIN catalog.size_systems ss ON s.size_system_id = ss.id
     WHERE psa.product_id = p.id AND psa.is_available = true
    ), '[]'::json
  ) as available_sizes,
  COALESCE(
    (SELECT json_agg(json_build_object('id', pv.id, 'color', pv.color, 'sku', pv.sku))
     FROM product_variants pv
     WHERE pv.product_id = p.id
    ), '[]'::json
  ) as variants,
  COALESCE(
    (SELECT json_build_object(
        'rating', AVG(pr.rating)::numeric(3,2),
        'count', COUNT(pr.id)
      )
     FROM customer_engagement.product_reviews pr
     WHERE pr.product_id = p.id AND pr.is_approved = true
    ), json_build_object('rating', 0, 'count', 0)
  ) as reviews,
  (SELECT pi.url FROM product_images pi 
   WHERE pi.product_id = p.id AND pi.is_primary = true
   LIMIT 1) as primary_image,
  p.created_at,
  p.updated_at
FROM 
  products p
LEFT JOIN 
  categories c ON p.category_id = c.id
LEFT JOIN 
  catalog.brands b ON p.brand_id = b.id;

-- Tạo indexes tìm kiếm toàn văn
CREATE INDEX IF NOT EXISTS idx_products_search ON products USING gin(search_vector);
CREATE INDEX IF NOT EXISTS idx_categories_search ON categories USING gin(search_vector);
CREATE INDEX IF NOT EXISTS idx_brands_search ON catalog.brands USING gin(search_vector);

-- Tạo function cập nhật vector tìm kiếm cho sản phẩm
CREATE OR REPLACE FUNCTION update_product_search_vector()
RETURNS trigger AS $$
BEGIN
  NEW.search_vector := 
    setweight(to_tsvector('simple', COALESCE(NEW.name, '')), 'A') ||
    setweight(to_tsvector('simple', COALESCE(NEW.description, '')), 'B') ||
    setweight(to_tsvector('simple', COALESCE(NEW.sku, '')), 'A');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;
