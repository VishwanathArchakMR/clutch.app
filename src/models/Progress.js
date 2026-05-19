// ============================================================
// Progress Model - Database Operations
// ============================================================

const db = require('../config/database');

class Progress {
  /**
   * Log Progress Entry
   */
  static async logProgress(userId, progressData) {
    const {
      weight, body_fat_percentage, calories_burned,
      water_intake_liters, workout_completed, workout_duration_minutes, notes
    } = progressData;

    const sql = `
      INSERT INTO progress (
        user_id, weight, body_fat_percentage, calories_burned,
        water_intake_liters, workout_completed, workout_duration_minutes, notes, date_logged
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, CURDATE())
      ON DUPLICATE KEY UPDATE
        weight = VALUES(weight),
        body_fat_percentage = VALUES(body_fat_percentage),
        calories_burned = VALUES(calories_burned),
        water_intake_liters = VALUES(water_intake_liters),
        workout_completed = VALUES(workout_completed),
        workout_duration_minutes = VALUES(workout_duration_minutes),
        notes = VALUES(notes)
    `;

    const result = await db.query(sql, [
      userId, weight, body_fat_percentage, calories_burned,
      water_intake_liters, workout_completed, workout_duration_minutes, notes
    ]);

    return result;
  }

  /**
   * Get Progress by User
   */
  static async getByUser(userId, limit = 100, offset = 0) {
    const sql = `
      SELECT * FROM progress
      WHERE user_id = ?
      ORDER BY date_logged DESC
      LIMIT ? OFFSET ?
    `;

    return await db.query(sql, [userId, limit, offset]);
  }

  /**
   * Get Progress Summary
   */
  static async getProgressSummary(userId, days = 30) {
    const sql = `
      SELECT
        p.user_id,
        COUNT(*) AS days_logged,
        ROUND(AVG(p.weight), 2) AS avg_weight,
        MIN(p.weight) AS min_weight,
        MAX(p.weight) AS max_weight,
        (SELECT weight FROM progress WHERE user_id = ? ORDER BY date_logged DESC LIMIT 1) AS current_weight,
        (SELECT weight FROM progress WHERE user_id = ? AND date_logged >= DATE_SUB(CURDATE(), INTERVAL ? DAY) ORDER BY date_logged ASC LIMIT 1) AS start_weight,
        ROUND(SUM(p.calories_burned), 0) AS total_calories_burned,
        ROUND(AVG(p.calories_burned), 0) AS avg_daily_calories,
        SUM(CASE WHEN p.workout_completed THEN 1 ELSE 0 END) AS workouts_logged,
        ROUND(AVG(p.water_intake_liters), 2) AS avg_water_intake,
        ROUND(AVG(p.body_fat_percentage), 2) AS avg_body_fat
      FROM progress p
      WHERE p.user_id = ? AND p.date_logged >= DATE_SUB(CURDATE(), INTERVAL ? DAY)
      GROUP BY p.user_id
    `;

    const results = await db.query(sql, [userId, userId, days, userId, days]);
    return results.length > 0 ? results[0] : null;
  }

  /**
   * Get Progress for Date Range
   */
  static async getRange(userId, startDate, endDate) {
    const sql = `
      SELECT * FROM progress
      WHERE user_id = ? AND date_logged BETWEEN ? AND ?
      ORDER BY date_logged ASC
    `;

    return await db.query(sql, [userId, startDate, endDate]);
  }

  /**
   * Get Latest Progress Entry
   */
  static async getLatest(userId) {
    const sql = `
      SELECT * FROM progress
      WHERE user_id = ?
      ORDER BY date_logged DESC
      LIMIT 1
    `;

    const results = await db.query(sql, [userId]);
    return results.length > 0 ? results[0] : null;
  }

  /**
   * Get Weight Trend (Week/Month/Year)
   */
  static async getWeightTrend(userId, period = '7') {
    const periodMap = {
      '7': 7,
      '30': 30,
      '90': 90,
      '365': 365
    };

    const days = periodMap[period] || 7;

    const sql = `
      SELECT
        DATE(date_logged) AS date,
        weight,
        ROUND(AVG(weight) OVER (ORDER BY date_logged ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2) AS moving_avg,
        LAG(weight) OVER (ORDER BY date_logged) AS previous_weight,
        ROUND(weight - LAG(weight) OVER (ORDER BY date_logged), 2) AS daily_change,
        calories_burned,
        water_intake_liters,
        workout_completed
      FROM progress
      WHERE user_id = ? AND date_logged >= DATE_SUB(CURDATE(), INTERVAL ? DAY)
      ORDER BY date_logged ASC
    `;

    return await db.query(sql, [userId, days]);
  }

  /**
   * Get Calorie Burn Analytics
   */
  static async getCalorieAnalytics(userId, days = 30) {
    const sql = `
      SELECT
        DATE(date_logged) AS date,
        calories_burned,
        workout_completed,
        SUM(calories_burned) OVER (
          ORDER BY date_logged
          ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
        ) AS rolling_30d_total,
        AVG(calories_burned) OVER (
          ORDER BY date_logged
          ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ) AS moving_7d_avg
      FROM progress
      WHERE user_id = ? AND date_logged >= DATE_SUB(CURDATE(), INTERVAL ? DAY)
      ORDER BY date_logged ASC
    `;

    return await db.query(sql, [userId, days]);
  }

  /**
   * Get Hydration Analytics
   */
  static async getHydrationAnalytics(userId, days = 30) {
    const sql = `
      SELECT
        DATE(date_logged) AS date,
        water_intake_liters,
        AVG(water_intake_liters) OVER (
          ORDER BY date_logged
          ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ) AS moving_avg
      FROM progress
      WHERE user_id = ? AND date_logged >= DATE_SUB(CURDATE(), INTERVAL ? DAY)
      ORDER BY date_logged ASC
    `;

    return await db.query(sql, [userId, days]);
  }

  /**
   * Get Body Composition Changes
   */
  static async getBodyComposition(userId, days = 90) {
    const sql = `
      SELECT
        DATE(date_logged) AS date,
        weight,
        body_fat_percentage,
        ROUND(weight * body_fat_percentage / 100, 2) AS fat_mass,
        ROUND(weight * (100 - body_fat_percentage) / 100, 2) AS lean_mass
      FROM progress
      WHERE user_id = ? AND body_fat_percentage IS NOT NULL
        AND date_logged >= DATE_SUB(CURDATE(), INTERVAL ? DAY)
      ORDER BY date_logged ASC
    `;

    return await db.query(sql, [userId, days]);
  }

  /**
   * Get Workout Consistency
   */
  static async getConsistency(userId, days = 30) {
    const sql = `
      SELECT
        DATE(date_logged) AS date,
        CASE WHEN workout_completed THEN 1 ELSE 0 END AS workout_done,
        SUM(CASE WHEN workout_completed THEN 1 ELSE 0 END) OVER (
          ORDER BY date_logged
          ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ) AS workouts_last_7_days
      FROM progress
      WHERE user_id = ? AND date_logged >= DATE_SUB(CURDATE(), INTERVAL ? DAY)
      ORDER BY date_logged ASC
    `;

    return await db.query(sql, [userId, days]);
  }

  /**
   * Delete Progress Entry
   */
  static async delete(progressId) {
    const sql = 'DELETE FROM progress WHERE progress_id = ?';
    await db.query(sql, [progressId]);
  }
}

module.exports = Progress;
