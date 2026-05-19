# Phase 4: Backend API Endpoints to Build

This document maps the stored procedures to the API endpoints that need to be created to expose them to the frontend.

---

## User Profile & Onboarding Endpoints

### 1. Get User Complete Profile
**Endpoint:** `GET /api/users/:id/profile`

**Purpose:** Get user's complete profile with all new fields

**Frontend Call:**
```javascript
const response = await api.get(`/api/users/${userId}/profile`);
// Returns: name, email, height, weight, age, gender, fitness_level, 
//          workout_frequency, body_condition, target_body_type, 
//          available_workout_time, has_completed_onboarding, 
//          profile_completion_percentage, bmi, last_progress_update
```

**Backend Implementation:**
```javascript
router.get('/users/:id/profile', verifyToken, async (req, res) => {
  try {
    const userId = req.params.id;
    const result = await query(
      `SELECT * FROM users WHERE user_id = ?`,
      [userId]
    );
    res.json({ success: true, data: result[0] });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

---

### 2. Update User Profile
**Endpoint:** `PUT /api/users/:id/profile`

**Purpose:** Update user profile (height, weight, preferences, medical info, etc.)

**Frontend Call:**
```javascript
const response = await api.put(`/api/users/${userId}/profile`, {
  height: 175,
  weight: 75,
  workout_frequency_per_week: 4,
  body_condition: 'Moderately Active',
  target_body_type: 'Athletic',
  workout_preference: 'Gym',
  available_workout_time: 60,
  expected_timeline_weeks: 12,
  medical_limitations: 'None'
});
```

**Backend Implementation:**
```javascript
router.put('/users/:id/profile', verifyToken, async (req, res) => {
  try {
    const userId = req.params.id;
    const { height, weight, workout_frequency_per_week, body_condition, ... } = req.body;
    
    const result = await query(
      `UPDATE users SET height = ?, weight = ?, workout_frequency_per_week = ?, 
       body_condition = ?, ... WHERE user_id = ?`,
      [height, weight, workout_frequency_per_week, body_condition, ..., userId]
    );
    
    // Auto-calculates BMI through generated column
    // Auto-updates profile_completion_percentage via trigger
    
    res.json({ success: true, message: 'Profile updated' });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

---

### 3. Get Onboarding Progress
**Endpoint:** `GET /api/users/:id/onboarding/progress`

**Purpose:** Get which onboarding steps user has completed

**Frontend Call:**
```javascript
const response = await api.get(`/api/users/${userId}/onboarding/progress`);
// Returns: { step_1_basic_info, step_2_physical_profile, ..., all_steps_completed }
```

**Backend Implementation:**
```javascript
router.get('/users/:id/onboarding/progress', verifyToken, async (req, res) => {
  try {
    const userId = req.params.id;
    const result = await query(
      `SELECT * FROM user_onboarding_progress WHERE user_id = ?`,
      [userId]
    );
    res.json({ success: true, data: result[0] || null });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

---

### 4. Update Onboarding Step
**Endpoint:** `PUT /api/users/:id/onboarding/:step`

**Purpose:** Mark an onboarding step as complete

**Frontend Call:**
```javascript
const response = await api.put(`/api/users/${userId}/onboarding/step_2`);
// Steps: step_1, step_2, step_3, step_4, step_5, step_6

// Or with data for that step
const response = await api.put(`/api/users/${userId}/onboarding/step_2`, {
  height: 175,
  weight: 75,
  body_fat_percentage: 18.5
});
```

**Backend Implementation:**
```javascript
router.put('/users/:id/onboarding/:step', verifyToken, async (req, res) => {
  try {
    const userId = req.params.id;
    const step = req.params.step;
    const data = req.body;
    
    // Update user profile with step data if provided
    if (Object.keys(data).length > 0) {
      await query(
        `UPDATE users SET ${Object.keys(data).map(k => k + ' = ?').join(', ')} 
         WHERE user_id = ?`,
        [...Object.values(data), userId]
      );
    }
    
    // Mark step as complete in stored procedure
    await query(
      `CALL sp_update_onboarding_step(?, ?)`,
      [userId, step]
    );
    
    res.json({ success: true, message: `${step} completed` });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

---

### 5. Get Profile Completion Percentage
**Endpoint:** `GET /api/users/:id/profile/completion`

**Purpose:** Get user's profile completion percentage (0-100)

**Frontend Call:**
```javascript
const response = await api.get(`/api/users/${userId}/profile/completion`);
// Returns: { profile_completion_percentage: 65 }
```

**Backend Implementation:**
```javascript
router.get('/users/:id/profile/completion', verifyToken, async (req, res) => {
  try {
    const userId = req.params.id;
    const result = await query(
      `SELECT profile_completion_percentage FROM users WHERE user_id = ?`,
      [userId]
    );
    res.json({ success: true, data: result[0] });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

---

## Recommendations Endpoints

### 6. Get Recommended Workouts
**Endpoint:** `GET /api/recommendations/workouts?limit=6`

**Purpose:** Get personalized workout recommendations

**Frontend Call:**
```javascript
const response = await api.get('/api/recommendations/workouts?limit=6');
// Returns: [
//   {
//     workout_id, workout_name, description, duration_minutes, difficulty,
//     estimated_calories, intensity_level, video_url, thumbnail_url, 
//     goal_name, exercise_count, match_score
//   }, ...
// ]
```

**Backend Implementation:**
```javascript
router.get('/recommendations/workouts', verifyToken, async (req, res) => {
  try {
    const userId = req.user.userId;
    const limit = req.query.limit || 6;
    
    const results = await query(
      `CALL sp_get_recommended_workouts(?, ?)`,
      [userId, limit]
    );
    
    res.json({ success: true, data: results[0] });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

---

### 7. Get Recommended Diets
**Endpoint:** `GET /api/recommendations/diets?limit=5`

**Purpose:** Get personalized diet recommendations

**Frontend Call:**
```javascript
const response = await api.get('/api/recommendations/diets?limit=5');
// Returns: [
//   {
//     diet_id, diet_name, description, daily_calories, protein_grams, carbs_grams,
//     fats_grams, diet_type, difficulty, video_url, goal_name,
//     protein_percentage, carbs_percentage, fats_percentage, calorie_match_score
//   }, ...
// ]
```

**Backend Implementation:**
```javascript
router.get('/recommendations/diets', verifyToken, async (req, res) => {
  try {
    const userId = req.user.userId;
    const limit = req.query.limit || 5;
    
    const results = await query(
      `CALL sp_get_recommended_diets(?, ?)`,
      [userId, limit]
    );
    
    res.json({ success: true, data: results[0] });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

---

## Progress & Analytics Endpoints

### 8. Log Daily Progress
**Endpoint:** `POST /api/progress/daily-log`

**Purpose:** Log daily tracking data (weight, calories, workouts, etc.)

**Frontend Call:**
```javascript
const response = await api.post('/api/progress/daily-log', {
  weight: 75.5,
  body_fat_percentage: 18.5,
  water_intake_liters: 3.5,
  calories_consumed: 2000,
  calories_burned: 500,
  workouts_completed: 2,
  diet_plans_completed: 1,
  mood: 'Great',
  energy_level: 8,
  sleep_hours: 8.0,
  notes: 'Great workout today'
});
```

**Backend Implementation:**
```javascript
router.post('/progress/daily-log', verifyToken, async (req, res) => {
  try {
    const userId = req.user.userId;
    const {
      weight, body_fat_percentage, water_intake_liters, calories_consumed,
      calories_burned, workouts_completed, diet_plans_completed,
      mood, energy_level, sleep_hours, notes
    } = req.body;
    
    await query(
      `CALL sp_log_daily_progress(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        userId, weight, calories_consumed, calories_burned, water_intake_liters,
        workouts_completed, diet_plans_completed, mood, energy_level, sleep_hours, notes
      ]
    );
    
    res.json({ success: true, message: 'Progress logged' });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

---

### 9. Get Progress Analytics
**Endpoint:** `GET /api/progress/analytics`

**Purpose:** Get 7-day, 30-day, 90-day analytics

**Frontend Call:**
```javascript
const response = await api.get('/api/progress/analytics');
// Returns: [
//   {
//     period: 'Last 7 Days',
//     days_logged: 7,
//     avg_weight: 75.3,
//     min_weight: 75.0,
//     max_weight: 75.8,
//     weight_change: -0.3,
//     avg_calories_consumed: 2000,
//     avg_calories_burned: 450,
//     avg_water_intake: 3.2,
//     avg_consistency: 85,
//     avg_sleep: 8.0,
//     total_workouts: 14
//   },
//   { period: 'Last 30 Days', ... },
//   { period: 'Last 90 Days', ... }
// ]
```

**Backend Implementation:**
```javascript
router.get('/progress/analytics', verifyToken, async (req, res) => {
  try {
    const userId = req.user.userId;
    
    const results = await query(
      `CALL sp_get_user_progress_analytics(?)`,
      [userId]
    );
    
    res.json({ success: true, data: results[0] });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

---

### 10. Get Goal Progress
**Endpoint:** `GET /api/progress/goal-progress`

**Purpose:** Get progress towards user's fitness goal (0-100%)

**Frontend Call:**
```javascript
const response = await api.get('/api/progress/goal-progress');
// Returns: { progress_percentage: 50 }
```

**Backend Implementation:**
```javascript
router.get('/progress/goal-progress', verifyToken, async (req, res) => {
  try {
    const userId = req.user.userId;
    let progressPercentage = 0;
    
    await query(
      `CALL sp_calculate_goal_progress(?, @progress)`,
      [userId]
    );
    
    const result = await query(`SELECT @progress as progress`);
    progressPercentage = result[0].progress || 0;
    
    res.json({ success: true, data: { progress_percentage: progressPercentage } });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

---

### 11. Get Weight Trend Data
**Endpoint:** `GET /api/progress/weight-trend?days=30`

**Purpose:** Get weight data for charting trends

**Frontend Call:**
```javascript
const response = await api.get('/api/progress/weight-trend?days=30');
// Returns: [
//   { date: '2024-01-15', weight: 75.5 },
//   { date: '2024-01-16', weight: 75.3 },
//   ...
// ]
```

**Backend Implementation:**
```javascript
router.get('/progress/weight-trend', verifyToken, async (req, res) => {
  try {
    const userId = req.user.userId;
    const days = req.query.days || 30;
    
    const results = await query(
      `SELECT progress_date as date, weight
       FROM daily_progress
       WHERE user_id = ? AND progress_date >= DATE_SUB(CURDATE(), INTERVAL ? DAY)
       ORDER BY progress_date ASC`,
      [userId, days]
    );
    
    res.json({ success: true, data: results });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

---

## Notifications Endpoints

### 12. Get User Notifications
**Endpoint:** `GET /api/notifications?limit=10&unread_only=false`

**Purpose:** Get user's notifications

**Frontend Call:**
```javascript
const response = await api.get('/api/notifications?limit=10&unread_only=true');
// Returns: [
//   {
//     notification_id, notification_type, title, message,
//     action_url, is_read, created_at, expires_at
//   }, ...
// ]
```

**Backend Implementation:**
```javascript
router.get('/notifications', verifyToken, async (req, res) => {
  try {
    const userId = req.user.userId;
    const limit = req.query.limit || 10;
    const unreadOnly = req.query.unread_only === 'true';
    
    let sql = `SELECT * FROM system_notifications WHERE user_id = ?`;
    if (unreadOnly) {
      sql += ` AND is_read = FALSE`;
    }
    sql += ` ORDER BY created_at DESC LIMIT ?`;
    
    const results = await query(sql, [userId, limit]);
    res.json({ success: true, data: results });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

---

### 13. Mark Notification as Read
**Endpoint:** `PUT /api/notifications/:id/read`

**Purpose:** Mark a notification as read

**Frontend Call:**
```javascript
const response = await api.put('/api/notifications/42/read');
```

**Backend Implementation:**
```javascript
router.put('/notifications/:id/read', verifyToken, async (req, res) => {
  try {
    const notificationId = req.params.id;
    const userId = req.user.userId;
    
    await query(
      `UPDATE system_notifications SET is_read = TRUE 
       WHERE notification_id = ? AND user_id = ?`,
      [notificationId, userId]
    );
    
    res.json({ success: true, message: 'Notification marked as read' });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

---

### 14. Delete Notification
**Endpoint:** `DELETE /api/notifications/:id`

**Purpose:** Delete a notification

**Frontend Call:**
```javascript
const response = await api.delete('/api/notifications/42');
```

**Backend Implementation:**
```javascript
router.delete('/notifications/:id', verifyToken, async (req, res) => {
  try {
    const notificationId = req.params.id;
    const userId = req.user.userId;
    
    await query(
      `DELETE FROM system_notifications 
       WHERE notification_id = ? AND user_id = ?`,
      [notificationId, userId]
    );
    
    res.json({ success: true, message: 'Notification deleted' });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

---

## Admin Endpoints

### 15. Upload Exercise Video
**Endpoint:** `POST /api/admin/exercises/:id/upload-video`

**Purpose:** Upload MP4 video to Cloudinary and save URL

**Frontend Call:**
```javascript
const formData = new FormData();
formData.append('video', videoFile); // MP4 file
formData.append('thumbnail', thumbnailFile); // JPG/PNG

const response = await api.post(`/api/admin/exercises/42/upload-video`, formData, {
  headers: { 'Content-Type': 'multipart/form-data' }
});
```

**Backend Implementation:**
```javascript
router.post('/admin/exercises/:id/upload-video', verifyToken, requireAdmin, async (req, res) => {
  try {
    const exerciseId = req.params.id;
    const video = req.files.video;
    const thumbnail = req.files.thumbnail;
    
    // Upload to Cloudinary
    const videoResult = await cloudinary.uploader.upload(video.tempFilePath, {
      resource_type: 'video'
    });
    const thumbnailResult = await cloudinary.uploader.upload(thumbnail.tempFilePath);
    
    // Save URLs to database
    await query(
      `UPDATE exercises SET exercise_video_url = ?, thumbnail_url = ? WHERE exercise_id = ?`,
      [videoResult.secure_url, thumbnailResult.secure_url, exerciseId]
    );
    
    // Log admin activity
    await query(
      `CALL sp_log_admin_activity(?, 'Upload', 'Exercise Video', ?, ?)`,
      [req.user.userId, exerciseId, 'Video Uploaded']
    );
    
    res.json({ success: true, data: { video_url: videoResult.secure_url } });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

---

### 16. Create Meal
**Endpoint:** `POST /api/admin/meals`

**Purpose:** Create new meal in database

**Frontend Call:**
```javascript
const response = await api.post('/api/admin/meals', {
  meal_name: 'Grilled Chicken Salad',
  meal_type: 'Lunch',
  description: 'Healthy chicken salad with vegetables',
  calories: 450,
  protein_grams: 42,
  carbs_grams: 32,
  fats_grams: 14,
  ingredients: 'Chicken, Mixed Greens, Vegetables, Olive Oil',
  prep_time_minutes: 15,
  difficulty: 'Easy',
  cuisine_type: 'Western',
  is_vegetarian: false
});
```

---

### 17. Create Diet Plan
**Endpoint:** `POST /api/admin/diet-plans`

**Purpose:** Create new diet plan

**Frontend Call:**
```javascript
const response = await api.post('/api/admin/diet-plans', {
  goal_id: 1,
  diet_name: 'Custom Muscle Gain',
  description: 'High calorie muscle building plan',
  daily_calories: 3000,
  protein_grams: 200,
  carbs_grams: 350,
  fats_grams: 80,
  meal_count: 5,
  difficulty: 'Medium',
  diet_type: 'Muscle Gain'
});
```

---

### 18. Create Workout Type
**Endpoint:** `POST /api/admin/workout-types`

**Purpose:** Create new workout type/category

**Frontend Call:**
```javascript
const response = await api.post('/api/admin/workout-types', {
  type_name: 'Custom Split',
  description: 'Custom workout split type',
  icon_name: 'dumbbell',
  color_code: '#FF6B6B'
});
```

---

### 19. Get Admin Activity Log
**Endpoint:** `GET /api/admin/activity-log?limit=50&entity_type=Workout`

**Purpose:** View all admin changes

**Frontend Call:**
```javascript
const response = await api.get('/api/admin/activity-log?limit=50&entity_type=Workout');
// Returns: [
//   {
//     log_id, admin_id, action_type, entity_type, entity_id, entity_name,
//     changes, ip_address, timestamp
//   }, ...
// ]
```

---

## Summary of Endpoints

**User & Onboarding (5 endpoints):**
- ✅ GET /api/users/:id/profile
- ✅ PUT /api/users/:id/profile
- ✅ GET /api/users/:id/onboarding/progress
- ✅ PUT /api/users/:id/onboarding/:step
- ✅ GET /api/users/:id/profile/completion

**Recommendations (2 endpoints):**
- ✅ GET /api/recommendations/workouts
- ✅ GET /api/recommendations/diets

**Progress & Analytics (4 endpoints):**
- ✅ POST /api/progress/daily-log
- ✅ GET /api/progress/analytics
- ✅ GET /api/progress/goal-progress
- ✅ GET /api/progress/weight-trend

**Notifications (3 endpoints):**
- ✅ GET /api/notifications
- ✅ PUT /api/notifications/:id/read
- ✅ DELETE /api/notifications/:id

**Admin (5 endpoints):**
- ✅ POST /api/admin/exercises/:id/upload-video
- ✅ POST /api/admin/meals
- ✅ POST /api/admin/diet-plans
- ✅ POST /api/admin/workout-types
- ✅ GET /api/admin/activity-log

**Total: 19 endpoints**

All endpoints use the stored procedures for backend logic, ensuring complete integration with the database enhancements.
