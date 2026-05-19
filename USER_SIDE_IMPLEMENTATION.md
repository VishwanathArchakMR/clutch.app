# CLUTCH USER SIDE - Complete Implementation Guide

## 🎯 Project Goal
Transform the current mock-data frontend into a **fully dynamic, database-driven fitness platform** that works like Nike Training Club, Hevy, and MyFitnessPal.

---

## 📋 Implementation Checklist

### PHASE 1: API Services (Frontend)
- [ ] Create userAPI.js - User profile and onboarding
- [ ] Create exerciseAPI.js - Browse and search exercises
- [ ] Create workoutAPI.js - Browse and start workouts
- [ ] Create dietAPI.js - Get diet recommendations
- [ ] Create progressAPI.js - Track weight and workouts
- [ ] Create analyticsAPI.js - User analytics
- [ ] Create recommendationAPI.js - Get SQL-based recommendations

### PHASE 2: User Pages (Frontend)
- [ ] Update Dashboard.jsx - Real data from APIs
- [ ] Create Onboarding.jsx - Fitness goal setup
- [ ] Update Workouts.jsx - Dynamic workout list with search/filter
- [ ] Update Diets.jsx - Dynamic diet recommendations
- [ ] Create Progress.jsx - Weight and workout tracking
- [ ] Update Analytics.jsx - Real-time charts
- [ ] Update Profile.jsx - User stats and preferences

### PHASE 3: Backend Controllers
- [ ] Update userController - Get profile with stats
- [ ] Create/Update recommendationController - SQL-based recommendations
- [ ] Update progressController - Log and track progress
- [ ] Update analyticsController - User analytics queries

### PHASE 4: Database & Seed Data
- [ ] Create professional seed data (exercises, workouts, diets)
- [ ] Add recommendation mappings
- [ ] Verify all foreign keys and relationships

### PHASE 5: Integration & Testing
- [ ] Test full user workflow
- [ ] Verify real-time updates
- [ ] Performance optimization

---

## 🔄 Data Flow Architecture

```
User Interface (React)
    ↓
API Services (Axios + JWT)
    ↓
Backend Controllers (Node.js/Express)
    ↓
MySQL Queries (Stored Procedures + Views)
    ↓
Database (MySQL)
    ↓
Results sent back as JSON
    ↓
Dynamic Rendering (React Components)
```

---

## 📱 USER WORKFLOW

### 1. LANDING PAGE
**File:** `frontend/src/pages/Landing.jsx`
- Hero section with fitness branding
- Feature highlights
- Testimonials
- CTA: "Get Started"
- Route to `/signup`

### 2. SIGNUP/LOGIN
**Files:** `frontend/src/pages/Signup.jsx`, `Login.jsx`
- Email/password authentication
- JWT token storage
- Redirect to onboarding (if new) or dashboard (if existing)

### 3. ONBOARDING (NEW)
**File:** `frontend/src/pages/Onboarding.jsx`
**Purpose:** Gather fitness profile for personalized recommendations

**Questions:**
```
1. What's your primary goal?
   - Weight Loss
   - Muscle Gain
   - Maintenance
   - Strength
   - Endurance

2. How many days/week can you workout?
   - 3 days
   - 4 days
   - 5 days
   - 6 days
   - 7 days

3. What equipment do you have access to?
   - Gym membership (full equipment)
   - Home gym (dumbbells, barbells)
   - Minimal equipment (bodyweight)

4. Your experience level?
   - Beginner
   - Intermediate
   - Advanced
```

**On Submit:**
- Save to database
- Calculate BMI (height/weight already entered in signup)
- Generate SQL recommendations
- Redirect to dashboard

### 4. DASHBOARD
**File:** `frontend/src/pages/Dashboard.jsx`

**Sections:**
```
┌─────────────────────────────────────────────┐
│ Welcome back, {name}! 👋                    │
│ Here's your fitness overview for this week  │
│                                             │
├─────────────────────────────────────────────┤
│                                             │
│  [Current Weight] [BMI] [Daily Calories]    │
│  [Goal Progress]                            │
│                                             │
├─────────────────────────────────────────────┤
│                                             │
│  Weight Progress Chart (Last 30 days)       │
│  Workout Completion Chart (This week)       │
│                                             │
├─────────────────────────────────────────────┤
│                                             │
│  📊 Your Profile                            │
│  • Fitness Level: {from DB}                 │
│  • Primary Goal: {from DB}                  │
│  • Member Since: {from DB}                  │
│  • BMI Category: {calculated}               │
│                                             │
├─────────────────────────────────────────────┤
│                                             │
│  ⚡ Recommended Workouts (SQL-based)        │
│  [Workout Card 1] [Workout Card 2] [...]   │
│                                             │
├─────────────────────────────────────────────┤
│                                             │
│  🎯 Recommended Diets (SQL-based)           │
│  [Diet Card 1] [Diet Card 2]                │
│                                             │
└─────────────────────────────────────────────┘
```

**API Calls:**
```javascript
// On mount, fetch in parallel:
Promise.all([
  GET /api/users/profile          // User stats
  GET /api/recommendations        // Get 3 workouts
  GET /api/diets/recommended      // Get 2 diets
  GET /api/analytics/dashboard    // Charts data
  GET /api/progress/latest        // Latest weight
])
```

### 5. WORKOUTS PAGE
**File:** `frontend/src/pages/Workouts.jsx`

**Features:**
```
[Search: "chest"]
[Filter by Muscle: Chest, Back, Legs...]
[Filter by Difficulty: Beginner, Intermediate, Advanced]
[Filter by Duration: <30min, 30-60min, >60min]

Grid Display:
[Workout Card 1] [Workout Card 2] [Workout Card 3]
[Workout Card 4] [Workout Card 5] [Workout Card 6]

Each Card Shows:
• Workout name
• Duration
• Difficulty badge
• Calories burned
• Equipment needed
• "Start Workout" button
```

**API Calls:**
```javascript
GET /api/workouts?search=chest&muscle=chest&difficulty=intermediate&duration=30-60
```

**On "Start Workout":**
```javascript
POST /api/progress/log
{
  workout_id: 1,
  status: "started",
  timestamp: now
}
```

### 6. DIET PAGE
**File:** `frontend/src/pages/Diets.jsx`

**Features:**
```
Based on user's goal (from DB):
- Weight Loss → Show low-cal, high-protein diets
- Muscle Gain → Show high-cal, high-protein diets
- Maintenance → Show balanced diets

Display:
[Diet Card 1] [Diet Card 2] [Diet Card 3]

Each Card Shows:
• Diet name
• Goal type
• Daily calories
• Macro breakdown (protein/carbs/fats)
• Meal types included
• "Follow Diet" button
```

**API Call:**
```javascript
GET /api/diets/recommended
// Returns diets based on user's goal and BMI
```

### 7. PROGRESS PAGE (NEW)
**File:** `frontend/src/pages/Progress.jsx`

**Features:**
```
┌─────────────────────────────────────────────┐
│ Track Your Progress                         │
├─────────────────────────────────────────────┤
│                                             │
│ Update Weight                               │
│ [Weight Input] [Save]                       │
│                                             │
│ Track Workout                               │
│ [Workout Dropdown] [Completed] [Save]       │
│                                             │
│ Track Water Intake                          │
│ [Glasses Input] [Save]                      │
│                                             │
├─────────────────────────────────────────────┤
│                                             │
│ Weight History (Last 30 days)               │
│ [Line Chart with Trend]                     │
│                                             │
│ Workout History                             │
│ [Table: Date | Workout | Duration | Cal]   │
│                                             │
└─────────────────────────────────────────────┘
```

**API Calls:**
```javascript
// Get progress data
GET /api/progress?days=30

// Log new entry
POST /api/progress/log
{
  type: "weight",
  value: 75,
  date: "2026-05-13"
}
```

### 8. ANALYTICS PAGE
**File:** `frontend/src/pages/Analytics.jsx`

**Charts:**
- Weight trend (30/60/90 days)
- Workout frequency (bar chart)
- Calories burned (area chart)
- Goal completion (progress bar)
- Macro breakdown (pie chart)

**API Calls:**
```javascript
GET /api/analytics/weight-trend?days=30
GET /api/analytics/workouts?days=30
GET /api/analytics/calories?days=30
GET /api/analytics/goal-progress
GET /api/analytics/macros
```

---

## 🗄️ Database Requirements

### Tables Needed:
1. **users** - Already exists
2. **user_goals** - User's fitness goals
3. **exercises** - Exercise library (100+ professional exercises)
4. **workouts** - Workout programs
5. **workout_exercises** - Link exercises to workouts
6. **diets** - Diet plans
7. **diet_foods** - Foods in diets
8. **progress** - Weight and workout logs
9. **recommendations** - SQL-based recommendation mappings
10. **user_preferences** - User settings

### Key Queries:

**Get Recommended Workouts:**
```sql
SELECT w.* FROM workouts w
JOIN recommendation_mappings r ON w.id = r.workout_id
WHERE r.goal_id = {user_goal}
AND r.bmi_range_min <= {user_bmi}
AND r.bmi_range_max >= {user_bmi}
LIMIT 3;
```

**Get Recommended Diets:**
```sql
SELECT d.* FROM diets d
JOIN recommendation_mappings r ON d.id = r.diet_id
WHERE r.goal_id = {user_goal}
AND r.fitness_level = {user_fitness_level}
LIMIT 2;
```

**Get User Analytics:**
```sql
SELECT 
  DATE(date_logged) AS date,
  AVG(weight) AS weight,
  SUM(calories_burned) AS calories
FROM progress
WHERE user_id = {user_id}
GROUP BY DATE(date_logged)
ORDER BY date DESC
LIMIT 30;
```

---

## 🎨 Frontend Implementation Order

### Week 1: Core Pages
1. Update Dashboard.jsx (remove hardcoded data)
2. Create Onboarding.jsx (fitness profile)
3. Create userAPI.js (fetch user profile)
4. Create recommendationAPI.js (fetch recommendations)

### Week 2: Workout & Diet
1. Update Workouts.jsx (dynamic list + search/filter)
2. Update Diets.jsx (dynamic recommendations)
3. Create workoutAPI.js
4. Create dietAPI.js

### Week 3: Tracking & Analytics
1. Create Progress.jsx (weight tracking)
2. Update Analytics.jsx (real charts)
3. Create progressAPI.js
4. Update analyticsAPI.js

### Week 4: Polish & Testing
1. Add loading states
2. Error handling
3. Performance optimization
4. Mobile responsiveness

---

## 🚀 Implementation Steps

### Step 1: Create User API Service
**File:** `frontend/src/services/api/userAPI.js`
```javascript
export const getProfile = () => 
  axios.get('/api/users/profile');

export const updateProfile = (data) => 
  axios.put('/api/users/profile', data);

export const completeOnboarding = (data) => 
  axios.post('/api/users/onboarding', data);
```

### Step 2: Create Recommendation API Service
**File:** `frontend/src/services/api/recommendationAPI.js`
```javascript
export const getRecommendedWorkouts = () => 
  axios.get('/api/recommendations/workouts');

export const getRecommendedDiets = () => 
  axios.get('/api/recommendations/diets');
```

### Step 3: Update Dashboard
```javascript
// Replace mock data with:
const { data: profile } = await getProfile();
const { data: workouts } = await getRecommendedWorkouts();
const { data: diets } = await getRecommendedDiets();
const { data: analytics } = await getDashboardAnalytics();
```

### Step 4: Create Onboarding Page
Guide users through fitness goal selection after signup.

### Step 5: Create Progress Tracking
Allow users to log weight, workouts, meals.

---

## 📊 Professional Seed Data

### Exercises (100+ exercises)
```json
{
  "name": "Dumbbell Bench Press",
  "category": "Strength",
  "muscle_group": "Chest",
  "difficulty": "Intermediate",
  "equipment": "Dumbbell",
  "duration_seconds": 60,
  "calories_per_rep": 0.5,
  "video_url": "https://cloudinary.com/...",
  "instructions": "...",
  "common_mistakes": "..."
}
```

### Workouts (20+ programs)
```json
{
  "name": "Push Day Strength",
  "description": "Chest, Shoulders, Triceps",
  "difficulty": "Intermediate",
  "duration_minutes": 60,
  "exercises": [
    "Barbell Bench Press",
    "Incline Dumbbell Press",
    "Cable Flyes",
    "Overhead Press",
    "Tricep Dips",
    "Close-Grip Bench Press"
  ],
  "calories_burned": 450,
  "equipment": ["Barbell", "Dumbbell", "Bench"]
}
```

### Diets (10+ plans)
```json
{
  "name": "High Protein Bulk",
  "goal": "Muscle Gain",
  "daily_calories": 2800,
  "protein_grams": 200,
  "carbs_grams": 300,
  "fats_grams": 93,
  "meal_plan": [
    { "time": "Breakfast", "foods": [...] },
    { "time": "Lunch", "foods": [...] },
    { "time": "Dinner", "foods": [...] }
  ]
}
```

---

## ✅ Completion Checklist

- [ ] All user pages fetch from APIs (no hardcoded data)
- [ ] Onboarding flow complete
- [ ] Dashboard shows real recommendations
- [ ] Workouts page has search/filter
- [ ] Progress tracking works
- [ ] Analytics pages have real data
- [ ] All API calls use JWT tokens
- [ ] Loading states implemented
- [ ] Error handling for failed API calls
- [ ] Responsive mobile design
- [ ] Professional seed data loaded
- [ ] Recommendation engine working (SQL)
- [ ] Charts display real data
- [ ] User can complete full fitness journey

---

## 🎯 Success Criteria

When complete, user should be able to:

1. ✅ Sign up with fitness profile
2. ✅ Get personalized workout recommendations
3. ✅ Get personalized diet recommendations
4. ✅ Browse and search exercises
5. ✅ Start and log workouts
6. ✅ Track weight progress
7. ✅ View analytics and trends
8. ✅ See recommendations update based on progress
9. ✅ Complete a full week of training

---

## 📝 Notes

- **No hardcoded data** - Everything comes from MySQL
- **Database-driven** - Recommendations use SQL logic, not AI
- **Professional feel** - Similar to real fitness apps
- **Real-time updates** - Charts update as user logs progress
- **Mobile-first** - Responsive on all devices
- **Performance** - Optimize queries and cache when possible

---

**Status:** Ready for implementation  
**Estimated Time:** 2-3 weeks  
**Priority:** Complete this BEFORE admin features  

Let's build a world-class fitness platform! 🚀
