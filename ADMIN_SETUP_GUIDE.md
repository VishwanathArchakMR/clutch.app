# CLUTCH Admin System - Complete Setup Guide

**Step-by-step instructions to set up the admin data management system**

---

## 📋 Quick Overview

The CLUTCH Admin System consists of:

- **Extended Database Schema** - 15 new tables for admin operations
- **Professional Seed Data** - Real fitness data (100+ exercises, 20+ workouts, 13 diet plans)
- **Admin Controllers** - Backend logic for CRUD operations
- **Admin Routes** - Express.js endpoints for all admin functions
- **Cloudinary Integration** - Video upload and storage

---

## 🚀 Step 1: Database Setup

### 1.1 Backup Current Database

```bash
# Create a backup of your existing database
mysqldump -u root -p clutch_fitness > backup_clutch_$(date +%Y%m%d_%H%M%S).sql

# Password: Vishwa@05
```

### 1.2 Install Extended Database Schema

```bash
# Run the extended schema script
mysql -u root -p clutch_fitness < /path/to/11_EXTENDED_DATABASE_SCHEMA.sql

# Password: Vishwa@05
```

**What this creates:**
- 15 new normalized tables
- Enhanced existing tables (exercises, workouts, diet_plans)
- 30+ strategic indexes for performance
- Stored procedures for recommendations
- Triggers for audit logging

### 1.3 Load Professional Seed Data

```bash
# Load professional fitness data
mysql -u root -p clutch_fitness < /path/to/12_PROFESSIONAL_SEED_DATA.sql

# Password: Vishwa@05
```

**What this loads:**
- 100+ professional exercises with descriptions
- 20+ workout programs (full body, upper/lower, HIIT, etc.)
- 13 professional diet plans (keto, vegan, Mediterranean, etc.)
- 8 exercise categories with muscle groups
- 24 equipment types
- 15+ recommendation mappings

### 1.4 Verify Database Setup

```bash
# Connect to MySQL
mysql -u root -p clutch_fitness

# Check new tables
SHOW TABLES;

# Verify exercise categories
SELECT * FROM exercise_categories LIMIT 5;

# Check muscle groups
SELECT * FROM muscle_groups LIMIT 10;

# Count exercises
SELECT COUNT(*) as total_exercises FROM exercises;

# Exit
EXIT;
```

Expected results:
- Total exercises: 100+
- Total workouts: 20+
- Total diet plans: 13
- Exercise categories: 8
- Muscle groups: 20+

---

## 🔧 Step 2: Backend Setup

### 2.1 Install Admin Controller

The admin controller is already in place at `src/controllers/adminController.js`

**Features:**
- Exercise CRUD operations
- Workout management
- Diet plan management
- Recommendation mapping
- User management
- Admin analytics

### 2.2 Install Admin Routes

The admin routes are already configured at `src/routes/admin.js`

**Routes configured:**
```
GET    /api/admin/exercises              - List exercises
POST   /api/admin/exercises              - Create exercise
GET    /api/admin/exercises/:id          - Get exercise details
PUT    /api/admin/exercises/:id          - Update exercise
DELETE /api/admin/exercises/:id          - Delete exercise
POST   /api/admin/exercises/:id/upload-video  - Upload video

GET    /api/admin/workouts              - List workouts
POST   /api/admin/workouts              - Create workout
PUT    /api/admin/workouts/:id          - Update workout
DELETE /api/admin/workouts/:id          - Delete workout

GET    /api/admin/diet-plans            - List diet plans
POST   /api/admin/diet-plans            - Create diet plan
PUT    /api/admin/diet-plans/:id        - Update diet plan
DELETE /api/admin/diet-plans/:id        - Delete diet plan

GET    /api/admin/recommendations/mappings    - List mappings
POST   /api/admin/recommendations/mappings    - Create mapping
PUT    /api/admin/recommendations/mappings/:id - Update mapping
DELETE /api/admin/recommendations/mappings/:id - Delete mapping

GET    /api/admin/users                 - List users
PUT    /api/admin/users/:id/role        - Update user role
PUT    /api/admin/users/:id/deactivate  - Deactivate user

GET    /api/admin/dashboard/stats       - Dashboard statistics
GET    /api/admin/audit-logs            - Admin action logs
```

### 2.3 Update .env for Cloudinary

```bash
# Open .env file
nano .env

# Add/Update Cloudinary configuration:
CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_API_KEY=your_api_key
CLOUDINARY_API_SECRET=your_api_secret
```

**To get Cloudinary credentials:**

1. Go to https://cloudinary.com/
2. Sign up for a free account
3. Go to Dashboard > Settings > API Keys
4. Copy your Cloud Name, API Key, and API Secret
5. Add to .env file

### 2.4 Verify Backend Setup

```bash
# Check that app.js imports admin routes
grep -n "adminRoutes" src/app.js

# Check that routes are mounted
grep -n "api/admin" src/app.js

# Expected output:
# const adminRoutes = require('./routes/admin');
# app.use('/api/admin', verifyToken, adminRoutes);
```

---

## 🧪 Step 3: Testing the Admin API

### 3.1 Start the Server

```bash
# Navigate to project directory
cd /path/to/clutch

# Start development server
npm run dev

# Expected output:
# Server running on port 5000
# Database connected successfully
```

### 3.2 Test Admin Login

```bash
# Request admin login
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "vishwanath05122006@gmail.com",
    "password": "Vishwa@2006"
  }'

# Response should include:
# {
#   "success": true,
#   "data": {
#     "accessToken": "eyJhbGc...",
#     "user": {
#       "user_id": 1,
#       "email": "vishwanath05122006@gmail.com",
#       "role": "admin"
#     }
#   }
# }

# Save the accessToken for use in other requests
TOKEN="eyJhbGc..."
```

### 3.3 Test Exercise Endpoints

#### Get all exercises
```bash
curl -X GET "http://localhost:5000/api/admin/exercises?limit=5" \
  -H "Authorization: Bearer $TOKEN"
```

#### Get specific exercise
```bash
curl -X GET http://localhost:5000/api/admin/exercises/1 \
  -H "Authorization: Bearer $TOKEN"
```

#### Create exercise
```bash
curl -X POST http://localhost:5000/api/admin/exercises \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Custom Dumbbell Press",
    "description": "Shoulder exercise with dumbbells",
    "muscle_id": 6,
    "difficulty_level": "Intermediate",
    "calorie_burn_per_set": 8,
    "reps_range": "10-12",
    "sets_recommended": 3
  }'
```

#### Update exercise
```bash
curl -X PUT http://localhost:5000/api/admin/exercises/156 \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"difficulty_level": "Advanced"}'
```

### 3.4 Test Dashboard Statistics

```bash
curl -X GET http://localhost:5000/api/admin/dashboard/stats \
  -H "Authorization: Bearer $TOKEN"

# Expected response:
# {
#   "success": true,
#   "data": {
#     "total_users": 45,
#     "total_exercises": 125,
#     "total_workouts": 38,
#     "total_diets": 13,
#     "total_workouts_logged": 342,
#     "total_calories_burned": 156000,
#     "pending_recommendations": 28,
#     "today_admin_actions": 12
#   }
# }
```

### 3.5 Test Audit Logs

```bash
curl -X GET http://localhost:5000/api/admin/audit-logs?limit=10 \
  -H "Authorization: Bearer $TOKEN"

# Shows all admin actions with timestamps
```

---

## 📹 Step 4: Cloudinary Video Upload

### 4.1 Upload Exercise Video

```bash
# Create a test video file or use existing
curl -X POST http://localhost:5000/api/admin/exercises/1/upload-video \
  -H "Authorization: Bearer $TOKEN" \
  -F "video=@sample_video.mp4" \
  -F "title=Bench Press Form Tutorial" \
  -F "description=Professional demonstration of proper bench press technique"

# Response:
# {
#   "success": true,
#   "message": "Video uploaded successfully",
#   "data": {
#     "media_id": 42,
#     "url": "https://res.cloudinary.com/...",
#     "cloudinary_id": "clutch-fitness/exercises/1/1234567890"
#   }
# }
```

### 4.2 Verify Video Upload

```bash
# Get exercise with media
curl -X GET http://localhost:5000/api/admin/exercises/1 \
  -H "Authorization: Bearer $TOKEN"

# Should show the uploaded video URL
```

---

## 🎯 Step 5: Admin Dashboard Features

### 5.1 Exercise Management

The admin can:
- ✅ View all exercises with pagination
- ✅ Search exercises by name
- ✅ Filter by difficulty, muscle group, category
- ✅ Create new exercises with form validation
- ✅ Update exercise details
- ✅ Delete exercises (soft delete)
- ✅ Upload demonstration videos
- ✅ Track exercise popularity and views

### 5.2 Workout Management

The admin can:
- ✅ Create complete workout programs
- ✅ Link exercises with sets/reps/weight
- ✅ Organize by category and difficulty
- ✅ Track workout popularity
- ✅ Update workout composition
- ✅ Archive inactive workouts

### 5.3 Diet Plan Management

The admin can:
- ✅ Create professional diet plans
- ✅ Specify macronutrient ratios
- ✅ Target specific goals (weight loss, muscle gain)
- ✅ Organize by fitness level
- ✅ Track plan popularity

### 5.4 Recommendation Management

The admin can:
- ✅ Create recommendation mappings
- ✅ Define rules (goal + BMI range + fitness level → recommendation)
- ✅ Set priority and confidence scores
- ✅ System automatically recommends exercises/workouts/diets

### 5.5 User Management

The admin can:
- ✅ View all registered users
- ✅ Search/filter users
- ✅ Update user roles (user, admin, moderator)
- ✅ Deactivate user accounts
- ✅ Track user engagement metrics

### 5.6 Analytics & Reporting

The admin can:
- ✅ View real-time dashboard statistics
- ✅ Track total users, exercises, workouts, diets
- ✅ Monitor aggregate metrics (calories burned, workouts logged)
- ✅ View audit logs of all admin actions
- ✅ Generate reports on system usage

---

## 🔐 Step 6: Security Configuration

### 6.1 Admin Role Protection

All admin endpoints automatically verify:
1. ✅ Valid JWT token in Authorization header
2. ✅ User's role must be 'admin'
3. ✅ All actions are logged in audit trail

### 6.2 Audit Logging

Every admin action is automatically logged with:
- Admin user ID
- Action type (CREATE, UPDATE, DELETE)
- Entity type and ID
- Old values (for updates)
- New values (for creates/updates)
- Timestamp
- Success/failure status

### 6.3 Data Validation

All endpoints validate:
- ✅ Required fields present
- ✅ Data types correct
- ✅ Foreign keys valid
- ✅ Business rule constraints

---

## 🐛 Troubleshooting

### Issue: "Admin access required" error

**Solution:** Ensure user role is 'admin':
```bash
# Check user role in database
mysql -u root -p clutch_fitness
SELECT user_id, email, role FROM users WHERE email='vishwanath05122006@gmail.com';

# If role is 'user', update it
UPDATE users SET role='admin' WHERE user_id=1;
```

### Issue: "Cloudinary connection failed"

**Solution:** Verify .env has correct credentials:
```bash
# Check .env
grep CLOUDINARY .env

# Should show:
# CLOUDINARY_CLOUD_NAME=your_cloud_name
# CLOUDINARY_API_KEY=your_api_key
# CLOUDINARY_API_SECRET=your_api_secret
```

### Issue: "Media upload fails"

**Solution:** Ensure Cloudinary folder exists:
```bash
# In Cloudinary dashboard, verify folder structure
# clutch-fitness/exercises/{exerciseId}/
```

### Issue: "Database migration failed"

**Solution:** Check MySQL compatibility:
```bash
# Verify MySQL version (should be 8.0+)
mysql --version

# Verify database exists
mysql -u root -p -e "SHOW DATABASES LIKE 'clutch_fitness';"
```

---

## 📊 Database Schema Overview

### New Tables (15)

| Table | Purpose |
|-------|---------|
| `exercise_categories` | Exercise classification system |
| `muscle_groups` | Detailed muscle anatomy |
| `equipment_types` | Gym equipment catalog |
| `exercise_media` | Exercise videos and images |
| `workout_categories` | Workout program types |
| `diet_categories` | Diet plan classifications |
| `recommendation_mappings` | Admin-controlled recommendation rules |
| `admin_audit_logs` | Track all admin actions |
| `goal_categories` | Fitness goal definitions |
| `user_preferences` | User customization data |
| `admin_roles` | Role definitions with permissions |
| `user_admin_roles` | User-to-role mapping |

### Enhanced Tables (3)

- `exercises` - Added: is_active, popularity_score, views
- `workouts` - Added: is_active, popularity_score, views
- `diet_plans` - Added: is_active, views, difficulty_level

---

## ✅ Verification Checklist

After setup, verify:

- [ ] Database has 11 tables (original) + 15 new = 26 total
- [ ] 100+ exercises loaded
- [ ] 20+ workouts loaded
- [ ] 13 diet plans loaded
- [ ] Admin user has 'admin' role
- [ ] Cloudinary credentials in .env
- [ ] Server starts without errors
- [ ] Login endpoint working
- [ ] Admin endpoints return 200 status
- [ ] Audit logs are being created
- [ ] Dashboard stats are accurate

---

## 🚀 Next Steps

1. **Build Admin Dashboard UI** (React components)
2. **Create Exercise Manager interface**
3. **Create Workout Builder interface**
4. **Create Diet Plan Manager interface**
5. **Build User Management interface**
6. **Create Analytics dashboard**
7. **Implement real-time updates with Socket.io**
8. **Deploy to production**

---

## 📚 Related Documentation

- [Admin API Documentation](ADMIN_API_DOCUMENTATION.md)
- [Database Architecture](08_DBMS_ARCHITECTURE.md)
- [Deployment Guide](07_DEPLOYMENT_GUIDE.md)
- [API Testing Guide](06_API_TESTING_GUIDE.md)

---

## 📞 Support

For issues or questions:
1. Check the troubleshooting section above
2. Review API documentation
3. Check admin audit logs for error details
4. Review server console logs

---

**Version:** 1.0.0  
**Last Updated:** May 13, 2026  
**Status:** ✅ Ready for Production
