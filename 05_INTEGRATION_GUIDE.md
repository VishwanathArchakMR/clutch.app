# CLUTCH - Complete Integration Guide

**Fitness Management & Workout Recommendation System**

---

## Table of Contents

1. [System Architecture](#system-architecture)
2. [Frontend Integration](#frontend-integration)
3. [API Integration](#api-integration)
4. [Database Integration](#database-integration)
5. [Authentication Flow](#authentication-flow)
6. [Data Flow Diagrams](#data-flow-diagrams)
7. [Error Handling](#error-handling)
8. [Integration Checklist](#integration-checklist)

---

## System Architecture

### Three-Tier Architecture

```
┌─────────────────────────────────────────────────────┐
│  PRESENTATION LAYER (React 18 Frontend)             │
│  - React Components, Hooks, Context API             │
│  - Tailwind CSS Styling, Framer Motion              │
│  - Recharts Data Visualization                      │
│  - Client-side routing, state management            │
└─────────────────┬───────────────────────────────────┘
                  │ HTTP/HTTPS + JSON
                  │ JWT Authorization Header
                  ↓
┌─────────────────────────────────────────────────────┐
│  APPLICATION LAYER (Express.js REST API)            │
│  - Route handlers, controllers, middleware          │
│  - Request validation, authentication, authorization│
│  - Error handling, logging, response formatting     │
│  - Business logic, SQL query execution              │
└─────────────────┬───────────────────────────────────┘
                  │ MySQL Protocol (Port 3306)
                  │ Connection Pooling
                  ↓
┌─────────────────────────────────────────────────────┐
│  DATA LAYER (MySQL 8.0+ Database)                   │
│  - 11 normalized tables (3NF)                       │
│  - 7 stored procedures, 5 triggers, 10 views        │
│  - Strategic indexes for performance                │
│  - Foreign key constraints                          │
└─────────────────────────────────────────────────────┘
```

### Technology Stack

**Frontend:**
- React 18.2.0 with Hooks
- React Router v6.20.0 for navigation
- Tailwind CSS 3.3.6 for styling
- Framer Motion for animations
- Recharts for data visualization
- Axios for HTTP requests
- Context API for state management

**Backend:**
- Node.js 18+ runtime
- Express.js 4.18.2 framework
- MySQL2 3.6.0 with connection pooling
- jsonwebtoken 9.0.2 for JWT auth
- bcryptjs 2.4.3 for password hashing
- express-validator for input validation
- CORS for cross-origin requests

**Database:**
- MySQL 8.0+
- 11 normalized tables
- Stored procedures for business logic
- Triggers for automation
- Views for analytics
- Window functions for advanced queries

---

## Frontend Integration

### Environment Setup

**File: `frontend/.env.local`**
```
VITE_API_URL=http://localhost:5000/api
VITE_JWT_EXPIRY=24h
```

### API Service Integration

**File: `frontend/src/services/api.js`**
```javascript
import axios from 'axios';

const API_URL = import.meta.env.VITE_API_URL || 'http://localhost:5000/api';

const api = axios.create({
  baseURL: API_URL,
  timeout: 10000,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Request interceptor - add token to headers
api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('accessToken');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => Promise.reject(error)
);

// Response interceptor - handle token refresh
api.interceptors.response.use(
  (response) => response,
  async (error) => {
    const originalRequest = error.config;
    if (error.response?.status === 401 && !originalRequest._retry) {
      originalRequest._retry = true;
      try {
        const refreshToken = localStorage.getItem('refreshToken');
        const response = await axios.post(`${API_URL}/auth/refresh`, { 
          refreshToken 
        });
        const { accessToken } = response.data.tokens;
        localStorage.setItem('accessToken', accessToken);
        originalRequest.headers.Authorization = `Bearer ${accessToken}`;
        return api(originalRequest);
      } catch (refreshError) {
        localStorage.removeItem('accessToken');
        localStorage.removeItem('refreshToken');
        localStorage.removeItem('user');
        window.location.href = '/login';
        return Promise.reject(refreshError);
      }
    }
    return Promise.reject(error);
  }
);

export default api;
```

### Authentication Context

**File: `frontend/src/context/AuthContext.jsx`**
```javascript
import { createContext, useState, useEffect } from 'react';
import authService from '../services/authService';

export const AuthContext = createContext();

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  // Initialize auth state from localStorage
  useEffect(() => {
    const storedUser = localStorage.getItem('user');
    if (storedUser) {
      try {
        setUser(JSON.parse(storedUser));
      } catch (err) {
        console.error('Failed to parse stored user:', err);
        localStorage.removeItem('user');
      }
    }
    setLoading(false);
  }, []);

  const login = async (email, password) => {
    try {
      setError(null);
      const response = await authService.login(email, password);
      setUser(response.user);
      return response;
    } catch (err) {
      setError(err.message);
      throw err;
    }
  };

  const register = async (userData) => {
    try {
      setError(null);
      const response = await authService.register(userData);
      setUser(response.user);
      return response;
    } catch (err) {
      setError(err.message);
      throw err;
    }
  };

  const logout = () => {
    authService.logout();
    setUser(null);
    setError(null);
  };

  return (
    <AuthContext.Provider value={{
      user,
      loading,
      error,
      isAuthenticated: !!user,
      isAdmin: user?.role === 'admin',
      login,
      register,
      logout,
    }}>
      {children}
    </AuthContext.Provider>
  );
};
```

### Protected Route Component

**File: `frontend/src/App.jsx`**
```javascript
const ProtectedRoute = ({ children, requiredRole = null }) => {
  const { isAuthenticated, user, loading } = useAuth();

  if (loading) {
    return (
      <div className="min-h-screen bg-dark-900 flex items-center justify-center">
        <div className="spinner"></div>
      </div>
    );
  }

  if (!isAuthenticated) {
    return <Navigate to="/login" replace />;
  }

  if (requiredRole && user?.role !== requiredRole) {
    return <Navigate to="/dashboard" replace />;
  }

  return children;
};
```

---

## API Integration

### Base URL Configuration

**Development:**
```
http://localhost:5000/api
```

**Production:**
```
https://api.clutchfitness.com/api
```

### Authentication Endpoints

#### Register User
```
POST /api/auth/register
Content-Type: application/json

{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "SecurePass123",
  "age": 25,
  "gender": "Male",
  "height": 180,
  "weight": 75
}

Response 201:
{
  "success": true,
  "message": "User registered successfully",
  "data": {
    "user_id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    "fitness_level": "Beginner",
    "bmi": 23.1
  },
  "tokens": {
    "accessToken": "eyJhbGc...",
    "refreshToken": "eyJhbGc..."
  }
}
```

#### Login User
```
POST /api/auth/login
Content-Type: application/json

{
  "email": "john@example.com",
  "password": "SecurePass123"
}

Response 200:
{
  "success": true,
  "message": "Login successful",
  "data": {
    "user_id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    "fitness_level": "Beginner",
    "bmi": 23.1,
    "active_goals": 2,
    "total_workouts": 5
  },
  "tokens": {
    "accessToken": "eyJhbGc...",
    "refreshToken": "eyJhbGc..."
  }
}
```

#### Refresh Token
```
POST /api/auth/refresh
Content-Type: application/json

{
  "refreshToken": "eyJhbGc..."
}

Response 200:
{
  "tokens": {
    "accessToken": "eyJhbGc...",
    "refreshToken": "eyJhbGc..."
  }
}
```

### User Endpoints

#### Get User Profile
```
GET /api/users/profile
Authorization: Bearer <accessToken>

Response 200:
{
  "success": true,
  "data": {
    "user_id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    "age": 25,
    "gender": "Male",
    "height": 180,
    "weight": 75,
    "fitness_level": "Beginner",
    "bmi": 23.1,
    "created_at": "2024-01-15T10:30:00Z"
  }
}
```

#### Update User Profile
```
PUT /api/users/profile
Authorization: Bearer <accessToken>
Content-Type: application/json

{
  "name": "John Doe",
  "age": 26,
  "height": 180,
  "weight": 72
}

Response 200:
{
  "success": true,
  "message": "Profile updated successfully",
  "data": { /* updated user object */ }
}
```

#### Change Password
```
POST /api/auth/change-password
Authorization: Bearer <accessToken>
Content-Type: application/json

{
  "oldPassword": "SecurePass123",
  "newPassword": "NewPass456"
}

Response 200:
{
  "success": true,
  "message": "Password changed successfully"
}
```

### Workout Endpoints

#### Get Workouts
```
GET /api/workouts?page=1&limit=10&muscle_group=chest&difficulty=intermediate
Authorization: Bearer <accessToken>

Response 200:
{
  "success": true,
  "data": [
    {
      "workout_id": 1,
      "name": "Chest Press",
      "description": "Push-based chest exercise",
      "duration": 30,
      "difficulty": "Beginner",
      "calories_burn": 150,
      "muscle_groups": ["Chest", "Triceps"],
      "equipment": ["Dumbbell"]
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 10,
    "total": 50
  }
}
```

#### Log Workout
```
POST /api/workouts
Authorization: Bearer <accessToken>
Content-Type: application/json

{
  "workout_id": 1,
  "date": "2024-01-20",
  "duration": 35,
  "calories_burned": 180,
  "sets": 3,
  "reps": 12,
  "weight": 50,
  "notes": "Great session"
}

Response 201:
{
  "success": true,
  "message": "Workout logged successfully",
  "data": {
    "history_id": 1,
    "user_id": 1,
    "workout_id": 1,
    "date": "2024-01-20",
    "duration": 35,
    "calories_burned": 180
  }
}
```

### Goal Endpoints

#### Get User Goals
```
GET /api/goals?status=active
Authorization: Bearer <accessToken>

Response 200:
{
  "success": true,
  "data": [
    {
      "goal_id": 1,
      "user_id": 1,
      "goal_type": "weight_loss",
      "target_weight": 70,
      "current_weight": 75,
      "deadline": "2024-06-30",
      "status": "active",
      "progress": 20
    }
  ]
}
```

#### Create Goal
```
POST /api/goals
Authorization: Bearer <accessToken>
Content-Type: application/json

{
  "goal_type": "weight_loss",
  "target_weight": 70,
  "deadline": "2024-06-30"
}

Response 201:
{
  "success": true,
  "message": "Goal created successfully",
  "data": { /* goal object */ }
}
```

### Analytics Endpoints

#### Get User Analytics
```
GET /api/analytics/user-activity?userId=1&timeRange=month
Authorization: Bearer <accessToken>

Response 200:
{
  "success": true,
  "data": {
    "total_workouts": 24,
    "total_calories": 4800,
    "weight_change": -2.5,
    "active_goals": 2,
    "goal_completion_rate": 85,
    "workouts_this_month": 6,
    "engagement_level": "High",
    "user_rank": 12
  }
}
```

#### Get Workout Recommendations
```
GET /api/recommendations/workouts?userId=1&limit=5
Authorization: Bearer <accessToken>

Response 200:
{
  "success": true,
  "data": [
    {
      "workout_id": 5,
      "name": "Leg Press",
      "reason": "Matches fitness level and untouched muscle group",
      "recommendation_score": 92,
      "confidence": 0.95
    }
  ]
}
```

---

## Database Integration

### Connection Pooling

**File: `src/config/database.js`**
```javascript
import mysql from 'mysql2/promise';

const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'clutch_fitness',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  enableKeepAlive: true,
  keepAliveInitialDelayMs: 0,
});

export default pool;
```

### Query Execution Pattern

```javascript
// In models or controllers
import pool from '../config/database';

const getUserById = async (userId) => {
  const connection = await pool.getConnection();
  try {
    const [rows] = await connection.query(
      'SELECT * FROM users WHERE user_id = ?',
      [userId]
    );
    return rows[0];
  } catch (error) {
    console.error('Database error:', error);
    throw error;
  } finally {
    connection.release();
  }
};

// Using stored procedures
const getWorkoutRecommendations = async (userId, limit = 5) => {
  const connection = await pool.getConnection();
  try {
    const [rows] = await connection.query(
      'CALL recommend_workouts(?, ?)',
      [userId, limit]
    );
    return rows[0];
  } finally {
    connection.release();
  }
};
```

### Transaction Handling

```javascript
const logWorkoutWithProgress = async (userId, workoutId, caloriesBurned) => {
  const connection = await pool.getConnection();
  await connection.beginTransaction();
  
  try {
    // Log workout
    await connection.query(
      'INSERT INTO workout_history (user_id, workout_id, calories_burned) VALUES (?, ?, ?)',
      [userId, workoutId, caloriesBurned]
    );

    // Update progress
    await connection.query(
      'CALL calculate_progress_summary(?)',
      [userId]
    );

    await connection.commit();
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
};
```

---

## Authentication Flow

### Login Flow

```
User Input (email, password)
         ↓
Frontend Validation
         ↓
POST /api/auth/login
         ↓
Backend: Hash received password with bcryptjs
         ↓
Query: SELECT * FROM users WHERE email = ?
         ↓
Compare hashed password with stored hash
         ↓
Generate JWT Tokens:
  - accessToken (24h expiry)
  - refreshToken (7d expiry)
         ↓
Save tokens & user to localStorage
         ↓
Set Authorization header for future requests
         ↓
Navigate to /dashboard
         ↓
ProtectedRoute checks token validity
         ↓
Axios interceptor adds token to all requests
```

### Token Refresh Flow

```
API Request with expired accessToken
         ↓
Backend: 401 Unauthorized response
         ↓
Axios interceptor detects 401
         ↓
POST /api/auth/refresh with refreshToken
         ↓
Backend: Verify refreshToken validity
         ↓
Generate new accessToken
         ↓
Update localStorage with new token
         ↓
Retry original request with new token
         ↓
Success response
```

### Request Authorization

```
Every API request includes:

Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...

Backend middleware verifyToken:
  1. Extract token from header
  2. Verify signature with JWT secret
  3. Check expiration
  4. Attach decoded payload to request
  5. Continue to route handler
```

---

## Data Flow Diagrams

### Registration Flow

```
┌─────────────┐
│   Register  │
│    Form     │
└──────┬──────┘
       │ 1. Validate email format, password strength
       │ 2. Hash password with bcryptjs
       │ 3. Check gender capitalization (Male/Female/Other)
       ↓
┌─────────────┐
│  Frontend   │ POST /api/auth/register
│   Submit    │ {name, email, password, age, gender, height, weight}
└──────┬──────┘
       │
       ↓
┌─────────────────┐
│  Auth Service   │ 4. Validate input with express-validator
│  (Backend)      │ 5. Check if email already exists
│                 │ 6. Hash password (bcryptjs)
└──────┬──────────┘
       │
       ↓
┌─────────────────┐
│  Database       │ 7. INSERT INTO users (name, email, password_hash, ...)
│  (MySQL)        │ 8. TRIGGER: Calculates initial BMI & fitness_level
│                 │ 9. TRIGGER: Creates initial goals or recommendations
└──────┬──────────┘
       │
       ↓
┌─────────────────┐
│  JWT Service    │ 10. Generate accessToken (24h) + refreshToken (7d)
└──────┬──────────┘
       │
       ↓
┌─────────────────┐
│  Response       │ 11. Return tokens + user data
│  200 OK         │ 12. Save to localStorage (accessToken, refreshToken, user)
└─────────────────┘
```

### Workout Logging Flow

```
┌──────────────────┐
│  Workout List    │
│  Component       │
└────────┬─────────┘
         │ 1. Fetch available workouts
         │    GET /api/workouts?page=1&limit=10
         ↓
┌──────────────────┐
│  User Selects    │
│  Workout         │
└────────┬─────────┘
         │ 2. User enters: duration, weight, sets, reps
         │ 3. Frontend calculates calories (if needed)
         ↓
┌──────────────────┐
│  Log Workout     │
│  Submit          │ POST /api/workouts
│                  │ {workout_id, duration, weight, sets, reps, calories_burned}
└────────┬─────────┘
         │
         ↓
┌──────────────────┐
│  Backend         │ 4. Validate input
│  Controller      │ 5. Check user authentication
└────────┬─────────┘
         │
         ↓
┌──────────────────────┐
│  Database            │ 6. INSERT INTO workout_history
│  (MySQL)             │ 7. TRIGGER: Updates user progress
│                      │ 8. TRIGGER: Updates goal progress
│                      │ 9. TRIGGER: Checks for goal completion
│                      │ 10. TRIGGER: Generates recommendations
└────────┬─────────────┘
         │
         ↓
┌──────────────────┐
│  Response        │ 11. Return confirmation + updated stats
│  201 Created     │
└─────────────────┘
```

### Analytics Data Flow

```
┌──────────────────┐
│  Analytics Page  │
│  Component       │
└────────┬─────────┘
         │ 1. User selects time range (week/month/year)
         │ 2. GET /api/analytics/user-activity
         ↓
┌──────────────────┐
│  Backend         │ 3. Load user ID from JWT token
│  Analytics API   │ 4. Query workout_history for time range
└────────┬─────────┘
         │
         ↓
┌─────────────────────────┐
│  Database Views         │ 5. Execute VIEW: user_progress_summary
│  & Stored Procedures    │ 6. Execute VIEW: completion_rate_by_goal
│                         │ 7. Execute PROCEDURE: get_workout_analytics
└────────┬────────────────┘
         │
         ↓
┌──────────────────────────┐
│  Aggregate Data          │ 8. Calculate:
│  & Format Response       │    - Total workouts, calories, weight change
│                          │    - Goal progress, streaks
│                          │    - Engagement metrics
└────────┬─────────────────┘
         │
         ↓
┌────────────────────┐
│  Response          │ 9. Return aggregated analytics
│  200 OK            │ 10. Charts/graphs render with Recharts
│  {analytics}       │
└────────────────────┘
```

---

## Error Handling

### Frontend Error Handling

```javascript
try {
  const response = await login(email, password);
  navigate('/dashboard');
} catch (err) {
  const errorMessage = err.response?.data?.message || 
                      err.message || 
                      'An error occurred';
  setError(errorMessage);
  setLoading(false);
}
```

### Backend Error Handling

```javascript
// 400 Bad Request - Validation error
res.status(400).json({
  success: false,
  message: 'Validation failed',
  errors: [
    { field: 'email', message: 'Invalid email format' },
    { field: 'password', message: 'Password must be at least 8 characters' }
  ]
});

// 401 Unauthorized
res.status(401).json({
  success: false,
  message: 'Invalid credentials'
});

// 403 Forbidden
res.status(403).json({
  success: false,
  message: 'Insufficient permissions'
});

// 404 Not Found
res.status(404).json({
  success: false,
  message: 'Resource not found'
});

// 500 Internal Server Error
res.status(500).json({
  success: false,
  message: 'Internal server error',
  error: process.env.NODE_ENV === 'development' ? error.message : undefined
});
```

### Common Integration Errors

| Error | Cause | Solution |
|-------|-------|----------|
| 401 Unauthorized | Invalid/expired token | Refresh token or re-login |
| 403 Forbidden | Insufficient role | Use account with proper permissions |
| 404 Not Found | Wrong endpoint URL | Verify API endpoint path |
| 422 Unprocessable Entity | Validation failed | Check request body format |
| 500 Server Error | Backend crash | Check backend logs, restart server |
| CORS Error | Wrong CORS headers | Verify CORS configuration in Express |
| Connection refused | Backend not running | Start backend server (npm run dev) |

---

## Integration Checklist

### Frontend Integration

- [ ] Environment variables configured (.env.local)
- [ ] API service configured (api.js with interceptors)
- [ ] Auth context properly initialized
- [ ] Protected routes implemented
- [ ] Token persistence (localStorage) working
- [ ] Token refresh mechanism functional
- [ ] Error messages displaying correctly
- [ ] Loading states visible during API calls
- [ ] Mobile responsive design tested
- [ ] Cross-browser compatibility verified

### Backend Integration

- [ ] Database connection pool configured
- [ ] All routes implemented and tested
- [ ] Middleware chain properly ordered
- [ ] JWT verification working
- [ ] Role-based access control functional
- [ ] Input validation on all endpoints
- [ ] Error handling consistent
- [ ] CORS headers set correctly
- [ ] Rate limiting implemented (optional)
- [ ] Request logging enabled

### Database Integration

- [ ] All 11 tables created with proper relationships
- [ ] Primary keys and foreign keys configured
- [ ] All indexes created for performance
- [ ] 7 stored procedures working
- [ ] 5 triggers firing correctly
- [ ] 10 views accessible and fast
- [ ] Sample data inserted
- [ ] Backup strategy implemented
- [ ] Connection pooling enabled
- [ ] Query optimization verified

### Security Integration

- [ ] Password hashing with bcryptjs
- [ ] JWT tokens properly validated
- [ ] SQL injection prevention (parameterized queries)
- [ ] XSS prevention (input sanitization)
- [ ] CSRF protection implemented
- [ ] Rate limiting on auth endpoints
- [ ] HTTPS ready for production
- [ ] Sensitive data not logged
- [ ] Environment variables for secrets
- [ ] Security headers configured

### Testing Integration

- [ ] Unit tests for utilities
- [ ] Integration tests for API routes
- [ ] Database tests for queries
- [ ] End-to-end tests for flows
- [ ] Error scenarios tested
- [ ] Performance tested
- [ ] Load testing completed
- [ ] Security testing done
- [ ] Browser compatibility tested
- [ ] Mobile device tested

---

**Last Updated:** May 2024
**Status:** Complete
**Version:** 1.0.0
