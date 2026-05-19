/**
 * CLUTCH Phase 4: Complete API Routes
 * All 19 API Endpoints for Frontend Integration
 *
 * Integration Points:
 * - 9 Stored Procedures from Phase 3
 * - JWT Authentication Middleware
 * - Admin Role Verification
 * - Cloudinary Integration
 * - Input Validation
 * - Error Handling
 *
 * Usage:
 * const clutchRoutes = require('./routes/clutchApi');
 * app.use('/api', clutchRoutes);
 */

const express = require('express');
const router = express.Router();
const fileUpload = require('express-fileupload');
const cloudinary = require('cloudinary').v2;
const validator = require('validator');

// Middleware - Configure Cloudinary
cloudinary.config({
  cloud_name: process.env.CLOUDINARY_CLOUD_NAME,
  api_key: process.env.CLOUDINARY_API_KEY,
  api_secret: process.env.CLOUDINARY_API_SECRET
});

/**
 * MIDDLEWARE
 */

// JWT Verification Middleware
const verifyToken = (req, res, next) => {
  const token = req.headers.authorization?.split(' ')[1];
  if (!token) {
    return res.status(401).json({ success: false, message: 'No token provided' });
  }
  // Implement JWT verification based on your auth system
  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = decoded;
    next();
  } catch (error) {
    res.status(401).json({ success: false, message: 'Invalid token' });
  }
};

// Admin Role Verification
const requireAdmin = (req, res, next) => {
  if (req.user.role !== 'admin') {
    return res.status(403).json({ success: false, message: 'Admin access required' });
  }
  next();
};

// File Upload Middleware
router.use(fileUpload({
  useTempFiles: true,
  tempFileDir: '/tmp/',
  limits: { fileSize: 500 * 1024 * 1024 } // 500MB for videos
}));

// Helper function for database queries
async function query(sql, params = []) {
  // Replace with your database connection method
  // Example: return db.query(sql, params);
  // This assumes you have a db connection pool exported from your config
  const db = require('../config/database');
  return new Promise((resolve, reject) => {
    db.query(sql, params, (error, results) => {
      if (error) reject(error);
      resolve(results);
    });
  });
}

/**
 * ============================================
 * USER PROFILE & ONBOARDING ENDPOINTS (5)
 * ============================================
 */

/**
 * 1. GET /api/users/:id/profile
 * Get user's complete profile with all new fields
 */
router.get('/users/:id/profile', verifyToken, async (req, res) => {
  try {
    const userId = req.params.id;

    // Verify user can only access their own profile (or admin can access any)
    if (req.user.userId !== parseInt(userId) && req.user.role !== 'admin') {
      return res.status(403).json({ success: false, message: 'Unauthorized' });
    }

    const result = await query(
      `SELECT user_id, name, email, height, weight, age, gender, fitness_level,
              workout_frequency_per_week, body_condition, target_body_type,
              available_workout_time, has_completed_onboarding,
              profile_completion_percentage, bmi, last_progress_update,
              body_fat_percentage, chest_measurement, waist_measurement,
              hip_measurement, arm_measurement, thigh_measurement,
              medical_limitations, expected_timeline_weeks, created_at, updated_at
       FROM users WHERE user_id = ?`,
      [userId]
    );

    if (result.length === 0) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    res.json({ success: true, data: result[0] });
  } catch (error) {
    console.error('Error fetching user profile:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * 2. PUT /api/users/:id/profile
 * Update user profile (height, weight, preferences, medical info, etc.)
 */
router.put('/users/:id/profile', verifyToken, async (req, res) => {
  try {
    const userId = req.params.id;

    // Verify authorization
    if (req.user.userId !== parseInt(userId) && req.user.role !== 'admin') {
      return res.status(403).json({ success: false, message: 'Unauthorized' });
    }

    const {
      height, weight, age, gender, fitness_level, workout_frequency_per_week,
      body_condition, target_body_type, workout_preference, available_workout_time,
      expected_timeline_weeks, medical_limitations, body_fat_percentage,
      chest_measurement, waist_measurement, hip_measurement,
      arm_measurement, thigh_measurement
    } = req.body;

    // Input validation
    if (height && (!validator.isFloat(height.toString()) || height <= 0)) {
      return res.status(400).json({ success: false, message: 'Invalid height' });
    }
    if (weight && (!validator.isFloat(weight.toString()) || weight <= 0)) {
      return res.status(400).json({ success: false, message: 'Invalid weight' });
    }

    // Build dynamic UPDATE query
    const fields = [];
    const values = [];

    if (height !== undefined) { fields.push('height = ?'); values.push(height); }
    if (weight !== undefined) { fields.push('weight = ?'); values.push(weight); }
    if (age !== undefined) { fields.push('age = ?'); values.push(age); }
    if (gender !== undefined) { fields.push('gender = ?'); values.push(gender); }
    if (fitness_level !== undefined) { fields.push('fitness_level = ?'); values.push(fitness_level); }
    if (workout_frequency_per_week !== undefined) { fields.push('workout_frequency_per_week = ?'); values.push(workout_frequency_per_week); }
    if (body_condition !== undefined) { fields.push('body_condition = ?'); values.push(body_condition); }
    if (target_body_type !== undefined) { fields.push('target_body_type = ?'); values.push(target_body_type); }
    if (workout_preference !== undefined) { fields.push('workout_preference = ?'); values.push(workout_preference); }
    if (available_workout_time !== undefined) { fields.push('available_workout_time = ?'); values.push(available_workout_time); }
    if (expected_timeline_weeks !== undefined) { fields.push('expected_timeline_weeks = ?'); values.push(expected_timeline_weeks); }
    if (medical_limitations !== undefined) { fields.push('medical_limitations = ?'); values.push(medical_limitations); }
    if (body_fat_percentage !== undefined) { fields.push('body_fat_percentage = ?'); values.push(body_fat_percentage); }
    if (chest_measurement !== undefined) { fields.push('chest_measurement = ?'); values.push(chest_measurement); }
    if (waist_measurement !== undefined) { fields.push('waist_measurement = ?'); values.push(waist_measurement); }
    if (hip_measurement !== undefined) { fields.push('hip_measurement = ?'); values.push(hip_measurement); }
    if (arm_measurement !== undefined) { fields.push('arm_measurement = ?'); values.push(arm_measurement); }
    if (thigh_measurement !== undefined) { fields.push('thigh_measurement = ?'); values.push(thigh_measurement); }

    if (fields.length === 0) {
      return res.status(400).json({ success: false, message: 'No fields to update' });
    }

    fields.push('updated_at = NOW()');
    values.push(userId);

    const updateQuery = `UPDATE users SET ${fields.join(', ')} WHERE user_id = ?`;
    await query(updateQuery, values);

    // Profile completion percentage is auto-updated via trigger
    res.json({ success: true, message: 'Profile updated successfully' });
  } catch (error) {
    console.error('Error updating user profile:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * 3. GET /api/users/:id/onboarding/progress
 * Get which onboarding steps user has completed
 */
router.get('/users/:id/onboarding/progress', verifyToken, async (req, res) => {
  try {
    const userId = req.params.id;

    const result = await query(
      `SELECT user_id, step_1_basic_info, step_2_physical_profile,
              step_3_fitness_profile, step_4_goals, step_5_preferences,
              step_6_medical, all_steps_completed, completion_date,
              created_at, updated_at
       FROM user_onboarding_progress WHERE user_id = ?`,
      [userId]
    );

    if (result.length === 0) {
      // Create onboarding record if doesn't exist
      await query(
        `INSERT INTO user_onboarding_progress (user_id) VALUES (?)`,
        [userId]
      );
      return res.json({ success: true, data: null, message: 'Onboarding record created' });
    }

    res.json({ success: true, data: result[0] });
  } catch (error) {
    console.error('Error fetching onboarding progress:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * 4. PUT /api/users/:id/onboarding/:step
 * Mark an onboarding step as complete
 */
router.put('/users/:id/onboarding/:step', verifyToken, async (req, res) => {
  try {
    const userId = req.params.id;
    const step = req.params.step;
    const data = req.body;

    // Validate step parameter
    const validSteps = ['step_1', 'step_2', 'step_3', 'step_4', 'step_5', 'step_6'];
    if (!validSteps.includes(step)) {
      return res.status(400).json({ success: false, message: 'Invalid step' });
    }

    // Update user profile with step data if provided
    if (data && Object.keys(data).length > 0) {
      const updateFields = [];
      const updateValues = [];

      for (const [key, value] of Object.entries(data)) {
        if (value !== undefined) {
          updateFields.push(`${key} = ?`);
          updateValues.push(value);
        }
      }

      if (updateFields.length > 0) {
        updateValues.push(userId);
        await query(
          `UPDATE users SET ${updateFields.join(', ')}, updated_at = NOW() WHERE user_id = ?`,
          updateValues
        );
      }
    }

    // Mark step as complete using stored procedure
    await query(
      `CALL sp_update_onboarding_step(?, ?)`,
      [userId, step]
    );

    res.json({ success: true, message: `${step} completed successfully` });
  } catch (error) {
    console.error('Error updating onboarding step:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * 5. GET /api/users/:id/profile/completion
 * Get user's profile completion percentage (0-100)
 */
router.get('/users/:id/profile/completion', verifyToken, async (req, res) => {
  try {
    const userId = req.params.id;

    const result = await query(
      `SELECT profile_completion_percentage FROM users WHERE user_id = ?`,
      [userId]
    );

    if (result.length === 0) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    res.json({
      success: true,
      data: {
        profile_completion_percentage: result[0].profile_completion_percentage || 0
      }
    });
  } catch (error) {
    console.error('Error fetching profile completion:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * ============================================
 * RECOMMENDATIONS ENDPOINTS (2)
 * ============================================
 */

/**
 * 6. GET /api/recommendations/workouts?limit=6
 * Get personalized workout recommendations
 */
router.get('/recommendations/workouts', verifyToken, async (req, res) => {
  try {
    const userId = req.user.userId;
    const limit = parseInt(req.query.limit) || 6;

    // Validate limit
    if (limit < 1 || limit > 20) {
      return res.status(400).json({ success: false, message: 'Limit must be between 1 and 20' });
    }

    const results = await query(
      `CALL sp_get_recommended_workouts(?, ?)`,
      [userId, limit]
    );

    res.json({ success: true, data: results[0] || [] });
  } catch (error) {
    console.error('Error fetching workout recommendations:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * 7. GET /api/recommendations/diets?limit=5
 * Get personalized diet recommendations
 */
router.get('/recommendations/diets', verifyToken, async (req, res) => {
  try {
    const userId = req.user.userId;
    const limit = parseInt(req.query.limit) || 5;

    // Validate limit
    if (limit < 1 || limit > 20) {
      return res.status(400).json({ success: false, message: 'Limit must be between 1 and 20' });
    }

    const results = await query(
      `CALL sp_get_recommended_diets(?, ?)`,
      [userId, limit]
    );

    res.json({ success: true, data: results[0] || [] });
  } catch (error) {
    console.error('Error fetching diet recommendations:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * ============================================
 * PROGRESS & ANALYTICS ENDPOINTS (4)
 * ============================================
 */

/**
 * 8. POST /api/progress/daily-log
 * Log daily tracking data (weight, calories, workouts, etc.)
 */
router.post('/progress/daily-log', verifyToken, async (req, res) => {
  try {
    const userId = req.user.userId;
    const {
      weight, body_fat_percentage, water_intake_liters, calories_consumed,
      calories_burned, workouts_completed, diet_plans_completed,
      mood, energy_level, sleep_hours, notes
    } = req.body;

    // Input validation
    if (!weight || !validator.isFloat(weight.toString())) {
      return res.status(400).json({ success: false, message: 'Valid weight is required' });
    }

    if (calories_consumed !== undefined && !validator.isInt(calories_consumed.toString())) {
      return res.status(400).json({ success: false, message: 'Calories consumed must be an integer' });
    }

    // Call stored procedure to log progress
    await query(
      `CALL sp_log_daily_progress(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        userId,
        weight,
        calories_consumed || 0,
        calories_burned || 0,
        water_intake_liters || 0,
        workouts_completed || 0,
        diet_plans_completed || 0,
        mood || 'Neutral',
        energy_level || 5,
        sleep_hours || 0,
        notes || ''
      ]
    );

    res.json({ success: true, message: 'Daily progress logged successfully' });
  } catch (error) {
    console.error('Error logging daily progress:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * 9. GET /api/progress/analytics
 * Get 7-day, 30-day, 90-day analytics
 */
router.get('/progress/analytics', verifyToken, async (req, res) => {
  try {
    const userId = req.user.userId;

    const results = await query(
      `CALL sp_get_user_progress_analytics(?)`,
      [userId]
    );

    // Format results with period names
    const analytics = (results[0] || []).map((row, index) => {
      const periods = ['Last 7 Days', 'Last 30 Days', 'Last 90 Days'];
      return {
        period: periods[index] || 'Period',
        ...row
      };
    });

    res.json({ success: true, data: analytics });
  } catch (error) {
    console.error('Error fetching progress analytics:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * 10. GET /api/progress/goal-progress
 * Get progress towards user's fitness goal (0-100%)
 */
router.get('/progress/goal-progress', verifyToken, async (req, res) => {
  try {
    const userId = req.user.userId;
    let progressPercentage = 0;

    await query(
      `CALL sp_calculate_goal_progress(?, @progress)`,
      [userId]
    );

    const result = await query(`SELECT @progress as progress`);
    progressPercentage = result[0]?.progress || 0;

    res.json({
      success: true,
      data: { progress_percentage: progressPercentage }
    });
  } catch (error) {
    console.error('Error calculating goal progress:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * 11. GET /api/progress/weight-trend?days=30
 * Get weight data for charting trends
 */
router.get('/progress/weight-trend', verifyToken, async (req, res) => {
  try {
    const userId = req.user.userId;
    const days = parseInt(req.query.days) || 30;

    // Validate days
    if (days < 1 || days > 365) {
      return res.status(400).json({ success: false, message: 'Days must be between 1 and 365' });
    }

    const results = await query(
      `SELECT progress_date as date, weight
       FROM daily_progress
       WHERE user_id = ? AND progress_date >= DATE_SUB(CURDATE(), INTERVAL ? DAY)
       ORDER BY progress_date ASC`,
      [userId, days]
    );

    res.json({ success: true, data: results || [] });
  } catch (error) {
    console.error('Error fetching weight trend:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * ============================================
 * NOTIFICATIONS ENDPOINTS (3)
 * ============================================
 */

/**
 * 12. GET /api/notifications?limit=10&unread_only=false
 * Get user's notifications
 */
router.get('/notifications', verifyToken, async (req, res) => {
  try {
    const userId = req.user.userId;
    const limit = parseInt(req.query.limit) || 10;
    const unreadOnly = req.query.unread_only === 'true';

    // Validate limit
    if (limit < 1 || limit > 100) {
      return res.status(400).json({ success: false, message: 'Limit must be between 1 and 100' });
    }

    let sql = `SELECT notification_id, notification_type, title, message,
                      action_url, is_read, created_at, expires_at
               FROM system_notifications WHERE user_id = ?`;
    const params = [userId];

    if (unreadOnly) {
      sql += ` AND is_read = FALSE`;
    }

    sql += ` AND (expires_at IS NULL OR expires_at > NOW())
             ORDER BY created_at DESC LIMIT ?`;
    params.push(limit);

    const results = await query(sql, params);

    res.json({ success: true, data: results || [] });
  } catch (error) {
    console.error('Error fetching notifications:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * 13. PUT /api/notifications/:id/read
 * Mark a notification as read
 */
router.put('/notifications/:id/read', verifyToken, async (req, res) => {
  try {
    const notificationId = req.params.id;
    const userId = req.user.userId;

    const result = await query(
      `UPDATE system_notifications SET is_read = TRUE
       WHERE notification_id = ? AND user_id = ?`,
      [notificationId, userId]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ success: false, message: 'Notification not found' });
    }

    res.json({ success: true, message: 'Notification marked as read' });
  } catch (error) {
    console.error('Error marking notification as read:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * 14. DELETE /api/notifications/:id
 * Delete a notification
 */
router.delete('/notifications/:id', verifyToken, async (req, res) => {
  try {
    const notificationId = req.params.id;
    const userId = req.user.userId;

    const result = await query(
      `DELETE FROM system_notifications
       WHERE notification_id = ? AND user_id = ?`,
      [notificationId, userId]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ success: false, message: 'Notification not found' });
    }

    res.json({ success: true, message: 'Notification deleted' });
  } catch (error) {
    console.error('Error deleting notification:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * ============================================
 * ADMIN ENDPOINTS (5)
 * ============================================
 */

/**
 * 15. POST /api/admin/exercises/:id/upload-video
 * Upload MP4 video to Cloudinary and save URL
 */
router.post('/admin/exercises/:id/upload-video', verifyToken, requireAdmin, async (req, res) => {
  try {
    const exerciseId = req.params.id;

    // Validate files
    if (!req.files || !req.files.video) {
      return res.status(400).json({ success: false, message: 'Video file is required' });
    }

    const videoFile = req.files.video;
    const thumbnailFile = req.files.thumbnail;

    // Validate file types
    if (!videoFile.mimetype.includes('video')) {
      return res.status(400).json({ success: false, message: 'Invalid video file format' });
    }

    if (thumbnailFile && !thumbnailFile.mimetype.includes('image')) {
      return res.status(400).json({ success: false, message: 'Invalid thumbnail file format' });
    }

    // Upload video to Cloudinary
    const videoResult = await cloudinary.uploader.upload(videoFile.tempFilePath, {
      resource_type: 'video',
      folder: 'clutch/exercises'
    });

    let thumbnailUrl = null;
    if (thumbnailFile) {
      const thumbnailResult = await cloudinary.uploader.upload(thumbnailFile.tempFilePath, {
        folder: 'clutch/thumbnails'
      });
      thumbnailUrl = thumbnailResult.secure_url;
    }

    // Save URLs to database
    await query(
      `UPDATE exercises
       SET video_url = ?, thumbnail_url = ?, updated_at = NOW()
       WHERE exercise_id = ?`,
      [videoResult.secure_url, thumbnailUrl, exerciseId]
    );

    // Log admin activity
    await query(
      `INSERT INTO admin_activity_log
       (admin_id, action_type, entity_type, entity_id, entity_name, changes, timestamp)
       VALUES (?, ?, ?, ?, ?, ?, NOW())`,
      [
        req.user.userId,
        'Upload',
        'Exercise Video',
        exerciseId,
        'Video Upload',
        JSON.stringify({ video_url: videoResult.secure_url, thumbnail_url: thumbnailUrl })
      ]
    );

    res.json({
      success: true,
      data: {
        video_url: videoResult.secure_url,
        thumbnail_url: thumbnailUrl,
        video_id: videoResult.public_id
      }
    });
  } catch (error) {
    console.error('Error uploading exercise video:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * 16. POST /api/admin/meals
 * Create new meal in database
 */
router.post('/admin/meals', verifyToken, requireAdmin, async (req, res) => {
  try {
    const {
      meal_name, meal_type, description, calories, protein_grams,
      carbs_grams, fats_grams, ingredients, prep_time_minutes,
      difficulty, cuisine_type, is_vegetarian, is_vegan
    } = req.body;

    // Input validation
    if (!meal_name || !meal_type) {
      return res.status(400).json({ success: false, message: 'Meal name and type are required' });
    }

    if (!['Breakfast', 'Lunch', 'Dinner', 'Snack', 'Pre-Workout', 'Post-Workout'].includes(meal_type)) {
      return res.status(400).json({ success: false, message: 'Invalid meal type' });
    }

    const result = await query(
      `INSERT INTO meals
       (meal_name, meal_type, description, calories, protein_grams, carbs_grams,
        fats_grams, ingredients, prep_time_minutes, difficulty, cuisine_type,
        is_vegetarian, is_vegan, created_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())`,
      [
        meal_name, meal_type, description, calories, protein_grams,
        carbs_grams, fats_grams, ingredients, prep_time_minutes,
        difficulty || 'Medium', cuisine_type || 'General',
        is_vegetarian || false, is_vegan || false
      ]
    );

    // Log admin activity
    await query(
      `INSERT INTO admin_activity_log
       (admin_id, action_type, entity_type, entity_id, entity_name, changes, timestamp)
       VALUES (?, ?, ?, ?, ?, ?, NOW())`,
      [req.user.userId, 'Create', 'Meal', result.insertId, meal_name, JSON.stringify(req.body)]
    );

    res.json({
      success: true,
      message: 'Meal created successfully',
      data: { meal_id: result.insertId }
    });
  } catch (error) {
    console.error('Error creating meal:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * 17. POST /api/admin/diet-plans
 * Create new diet plan
 */
router.post('/admin/diet-plans', verifyToken, requireAdmin, async (req, res) => {
  try {
    const {
      goal_id, diet_name, description, daily_calories, protein_grams,
      carbs_grams, fats_grams, meal_count, difficulty, diet_type,
      duration_days, video_url
    } = req.body;

    // Input validation
    if (!goal_id || !diet_name || !daily_calories) {
      return res.status(400).json({
        success: false,
        message: 'Goal ID, diet name, and daily calories are required'
      });
    }

    const result = await query(
      `INSERT INTO diet_plans
       (goal_id, diet_name, description, daily_calories, protein_grams,
        carbs_grams, fats_grams, meal_count, difficulty, diet_type,
        duration_days, video_url, created_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())`,
      [
        goal_id, diet_name, description, daily_calories, protein_grams,
        carbs_grams, fats_grams, meal_count || 3, difficulty || 'Medium',
        diet_type || 'Balanced', duration_days || 30, video_url || null
      ]
    );

    // Log admin activity
    await query(
      `INSERT INTO admin_activity_log
       (admin_id, action_type, entity_type, entity_id, entity_name, changes, timestamp)
       VALUES (?, ?, ?, ?, ?, ?, NOW())`,
      [req.user.userId, 'Create', 'Diet Plan', result.insertId, diet_name, JSON.stringify(req.body)]
    );

    res.json({
      success: true,
      message: 'Diet plan created successfully',
      data: { diet_plan_id: result.insertId }
    });
  } catch (error) {
    console.error('Error creating diet plan:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * 18. POST /api/admin/workout-types
 * Create new workout type/category
 */
router.post('/admin/workout-types', verifyToken, requireAdmin, async (req, res) => {
  try {
    const {
      type_name, description, icon_name, color_code, is_active
    } = req.body;

    // Input validation
    if (!type_name) {
      return res.status(400).json({ success: false, message: 'Type name is required' });
    }

    const result = await query(
      `INSERT INTO workout_types
       (type_name, description, icon_name, color_code, is_active, created_at)
       VALUES (?, ?, ?, ?, ?, NOW())`,
      [
        type_name,
        description || '',
        icon_name || 'dumbbell',
        color_code || '#6366F1',
        is_active !== false
      ]
    );

    // Log admin activity
    await query(
      `INSERT INTO admin_activity_log
       (admin_id, action_type, entity_type, entity_id, entity_name, changes, timestamp)
       VALUES (?, ?, ?, ?, ?, ?, NOW())`,
      [req.user.userId, 'Create', 'Workout Type', result.insertId, type_name, JSON.stringify(req.body)]
    );

    res.json({
      success: true,
      message: 'Workout type created successfully',
      data: { workout_type_id: result.insertId }
    });
  } catch (error) {
    console.error('Error creating workout type:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * 19. GET /api/admin/activity-log?limit=50&entity_type=Workout
 * View all admin changes
 */
router.get('/admin/activity-log', verifyToken, requireAdmin, async (req, res) => {
  try {
    const limit = parseInt(req.query.limit) || 50;
    const entityType = req.query.entity_type;
    const actionType = req.query.action_type;

    // Validate limit
    if (limit < 1 || limit > 500) {
      return res.status(400).json({ success: false, message: 'Limit must be between 1 and 500' });
    }

    let sql = `SELECT log_id, admin_id, action_type, entity_type, entity_id,
                      entity_name, changes, ip_address, timestamp
               FROM admin_activity_log WHERE 1=1`;
    const params = [];

    if (entityType) {
      sql += ` AND entity_type = ?`;
      params.push(entityType);
    }

    if (actionType) {
      sql += ` AND action_type = ?`;
      params.push(actionType);
    }

    sql += ` ORDER BY timestamp DESC LIMIT ?`;
    params.push(limit);

    const results = await query(sql, params);

    res.json({
      success: true,
      data: results || [],
      total: results.length,
      limit
    });
  } catch (error) {
    console.error('Error fetching activity log:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * ============================================
 * ERROR HANDLER MIDDLEWARE
 * ============================================
 */

router.use((err, req, res, next) => {
  console.error('API Error:', err);
  res.status(500).json({
    success: false,
    message: process.env.NODE_ENV === 'production'
      ? 'Internal server error'
      : err.message
  });
});

module.exports = router;
