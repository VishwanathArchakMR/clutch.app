// ============================================================
// Server Entry Point
// ============================================================

require('dotenv').config();
const app = require('./src/app');
const { testConnection, shutdown } = require('./src/config/database');
const { runMigrations } = require('./src/config/migrate');
const { runSeed }       = require('./src/config/seed');

const PORT = process.env.PORT || 5000;
const NODE_ENV = process.env.NODE_ENV || 'development';

// ============================================================
// START SERVER
// ============================================================

const startServer = async () => {
  try {
    // Test database connection
    const dbConnected = await testConnection();
    if (!dbConnected) {
      console.error('✗ Failed to connect to database');
      process.exit(1);
    }

    // Auto-apply schema migrations (safe / idempotent)
    await runMigrations();

    // Auto-seed workout programs + diet plans if tables are empty
    await runSeed();

    // Start HTTP server
    const server = app.listen(PORT, () => {
      console.log(`
        ╔═══════════════════════════════════════════════════════╗
        ║   CLUTCH - Fitness Management System Started         ║
        ║                                                       ║
        ║   Environment: ${NODE_ENV.padEnd(32)} ║
        ║   Server:      http://localhost:${PORT}             ║
        ║   API Base:    http://localhost:${PORT}/api        ║
        ║   Health:      http://localhost:${PORT}/health     ║
        ║                                                       ║
        ║   📊 Database: Connected                            ║
        ║   🚀 Server:   Running                              ║
        ║                                                       ║
        ╚═══════════════════════════════════════════════════════╝
      `);
    });

    // ============================================================
    // GRACEFUL SHUTDOWN
    // ============================================================

    process.on('SIGTERM', async () => {
      console.log('SIGTERM signal received: closing HTTP server');
      server.close(async () => {
        console.log('HTTP server closed');
        await shutdown();
        process.exit(0);
      });
    });

    process.on('SIGINT', async () => {
      console.log('SIGINT signal received: closing HTTP server');
      server.close(async () => {
        console.log('HTTP server closed');
        await shutdown();
        process.exit(0);
      });
    });

    // Handle uncaught exceptions
    process.on('uncaughtException', (error) => {
      console.error('Uncaught Exception:', error);
      process.exit(1);
    });

    // Handle unhandled promise rejections
    process.on('unhandledRejection', (reason, promise) => {
      console.error('Unhandled Rejection at:', promise, 'reason:', reason);
      process.exit(1);
    });

  } catch (error) {
    console.error('Failed to start server:', error);
    process.exit(1);
  }
};

// Start the server
startServer();

module.exports = app;
