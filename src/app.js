// ============================================================
// Express Application Setup
// ============================================================

const express = require('express');
const cors = require('cors');
require('dotenv').config();

// Middleware
const { verifyToken, requireAdmin } = require('./middleware/auth');

// Routes
const authRoutes = require('./routes/auth');
const userRoutes = require('./routes/users');
const goalRoutes = require('./routes/goals');
const exerciseRoutes = require('./routes/exercises');
const workoutRoutes = require('./routes/workouts');
const dietRoutes = require('./routes/diets');
const progressRoutes = require('./routes/progress');
const recommendationRoutes = require('./routes/recommendations');
const analyticsRoutes = require('./routes/analytics');
const adminRoutes = require('./routes/admin');

// Initialize Express
const app = express();

// ============================================================
// MIDDLEWARE SETUP
// ============================================================

// CORS Configuration
const corsOptions = {
  origin: process.env.CORS_ORIGIN || 'http://localhost:3000',
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH'],
  allowedHeaders: ['Content-Type', 'Authorization']
};
app.use(cors(corsOptions));

// Body Parser
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ limit: '10mb', extended: true }));

// Request Logging Middleware
app.use((req, res, next) => {
  const timestamp = new Date().toISOString();
  console.log(`[${timestamp}] ${req.method} ${req.path}`);
  next();
});

// ============================================================
// ROUTES
// ============================================================

// Health Check
app.get('/health', (req, res) => {
  res.status(200).json({
    success: true,
    message: 'Server is running',
    timestamp: new Date().toISOString()
  });
});

// API Routes
app.use('/api/auth', authRoutes);
app.use('/api/users', verifyToken, userRoutes);
app.use('/api/goals', verifyToken, goalRoutes);
app.use('/api/exercises', verifyToken, exerciseRoutes);
app.use('/api/workouts', verifyToken, workoutRoutes);
app.use('/api/diets', verifyToken, dietRoutes);
app.use('/api/progress', verifyToken, progressRoutes);
app.use('/api/recommendations', verifyToken, recommendationRoutes);
app.use('/api/analytics', verifyToken, analyticsRoutes);

// Admin Routes (requires authentication + admin role)
app.use('/api/admin', verifyToken, adminRoutes);

// ============================================================
// ERROR HANDLING
// ============================================================

// 404 Handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'Route not found',
    path: req.path,
    method: req.method
  });
});

// Global Error Handler
app.use((error, req, res, next) => {
  console.error('Global error handler:', error);

  const statusCode = error.statusCode || 500;
  const message = error.message || 'Internal server error';

  res.status(statusCode).json({
    success: false,
    message,
    error: process.env.NODE_ENV === 'development' ? error.stack : undefined
  });
});

module.exports = app;
