# CLUTCH - Complete Implementation Guide

This guide walks you through setting up the complete CLUTCH fitness management system.

## 📋 Table of Contents

1. [Prerequisites](#prerequisites)
2. [Database Setup](#database-setup)
3. [Backend Setup](#backend-setup)
4. [API Testing](#api-testing)
5. [Frontend Integration](#frontend-integration)
6. [Production Deployment](#production-deployment)

---

## Prerequisites

### Required Software

- **Node.js**: v18.0.0 or higher
- **MySQL**: v8.0 or higher
- **npm**: v9.0.0 or higher
- **Git**: Latest version

### System Requirements

- **RAM**: Minimum 4GB
- **Storage**: 2GB free space
- **CPU**: 2+ cores recommended

### Development Tools (Optional)

- **MySQL Workbench** - GUI for database management
- **Postman** - API testing tool
- **DBeaver** - Database IDE
- **VS Code** - Code editor

---

## Database Setup

### Step 1: Create MySQL User

```bash
mysql -u root -p

# In MySQL console:
CREATE USER 'clutch_user'@'localhost' IDENTIFIED BY 'SecurePassword123';
GRANT ALL PRIVILEGES ON clutch_fitness.* TO 'clutch_user'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

### Step 2: Initialize Database

```bash
# Navigate to project directory
cd /path/to/clutch-backend

# Import schema
mysql -u clutch_user -p clutch_fitness < 01_database_schema.sql

# Import procedures, triggers, views
mysql -u clutch_user -p clutch_fitness < 02_stored_procedures_triggers_views.sql

# Verify setup
mysql -u clutch_user -p clutch_fitness -e "SHOW TABLES;"
```

### Step 3: Verify Tables Created

```sql
mysql -u clutch_user -p clutch_fitness

-- Check tables
SHOW TABLES;

-- Verify procedures
SHOW PROCEDURE STATUS WHERE Db = 'clutch_fitness';

-- Verify views
SHOW FULL TABLES IN clutch_fitness WHERE TABLE_TYPE LIKE 'VIEW';

-- Check sample data
SELECT COUNT(*) FROM users;
SELECT COUNT(*) FROM exercises;
SELECT COUNT(*) FROM goals;
```

---

## Backend Setup

### Step 1: Install Dependencies

```bash
# Navigate to backend directory
cd clutch-backend

# Install packages
npm install

# Verify installation
npm list
```

### Step 2: Configure Environment

```bash
# Copy example env file
cp .env.example .env

# Edit configuration
nano .env
```

**Required .env variables:**

```env
# Server
PORT=5000
NODE_ENV=development

# Database
DB_HOST=localhost
DB_USER=clutch_user
DB_PASSWORD=SecurePassword123
DB_NAME=clutch_fitness
DB_PORT=3306

# JWT
JWT_SECRET=your_super_secret_key_at_least_32_characters_long
JWT_REFRESH_SECRET=another_secret_key_at_least_32_characters

# CORS
CORS_ORIGIN=http://localhost:3000
```

### Step 3: Verify Database Connection

```bash
# Test connection
npm run test

# Or manually test
node -e "require('./src/config/database').testConnection()"
```

### Step 4: Start Development Server

```bash
# Development mode (with auto-reload)
npm run dev

# Production mode
npm start

# Expected output:
# ✓ Database connection successful
# ╔═══════════════════════════════════════╗
# ║ CLUTCH Server Started                 ║
# ║ Server: http://localhost:5000         ║
# ╚═══════════════════════════════════════╝
```

---

## API Testing

### Testing with cURL

#### 1. Register User

```bash
curl -X POST http://localhost:5000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "email": "john@example.com",
    "password": "SecurePass123",
    "age": 28,
    "gender": "Male",
    "height": 175,
    "weight": 85,
    "fitness_level": "Beginner"
  }'
```

#### 2. Login

```bash
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "SecurePass123"
  }'

# Response includes:
# {
#   "accessToken": "eyJhbGc...",
#   "refreshToken": "eyJhbGc..."
# }
```

#### 3. Get User Profile (with token)

```bash
curl -X GET http://localhost:5000/api/users/profile \
  -H "Authorization: Bearer eyJhbGc..."
```

#### 4. Get All Goals

```bash
curl -X GET http://localhost:5000/api/goals \
  -H "Authorization: Bearer eyJhbGc..."
```

#### 5. Create User Goal

```bash
curl -X POST http://localhost:5000/api/user-goals \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer eyJhbGc..." \
  -d '{
    "goal_id": 1,
    "target_weight": 75,
    "start_date": "2026-05-12"
  }'
```

#### 6. Get Recommendations

```bash
curl -X GET http://localhost:5000/api/recommendations \
  -H "Authorization: Bearer eyJhbGc..."
```

#### 7. Log Progress

```bash
curl -X POST http://localhost:5000/api/progress \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer eyJhbGc..." \
  -d '{
    "weight": 84.5,
    "body_fat_percentage": 22.5,
    "calories_burned": 500,
    "water_intake_liters": 2.5,
    "workout_completed": true,
    "workout_duration_minutes": 45
  }'
```

### Using Postman

1. **Import Collection**
   - Create new collection: "CLUTCH API"
   - Add folders: Auth, Users, Goals, Workouts, etc.

2. **Set Up Variables**
   - `base_url`: http://localhost:5000
   - `token`: (set after login)

3. **Create Requests**
   - Use provided cURL examples
   - Set authorization header automatically

---

## Advanced SQL Queries

### Test Recommendation Engine

```sql
-- Call recommendation procedure
CALL recommend_workouts(1, 5);

-- Generate diet plan
CALL generate_diet_plan(1);

-- Get progress summary
CALL calculate_progress_summary(1, 30);

-- Get workout analytics
CALL get_workout_analytics(1, 90);
```

### Query Recommendations View

```sql
-- View pending recommendations
SELECT * FROM v_pending_recommendations;

-- View top workouts
SELECT * FROM v_top_workouts LIMIT 5;

-- View user progress summary
SELECT * FROM v_user_progress_summary WHERE user_id = 1;

-- View goals progress
SELECT * FROM v_goals_progress WHERE user_id = 1;
```

---

## Frontend Integration

### React Setup (Example)

```bash
# Create React app
npx create-react-app clutch-frontend
cd clutch-frontend

# Install dependencies
npm install axios react-router-dom recharts
```

### API Service

```javascript
// src/services/api.js
import axios from 'axios';

const API_BASE = 'http://localhost:5000/api';

const api = axios.create({
  baseURL: API_BASE
});

// Add token to requests
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('accessToken');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

export const authAPI = {
  register: (data) => api.post('/auth/register', data),
  login: (data) => api.post('/auth/login', data),
  logout: () => api.post('/auth/logout')
};

export const userAPI = {
  getProfile: () => api.get('/users/profile'),
  updateProfile: (data) => api.put('/users/profile', data),
  getStats: () => api.get('/users/stats')
};

export const goalAPI = {
  getAll: () => api.get('/goals'),
  getUserGoals: () => api.get('/user-goals'),
  addGoal: (data) => api.post('/user-goals', data)
};

export default api;
```

---

## Production Deployment

### 1. Environment Setup

```bash
# Generate strong JWT secrets
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"

# Update .env
NODE_ENV=production
JWT_SECRET=<generated-secret>
JWT_REFRESH_SECRET=<generated-secret>
```

### 2. Database Backup

```bash
# Create backup
mysqldump -u clutch_user -p clutch_fitness > backup.sql

# Schedule daily backups
crontab -e
# Add: 0 2 * * * mysqldump -u clutch_user -p clutch_fitness > /backups/backup-$(date +%Y%m%d).sql
```

### 3. SSL/HTTPS

```bash
# Using Let's Encrypt & nginx
sudo certbot certonly --standalone -d your-domain.com

# Configure nginx to use certificates
# Update NODE_ENV to production
```

### 4. Deploy to Production

```bash
# Option 1: Direct Server
ssh user@server.com
git clone <repo>
cd clutch-backend
npm install --production
npm start

# Option 2: Docker
docker build -t clutch-api .
docker run -p 5000:5000 --env-file .env clutch-api

# Option 3: Heroku
heroku create clutch-api
git push heroku main
```

### 5. Monitoring & Logging

```bash
# Setup PM2 for process management
npm install -g pm2
pm2 start server.js --name "clutch-api"
pm2 startup
pm2 save

# Monitor
pm2 monit
```

---

## Troubleshooting

### Database Connection Failed

```bash
# Check MySQL is running
mysql -u root -e "SELECT 1"

# Verify credentials
mysql -u clutch_user -p clutch_fitness -e "SELECT 1"

# Check port
netstat -an | grep 3306
```

### JWT Token Errors

```bash
# Regenerate JWT secrets in .env
JWT_SECRET=<new-secret>
JWT_REFRESH_SECRET=<new-secret>

# Restart server
npm run dev
```

### Stored Procedure Errors

```bash
# Verify procedures exist
SHOW PROCEDURE STATUS WHERE Db = 'clutch_fitness';

# Re-import if missing
mysql -u clutch_user -p clutch_fitness < 02_stored_procedures_triggers_views.sql
```

---

## Performance Optimization

### 1. Database Optimization

```sql
-- Analyze query performance
EXPLAIN SELECT * FROM users WHERE fitness_level = 'Beginner';

-- Add missing indexes
ALTER TABLE users ADD INDEX idx_fitness_level (fitness_level);
ALTER TABLE workout_history ADD INDEX idx_user_completed (user_id, completed_at);
```

### 2. Caching Strategy

```javascript
// Implement Redis caching
const redis = require('redis');
const client = redis.createClient();

app.get('/api/goals', async (req, res) => {
  const cached = await client.get('goals');
  if (cached) return res.json(JSON.parse(cached));
  
  const goals = await Goal.getAll();
  await client.setex('goals', 3600, JSON.stringify(goals));
  res.json(goals);
});
```

### 3. API Rate Limiting

```javascript
const rateLimit = require('express-rate-limit');

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 100
});

app.use('/api/', limiter);
```

---

## Next Steps

1. ✅ Database is set up with sample data
2. ✅ Backend API is running
3. ⏭️ Build React frontend with components
4. ⏭️ Integrate with backend APIs
5. ⏭️ Add analytics dashboard
6. ⏭️ Deploy to production

---

## Support & Resources

- **Database Docs**: `01_database_schema.sql`
- **API Routes**: `/src/routes/`
- **Models**: `/src/models/`
- **Procedures**: `02_stored_procedures_triggers_views.sql`

---

**Happy coding! 🚀**
