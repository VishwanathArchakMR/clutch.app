// ============================================================
// Recommendation Model - Database Operations
// ============================================================

const db = require('../config/database');

class Recommendation {
  /**
   * Create Recommendation
   */
  static async create(recommendationData) {
    const {
      user_id, workout_id, diet_id, recommendation_score,
      reason, recommendation_type, is_accepted
    } = recommendationData;

    const sql = `
      INSERT INTO recommendations (
        user_id, workout_id, diet_id, recommendation_score,
        reason, recommendation_type, is_accepted
      ) VALUES (?, ?, ?, ?, ?, ?, ?)
    `;

    const result = await db.query(sql, [
      user_id, workout_id || null, diet_id || null,
      recommendation_score, reason, recommendation_type, is_accepted || false
    ]);

    return {
      recommendation_id: result.insertId,
      ...recommendationData
    };
  }

  /**
   * Get User Recommendations
   */
  static async getByUser(userId, limit = 20) {
    const sql = `
      SELECT
        r.*,
        COALESCE(w.workout_name, d.diet_name) AS item_name,
        COALESCE(w.difficulty, 'N/A') AS difficulty,
        COALESCE(w.estimated_calories, d.daily_calories) AS calories,
        DATEDIFF(r.expires_at, NOW()) AS days_until_expiry
      FROM recommendations r
      LEFT JOIN workouts w ON r.workout_id = w.workout_id
      LEFT JOIN diet_plans d ON r.diet_id = d.diet_id
      WHERE r.user_id = ? AND r.expires_at > NOW()
      ORDER BY r.recommendation_score DESC, r.recommended_on DESC
      LIMIT ?
    `;

    return await db.query(sql, [userId, limit]);
  }

  /**
   * Get Pending Recommendations (Not Viewed)
   */
  static async getPending(userId) {
    const sql = `
      SELECT
        r.*,
        COALESCE(w.workout_name, d.diet_name) AS item_name,
        COALESCE(w.goal_id, d.goal_id) AS goal_id
      FROM recommendations r
      LEFT JOIN workouts w ON r.workout_id = w.workout_id
      LEFT JOIN diet_plans d ON r.diet_id = d.diet_id
      WHERE r.user_id = ? AND r.is_viewed = FALSE AND r.expires_at > NOW()
      ORDER BY r.recommendation_score DESC
    `;

    return await db.query(sql, [userId]);
  }

  /**
   * Get Recommendation by ID
   */
  static async getById(recommendationId) {
    const sql = `
      SELECT
        r.*,
        w.workout_name,
        w.description as workout_description,
        w.difficulty,
        w.duration_minutes,
        w.estimated_calories,
        d.diet_name,
        d.daily_calories
      FROM recommendations r
      LEFT JOIN workouts w ON r.workout_id = w.workout_id
      LEFT JOIN diet_plans d ON r.diet_id = d.diet_id
      WHERE r.recommendation_id = ?
    `;

    const results = await db.query(sql, [recommendationId]);
    return results.length > 0 ? results[0] : null;
  }

  /**
   * Mark Recommendation as Viewed
   */
  static async markAsViewed(recommendationId) {
    const sql = 'UPDATE recommendations SET is_viewed = TRUE WHERE recommendation_id = ?';
    await db.query(sql, [recommendationId]);
  }

  /**
   * Accept Recommendation
   */
  static async accept(recommendationId) {
    const sql = 'UPDATE recommendations SET is_accepted = TRUE, is_viewed = TRUE WHERE recommendation_id = ?';
    await db.query(sql, [recommendationId]);
  }

  /**
   * Reject Recommendation
   */
  static async reject(recommendationId) {
    const sql = 'DELETE FROM recommendations WHERE recommendation_id = ?';
    await db.query(sql, [recommendationId]);
  }

  /**
   * Generate Recommendations for User
   */
  static async generateForUser(userId) {
    const sql = 'CALL auto_generate_recommendations(?)';
    return await db.callProcedure('auto_generate_recommendations', [userId]);
  }

  /**
   * Get Recommendation Performance
   */
  static async getPerformance(days = 90) {
    const sql = `
      SELECT
        recommendation_type,
        COUNT(*) AS total_recommendations,
        SUM(CASE WHEN is_viewed THEN 1 ELSE 0 END) AS viewed_count,
        SUM(CASE WHEN is_accepted THEN 1 ELSE 0 END) AS accepted_count,
        ROUND(SUM(CASE WHEN is_viewed THEN 1 ELSE 0 END) /
          NULLIF(COUNT(*), 0) * 100, 2) AS view_rate,
        ROUND(SUM(CASE WHEN is_accepted THEN 1 ELSE 0 END) /
          NULLIF(COUNT(*), 0) * 100, 2) AS acceptance_rate,
        ROUND(AVG(recommendation_score), 2) AS avg_score
      FROM recommendations
      WHERE recommended_on >= DATE_SUB(NOW(), INTERVAL ? DAY)
      GROUP BY recommendation_type
    `;

    return await db.query(sql, [days]);
  }

  /**
   * Get Top Recommended Items
   */
  static async getTopItems(limit = 10, days = 90) {
    const sql = `
      SELECT
        COALESCE(w.workout_id, d.diet_id) AS item_id,
        COALESCE(w.workout_name, d.diet_name) AS item_name,
        COALESCE(r.recommendation_type) AS item_type,
        COUNT(*) AS recommended_count,
        SUM(CASE WHEN r.is_viewed THEN 1 ELSE 0 END) AS view_count,
        SUM(CASE WHEN r.is_accepted THEN 1 ELSE 0 END) AS acceptance_count,
        ROUND(AVG(r.recommendation_score), 2) AS avg_score
      FROM recommendations r
      LEFT JOIN workouts w ON r.workout_id = w.workout_id
      LEFT JOIN diet_plans d ON r.diet_id = d.diet_id
      WHERE r.recommended_on >= DATE_SUB(NOW(), INTERVAL ? DAY)
      GROUP BY item_id
      ORDER BY recommended_count DESC
      LIMIT ?
    `;

    return await db.query(sql, [days, limit]);
  }

  /**
   * Clean Expired Recommendations
   */
  static async cleanExpired() {
    const sql = 'DELETE FROM recommendations WHERE expires_at < NOW()';
    const result = await db.query(sql);
    return result.affectedRows;
  }

  /**
   * Get User Recommendation History
   */
  static async getHistory(userId, limit = 50) {
    const sql = `
      SELECT
        r.*,
        COALESCE(w.workout_name, d.diet_name) AS item_name,
        COALESCE(w.goal_id, d.goal_id) AS goal_id
      FROM recommendations r
      LEFT JOIN workouts w ON r.workout_id = w.workout_id
      LEFT JOIN diet_plans d ON r.diet_id = d.diet_id
      WHERE r.user_id = ?
      ORDER BY r.recommended_on DESC
      LIMIT ?
    `;

    return await db.query(sql, [userId, limit]);
  }
}

module.exports = Recommendation;
