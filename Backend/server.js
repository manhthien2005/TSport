const app = require('./src/app');
const { testConnection } = require('./src/config/database');

const PORT = process.env.PORT || 5000;

// Graceful shutdown handler
const gracefulShutdown = (signal) => {
  console.log(`\n📡 Received ${signal}. Starting graceful shutdown...`);
  
  // Close the server
  server.close(() => {
    console.log('🔄 HTTP server closed.');
    
    // Close database connections
    const { pool } = require('./src/config/database');
    pool.end(() => {
      console.log('💾 Database connections closed.');
      process.exit(0);
    });
  });

  // Force close after 10 seconds
  setTimeout(() => {
    console.log('⚠️ Could not close connections in time, forcefully shutting down');
    process.exit(1);
  }, 10000);
};

// Handle graceful shutdown
process.on('SIGTERM', () => gracefulShutdown('SIGTERM'));
process.on('SIGINT', () => gracefulShutdown('SIGINT'));

// Handle uncaught exceptions
process.on('uncaughtException', (err) => {
  console.error('💥 Uncaught Exception:', err);
  process.exit(1);
});

// Handle unhandled rejections
process.on('unhandledRejection', (err, promise) => {
  console.error('💥 Unhandled Rejection at:', promise, 'reason:', err);
  process.exit(1);
});

// Start server function
async function startServer() {
  try {
    // Test database connection first
    console.log('🔌 Testing database connection...');
    const dbConnected = await testConnection();
    
    if (!dbConnected) {
      console.error('❌ Failed to connect to database. Please check your database configuration.');
      process.exit(1);
    }

    // Start the server
    const server = app.listen(PORT, () => {
      console.log('\n🎉 ===================================');
      console.log('🚀 SM_TP Backend Server Started!');
      console.log('🎉 ===================================');
      console.log(`📡 Server running on port: ${PORT}`);
      console.log(`🌍 Environment: ${process.env.NODE_ENV || 'development'}`);
      console.log(`🔗 API Base URL: http://localhost:${PORT}/api`);
      console.log(`🏥 Health Check: http://localhost:${PORT}/health`);
      console.log(`📱 Frontend URL: ${process.env.FRONTEND_URL || 'http://localhost:3000'}`);
      console.log(`💾 Database: ${process.env.DB_NAME || 'sm_tp'} on ${process.env.DB_HOST || 'localhost'}`);
      console.log('\n📋 Available Endpoints:');
      console.log('   • POST /api/auth/register - User registration');
      console.log('   • POST /api/auth/login - User login');
      console.log('   • GET  /api/auth/profile - Get user profile');
      console.log('   • GET  /api/products - Get all products');
      console.log('   • GET  /api/products/:id - Get product by ID');
      console.log('   • GET  /api/users - Get all users (admin)');
      console.log('\n⚡ Ready to accept connections!');
      console.log('=====================================\n');
    });

    // Store server reference for graceful shutdown
    global.server = server;

    // Handle server errors
    server.on('error', (err) => {
      if (err.code === 'EADDRINUSE') {
        console.error(`❌ Port ${PORT} is already in use. Please use a different port.`);
        process.exit(1);
      } else {
        console.error('❌ Server error:', err);
        process.exit(1);
      }
    });

  } catch (error) {
    console.error('❌ Failed to start server:', error);
    process.exit(1);
  }
}

// Start the server
startServer();
