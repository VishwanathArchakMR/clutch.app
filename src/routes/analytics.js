// ============================================================
// Analytics Routes – Real database data
// Powers the user analytics dashboard with actual DB queries
// ============================================================

const express = require('express');
const router  = express.Router();
const { query } = require('../config/database');

// ─────────────────────────────────────────────────────────────
// GET /api/analytics/dashboard
// Full user analytics summary – used by Analytics page
// ─────────────────────────────────────────────────────────────
router.get('/dashboard', async (req, res) => {
  try {
    const userId = req.user.userId;
    const days   = parseInt(req.query.days) || 30;

    // 1. User profile + streak (defensive — falls back if new columns missing)
    let userRow = {};
    try {
      const rows = await query(`
        SELECT
          u.name, u.weight, u.height, u.fitness_level,
          u.current_streak, u.longest_streak, u.profile_score,
          ROUND(u.weight / POWER(u.height/100, 2), 1)  AS bmi,
          g.goal_name, g.category AS goal_category,
          up.diet_type, up.intensity_pref, up.hydration_goal_liters
        FROM users u
        LEFT JOIN user_goals ug       ON u.user_id = ug.user_id AND ug.status = 'Active'
        LEFT JOIN goals g             ON ug.goal_id = g.goal_id
        LEFT JOIN user_preferences up ON u.user_id = up.user_id
        WHERE u.user_id = ?
        LIMIT 1
      `, [userId]);
      userRow = rows[0] || {};
    } catch (e) {
      // Fallback without new columns or user_preferences
      try {
        const rows = await query(`
          SELECT u.name, u.weight, u.height, u.fitness_level,
            0 AS current_streak, 0 AS longest_streak, 0 AS profile_score,
            ROUND(u.weight / POWER(u.height/100, 2), 1) AS bmi,
            g.goal_name, g.category AS goal_category
          FROM users u
          LEFT JOIN user_goals ug ON u.user_id = ug.user_id AND ug.status = 'Active'
          LEFT JOIN goals g       ON ug.goal_id = g.goal_id
          WHERE u.user_id = ? LIMIT 1
        `, [userId]);
        userRow = rows[0] || {};
      } catch (e2) {
        const rows = await query('SELECT name, weight, height, fitness_level FROM users WHERE user_id = ?', [userId]);
        userRow = rows[0] || {};
      }
    }

    // 2. Weight progress
    const weightTrend = await query(`
      SELECT date_logged AS date, weight, calories_burned AS calories,
             water_intake_liters AS water, body_fat_percentage AS body_fat
      FROM progress
      WHERE user_id = ? AND weight IS NOT NULL
        AND date_logged >= DATE_SUB(CURDATE(), INTERVAL ? DAY)
      ORDER BY date_logged ASC
    `, [userId, days]);

    // 3. Workout consistency
    let workoutActivity = [];
    try {
      workoutActivity = await query(`
        SELECT
          LEFT(DAYNAME(completed_at), 3)          AS name,
          DATE(completed_at)                       AS date,
          SUM(CASE WHEN status='Completed' THEN 1 ELSE 0 END) AS completed,
          COUNT(*)                                 AS planned,
          ROUND(AVG(actual_duration_minutes), 0)   AS avg_duration,
          ROUND(SUM(actual_calories_burned), 0)    AS total_calories
        FROM workout_history
        WHERE user_id = ?
          AND completed_at >= DATE_SUB(NOW(), INTERVAL ? DAY)
        GROUP BY DATE(completed_at), DAYNAME(completed_at)
        ORDER BY DATE(completed_at) ASC
      `, [userId, days]);
    } catch (e) { workoutActivity = []; }

    // 4. Workout totals
    let workoutTotals = {};
    try {
      const rows = await query(`
        SELECT
          COUNT(*)                                              AS total_sessions,
          SUM(CASE WHEN status='Completed' THEN 1 ELSE 0 END)  AS completed_sessions,
          ROUND(AVG(actual_duration_minutes), 0)               AS avg_duration,
          ROUND(SUM(actual_calories_burned), 0)                AS total_calories_burned,
          ROUND(AVG(rating), 1)                                AS avg_rating,
          MAX(DATE(completed_at))                              AS last_workout_date
        FROM workout_history
        WHERE user_id = ?
          AND created_at >= DATE_SUB(NOW(), INTERVAL ? DAY)
      `, [userId, days]);
      workoutTotals = rows[0] || {};
    } catch (e) { workoutTotals = {}; }

    // 5. Progress totals
    let progressTotals = {};
    try {
      const rows = await query(`
        SELECT
          COUNT(DISTINCT date_logged)                           AS days_logged,
          ROUND(AVG(water_intake_liters), 1)                   AS avg_water,
          ROUND(SUM(calories_burned), 0)                       AS total_calories_burned,
          (SELECT weight FROM progress WHERE user_id = ? ORDER BY date_logged ASC  LIMIT 1) AS start_weight,
          (SELECT weight FROM progress WHERE user_id = ? ORDER BY date_logged DESC LIMIT 1) AS latest_weight
        FROM progress
        WHERE user_id = ?
          AND date_logged >= DATE_SUB(CURDATE(), INTERVAL ? DAY)
      `, [userId, userId, userId, days]);
      progressTotals = rows[0] || {};
    } catch (e) { progressTotals = {}; }

    // 6. Muscle group breakdown
    let muscleBreakdown = [];
    try {
      muscleBreakdown = await query(`
        SELECT
          e.muscle_group                                         AS name,
          COUNT(DISTINCT wh.history_id)                          AS sessions,
          SUM(CASE WHEN wh.status='Completed' THEN 1 ELSE 0 END) AS completed
        FROM workout_history wh
        JOIN workouts w           ON wh.workout_id  = w.workout_id
        JOIN workout_exercises we ON w.workout_id   = we.workout_id
        JOIN exercises e          ON we.exercise_id = e.exercise_id
        WHERE wh.user_id = ?
          AND wh.created_at >= DATE_SUB(NOW(), INTERVAL ? DAY)
        GROUP BY e.muscle_group
        ORDER BY sessions DESC
        LIMIT 6
      `, [userId, days]);
    } catch (e) { muscleBreakdown = []; }

    // 7. Recommended diet macros (from diet recommendations)
    let macroRow = null;
    try {
      const rows = await query(`
        SELECT dp.protein_grams, dp.carbs_grams, dp.fats_grams, dp.daily_calories
        FROM recommendations r
        JOIN diet_plans dp ON r.diet_id = dp.diet_id
        WHERE r.user_id = ? AND r.recommendation_type = 'Diet'
          AND (r.expires_at IS NULL OR r.expires_at > NOW())
        ORDER BY r.recommendation_score DESC
        LIMIT 1
      `, [userId]);
      macroRow = rows[0] || null;
    } catch (e) { macroRow = null; }

    const weightChange = progressTotals.start_weight && progressTotals.latest_weight
      ? Math.round((progressTotals.start_weight - progressTotals.latest_weight) * 10) / 10
      : 0;

    const completionRate = workoutTotals.total_sessions > 0
      ? Math.round((workoutTotals.completed_sessions / workoutTotals.total_sessions) * 100)
      : 0;

    return res.json({
      success: true,
      data: {
        user:            userRow || {},
        weight_trend:    weightTrend,
        workout_activity:workoutActivity,
        muscle_breakdown:muscleBreakdown,
        summary: {
          weight_change:        weightChange,
          start_weight:         progressTotals.start_weight  || null,
          latest_weight:        progressTotals.latest_weight || null,
          total_workouts:       workoutTotals.total_sessions || 0,
          completed_workouts:   workoutTotals.completed_sessions || 0,
          completion_rate:      completionRate,
          avg_workout_duration: workoutTotals.avg_duration || 0,
          total_calories_burned:workoutTotals.total_calories_burned || 0,
          avg_rating:           workoutTotals.avg_rating || 0,
          days_logged:          progressTotals.days_logged || 0,
          avg_water:            progressTotals.avg_water || 0,
          current_streak:       userRow?.current_streak || 0,
          longest_streak:       userRow?.longest_streak || 0,
          last_workout_date:    workoutTotals.last_workout_date || null
        },
        macros: macroRow ? {
          protein: Math.round(macroRow.protein_grams),
          carbs:   Math.round(macroRow.carbs_grams),
          fats:    Math.round(macroRow.fats_grams),
          calories:Math.round(macroRow.daily_calories)
        } : null
      }
    });
  } catch (error) {
    console.error('Analytics dashboard error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch analytics', error: error.message });
  }
});

// ─────────────────────────────────────────────────────────────
// GET /api/analytics/leaderboard
// Top users by various metrics (public stats only)
// ─────────────────────────────────────────────────────────────
router.get('/leaderboard', async (req, res) => {
  try {
    const metric = req.query.metric || 'streak';
    const limit  = Math.min(parseInt(req.query.limit) || 10, 50);

    let orderBy = 'completed_workouts DESC';
    if (metric === 'workouts')  orderBy = 'completed_workouts DESC';
    if (metric === 'calories')  orderBy = 'total_calories DESC';
    if (metric === 'progress')  orderBy = 'days_logged DESC';

    const rows = await query(`
      SELECT
        u.name,
        u.fitness_level,
        0 AS current_streak,
        g.goal_name,
        COUNT(DISTINCT CASE WHEN wh.status='Completed' THEN wh.history_id END) AS completed_workouts,
        ROUND(SUM(wh.actual_calories_burned), 0)                                AS total_calories,
        COUNT(DISTINCT p.date_logged)                                           AS days_logged,
        ROUND(AVG(wh.rating), 1)                                                AS avg_rating
      FROM users u
      LEFT JOIN user_goals ug  ON u.user_id = ug.user_id AND ug.status = 'Active'
      LEFT JOIN goals g         ON ug.goal_id = g.goal_id
      LEFT JOIN workout_history wh ON u.user_id = wh.user_id
      LEFT JOIN progress p     ON u.user_id = p.user_id
      WHERE u.is_active = TRUE AND u.is_admin = FALSE
      GROUP BY u.user_id, g.goal_name
      ORDER BY ${orderBy}
      LIMIT ?
    `, [limit]);

    return res.json({ success: true, data: rows });
  } catch (error) {
    console.error('Leaderboard error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch leaderboard', error: error.message });
  }
});

// ─────────────────────────────────────────────────────────────
// GET /api/analytics/user-activity
// Simplified activity summary (used by some widgets)
// ─────────────────────────────────────────────────────────────
router.get('/user-activity', async (req, res) => {
  try {
    const userId = req.user.userId;
    const days   = parseInt(req.query.days) || 7;

    const activity = await query(`
      SELECT
        DATE(completed_at)                                    AS date,
        LEFT(DAYNAME(completed_at), 3)                        AS day_name,
        COUNT(*)                                              AS total,
        SUM(CASE WHEN status='Completed' THEN 1 ELSE 0 END)  AS completed,
        ROUND(SUM(actual_calories_burned), 0)                 AS calories
      FROM workout_history
      WHERE user_id = ?
        AND completed_at >= DATE_SUB(NOW(), INTERVAL ? DAY)
      GROUP BY DATE(completed_at)
      ORDER BY DATE(completed_at) ASC
    `, [userId, days]);

    return res.json({ success: true, data: activity });
  } catch (error) {
    console.error('User activity error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch user activity', error: error.message });
  }
});

module.exports = router;
