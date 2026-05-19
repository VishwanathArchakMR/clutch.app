// ============================================================
// Exercise Model - Database Operations
// ============================================================

const db = require('../config/database');

class Exercise {
  /**
   * Create Exercise
   */
  static async create(exerciseData) {
    const {
      exercise_name, muscle_group, body_part, equipment, difficulty,
      calories_burned_per_set, duration_seconds, exercise_video_url,
      thumbnail_url, instructions, common_mistakes
    } = exerciseData;

    const sql = `
      INSERT INTO exercises (
        exercise_name, muscle_group, body_part, equipment, difficulty,
        calories_burned_per_set, duration_seconds, exercise_video_url,
        thumbnail_url, instructions, common_mistakes
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `;

    const result = await db.query(sql, [
      exercise_name, muscle_group, body_part, equipment, difficulty,
      calories_burned_per_set, duration_seconds, exercise_video_url,
      thumbnail_url, instructions, common_mistakes
    ]);

    return {
      exercise_id: result.insertId,
      ...exerciseData
    };
  }

  /**
   * Get All Exercises
   */
  static async getAll(filters = {}, limit = 100, offset = 0) {
    let sql = 'SELECT * FROM exercises WHERE is_active = TRUE';
    const params = [];

    if (filters.muscle_group) {
      sql += ' AND muscle_group = ?';
      params.push(filters.muscle_group);
    }

    if (filters.difficulty) {
      sql += ' AND difficulty = ?';
      params.push(filters.difficulty);
    }

    if (filters.body_part) {
      sql += ' AND body_part LIKE ?';
      params.push(`%${filters.body_part}%`);
    }

    if (filters.equipment) {
      sql += ' AND equipment LIKE ?';
      params.push(`%${filters.equipment}%`);
    }

    if (filters.search) {
      sql += ' AND exercise_name LIKE ?';
      params.push(`%${filters.search}%`);
    }

    sql += ' ORDER BY exercise_name ASC LIMIT ? OFFSET ?';
    params.push(limit, offset);

    return await db.query(sql, params);
  }

  /**
   * Get Exercise by ID
   */
  static async getById(exerciseId) {
    const sql = 'SELECT * FROM exercises WHERE exercise_id = ?';
    const results = await db.query(sql, [exerciseId]);
    return results.length > 0 ? results[0] : null;
  }

  /**
   * Get Exercises by Muscle Group
   */
  static async getByMuscleGroup(muscleGroup) {
    const sql = `
      SELECT
        e.*,
        COUNT(DISTINCT we.workout_id) AS used_in_workouts
      FROM exercises e
      LEFT JOIN workout_exercises we ON e.exercise_id = we.exercise_id
      WHERE e.muscle_group = ? AND e.is_active = TRUE
      GROUP BY e.exercise_id
      ORDER BY e.exercise_name
    `;

    return await db.query(sql, [muscleGroup]);
  }

  /**
   * Get Popular Exercises
   */
  static async getPopular(limit = 10) {
    const sql = `
      SELECT
        e.*,
        COUNT(DISTINCT we.workout_id) AS used_in_workouts,
        COUNT(DISTINCT wh.user_id) AS users_completed,
        ROUND(AVG(CASE WHEN wh.rating IS NOT NULL THEN wh.rating ELSE 0 END), 2) AS avg_rating
      FROM exercises e
      LEFT JOIN workout_exercises we ON e.exercise_id = we.exercise_id
      LEFT JOIN workout_history wh ON we.workout_id = wh.workout_id
      WHERE e.is_active = TRUE
      GROUP BY e.exercise_id
      HAVING users_completed > 0
      ORDER BY users_completed DESC, avg_rating DESC
      LIMIT ?
    `;

    return await db.query(sql, [limit]);
  }

  /**
   * Get All Muscle Groups (Unique)
   */
  static async getMuscleGroups() {
    const sql = `
      SELECT DISTINCT muscle_group, COUNT(*) as count
      FROM exercises
      WHERE is_active = TRUE
      GROUP BY muscle_group
      ORDER BY muscle_group
    `;

    return await db.query(sql);
  }

  /**
   * Update Exercise
   */
  static async update(exerciseId, updates) {
    const allowed = [
      'exercise_name', 'muscle_group', 'body_part', 'equipment',
      'difficulty', 'calories_burned_per_set', 'duration_seconds',
      'exercise_video_url', 'thumbnail_url', 'instructions', 'common_mistakes'
    ];

    const fields = [];
    const values = [];

    for (const [key, value] of Object.entries(updates)) {
      if (allowed.includes(key) && value !== undefined) {
        fields.push(`${key} = ?`);
        values.push(value);
      }
    }

    if (fields.length === 0) return this.getById(exerciseId);

    values.push(exerciseId);
    const sql = `UPDATE exercises SET ${fields.join(', ')} WHERE exercise_id = ?`;

    await db.query(sql, values);
    return this.getById(exerciseId);
  }

  /**
   * Deactivate Exercise
   */
  static async deactivate(exerciseId) {
    const sql = 'UPDATE exercises SET is_active = FALSE WHERE exercise_id = ?';
    await db.query(sql, [exerciseId]);
  }

  /**
   * Get Exercise Performance Stats
   */
  static async getPerformanceStats(exerciseId) {
    const sql = `
      SELECT
        e.*,
        COUNT(DISTINCT we.workout_id) AS in_workouts,
        COUNT(DISTINCT wh.user_id) AS users_completed,
        COUNT(DISTINCT wh.history_id) AS total_times_completed,
        ROUND(AVG(wh.actual_duration_minutes), 1) AS avg_duration,
        ROUND(AVG(CASE WHEN wh.rating IS NOT NULL THEN wh.rating ELSE 0 END), 2) AS avg_rating,
        SUM(CASE WHEN wh.difficulty_felt = 'Easy' THEN 1 ELSE 0 END) AS felt_easy,
        SUM(CASE WHEN wh.difficulty_felt = 'Moderate' THEN 1 ELSE 0 END) AS felt_moderate,
        SUM(CASE WHEN wh.difficulty_felt = 'Hard' THEN 1 ELSE 0 END) AS felt_hard
      FROM exercises e
      LEFT JOIN workout_exercises we ON e.exercise_id = we.exercise_id
      LEFT JOIN workout_history wh ON we.workout_id = wh.workout_id AND wh.status = 'Completed'
      WHERE e.exercise_id = ?
      GROUP BY e.exercise_id
    `;

    const results = await db.query(sql, [exerciseId]);
    return results.length > 0 ? results[0] : null;
  }

  /**
   * Search Exercises
   */
  static async search(keyword, limit = 20) {
    const sql = `
      SELECT *
      FROM exercises
      WHERE is_active = TRUE
        AND (exercise_name LIKE ? OR muscle_group LIKE ? OR body_part LIKE ?)
      ORDER BY exercise_name
      LIMIT ?
    `;

    const searchTerm = `%${keyword}%`;
    return await db.query(sql, [searchTerm, searchTerm, searchTerm, limit]);
  }
}

module.exports = Exercise;
