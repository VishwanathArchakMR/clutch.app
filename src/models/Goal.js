// ============================================================
// Goal Model - Database Operations
// ============================================================

const db = require('../config/database');

class Goal {
  /**
   * Get All Goals
   */
  static async getAll() {
    const sql = 'SELECT * FROM goals ORDER BY goal_name';
    return await db.query(sql);
  }

  /**
   * Get Goal by ID
   */
  static async getById(goalId) {
    const sql = 'SELECT * FROM goals WHERE goal_id = ?';
    const results = await db.query(sql, [goalId]);
    return results.length > 0 ? results[0] : null;
  }

  /**
   * Get Goals by Category
   */
  static async getByCategory(category) {
    const sql = 'SELECT * FROM goals WHERE category = ? ORDER BY goal_name';
    return await db.query(sql, [category]);
  }

  /**
   * Create Custom Goal
   */
  static async create(goalData) {
    const { goal_name, description, category } = goalData;

    const sql = `
      INSERT INTO goals (goal_name, description, category)
      VALUES (?, ?, ?)
    `;

    const result = await db.query(sql, [goal_name, description, category]);

    return {
      goal_id: result.insertId,
      ...goalData
    };
  }

  /**
   * Add Goal to User
   */
  static async addToUser(userId, goalId, targetWeight, startDate) {
    const sql = `
      INSERT INTO user_goals (user_id, goal_id, target_weight, start_date, status)
      VALUES (?, ?, ?, ?, 'Active')
    `;

    const result = await db.query(sql, [userId, goalId, targetWeight || null, startDate]);

    return {
      user_goal_id: result.insertId
    };
  }

  /**
   * Get User's Goals
   */
  static async getUserGoals(userId, status = null) {
    let sql = `
      SELECT
        ug.*,
        g.*,
        COUNT(DISTINCT wh.workout_id) AS workouts_completed
      FROM user_goals ug
      JOIN goals g ON ug.goal_id = g.goal_id
      LEFT JOIN workouts w ON g.goal_id = w.goal_id
      LEFT JOIN workout_history wh ON w.workout_id = wh.workout_id
        AND wh.user_id = ug.user_id AND wh.status = 'Completed'
      WHERE ug.user_id = ?
    `;

    const params = [userId];

    if (status) {
      sql += ' AND ug.status = ?';
      params.push(status);
    }

    sql += ' GROUP BY ug.user_goal_id ORDER BY ug.created_at DESC';

    return await db.query(sql, params);
  }

  /**
   * Update User Goal
   */
  static async updateUserGoal(userGoalId, updates) {
    const { target_weight, status, end_date } = updates;

    const sql = `
      UPDATE user_goals
      SET
        target_weight = COALESCE(?, target_weight),
        status = COALESCE(?, status),
        end_date = COALESCE(?, end_date),
        updated_at = NOW()
      WHERE user_goal_id = ?
    `;

    await db.query(sql, [target_weight || null, status, end_date || null, userGoalId]);
  }

  /**
   * Remove Goal from User
   */
  static async removeFromUser(userGoalId) {
    const sql = 'DELETE FROM user_goals WHERE user_goal_id = ?';
    await db.query(sql, [userGoalId]);
  }

  /**
   * Get Goal Progress
   */
  static async getProgress(userGoalId) {
    const sql = `
      SELECT
        ug.*,
        g.goal_name,
        g.category,
        u.name,
        u.weight AS current_weight,
        ROUND(ug.target_weight - u.weight, 2) AS weight_remaining,
        COUNT(DISTINCT wh.workout_id) AS workouts_completed,
        SUM(CASE WHEN wh.status = 'Completed' THEN 1 ELSE 0 END) AS completed_count,
        DATEDIFF(CURDATE(), ug.start_date) AS days_elapsed,
        DATEDIFF(CURDATE(), ug.start_date) / NULLIF(ABS(ug.target_weight - (SELECT weight FROM users WHERE user_id = ug.user_id)), 0) AS days_per_kg
      FROM user_goals ug
      JOIN goals g ON ug.goal_id = g.goal_id
      JOIN users u ON ug.user_id = u.user_id
      LEFT JOIN workouts w ON g.goal_id = w.goal_id
      LEFT JOIN workout_history wh ON w.workout_id = wh.workout_id
        AND wh.user_id = ug.user_id
      WHERE ug.user_goal_id = ?
      GROUP BY ug.user_goal_id
    `;

    const results = await db.query(sql, [userGoalId]);
    return results.length > 0 ? results[0] : null;
  }

  /**
   * Get Goal Statistics
   */
  static async getStats(goalId) {
    const sql = `
      SELECT
        g.*,
        COUNT(DISTINCT ug.user_id) AS users_pursuing,
        SUM(CASE WHEN ug.status = 'Active' THEN 1 ELSE 0 END) AS currently_active,
        SUM(CASE WHEN ug.status = 'Completed' THEN 1 ELSE 0 END) AS completed,
        ROUND(SUM(CASE WHEN ug.status = 'Completed' THEN 1 ELSE 0 END) /
          NULLIF(COUNT(*), 0) * 100, 2) AS completion_rate,
        COUNT(DISTINCT w.workout_id) AS associated_workouts
      FROM goals g
      LEFT JOIN user_goals ug ON g.goal_id = ug.goal_id
      LEFT JOIN workouts w ON g.goal_id = w.goal_id
      WHERE g.goal_id = ?
      GROUP BY g.goal_id
    `;

    const results = await db.query(sql, [goalId]);
    return results.length > 0 ? results[0] : null;
  }

  /**
   * Get Popular Goals
   */
  static async getPopular(limit = 10) {
    const sql = `
      SELECT
        g.*,
        COUNT(DISTINCT ug.user_id) AS users_pursuing,
        ROUND(SUM(CASE WHEN ug.status = 'Completed' THEN 1 ELSE 0 END) /
          NULLIF(COUNT(ug.user_id), 0) * 100, 2) AS completion_rate
      FROM goals g
      LEFT JOIN user_goals ug ON g.goal_id = ug.goal_id
      GROUP BY g.goal_id
      HAVING users_pursuing > 0
      ORDER BY users_pursuing DESC
      LIMIT ?
    `;

    return await db.query(sql, [limit]);
  }

  /**
   * Get Goal Categories
   */
  static async getCategories() {
    const sql = `
      SELECT DISTINCT category FROM goals ORDER BY category
    `;

    return await db.query(sql);
  }
}

module.exports = Goal;
