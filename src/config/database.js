// ============================================================
// Database Connection Configuration
// ============================================================

const mysql = require('mysql2/promise');
require('dotenv').config();

// Create MySQL Connection Pool
const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'clutch_fitness',
  port: process.env.DB_PORT || 3306,
  waitForConnections: true,
  connectionLimit: parseInt(process.env.DB_POOL_LIMIT) || 10,
  queueLimit: 0,
  enableKeepAlive: true,
  keepAliveInitialDelayMs: 0,
  timezone: '+00:00'
});

// Test Connection
const testConnection = async () => {
  try {
    const connection = await pool.getConnection();
    console.log('✓ Database connection successful');
    connection.release();
    return true;
  } catch (error) {
    console.error('✗ Database connection failed:', error.message);
    return false;
  }
};

// Execute Query with Connection
const query = async (sql, args = []) => {
  const connection = await pool.getConnection();
  try {
    const [results] = await connection.execute(sql, args);
    return results;
  } catch (error) {
    console.error('Query error:', error);
    throw error;
  } finally {
    connection.release();
  }
};

// Execute Multiple Queries in Transaction
const transaction = async (queries) => {
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();
    const results = [];

    for (const q of queries) {
      const [result] = await connection.execute(q.sql, q.args || []);
      results.push(result);
    }

    await connection.commit();
    return results;
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
};

// Call Stored Procedure
const callProcedure = async (procedureName, params = []) => {
  const connection = await pool.getConnection();
  try {
    const placeholders = params.map(() => '?').join(',');
    const sql = `CALL ${procedureName}(${placeholders})`;
    const [results] = await connection.execute(sql, params);
    return results[0] || results;
  } catch (error) {
    console.error('Procedure call error:', error);
    throw error;
  } finally {
    connection.release();
  }
};

// Get Connection for Advanced Operations
const getConnection = async () => {
  return await pool.getConnection();
};

// Gracefully Shutdown
const shutdown = async () => {
  try {
    await pool.end();
    console.log('✓ Database connection pool closed');
  } catch (error) {
    console.error('Error closing database:', error);
  }
};

module.exports = {
  pool,
  query,
  transaction,
  callProcedure,
  getConnection,
  testConnection,
  shutdown
};
