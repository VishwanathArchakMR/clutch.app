// ============================================================
// User Model – Extended with Phase 3 profile fields
// ============================================================

const db = require('../config/database');

class User {
  // ──────────────────────────────────────────────
  // Create New User (basic fields at registration)
  // ──────────────────────────────────────────────
  static async create(userData) {
    const {
      name, email, password, age, gender, height, weight,
      fitness_level = 'Beginner'
    } = userData;

    const sql = `
      INSERT INTO users (name, email, password, age, gender, height, weight, fitness_level)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    `;
    const result = await db.query(sql, [name, email, password, age, gender, height, weight, fitness_level]);
    return { user_id: result.insertId, ...userData };
  }

  // ──────────────────────────────────────────────
  static async findByEmail(email) {
    const rows = await db.query('SELECT * FROM users WHERE email = ?', [email]);
    return rows.length ? rows[0] : null;
  }

  // ──────────────────────────────────────────────
  static async findById(userId) {
    const rows = await db.query('SELECT * FROM users WHERE user_id = ?', [userId]);
    return rows.length ? rows[0] : null;
  }

  // ──────────────────────────────────────────────
  // Full profile with stats, preferences, latest goal
  // Falls back to basic query if Phase 3 migration not yet applied
  // ──────────────────────────────────────────────
  static async getProfileWithStats(userId) {
    // Try full query first (works after CLUTCH_QUICK_MIGRATION.sql is run)
    try {
      const sql = `
        SELECT
          u.*,
          ROUND(u.weight / POWER(u.height/100, 2), 1)           AS calculated_bmi,
          COALESCE(up.diet_type, NULL)                           AS diet_type,
          COALESCE(up.intensity_pref, NULL)                      AS intensity_pref,
          COALESCE(up.preferred_session_time, NULL)              AS preferred_session_time,
          COALESCE(up.food_allergies, NULL)                      AS food_allergies,
          COALESCE(up.hydration_goal_liters, NULL)               AS hydration_goal_liters,
          g.goal_name                                            AS active_goal_name,
          g.category                                             AS active_goal_category,
          ug.start_date                                          AS goal_start_date,
          COUNT(DISTINCT wh.history_id)                          AS total_workouts,
          SUM(CASE WHEN wh.status = 'Completed' THEN 1 ELSE 0 END) AS completed_workouts,
          COUNT(DISTINCT p.date_logged)                          AS progress_days,
          (SELECT weight FROM progress
             WHERE user_id = u.user_id ORDER BY date_logged DESC LIMIT 1)  AS current_weight,
          (SELECT weight FROM progress
             WHERE user_id = u.user_id ORDER BY date_logged ASC  LIMIT 1)  AS starting_weight,
          ROUND(AVG(wh.rating), 1)                               AS avg_workout_rating,
          u.current_streak,
          u.longest_streak,
          u.profile_score
        FROM users u
        LEFT JOIN user_preferences up ON u.user_id = up.user_id
        LEFT JOIN user_goals ug        ON u.user_id = ug.user_id AND ug.status = 'Active'
        LEFT JOIN goals g              ON ug.goal_id = g.goal_id
        LEFT JOIN workout_history wh   ON u.user_id = wh.user_id
        LEFT JOIN progress p           ON u.user_id = p.user_id
        WHERE u.user_id = ?
        GROUP BY u.user_id, up.diet_type, up.intensity_pref, up.preferred_session_time,
                 up.food_allergies, up.hydration_goal_liters, g.goal_name, g.category, ug.start_date
      `;
      const rows = await db.query(sql, [userId]);
      return rows.length ? rows[0] : null;
    } catch (e) {
      // Fallback: works with original schema (no Phase 3 columns)
      console.warn('getProfileWithStats falling back to basic query:', e.message);
      try {
        const sql = `
          SELECT
            u.*,
            ROUND(u.weight / POWER(u.height/100, 2), 1) AS calculated_bmi,
            g.goal_name    AS active_goal_name,
            g.category     AS active_goal_category,
            ug.start_date  AS goal_start_date,
            COUNT(DISTINCT wh.history_id) AS total_workouts,
            SUM(CASE WHEN wh.status = 'Completed' THEN 1 ELSE 0 END) AS completed_workouts,
            0 AS current_streak,
            0 AS longest_streak,
            0 AS profile_score
          FROM users u
          LEFT JOIN user_goals ug      ON u.user_id = ug.user_id AND ug.status = 'Active'
          LEFT JOIN goals g            ON ug.goal_id = g.goal_id
          LEFT JOIN workout_history wh ON u.user_id = wh.user_id
          WHERE u.user_id = ?
          GROUP BY u.user_id, g.goal_name, g.category, ug.start_date
        `;
        const rows = await db.query(sql, [userId]);
        return rows.length ? rows[0] : null;
      } catch (e2) {
        // Last resort: just the user row
        console.warn('getProfileWithStats basic fallback:', e2.message);
        const rows = await db.query(
          'SELECT *, 0 AS current_streak, 0 AS longest_streak, 0 AS profile_score FROM users WHERE user_id = ?',
          [userId]
        );
        return rows.length ? rows[0] : null;
      }
    }
  }

  // ──────────────────────────────────────────────
  // Update basic profile fields
  // ──────────────────────────────────────────────
  static async update(userId, updates) {
    const { name, age, gender, height, weight, fitness_level } = updates;
    const sql = `
      UPDATE users SET
        name          = COALESCE(?, name),
        age           = COALESCE(?, age),
        gender        = COALESCE(?, gender),
        height        = COALESCE(?, height),
        weight        = COALESCE(?, weight),
        fitness_level = COALESCE(?, fitness_level),
        updated_at    = NOW()
      WHERE user_id = ?
    `;
    await db.query(sql, [name, age, gender, height, weight, fitness_level, userId]);
    return this.findById(userId);
  }

  // ──────────────────────────────────────────────
  static async updatePassword(userId, hashedPassword) {
    await db.query('UPDATE users SET password = ?, updated_at = NOW() WHERE user_id = ?', [hashedPassword, userId]);
  }

  // ──────────────────────────────────────────────
  static async deactivate(userId) {
    await db.query('UPDATE users SET is_active = FALSE, updated_at = NOW() WHERE user_id = ?', [userId]);
  }

  static async activate(userId) {
    await db.query('UPDATE users SET is_active = TRUE, updated_at = NOW() WHERE user_id = ?', [userId]);
  }

  // ──────────────────────────────────────────────
  // Calculate & store profile completion score (0-100)
  // ──────────────────────────────────────────────
  static async calculateProfileScore(userId) {
    // Try stored procedure first
    try {
      const result = await db.callProcedure('calculate_profile_score', [userId]);
      if (result && result[0] && result[0].profile_score !== undefined) {
        return result[0].profile_score;
      }
    } catch (e) { /* fall through */ }

    // Fallback inline calculation — only uses columns guaranteed to exist
    try {
      const user = await this.findById(userId);
      if (!user) return 0;
      let score = 0;
      if (user.height)                   score += 10;
      if (user.weight)                   score += 10;
      if (user.age)                      score += 10;
      if (user.gender)                   score += 5;
      if (user.fitness_level)            score += 15;
      if (user.physical_condition)       score += 10; // only if col exists
      if (user.workout_preference)       score += 5;  // only if col exists
      if (user.onboarding_completed)     score += 10; // only if col exists
      // Check active goal
      try {
        const goals = await db.query(
          'SELECT COUNT(*) AS cnt FROM user_goals WHERE user_id = ? AND status = ?', [userId, 'Active']
        );
        if (goals[0].cnt > 0) score += 20;
      } catch (e) { score += 5; } // give partial credit
      // Check progress entries
      try {
        const prog = await db.query('SELECT COUNT(*) AS cnt FROM progress WHERE user_id = ?', [userId]);
        if (prog[0].cnt > 0) score += 5;
      } catch (e) {}
      // Try to persist (might fail if column missing — that's OK)
      try { await db.query('UPDATE users SET profile_score = ? WHERE user_id = ?', [score, userId]); } catch (e) {}
      return score;
    } catch (e) {
      return 0;
    }
  }

  // ──────────────────────────────────────────────
  // Detailed user statistics
  // ──────────────────────────────────────────────
  static async getUserStats(userId) {
    const sql = `
      SELECT
        u.user_id, u.name, u.email,
        ROUND(u.weight / POWER(u.height/100, 2), 1)  AS bmi,
        u.weight, u.height, u.age, u.gender,
        u.fitness_level, u.physical_condition,
        u.workout_preference, u.workout_frequency,
        u.available_time_mins, u.target_transformation,
        u.timeline_weeks, u.profile_score,
        u.current_streak, u.longest_streak,
        u.onboarding_completed,
        COUNT(DISTINCT ug.goal_id)                   AS total_goals,
        SUM(CASE WHEN ug.status='Active' THEN 1 ELSE 0 END)    AS active_goals,
        SUM(CASE WHEN ug.status='Completed' THEN 1 ELSE 0 END) AS completed_goals,
        COUNT(DISTINCT wh.history_id)                AS total_workouts,
        SUM(CASE WHEN wh.status='Completed' THEN 1 ELSE 0 END) AS completed_workouts,
        ROUND(
          SUM(CASE WHEN wh.status='Completed' THEN 1 ELSE 0 END) /
          NULLIF(COUNT(DISTINCT wh.history_id), 0) * 100, 1
        )                                            AS completion_rate,
        COUNT(DISTINCT p.date_logged)                AS days_logged,
        ROUND(SUM(p.calories_burned), 0)             AS total_calories_burned,
        ROUND(AVG(wh.rating), 1)                     AS avg_rating,
        DATE(MAX(wh.completed_at))                   AS last_workout,
        (SELECT weight FROM progress WHERE user_id = u.user_id ORDER BY date_logged DESC LIMIT 1) AS latest_weight,
        (SELECT weight FROM progress WHERE user_id = u.user_id ORDER BY date_logged ASC  LIMIT 1) AS starting_weight,
        u.created_at
      FROM users u
      LEFT JOIN user_goals ug     ON u.user_id = ug.user_id
      LEFT JOIN workout_history wh ON u.user_id = wh.user_id
      LEFT JOIN progress p         ON u.user_id = p.user_id
      WHERE u.user_id = ?
      GROUP BY u.user_id
    `;
    const rows = await db.query(sql, [userId]);
    return rows.length ? rows[0] : null;
  }

  // ──────────────────────────────────────────────
  static async getActiveGoals(userId) {
    // Level 1: full query with workout_history count + goals.category
    try {
      return await db.query(`
        SELECT
          ug.user_goal_id, ug.goal_id, g.goal_name, g.category,
          ug.start_date, ug.status,
          (SELECT COUNT(*) FROM workout_history
             WHERE user_id = ? AND workout_id IN
             (SELECT workout_id FROM workouts WHERE goal_id = g.goal_id)) AS workouts_done
        FROM user_goals ug
        JOIN goals g ON ug.goal_id = g.goal_id
        WHERE ug.user_id = ? AND ug.status = 'Active'
        ORDER BY ug.start_date DESC
      `, [userId, userId]);
    } catch (_) {}

    // Level 2: no workout_history subquery (table may not exist)
    try {
      return await db.query(`
        SELECT
          ug.user_goal_id, ug.goal_id, g.goal_name, g.category,
          ug.start_date, ug.status,
          0 AS workouts_done
        FROM user_goals ug
        JOIN goals g ON ug.goal_id = g.goal_id
        WHERE ug.user_id = ? AND ug.status = 'Active'
        ORDER BY ug.start_date DESC
      `, [userId]);
    } catch (_) {}

    // Level 3: user_goals or goals.category may not exist
    try {
      return await db.query(`
        SELECT
          ug.user_goal_id, ug.goal_id, g.goal_name, NULL AS category,
          ug.start_date, ug.status, 0 AS workouts_done
        FROM user_goals ug
        JOIN goals g ON ug.goal_id = g.goal_id
        WHERE ug.user_id = ? AND ug.status = 'Active'
      `, [userId]);
    } catch (_) {}

    return []; // user_goals table doesn't exist yet
  }

  // ──────────────────────────────────────────────
  static async calculateBMI(userId) {
    try {
      return await db.callProcedure('calculate_bmi', [userId]);
    } catch (e) {
      const user = await this.findById(userId);
      if (!user || !user.height || !user.weight) return null;
      const bmi = user.weight / Math.pow(user.height / 100, 2);
      return [{ bmi: Math.round(bmi * 10) / 10 }];
    }
  }

  // ──────────────────────────────────────────────
  static async getAllUsers(limit = 50, offset = 0, filters = {}) {
    let sql    = 'SELECT * FROM users WHERE 1=1';
    const params = [];
    if (filters.fitness_level) { sql += ' AND fitness_level = ?'; params.push(filters.fitness_level); }
    if (filters.is_active !== undefined) { sql += ' AND is_active = ?'; params.push(filters.is_active); }
    if (filters.search) {
      sql += ' AND (name LIKE ? OR email LIKE ?)';
      params.push(`%${filters.search}%`, `%${filters.search}%`);
    }
    sql += ' ORDER BY created_at DESC LIMIT ? OFFSET ?';
    params.push(limit, offset);
    return db.query(sql, params);
  }

  // ──────────────────────────────────────────────
  static async emailExists(email) {
    const rows = await db.query('SELECT user_id FROM users WHERE email = ? LIMIT 1', [email]);
    return rows.length > 0;
  }
}

module.exports = User;
