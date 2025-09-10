const { query, transaction } = require('../config/database');
const { hashPassword, comparePassword } = require('../utils/bcrypt');
const { generateTokenPair } = require('../utils/jwt');

class AuthController {
  // User registration
  async register(req, res, next) {
    try {
      const { email, username, password, fullName, phone } = req.body;

      // Check if user already exists
      const existingUser = await query(
        'SELECT id FROM security.users WHERE email = $1 OR username = $2',
        [email, username]
      );

      if (existingUser.rows.length > 0) {
        return res.status(400).json({
          success: false,
          message: 'User with this email or username already exists'
        });
      }

      // Hash password
      const { hashedPassword, salt } = await hashPassword(password);

      // Create user in transaction
      const result = await transaction(async (client) => {
        // Insert new user
        const newUserResult = await client.query(
          `INSERT INTO security.users (email, username, password_hash, salt, full_name, phone, email_verified) 
           VALUES ($1, $2, $3, $4, $5, $6, $7) 
           RETURNING id, email, username, full_name, phone, created_at`,
          [email, username, hashedPassword, salt, fullName, phone || null, false]
        );

        const newUser = newUserResult.rows[0];

        // Assign customer role by default
        const customerRoleResult = await client.query(
          "SELECT id FROM security.roles WHERE name = 'customer'"
        );

        if (customerRoleResult.rows.length > 0) {
          await client.query(
            'INSERT INTO security.user_roles (user_id, role_id) VALUES ($1, $2)',
            [newUser.id, customerRoleResult.rows[0].id]
          );
        }

        return newUser;
      });

      // Generate tokens
      const tokens = generateTokenPair(result.id, ['customer']);

      res.status(201).json({
        success: true,
        message: 'User registered successfully',
        data: {
          user: {
            id: result.id,
            email: result.email,
            username: result.username,
            fullName: result.full_name,
            phone: result.phone,
            roles: ['customer'],
            createdAt: result.created_at
          },
          tokens
        }
      });

    } catch (error) {
      console.error('Register error:', error);
      next(error);
    }
  }

  // User login
  async login(req, res, next) {
    try {
      const { username, password } = req.body;

      // Find user with roles
      const userResult = await query(
        `SELECT u.id, u.email, u.username, u.password_hash, u.full_name, u.phone,
                u.is_active, u.account_locked, u.failed_login_attempts,
                array_agg(r.name) FILTER (WHERE r.name IS NOT NULL) as roles
         FROM security.users u
         LEFT JOIN security.user_roles ur ON u.id = ur.user_id
         LEFT JOIN security.roles r ON ur.role_id = r.id
         WHERE u.username = $1 OR u.email = $1
         GROUP BY u.id`,
        [username]
      );

      if (userResult.rows.length === 0) {
        return res.status(401).json({
          success: false,
          message: 'Invalid credentials'
        });
      }

      const user = userResult.rows[0];

      // Check if account is active
      if (!user.is_active) {
        return res.status(401).json({
          success: false,
          message: 'Account is deactivated. Please contact support.'
        });
      }

      // Check if account is locked
      if (user.account_locked) {
        return res.status(401).json({
          success: false,
          message: 'Account is locked due to multiple failed login attempts. Please contact support.'
        });
      }

      // Verify password
      const isValidPassword = await comparePassword(password, user.password_hash);

      if (!isValidPassword) {
        // Increment failed login attempts
        const failedAttempts = user.failed_login_attempts + 1;
        const maxAttempts = parseInt(process.env.MAX_LOGIN_ATTEMPTS) || 5;
        
        if (failedAttempts >= maxAttempts) {
          await query(
            'UPDATE security.users SET failed_login_attempts = $1, account_locked = true, lock_reason = $2 WHERE id = $3',
            [failedAttempts, 'Too many failed login attempts', user.id]
          );
          
          return res.status(401).json({
            success: false,
            message: 'Account locked due to multiple failed login attempts'
          });
        } else {
          await query(
            'UPDATE security.users SET failed_login_attempts = $1 WHERE id = $2',
            [failedAttempts, user.id]
          );
        }

        return res.status(401).json({
          success: false,
          message: 'Invalid credentials'
        });
      }

      // Reset failed login attempts and update last login
      await query(
        'UPDATE security.users SET failed_login_attempts = 0, last_login = CURRENT_TIMESTAMP WHERE id = $1',
        [user.id]
      );

      // Generate tokens
      const roles = user.roles || [];
      const tokens = generateTokenPair(user.id, roles);

      res.json({
        success: true,
        message: 'Login successful',
        data: {
          user: {
            id: user.id,
            email: user.email,
            username: user.username,
            fullName: user.full_name,
            phone: user.phone,
            roles: roles
          },
          tokens
        }
      });

    } catch (error) {
      console.error('Login error:', error);
      next(error);
    }
  }

  // Get current user profile
  async getProfile(req, res, next) {
    try {
      const userResult = await query(
        `SELECT u.id, u.email, u.username, u.full_name, u.phone, u.created_at, u.last_login,
                array_agg(r.name) FILTER (WHERE r.name IS NOT NULL) as roles
         FROM security.users u
         LEFT JOIN security.user_roles ur ON u.id = ur.user_id
         LEFT JOIN security.roles r ON ur.role_id = r.id
         WHERE u.id = $1
         GROUP BY u.id`,
        [req.user.userId]
      );

      if (userResult.rows.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'User not found'
        });
      }

      const user = userResult.rows[0];

      res.json({
        success: true,
        data: {
          user: {
            id: user.id,
            email: user.email,
            username: user.username,
            fullName: user.full_name,
            phone: user.phone,
            roles: user.roles || [],
            createdAt: user.created_at,
            lastLogin: user.last_login
          }
        }
      });

    } catch (error) {
      console.error('Get profile error:', error);
      next(error);
    }
  }

  // Update user profile
  async updateProfile(req, res, next) {
    try {
      const { fullName, phone } = req.body;
      const userId = req.user.userId;

      const updateResult = await query(
        `UPDATE security.users 
         SET full_name = COALESCE($1, full_name), 
             phone = COALESCE($2, phone),
             updated_at = CURRENT_TIMESTAMP
         WHERE id = $3
         RETURNING id, email, username, full_name, phone, updated_at`,
        [fullName, phone, userId]
      );

      if (updateResult.rows.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'User not found'
        });
      }

      const updatedUser = updateResult.rows[0];

      res.json({
        success: true,
        message: 'Profile updated successfully',
        data: {
          user: {
            id: updatedUser.id,
            email: updatedUser.email,
            username: updatedUser.username,
            fullName: updatedUser.full_name,
            phone: updatedUser.phone,
            updatedAt: updatedUser.updated_at
          }
        }
      });

    } catch (error) {
      console.error('Update profile error:', error);
      next(error);
    }
  }

  // Change password
  async changePassword(req, res, next) {
    try {
      const { currentPassword, newPassword } = req.body;
      const userId = req.user.userId;

      // Get current password hash
      const userResult = await query(
        'SELECT password_hash FROM security.users WHERE id = $1',
        [userId]
      );

      if (userResult.rows.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'User not found'
        });
      }

      // Verify current password
      const isValidPassword = await comparePassword(currentPassword, userResult.rows[0].password_hash);

      if (!isValidPassword) {
        return res.status(400).json({
          success: false,
          message: 'Current password is incorrect'
        });
      }

      // Hash new password
      const { hashedPassword, salt } = await hashPassword(newPassword);

      // Update password
      await query(
        'UPDATE security.users SET password_hash = $1, salt = $2, updated_at = CURRENT_TIMESTAMP WHERE id = $3',
        [hashedPassword, salt, userId]
      );

      res.json({
        success: true,
        message: 'Password changed successfully'
      });

    } catch (error) {
      console.error('Change password error:', error);
      next(error);
    }
  }

  // Logout (mainly for client-side token removal, but can be used for token blacklisting)
  async logout(req, res) {
    res.json({
      success: true,
      message: 'Logged out successfully'
    });
  }
}

module.exports = new AuthController();
