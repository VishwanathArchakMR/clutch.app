// ============================================================
// Progress Routes – Real database implementation
// Tracks daily weight, calories, water, workouts, streaks
// ============================================================

const express = require('express');
const router  = express.Router();
const { query, callProcedure } = require('../config/database');

// ─────────────────────────────────────────────────────────────
// POST /api/progress
// Log today's progress entry (upsert – one entry per user per day)
// ─────────────────────────────────────────────────────────────
router.post('/', async (req, res) => {
  try {
    const userId = req.user.userId;
    const {
      weight,
      body_fat_percentage,
      calories_burned,
      water_intake_liters,
      workout_completed,
      workout_duration_minutes,
      notes,
      date_logged
    } = req.body;

    const logDate = date_logged || new Date().toISOString().split('T')[0];

    const sql = `
      INSERT INTO progress
        (user_id, weight, body_fat_percentage, calories_burned,
         water_intake_liters, workout_completed, workout_duration_minutes, notes, date_logged)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON DUPLICATE KEY UPDATE
        weight                  = COALESCE(VALUES(weight), weight),
        body_fat_percentage     = COALESCE(VALUES(body_fat_percentage), body_fat_percentage),
        calories_burned         = COALESCE(VALUES(calories_burned), calories_burned),
        water_intake_liters     = COALESCE(VALUES(water_intake_liters), water_intake_liters),
        workout_completed       = COALESCE(VALUES(workout_completed), workout_completed),
        workout_duration_minutes= COALESCE(VALUES(workout_duration_minutes), workout_duration_minutes),
        notes                   = COALESCE(VALUES(notes), notes)
    `;

    await query(sql, [
      userId, weight || null, body_fat_percentage || null, calories_burned || null,
      water_intake_liters || null, workout_completed || false,
      workout_duration_minutes || null, notes || null, logDate
    ]);

    // Update user's weight in users table if provided
    if (weight) {
      await query('UPDATE users SET weight = ?, updated_at = NOW() WHERE user_id = ?', [weight, userId]);
    }

    return res.status(201).json({ success: true, message: 'Progress logged successfully', data: { date_logged: logDate } });
  } catch (error) {
    console.error('Log progress error:', error);
    return res.status(500).json({ success: false, message: 'Failed to log progress', error: error.message });
  }
});

// ─────────────────────────────────────────────────────────────
// GET /api/progress
// Full progress history with optional days filter
// ─────────────────────────────────────────────────────────────
router.get('/', async (req, res) => {
  try {
    const userId = req.user.userId;
    const days   = parseInt(req.query.days) || 30;
    const limit  = Math.min(parseInt(req.query.limit) || 100, 365);

    const rows = await query(`
      SELECT
        progress_id, date_logged, weight, body_fat_percentage,
        calories_burned, water_intake_liters, workout_completed,
        workout_duration_minutes, notes, created_at
      FROM progress
      WHERE user_id = ?
        AND date_logged >= DATE_SUB(CURDATE(), INTERVAL ? DAY)
      ORDER BY date_logged ASC
      LIMIT ?
    `, [userId, days, limit]);

    return res.json({ success: true, data: rows });
  } catch (error) {
    console.error('Get progress error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch progress', error: error.message });
  }
});

// ─────────────────────────────────────────────────────────────
// GET /api/progress/summary
// Aggregated stats for the last N days (calls stored procedure)
// ─────────────────────────────────────────────────────────────
router.get('/summary', async (req, res) => {
  try {
    const userId = req.user.userId;
    const days   = parseInt(req.query.days) || 30;

    // Try stored procedure first, fall back to inline query
    let summary = null;
    try {
      const procResult = await callProcedure('calculate_progress_summary', [userId, days]);
      summary = procResult && procResult[0] ? procResult[0] : null;
    } catch (e) { /* fall through */ }

    if (!summary) {
      const rows = await query(`
        SELECT
          COUNT(DISTINCT date_logged)                         AS days_logged,
          ROUND(AVG(weight), 1)                              AS avg_weight,
          MIN(weight)                                        AS min_weight,
          MAX(weight)                                        AS max_weight,
          ROUND(SUM(calories_burned), 0)                     AS total_calories_burned,
          ROUND(AVG(calories_burned), 0)                     AS avg_daily_calories,
          ROUND(AVG(water_intake_liters), 1)                 AS avg_water_intake,
          SUM(CASE WHEN workout_completed = 1 THEN 1 ELSE 0 END) AS workout_days,
          ROUND(AVG(workout_duration_minutes), 0)            AS avg_workout_duration,
          (SELECT weight FROM progress p2
             WHERE p2.user_id = ? ORDER BY date_logged ASC  LIMIT 1) AS start_weight,
          (SELECT weight FROM progress p3
             WHERE p3.user_id = ? ORDER BY date_logged DESC LIMIT 1) AS latest_weight
        FROM progress p
        WHERE user_id = ?
          AND date_logged >= DATE_SUB(CURDATE(), INTERVAL ? DAY)
      `, [userId, userId, userId, days]);

      const r = rows[0] || {};

      summary = {
        days_logged:          r.days_logged || 0,
        avg_weight:           r.avg_weight  || 0,
        total_calories_burned:r.total_calories_burned || 0,
        avg_daily_calories:   r.avg_daily_calories || 0,
        avg_water_intake:     r.avg_water_intake || 0,
        workout_days:         r.workout_days || 0,
        avg_workout_duration: r.avg_workout_duration || 0,
        start_weight:         r.start_weight  || null,
        latest_weight:        r.latest_weight || null,
        total_weight_lost:    r.start_weight && r.latest_weight
                                ? Math.max(0, Math.round((r.start_weight - r.latest_weight) * 10) / 10)
                                : 0,
        consistency_percent:  r.days_logged && days
                                ? Math.round((r.days_logged / days) * 100)
                                : 0
      };
    }

    // Workout stats from workout_history (graceful if table missing)
    let workoutRows = [{}];
    try {
      workoutRows = await query(`
        SELECT
          COUNT(*)                                               AS total_workouts,
          SUM(CASE WHEN status='Completed' THEN 1 ELSE 0 END)   AS completed_workouts,
          ROUND(AVG(actual_duration_minutes), 0)                 AS avg_duration,
          ROUND(SUM(actual_calories_burned), 0)                  AS total_calories,
          ROUND(AVG(rating), 1)                                  AS avg_rating
        FROM workout_history
        WHERE user_id = ?
          AND created_at >= DATE_SUB(NOW(), INTERVAL ? DAY)
      `, [userId, days]);
    } catch (e) { workoutRows = [{}]; }

    const wStats = workoutRows[0] || {};

    return res.json({
      success: true,
      data: {
        ...summary,
        total_workouts:      wStats.total_workouts    || 0,
        completed_workouts:  wStats.completed_workouts || 0,
        avg_workout_duration:wStats.avg_duration       || summary.avg_workout_duration || 0,
        total_workout_calories: wStats.total_calories  || 0,
        avg_workout_rating:  wStats.avg_rating         || 0
      }
    });
  } catch (error) {
    console.error('Progress summary error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch progress summary', error: error.message });
  }
});

// ─────────────────────────────────────────────────────────────
// GET /api/progress/weight-trend
// Returns daily weight entries for charting
// ─────────────────────────────────────────────────────────────
router.get('/weight-trend', async (req, res) => {
  try {
    const userId = req.user.userId;
    const days   = parseInt(req.query.days) || 30;

    const rows = await query(`
      SELECT
        date_logged                                    AS date,
        weight,
        body_fat_percentage,
        calories_burned                                AS calories,
        water_intake_liters                            AS water
      FROM progress
      WHERE user_id = ? AND weight IS NOT NULL
        AND date_logged >= DATE_SUB(CURDATE(), INTERVAL ? DAY)
      ORDER BY date_logged ASC
    `, [userId, days]);

    return res.json({ success: true, data: rows });
  } catch (error) {
    console.error('Weight trend error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch weight trend', error: error.message });
  }
});

// ─────────────────────────────────────────────────────────────
// GET /api/progress/workout-stats
// Weekly workout completion data for bar chart
// ─────────────────────────────────────────────────────────────
router.get('/workout-stats', async (req, res) => {
  try {
    const userId = req.user.userId;
    const days   = parseInt(req.query.days) || 7;

    try {
      const rows = await query(`
        SELECT
          DATE(completed_at)                             AS date,
          LEFT(DAYNAME(completed_at), 3)                 AS name,
          COUNT(*)                                       AS workout_count,
          SUM(CASE WHEN status='Completed' THEN 1 ELSE 0 END) AS completed,
          ROUND(AVG(actual_duration_minutes), 0)         AS avg_duration,
          ROUND(SUM(actual_calories_burned), 0)          AS total_calories
        FROM workout_history
        WHERE user_id = ?
          AND completed_at >= DATE_SUB(NOW(), INTERVAL ? DAY)
        GROUP BY DATE(completed_at), DAYNAME(completed_at)
        ORDER BY DATE(completed_at) ASC
      `, [userId, days]);
      return res.json({ success: true, data: rows });
    } catch (e) {
      // workout_history table may not exist yet
      return res.json({ success: true, data: [] });
    }
  } catch (error) {
    return res.json({ success: true, data: [] });
  }
});

// ─────────────────────────────────────────────────────────────
// GET /api/progress/streak
// Current and longest streak
// ─────────────────────────────────────────────────────────────
router.get('/streak', async (req, res) => {
  try {
    const userId = req.user.userId;
    try {
      const rows = await query(
        'SELECT current_streak, longest_streak FROM users WHERE user_id = ?',
        [userId]
      );
      return res.json({ success: true, data: rows[0] || { current_streak: 0, longest_streak: 0 } });
    } catch (e) {
      // current_streak / longest_streak columns don't exist yet — return safe defaults
      return res.json({ success: true, data: { current_streak: 0, longest_streak: 0 } });
    }
  } catch (error) {
    return res.json({ success: true, data: { current_streak: 0, longest_streak: 0 } });
  }
});

// ─────────────────────────────────────────────────────────────
// POST /api/progress/log-workout
// Log a completed workout session
// ─────────────────────────────────────────────────────────────
router.post('/log-workout', async (req, res) => {
  try {
    const userId = req.user.userId;
    const {
      workout_id, status = 'Completed',
      actual_duration_minutes, actual_calories_burned,
      difficulty_felt, rating, notes
    } = req.body;

    if (!workout_id) return res.status(400).json({ success: false, message: 'workout_id required' });

    const result = await query(`
      INSERT INTO workout_history
        (user_id, workout_id, status, actual_duration_minutes,
         actual_calories_burned, difficulty_felt, rating, notes, completed_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())
    `, [
      userId, workout_id, status,
      actual_duration_minutes || null, actual_calories_burned || null,
      difficulty_felt || null, rating || null, notes || null
    ]);

    // Also mark today's progress as workout_completed
    const today = new Date().toISOString().split('T')[0];
    await query(`
      INSERT INTO progress (user_id, workout_completed, workout_duration_minutes, date_logged)
      VALUES (?, TRUE, ?, ?)
      ON DUPLICATE KEY UPDATE
        workout_completed        = TRUE,
        workout_duration_minutes = COALESCE(VALUES(workout_duration_minutes), workout_duration_minutes)
    `, [userId, actual_duration_minutes || null, today]);

    // Trigger streak update via stored procedure if available
    try { await callProcedure('update_streak', [userId]); } catch (e) {}

    return res.status(201).json({
      success: true,
      message: 'Workout logged successfully',
      data: { history_id: result.insertId }
    });
  } catch (error) {
    console.error('Log workout error:', error);
    return res.status(500).json({ success: false, message: 'Failed to log workout', error: error.message });
  }
});

// ─────────────────────────────────────────────────────────────
// GET /api/progress/workout-history
// Recent workout history with workout names
// ─────────────────────────────────────────────────────────────
router.get('/workout-history', async (req, res) => {
  try {
    const userId = req.user.userId;
    const limit  = Math.min(parseInt(req.query.limit) || 10, 100);

    const rows = await query(`
      SELECT
        wh.history_id, wh.workout_id, wh.status,
        wh.actual_duration_minutes, wh.actual_calories_burned,
        wh.difficulty_felt, wh.rating, wh.notes,
        DATE(wh.completed_at)  AS date,
        wh.completed_at,
        w.workout_name, w.difficulty, w.estimated_calories,
        g.goal_name
      FROM workout_history wh
      JOIN workouts w  ON wh.workout_id = w.workout_id
      LEFT JOIN goals g ON w.goal_id = g.goal_id
      WHERE wh.user_id = ?
      ORDER BY wh.completed_at DESC
      LIMIT ?
    `, [userId, limit]);

    return res.json({ success: true, data: rows });
  } catch (error) {
    console.error('Workout history error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch workout history', error: error.message });
  }
});

module.exports = router;
