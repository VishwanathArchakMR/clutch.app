<div align="center">

[![Portfolio](https://img.shields.io/badge/VAMR-ENGINEERING%20PORTFOLIO-0b1528?style=for-the-badge&logo=github&logoColor=55e7d3)](https://github.com/VishwanathArchakMR) [![Project atlas](https://img.shields.io/badge/EXPLORE-PROJECT%20ATLAS-38516c?style=for-the-badge)](https://github.com/VishwanathArchakMR/VishwanathArchakMR/blob/main/PROJECTS.md)

</div>

# CLUTCH - Fitness Management & Workout Recommendation System

A professional, database-driven fitness management platform with intelligent workout and diet recommendations powered by advanced SQL logic.

## 🎯 Project Overview

CLUTCH is a comprehensive fitness management system designed with a focus on robust database architecture, advanced DBMS features, and intelligent recommendation algorithms. The system helps users:

- **Create & Manage Profiles** - Track personal fitness data (height, weight, BMI)
- **Set Fitness Goals** - Define and track custom fitness objectives
- **Get Smart Recommendations** - Receive personalized workout & diet plans
- **Track Progress** - Log daily progress with detailed analytics
- **View Workout Demonstrations** - Access modern fitness video content
- **Analyze Performance** - Get detailed insights and leaderboards

## 🏗️ Architecture

### Tech Stack

**Frontend:**
- React.js
- Tailwind CSS
- Recharts (Analytics)
- Axios (HTTP Client)

**Backend:**
- Node.js + Express.js
- MySQL Database
- JWT Authentication
- bcryptjs (Password Hashing)

**Database:**
- MySQL 8.0+
- Normalized 3NF Schema
- Advanced Features: Stored Procedures, Triggers, Views, Transactions

## 📊 Database Design

### Schema Overview

11 Normalized Tables:

1. **users** - User profiles with calculated BMI
2. **goals** - Fitness goal templates
3. **user_goals** - User's active goals (M:M relationship)
4. **exercises** - Exercise database with video URLs
5. **workouts** - Workout templates
6. **workout_exercises** - Exercises in workouts (M:M)
7. **diet_plans** - Nutrition plans
8. **recommendations** - Smart recommendations
9. **progress** - Daily progress tracking
10. **workout_history** - Completed workouts
11. **admins** - Admin accounts

### Key Features

✅ **Normalization**: Full 3NF compliance
✅ **Relationships**: Foreign keys with cascading rules
✅ **Indexes**: Optimized for query performance
✅ **Constraints**: Data integrity enforcement
✅ **Generated Columns**: Auto-calculated BMI

## 🗄️ Advanced DBMS Features

### Stored Procedures

```sql
-- Generate workout recommendations
CALL recommend_workouts(user_id, limit)

-- Calculate BMI
CALL calculate_bmi(user_id)

-- Generate personalized diet plan
CALL generate_diet_plan(user_id)

-- Get progress summary
CALL calculate_progress_summary(user_id, days)

-- Auto-generate recommendations
CALL auto_generate_recommendations(user_id)
```

### Triggers

- Auto-update BMI after weight change
- Auto-generate recommendations after goal creation
- Auto-update user's last activity timestamp
- Auto-set recommendation expiry dates
- Prevent duplicate active goals per user

### Views

10+ Optimized Views:

- `v_active_users` - Active users summary
- `v_top_workouts` - Popular workouts
- `v_calorie_analytics` - Calorie burn analytics
- `v_user_progress_summary` - User progress overview
- `v_pending_recommendations` - Pending recommendations
- `v_exercise_performance` - Exercise usage stats
- `v_goals_progress` - Goal achievement tracking
- `v_fitness_distribution` - User fitness levels
- `v_completion_rate_by_goal` - Goal completion rates
- `v_bmi_distribution` - BMI categories

### Recommendation Engine

Pure SQL-based recommendation algorithm:
- Analyzes user goals, fitness level, and BMI
- Calculates compatibility scores (0-100)
- Considers workout history and recency
- Factors in calorie burn needs
- Prioritizes user preferences

## 🚀 API Endpoints

### Authentication
```
POST   /api/auth/register
POST   /api/auth/login
POST   /api/auth/refresh
POST   /api/auth/logout
POST   /api/auth/change-password
POST   /api/auth/forgot-password
```

### Users
```
GET    /api/users/profile
PUT    /api/users/profile
GET    /api/users/stats
GET    /api/users/goals
GET    /api/users (Admin)
```

### Goals
```
GET    /api/goals
POST   /api/goals
GET    /api/goals/:id
GET    /api/user-goals
POST   /api/user-goals
PUT    /api/user-goals/:id
DELETE /api/user-goals/:id
```

### Exercises
```
GET    /api/exercises
GET    /api/exercises/:id
GET    /api/exercises/muscle/:group
POST   /api/exercises (Admin)
PUT    /api/exercises/:id (Admin)
```

### Workouts
```
GET    /api/workouts
GET    /api/workouts/:id
GET    /api/workouts/:id/exercises
POST   /api/workouts
PUT    /api/workouts/:id
DELETE /api/workouts/:id
```

### Progress
```
GET    /api/progress
POST   /api/progress
GET    /api/progress/summary
GET    /api/progress/analytics
```

### Recommendations
```
GET    /api/recommendations
GET    /api/recommendations/:id
POST   /api/recommendations/:id/accept
POST   /api/recommendations/:id/view
GET    /api/recommendations/history
```

### Analytics
```
GET    /api/analytics/dashboard
GET    /api/analytics/progress
GET    /api/analytics/workouts
GET    /api/analytics/exercises
GET    /api/analytics/leaderboard
```

## 🔐 Security

✅ **Authentication**: JWT with refresh tokens
✅ **Password Security**: bcryptjs hashing (10 rounds)
✅ **Input Validation**: express-validator
✅ **SQL Injection Prevention**: Parameterized queries
✅ **CORS Configuration**: Restricted origins
✅ **Rate Limiting**: API rate limiting
✅ **Role-Based Access**: User & Admin roles

## 📦 Installation

### Prerequisites

- Node.js 18+
- MySQL 8.0+
- npm or yarn

### Setup Steps

1. **Clone Repository**
```bash
git clone <repo-url>
cd clutch-backend
```

2. **Install Dependencies**
```bash
npm install
```

3. **Configure Environment**
```bash
cp .env.example .env
# Edit .env with your configuration
```

4. **Create Database**
```bash
mysql -u root -p < 01_database_schema.sql
mysql -u root -p clutch_fitness < 02_stored_procedures_triggers_views.sql
```

5. **Start Server**
```bash
# Development
npm run dev

# Production
npm start
```

Server runs on `http://localhost:5000`

## 📈 Analytics & Reporting

The system includes comprehensive analytics:

- **User Progress Analytics** - 30-day, 90-day, lifetime metrics
- **Workout Performance** - Completion rates, user ratings, popularity
- **Exercise Analytics** - Usage by fitness level, muscle group
- **User Segmentation** - Active, moderately active, inactive users
- **Goal Achievement** - Goal completion rates by category
- **Leaderboard** - Top performers by points
- **BMI Distribution** - Health category analysis
- **Calorie Tracking** - Daily and weekly burn patterns

## 🧪 Testing

```bash
# Run tests
npm test

# Watch mode
npm run test:watch

# Coverage
npm run test:coverage
```

## 🚢 Deployment

### Production Checklist

- [ ] Environment variables configured
- [ ] Database backups scheduled
- [ ] SSL/HTTPS enabled
- [ ] Rate limiting configured
- [ ] Logging configured
- [ ] Monitoring setup
- [ ] Admin account created
- [ ] Email service configured (optional)

### Docker Deployment

```dockerfile
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .
EXPOSE 5000
CMD ["npm", "start"]
```

## 📚 Documentation

- **Database Schema**: `01_database_schema.sql`
- **Procedures & Triggers**: `02_stored_procedures_triggers_views.sql`
- **Analytics Queries**: `03_analytics_queries.sql`
- **Backend Structure**: `04_backend_project_structure.txt`
- **API Endpoints**: See routes folder

## 🤝 Contributing

1. Create feature branch
2. Commit changes
3. Push to branch
4. Open Pull Request

## 📝 License

MIT License - See LICENSE file

## 👥 Support

For issues and questions:
- Create an issue in the repository
- Contact: support@clutch.com

---

**Built with ❤️ by the CLUTCH Team**

*Making fitness data-driven and intelligent*
