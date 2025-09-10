const jwt = require('jsonwebtoken');
const { query } = require('../config/database');

// Authentication middleware
const authMiddleware = async (req, res, next) => {
  try {
    // Get token from header
    const authHeader = req.header('Authorization');
    
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({ 
        success: false,
        message: 'No token provided, authorization denied' 
      });
    }

    const token = authHeader.replace('Bearer ', '');

    if (!token) {
      return res.status(401).json({ 
        success: false,
        message: 'No token, authorization denied' 
      });
    }

    // Verify token
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    
    // Check if user still exists and is active
    const userResult = await query(
      'SELECT id, email, username, full_name, is_active FROM security.users WHERE id = $1',
      [decoded.userId]
    );

    if (userResult.rows.length === 0) {
      return res.status(401).json({ 
        success: false,
        message: 'User not found, token is not valid' 
      });
    }

    const user = userResult.rows[0];

    if (!user.is_active) {
      return res.status(401).json({ 
        success: false,
        message: 'Account is deactivated' 
      });
    }

    // Get user roles
    const rolesResult = await query(
      `SELECT r.name FROM security.roles r
       JOIN security.user_roles ur ON r.id = ur.role_id
       WHERE ur.user_id = $1`,
      [user.id]
    );

    const roles = rolesResult.rows.map(row => row.name);

    // Add user info to request
    req.user = {
      userId: user.id,
      email: user.email,
      username: user.username,
      fullName: user.full_name,
      roles: roles
    };

    next();
  } catch (error) {
    console.error('Auth middleware error:', error);
    
    if (error.name === 'JsonWebTokenError') {
      return res.status(401).json({ 
        success: false,
        message: 'Invalid token' 
      });
    }
    
    if (error.name === 'TokenExpiredError') {
      return res.status(401).json({ 
        success: false,
        message: 'Token expired' 
      });
    }
    
    res.status(500).json({ 
      success: false,
      message: 'Server error during authentication' 
    });
  }
};

// Role-based authorization middleware
const hasRole = (requiredRoles) => {
  return (req, res, next) => {
    try {
      if (!req.user) {
        return res.status(401).json({ 
          success: false,
          message: 'Authentication required' 
        });
      }

      const userRoles = req.user.roles || [];
      const hasPermission = requiredRoles.some(role => userRoles.includes(role));

      if (!hasPermission) {
        return res.status(403).json({ 
          success: false,
          message: 'Access denied. Insufficient permissions.',
          required: requiredRoles,
          current: userRoles
        });
      }

      next();
    } catch (error) {
      console.error('Role check error:', error);
      res.status(500).json({ 
        success: false,
        message: 'Server error during authorization' 
      });
    }
  };
};

// Permission-based authorization middleware
const hasPermission = (requiredPermissions) => {
  return async (req, res, next) => {
    try {
      if (!req.user) {
        return res.status(401).json({ 
          success: false,
          message: 'Authentication required' 
        });
      }

      // Get user permissions through roles
      const permissionsResult = await query(
        `SELECT DISTINCT p.name 
         FROM security.permissions p
         JOIN security.role_permissions rp ON p.id = rp.permission_id
         JOIN security.user_roles ur ON rp.role_id = ur.role_id
         WHERE ur.user_id = $1`,
        [req.user.userId]
      );

      const userPermissions = permissionsResult.rows.map(row => row.name);
      const hasRequiredPermission = requiredPermissions.some(permission => 
        userPermissions.includes(permission)
      );

      if (!hasRequiredPermission) {
        return res.status(403).json({ 
          success: false,
          message: 'Access denied. Insufficient permissions.',
          required: requiredPermissions,
          current: userPermissions
        });
      }

      req.user.permissions = userPermissions;
      next();
    } catch (error) {
      console.error('Permission check error:', error);
      res.status(500).json({ 
        success: false,
        message: 'Server error during permission check' 
      });
    }
  };
};

// Optional authentication middleware (doesn't fail if no token)
const optionalAuth = async (req, res, next) => {
  try {
    const authHeader = req.header('Authorization');
    
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return next(); // Continue without user info
    }

    const token = authHeader.replace('Bearer ', '');
    
    if (!token) {
      return next(); // Continue without user info
    }

    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    
    const userResult = await query(
      'SELECT id, email, username, full_name, is_active FROM security.users WHERE id = $1',
      [decoded.userId]
    );

    if (userResult.rows.length > 0 && userResult.rows[0].is_active) {
      req.user = {
        userId: userResult.rows[0].id,
        email: userResult.rows[0].email,
        username: userResult.rows[0].username,
        fullName: userResult.rows[0].full_name
      };
    }

    next();
  } catch (error) {
    // Ignore token errors in optional auth
    next();
  }
};

module.exports = {
  authMiddleware,
  hasRole,
  hasPermission,
  optionalAuth
};
