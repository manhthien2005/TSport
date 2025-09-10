const express = require('express');
const router = express.Router();

// Import middleware
const { authMiddleware, hasRole, optionalAuth } = require('../middleware/auth');
const { validateId, validatePagination } = require('../middleware/validation');

// Get all products (public route with optional auth)
router.get('/', 
  optionalAuth,
  validatePagination, 
  async (req, res, next) => {
    try {
      const { query } = require('../config/database');
      
      const page = parseInt(req.query.page) || 1;
      const limit = parseInt(req.query.limit) || 20;
      const offset = (page - 1) * limit;
      const sortBy = req.query.sortBy || 'created_at';
      const sortOrder = req.query.sortOrder || 'desc';
      const search = req.query.search || '';
      const categoryId = req.query.categoryId;
      const brandId = req.query.brandId;

      // Build WHERE clause
      let whereClause = 'WHERE p.is_active = true';
      const queryParams = [];
      let paramCount = 0;

      if (search) {
        paramCount++;
        whereClause += ` AND (p.name ILIKE $${paramCount} OR p.description ILIKE $${paramCount})`;
        queryParams.push(`%${search}%`);
      }

      if (categoryId) {
        paramCount++;
        whereClause += ` AND p.category_id = $${paramCount}`;
        queryParams.push(categoryId);
      }

      if (brandId) {
        paramCount++;
        whereClause += ` AND p.brand_id = $${paramCount}`;
        queryParams.push(brandId);
      }

      // Get total count
      const countQuery = `
        SELECT COUNT(*) 
        FROM catalog.products p 
        ${whereClause}
      `;
      const countResult = await query(countQuery, queryParams);
      const totalProducts = parseInt(countResult.rows[0].count);

      // Get products with pagination
      const productsQuery = `
        SELECT p.id, p.name, p.description, p.price, p.sku, p.is_active,
               p.created_at, p.updated_at,
               c.name as category_name,
               b.name as brand_name,
               (SELECT COUNT(*) FROM inventory.stock s WHERE s.product_id = p.id AND s.quantity > 0) as stock_locations
        FROM catalog.products p
        LEFT JOIN catalog.categories c ON p.category_id = c.id
        LEFT JOIN catalog.brands b ON p.brand_id = b.id
        ${whereClause}
        ORDER BY p.${sortBy} ${sortOrder}
        LIMIT $${paramCount + 1} OFFSET $${paramCount + 2}
      `;
      
      queryParams.push(limit, offset);
      const productsResult = await query(productsQuery, queryParams);

      const totalPages = Math.ceil(totalProducts / limit);

      res.json({
        success: true,
        data: {
          products: productsResult.rows,
          pagination: {
            currentPage: page,
            totalPages,
            totalProducts,
            limit,
            hasNextPage: page < totalPages,
            hasPrevPage: page > 1
          },
          filters: {
            search,
            categoryId,
            brandId
          }
        }
      });

    } catch (error) {
      console.error('Get products error:', error);
      next(error);
    }
  }
);

// Get product by ID (public route)
router.get('/:id', 
  validateId, 
  async (req, res, next) => {
    try {
      const { query } = require('../config/database');
      const productId = req.params.id;

      const productResult = await query(
        `SELECT p.id, p.name, p.description, p.price, p.sku, p.weight, p.dimensions,
                p.color, p.material, p.gender, p.is_active, p.created_at, p.updated_at,
                c.id as category_id, c.name as category_name, c.description as category_description,
                b.id as brand_id, b.name as brand_name, b.description as brand_description,
                ss.id as sizing_system_id, ss.name as sizing_system_name
         FROM catalog.products p
         LEFT JOIN catalog.categories c ON p.category_id = c.id
         LEFT JOIN catalog.brands b ON p.brand_id = b.id
         LEFT JOIN catalog.sizing_systems ss ON p.sizing_system_id = ss.id
         WHERE p.id = $1 AND p.is_active = true`,
        [productId]
      );

      if (productResult.rows.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'Product not found'
        });
      }

      // Get stock information
      const stockResult = await query(
        `SELECT s.quantity, s.reserved_quantity, s.location,
                w.name as warehouse_name, w.address as warehouse_address
         FROM inventory.stock s
         LEFT JOIN inventory.warehouses w ON s.warehouse_id = w.id
         WHERE s.product_id = $1 AND s.quantity > 0`,
        [productId]
      );

      // Get product images (if images table exists)
      const imagesResult = await query(
        `SELECT image_url, alt_text, is_primary, display_order
         FROM catalog.product_images
         WHERE product_id = $1
         ORDER BY is_primary DESC, display_order ASC`,
        [productId]
      ).catch(() => ({ rows: [] })); // Handle if table doesn't exist yet

      const product = {
        ...productResult.rows[0],
        stock: stockResult.rows,
        totalStock: stockResult.rows.reduce((sum, item) => sum + item.quantity, 0),
        images: imagesResult.rows
      };

      res.json({
        success: true,
        data: {
          product
        }
      });

    } catch (error) {
      console.error('Get product error:', error);
      next(error);
    }
  }
);

// Get categories (public route)
router.get('/categories/list', async (req, res, next) => {
  try {
    const { query } = require('../config/database');

    const categoriesResult = await query(
      `SELECT id, name, description, parent_id, is_active
       FROM catalog.categories
       WHERE is_active = true
       ORDER BY parent_id NULLS FIRST, name ASC`
    );

    res.json({
      success: true,
      data: {
        categories: categoriesResult.rows
      }
    });

  } catch (error) {
    console.error('Get categories error:', error);
    next(error);
  }
});

// Get brands (public route)
router.get('/brands/list', async (req, res, next) => {
  try {
    const { query } = require('../config/database');

    const brandsResult = await query(
      `SELECT id, name, description, logo_url, is_active
       FROM catalog.brands
       WHERE is_active = true
       ORDER BY name ASC`
    );

    res.json({
      success: true,
      data: {
        brands: brandsResult.rows
      }
    });

  } catch (error) {
    console.error('Get brands error:', error);
    next(error);
  }
});

// Protected routes below (require authentication)
router.use(authMiddleware);

// Create product (admin/staff only)
router.post('/', 
  hasRole(['admin', 'staff']), 
  async (req, res, next) => {
    try {
      const { query } = require('../config/database');
      const {
        name,
        description,
        price,
        sku,
        categoryId,
        brandId,
        weight,
        dimensions,
        color,
        material,
        gender,
        sizingSystemId
      } = req.body;

      const newProductResult = await query(
        `INSERT INTO catalog.products 
         (name, description, price, sku, category_id, brand_id, weight, dimensions, 
          color, material, gender, sizing_system_id, created_by)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13)
         RETURNING *`,
        [name, description, price, sku, categoryId, brandId, weight, dimensions,
         color, material, gender, sizingSystemId, req.user.userId]
      );

      res.status(201).json({
        success: true,
        message: 'Product created successfully',
        data: {
          product: newProductResult.rows[0]
        }
      });

    } catch (error) {
      console.error('Create product error:', error);
      next(error);
    }
  }
);

// Update product (admin/staff only)
router.put('/:id', 
  hasRole(['admin', 'staff']), 
  validateId, 
  async (req, res, next) => {
    try {
      const { query } = require('../config/database');
      const productId = req.params.id;
      const updateData = req.body;

      // Build dynamic update query
      const updateFields = [];
      const values = [];
      let paramCount = 0;

      Object.keys(updateData).forEach(key => {
        if (updateData[key] !== undefined) {
          paramCount++;
          updateFields.push(`${key} = $${paramCount}`);
          values.push(updateData[key]);
        }
      });

      if (updateFields.length === 0) {
        return res.status(400).json({
          success: false,
          message: 'No fields to update'
        });
      }

      paramCount++;
      values.push(productId);

      const updateQuery = `
        UPDATE catalog.products 
        SET ${updateFields.join(', ')}, updated_at = CURRENT_TIMESTAMP
        WHERE id = $${paramCount}
        RETURNING *
      `;

      const updateResult = await query(updateQuery, values);

      if (updateResult.rows.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'Product not found'
        });
      }

      res.json({
        success: true,
        message: 'Product updated successfully',
        data: {
          product: updateResult.rows[0]
        }
      });

    } catch (error) {
      console.error('Update product error:', error);
      next(error);
    }
  }
);

// Delete product (admin only)
router.delete('/:id', 
  hasRole(['admin']), 
  validateId, 
  async (req, res, next) => {
    try {
      const { query } = require('../config/database');
      const productId = req.params.id;

      // Soft delete - set is_active to false
      const deleteResult = await query(
        'UPDATE catalog.products SET is_active = false, updated_at = CURRENT_TIMESTAMP WHERE id = $1 RETURNING id, name',
        [productId]
      );

      if (deleteResult.rows.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'Product not found'
        });
      }

      res.json({
        success: true,
        message: 'Product deleted successfully',
        data: {
          deletedProduct: deleteResult.rows[0]
        }
      });

    } catch (error) {
      console.error('Delete product error:', error);
      next(error);
    }
  }
);

module.exports = router;
