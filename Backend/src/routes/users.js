const express = require('express');
const router = express.Router();

// Import middleware
const { authMiddleware, hasRole } = require('../middleware/auth');
const { validateId, validatePagination } = require('../middleware/validation');

// Apply authentication to all routes
router.use(authMiddleware);

// Get all users (admin only)
router.get('/', 
  hasRole(['admin']), 
  validatePagination, 
  async (req, res, next) => {
    try {
      const { query } = require('../config/database');
      
      const page = parseInt(req.query.page) || 1;
      const limit = parseInt(req.query.limit) || 10;
      const offset = (page - 1) * limit;
      const sortBy = req.query.sortBy || 'created_at';
      const sortOrder = req.query.sortOrder || 'desc';

      // Get total count
      const countResult = await query(
        'SELECT COUNT(*) FROM security.users'
      );
      const totalUsers = parseInt(countResult.rows[0].count);

      // Get users with pagination
      const usersResult = await query(
        `SELECT u.id, u.email, u.username, u.full_name, u.phone, u.is_active, 
                u.created_at, u.last_login,
                array_agg(r.name) FILTER (WHERE r.name IS NOT NULL) as roles
         FROM security.users u
         LEFT JOIN security.user_roles ur ON u.id = ur.user_id
         LEFT JOIN security.roles r ON ur.role_id = r.id
         GROUP BY u.id
         ORDER BY u.${sortBy} ${sortOrder}
         LIMIT $1 OFFSET $2`,
        [limit, offset]
      );

      const totalPages = Math.ceil(totalUsers / limit);

      res.json({
        success: true,
        data: {
          users: usersResult.rows,
          pagination: {
            currentPage: page,
            totalPages,
            totalUsers,
            limit,
            hasNextPage: page < totalPages,
            hasPrevPage: page > 1
          }
        }
      });

    } catch (error) {
      console.error('Get users error:', error);
      next(error);
    }
  }
);

// Get user by ID (admin only)
router.get('/:id', 
  hasRole(['admin']), 
  validateId, 
  async (req, res, next) => {
    try {
      const { query } = require('../config/database');
      const userId = req.params.id;

      const userResult = await query(
        `SELECT u.id, u.email, u.username, u.full_name, u.phone, u.is_active,
                u.created_at, u.last_login, u.failed_login_attempts, u.account_locked,
                array_agg(r.name) FILTER (WHERE r.name IS NOT NULL) as roles
         FROM security.users u
         LEFT JOIN security.user_roles ur ON u.id = ur.user_id
         LEFT JOIN security.roles r ON ur.role_id = r.id
         WHERE u.id = $1
         GROUP BY u.id`,
        [userId]
      );

      if (userResult.rows.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'User not found'
        });
      }

      res.json({
        success: true,
        data: {
          user: userResult.rows[0]
        }
      });

    } catch (error) {
      console.error('Get user error:', error);
      next(error);
    }
  }
);

// Activate/Deactivate user (admin only)
router.patch('/:id/status', 
  hasRole(['admin']), 
  validateId, 
  async (req, res, next) => {
    try {
      const { query } = require('../config/database');
      const userId = req.params.id;
      const { isActive } = req.body;

      if (typeof isActive !== 'boolean') {
        return res.status(400).json({
          success: false,
          message: 'isActive must be a boolean value'
        });
      }

      const updateResult = await query(
        'UPDATE security.users SET is_active = $1, updated_at = CURRENT_TIMESTAMP WHERE id = $2 RETURNING id, email, is_active',
        [isActive, userId]
      );

      if (updateResult.rows.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'User not found'
        });
      }

      res.json({
        success: true,
        message: `User ${isActive ? 'activated' : 'deactivated'} successfully`,
        data: {
          user: updateResult.rows[0]
        }
      });

    } catch (error) {
      console.error('Update user status error:', error);
      next(error);
    }
  }
);

// Unlock user account (admin only)
router.patch('/:id/unlock', 
  hasRole(['admin']), 
  validateId, 
  async (req, res, next) => {
    try {
      const { query } = require('../config/database');
      const userId = req.params.id;

      const updateResult = await query(
        `UPDATE security.users 
         SET account_locked = false, 
             failed_login_attempts = 0, 
             lock_reason = null,
             updated_at = CURRENT_TIMESTAMP 
         WHERE id = $1 
         RETURNING id, email, account_locked`,
        [userId]
      );

      if (updateResult.rows.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'User not found'
        });
      }

      res.json({
        success: true,
        message: 'User account unlocked successfully',
        data: {
          user: updateResult.rows[0]
        }
      });

    } catch (error) {
      console.error('Unlock user error:', error);
      next(error);
    }
  }
);

// Delete user (admin only)
router.delete('/:id', 
  hasRole(['admin']), 
  validateId, 
  async (req, res, next) => {
    try {
      const { query } = require('../config/database');
      const userId = req.params.id;

      // Prevent admin from deleting themselves
      if (parseInt(userId) === req.user.userId) {
        return res.status(400).json({
          success: false,
          message: 'You cannot delete your own account'
        });
      }

      const deleteResult = await query(
        'DELETE FROM security.users WHERE id = $1 RETURNING id, email',
        [userId]
      );

      if (deleteResult.rows.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'User not found'
        });
      }

      res.json({
        success: true,
        message: 'User deleted successfully',
        data: {
          deletedUser: deleteResult.rows[0]
        }
      });

    } catch (error) {
      console.error('Delete user error:', error);
      next(error);
    }
  }
);

module.exports = router;
