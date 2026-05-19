# Phase 4: Integration Guide

Complete guide to integrating the 19 API endpoints into your Express.js backend.

---

## 1. FILE PLACEMENT

Place the `CLUTCH_PHASE_4_ROUTES.js` file in your Express backend:

```
backend/
├── routes/
│   └── clutchApi.js          ← Rename CLUTCH_PHASE_4_ROUTES.js to this
├── config/
│   └── database.js           ← Your existing database connection
├── middleware/
│   └── auth.js               ← Your JWT verification middleware
└── server.js                 ← Main Express app file
```

---

## 2. ENVIRONMENT VARIABLES

Add these to your `.env` file:

```env
# Database Configuration
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_password
DB_NAME=clutch_fitness
DB_PORT=3306

# JWT Configuration
JWT_SECRET=your_jwt_secret_key
JWT_EXPIRE=7d

# Cloudinary Configuration (for video uploads)
CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_API_KEY=your_api_key
CLOUDINARY_API_SECRET=your_api_secret

# Server Configuration
NODE_ENV=development
SERVER_PORT=5000
```

---

## 3. INSTALL REQUIRED PACKAGES

```bash
npm install express-fileupload cloudinary validator
```

---

## 4. IMPORT AND USE IN EXPRESS APP

In your main `server.js` file:

```javascript
const express = require('express');
const clutchApi = require('./routes/clutchApi');

const app = express();

// Middleware
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Routes
app.use('/api', clutchApi);

// Start server
const PORT = process.env.SERVER_PORT || 5000;
app.listen(PORT, () => {
  console.log(`CLUTCH API running on port ${PORT}`);
});
```

---

## 5. DATABASE CONNECTION SETUP

Your `config/database.js` should export a connection pool:

```javascript
const mysql = require('mysql2');

const pool = mysql.createPool({
  connectionLimit: 10,
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  port: process.env.DB_PORT || 3306,
  charset: 'utf8mb4'
});

module.exports = pool;
```

---

## 6. JWT MIDDLEWARE

The routes expect a `verifyToken` middleware that:
1. Extracts the Bearer token from the Authorization header
2. Verifies the JWT
3. Attaches decoded user data to `req.user`

Example implementation:

```javascript
const jwt = require('jsonwebtoken');

const verifyToken = (req, res, next) => {
  const authHeader = req.headers.authorization;
  
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ success: false, message: 'No token provided' });
  }

  const token = authHeader.substring(7); // Remove 'Bearer ' prefix

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = {
      userId: decoded.userId,
      email: decoded.email,
      role: decoded.role // 'user' or 'admin'
    };
    next();
  } catch (error) {
    res.status(401).json({ success: false, message: 'Invalid token' });
  }
};

module.exports = verifyToken;
```

---

## 7. ADMIN MIDDLEWARE

The routes expect a `requireAdmin` middleware:

```javascript
const requireAdmin = (req, res, next) => {
  if (!req.user || req.user.role !== 'admin') {
    return res.status(403).json({ success: false, message: 'Admin access required' });
  }
  next();
};

module.exports = requireAdmin;
```

---

## 8. DATABASE QUERY HELPER

Update the `query` helper function in the routes file to match your database setup:

```javascript
// In CLUTCH_PHASE_4_ROUTES.js, replace the query function with:

async function query(sql, params = []) {
  const db = require('../config/database'); // Adjust path as needed
  
  return new Promise((resolve, reject) => {
    db.query(sql, params, (error, results) => {
      if (error) {
        console.error('Database Error:', sql, error);
        reject(error);
      } else {
        resolve(results);
      }
    });
  });
}
```

---

## 9. CLOUDINARY SETUP

1. Create a Cloudinary account at https://cloudinary.com
2. Get your Cloud Name, API Key, and API Secret
3. Add to `.env` as shown in section 2

Test Cloudinary integration:

```javascript
// In your routes file, the upload endpoints will use:
cloudinary.config({
  cloud_name: process.env.CLOUDINARY_CLOUD_NAME,
  api_key: process.env.CLOUDINARY_API_KEY,
  api_secret: process.env.CLOUDINARY_API_SECRET
});

// Videos upload to folder: clutch/exercises
// Thumbnails upload to folder: clutch/thumbnails
```

---

## 10. TESTING THE ENDPOINTS

### Using Postman

1. Import the endpoints into Postman
2. Set the Bearer token in Authorization tab
3. Test each endpoint

### Example Test Sequence

```
1. Get User Profile
   GET http://localhost:5000/api/users/1/profile
   Header: Authorization: Bearer <your_token>

2. Update User Profile
   PUT http://localhost:5000/api/users/1/profile
   Body: { "weight": 75.5, "height": 175 }

3. Get Recommendations
   GET http://localhost:5000/api/recommendations/workouts?limit=6
   
4. Log Daily Progress
   POST http://localhost:5000/api/progress/daily-log
   Body: { "weight": 75.5, "calories_consumed": 2000, ... }

5. Get Analytics
   GET http://localhost:5000/api/progress/analytics
```

---

## 11. ERROR HANDLING

All endpoints return consistent JSON responses:

**Success Response:**
```json
{
  "success": true,
  "data": { ... },
  "message": "Operation successful"
}
```

**Error Response:**
```json
{
  "success": false,
  "message": "Error description"
}
```

---

## 12. CORS CONFIGURATION

If your frontend is on a different domain, add CORS:

```javascript
const cors = require('cors');

app.use(cors({
  origin: process.env.FRONTEND_URL || 'http://localhost:3000',
  credentials: true
}));
```

---

## 13. LOGGING AND MONITORING

Add logging to track API usage:

```javascript
const morgan = require('morgan');

app.use(morgan('combined')); // HTTP request logging
```

---

## 14. RATE LIMITING (Optional but Recommended)

```javascript
const rateLimit = require('express-rate-limit');

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100 // limit each IP to 100 requests per windowMs
});

app.use('/api/', limiter);
```

---

## 15. COMPLETE EXAMPLE SERVER.JS

```javascript
require('dotenv').config();
const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
const clutchApi = require('./routes/clutchApi');

const app = express();

// Middleware
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(cors({
  origin: process.env.FRONTEND_URL || 'http://localhost:3000',
  credentials: true
}));
app.use(morgan('dev'));

// Health check
app.get('/health', (req, res) => {
  res.json({ success: true, message: 'Server is running' });
});

// API Routes
app.use('/api', clutchApi);

// 404 Handler
app.use((req, res) => {
  res.status(404).json({ success: false, message: 'Route not found' });
});

// Error Handler
app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({
    success: false,
    message: process.env.NODE_ENV === 'production'
      ? 'Internal server error'
      : err.message
  });
});

// Start Server
const PORT = process.env.SERVER_PORT || 5000;
app.listen(PORT, () => {
  console.log(`✅ CLUTCH API Server running on port ${PORT}`);
  console.log(`📊 Database: ${process.env.DB_NAME}`);
  console.log(`☁️  Cloudinary: ${process.env.CLOUDINARY_CLOUD_NAME}`);
});
```

---

## 16. ENDPOINT SUMMARY

### All 19 Endpoints Ready:

**User Profile & Onboarding (5):**
- ✅ GET /api/users/:id/profile
- ✅ PUT /api/users/:id/profile
- ✅ GET /api/users/:id/onboarding/progress
- ✅ PUT /api/users/:id/onboarding/:step
- ✅ GET /api/users/:id/profile/completion

**Recommendations (2):**
- ✅ GET /api/recommendations/workouts
- ✅ GET /api/recommendations/diets

**Progress & Analytics (4):**
- ✅ POST /api/progress/daily-log
- ✅ GET /api/progress/analytics
- ✅ GET /api/progress/goal-progress
- ✅ GET /api/progress/weight-trend

**Notifications (3):**
- ✅ GET /api/notifications
- ✅ PUT /api/notifications/:id/read
- ✅ DELETE /api/notifications/:id

**Admin (5):**
- ✅ POST /api/admin/exercises/:id/upload-video
- ✅ POST /api/admin/meals
- ✅ POST /api/admin/diet-plans
- ✅ POST /api/admin/workout-types
- ✅ GET /api/admin/activity-log

---

## 17. NEXT STEPS

After integrating Phase 4:

1. **Phase 5:** Build frontend React components that call these endpoints
2. **Phase 6:** Implement video streaming and management
3. **Phase 7:** Testing, optimization, and deployment

---

## 18. TROUBLESHOOTING

**Error: "Procedure doesn't exist"**
- Ensure all 3 SQL files from Phases 1-3 were executed
- Verify stored procedures exist: `SHOW PROCEDURE STATUS;`

**Error: "Cannot find module 'cloudinary'"**
- Run: `npm install cloudinary`

**Error: "Token verification failed"**
- Check JWT_SECRET in .env matches your auth system
- Verify Bearer token format in Authorization header

**Error: "Database connection failed"**
- Check DB credentials in .env
- Verify MySQL server is running
- Ensure clutch_fitness database exists

---

## 19. SUPPORT

For detailed information:
- See PHASE_4_API_ENDPOINTS.md for endpoint specifications
- See CLUTCH_COMPLETE_IMPROVEMENT_GUIDE.md for system architecture
- See IMPLEMENTATION_QUICKSTART.txt for database setup
