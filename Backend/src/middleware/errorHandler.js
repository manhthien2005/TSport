// Global error handler middleware
const errorHandler = (err, req, res, next) => {
  let error = { ...err };
  error.message = err.message;

  // Log error
  console.error(`❌ Error: ${err.message}`);
  if (process.env.NODE_ENV === 'development') {
    console.error(err.stack);
  }

  // PostgreSQL errors
  if (err.code) {
    switch (err.code) {
      case '23505': // unique_violation
        error = { 
          message: 'Duplicate value provided. This record already exists.', 
          statusCode: 400,
          field: err.detail
        };
        break;
      case '23503': // foreign_key_violation
        error = { 
          message: 'Referenced record does not exist', 
          statusCode: 400 
        };
        break;
      case '23502': // not_null_violation
        error = { 
          message: 'Required field is missing', 
          statusCode: 400,
          field: err.column
        };
        break;
      case '42P01': // undefined_table
        error = { 
          message: 'Database table not found', 
          statusCode: 500 
        };
        break;
      case '28P01': // invalid_password
        error = { 
          message: 'Database authentication failed', 
          statusCode: 500 
        };
        break;
      case '3D000': // invalid_catalog_name
        error = { 
          message: 'Database does not exist', 
          statusCode: 500 
        };
        break;
      default:
        error = { 
          message: 'Database error occurred', 
          statusCode: 500 
        };
    }
  }

  // JWT errors
  if (err.name === 'JsonWebTokenError') {
    error = { message: 'Invalid token', statusCode: 401 };
  }

  if (err.name === 'TokenExpiredError') {
    error = { message: 'Token expired', statusCode: 401 };
  }

  // Validation errors
  if (err.name === 'ValidationError') {
    const message = Object.values(err.errors).map(val => val.message);
    error = { message, statusCode: 400 };
  }

  // Multer errors (file upload)
  if (err.code === 'LIMIT_FILE_SIZE') {
    error = { message: 'File size too large', statusCode: 400 };
  }

  if (err.code === 'LIMIT_UNEXPECTED_FILE') {
    error = { message: 'Unexpected file field', statusCode: 400 };
  }

  // Default error response
  const statusCode = error.statusCode || 500;
  const message = error.message || 'Internal Server Error';

  res.status(statusCode).json({
    success: false,
    error: message,
    ...(error.field && { field: error.field }),
    ...(process.env.NODE_ENV === 'development' && { 
      stack: err.stack,
      details: err 
    })
  });
};

module.exports = errorHandler;
