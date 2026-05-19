// ============================================================
// Workout Model - Database Operations
// ============================================================

const db = require('../config/database');

class Workout {
  /**
   * Create Workout
   */
  static async create(workoutData) {
    const {
      workout_name, goal_id, description, duration_minutes,
      difficulty, estimated_calories, created_by_user_id
    } = workoutData;

    const sql = `
      INSERT INTO workouts (
        workout_name, goal_id, description, duration_minutes,
        difficulty, estimated_calories, created_by_user_id
      ) VALUES (?, ?, ?, ?, ?, ?, ?)
    `;

    const result = await db.query(sql, [
      workout_name, goal_id, description, duration_minutes,
      difficulty, estimated_calories, created_by_user_id || null
    ]);

    return {
      workout_id: result.insertId,
      ...workoutData
    };
  }

  /**
   * Get All Workouts
   */
  static async getAll(filters = {}, limit = 100, offset = 0) {
    let sql = `
      SELECT
        w.*,
        g.goal_name,
        COUNT(DISTINCT we.exercise_id) AS exercise_count
      FROM workouts w
      JOIN goals g ON w.goal_id = g.goal_id
      LEFT JOIN workout_exercises we ON w.workout_id = we.workout_id
      WHERE w.is_active = TRUE
    `;
    const params = [];

    if (filters.goal_id) {
      sql += ' AND w.goal_id = ?';
      params.push(filters.goal_id);
    }

    if (filters.difficulty) {
      sql += ' AND w.difficulty = ?';
      params.push(filters.difficulty);
    }

    if (filters.search) {
      sql += ' AND w.workout_name LIKE ?';
      params.push(`%${filters.search}%`);
    }

    sql += ' GROUP BY w.workout_id ORDER BY w.created_at DESC LIMIT ? OFFSET ?';
    params.push(limit, offset);

    return await db.query(sql, params);
  }

  /**
   * Get Workout by ID
   */
  static async getById(workoutId) {
    const sql = `
      SELECT
        w.*,
        g.goal_name,
        COUNT(DISTINCT we.exercise_id) AS exercise_count
      FROM workouts w
      JOIN goals g ON w.goal_id = g.goal_id
      LEFT JOIN workout_exercises we ON w.workout_id = we.workout_id
      WHERE w.workout_id = ?
      GROUP BY w.workout_id
    `;

    const results = await db.query(sql, [workoutId]);
    return results.length > 0 ? results[0] : null;
  }

  /**
   * Get Workout with Exercises
   */
  static async getWithExercises(workoutId) {
    const workoutSql = `SELECT * FROM workouts WHERE workout_id = ?`;
    const workoutResults = await db.query(workoutSql, [workoutId]);

    if (workoutResults.length === 0) return null;

    const exercisesSql = `
      SELECT
        we.workout_exercise_id,
        we.sequence_order,
        we.sets,
        we.reps,
        we.rest_time_seconds,
        we.notes,
        e.exercise_id,
        e.exercise_name,
        e.muscle_group,
        e.difficulty,
        e.calories_burned_per_set,
        e.exercise_video_url,
        e.thumbnail_url,
        e.instructions,
        e.common_mistakes
      FROM workout_exercises we
      JOIN exercises e ON we.exercise_id = e.exercise_id
      WHERE we.workout_id = ?
      ORDER BY we.sequence_order ASC
    `;

    const exercises = await db.query(exercisesSql, [workoutId]);

    return {
      ...workoutResults[0],
      exercises
    };
  }

  /**
   * Update Workout
   */
  static async update(workoutId, updates) {
    const allowed = ['workout_name', 'goal_id', 'description', 'duration_minutes', 'difficulty', 'estimated_calories'];
    const fields = [];
    const values = [];

    for (const [key, value] of Object.entries(updates)) {
      if (allowed.includes(key) && value !== undefined) {
        fields.push(`${key} = ?`);
        values.push(value);
      }
    }

    if (fields.length === 0) return this.getById(workoutId);

    fields.push('updated_at = NOW()');
    values.push(workoutId);
    const sql = `UPDATE workouts SET ${fields.join(', ')} WHERE workout_id = ?`;

    await db.query(sql, values);
    return this.getById(workoutId);
  }

  /**
   * Add Exercise to Workout
   */
  static async addExercise(workoutId, exerciseId, sequence_order, sets, reps, rest_time_seconds, notes) {
    const sql = `
      INSERT INTO workout_exercises (workout_id, exercise_id, sequence_order, sets, reps, rest_time_seconds, notes)
      VALUES (?, ?, ?, ?, ?, ?, ?)
    `;

    const result = await db.query(sql, [workoutId, exerciseId, sequence_order, sets, reps, rest_time_seconds, notes]);

    return {
      workout_exercise_id: result.insertId
    };
  }

  /**
   * Remove Exercise from Workout
   */
  static async removeExercise(workoutExerciseId) {
    const sql = 'DELETE FROM workout_exercises WHERE workout_exercise_id = ?';
    await db.query(sql, [workoutExerciseId]);
  }

  /**
   * Deactivate Workout
   */
  static async deactivate(workoutId) {
    const sql = 'UPDATE workouts SET is_active = FALSE WHERE workout_id = ?';
    await db.query(sql, [workoutId]);
  }

  /**
   * Get Top Workouts
   */
  static async getTopWorkouts(limit = 10) {
    const sql = `
      SELECT
        w.*,
        g.goal_name,
        COUNT(DISTINCT wh.user_id) AS users_completed,
        COUNT(DISTINCT wh.history_id) AS total_times_completed,
        ROUND(AVG(CASE WHEN wh.rating IS NOT NULL THEN wh.rating ELSE 0 END), 2) AS avg_rating,
        COUNT(DISTINCT we.exercise_id) AS exercise_count
      FROM workouts w
      JOIN goals g ON w.goal_id = g.goal_id
      LEFT JOIN workout_history wh ON w.workout_id = wh.workout_id
      LEFT JOIN workout_exercises we ON w.workout_id = we.workout_id
      WHERE w.is_active = TRUE
      GROUP BY w.workout_id
      HAVING users_completed > 0
      ORDER BY avg_rating DESC, total_times_completed DESC
      LIMIT ?
    `;

    return await db.query(sql, [limit]);
  }

  /**
   * Get Workouts by Goal
   */
  static async getByGoal(goalId, limit = 50) {
    const sql = `
      SELECT
        w.*,
        COUNT(DISTINCT we.exercise_id) AS exercise_count,
        COUNT(DISTINCT wh.user_id) AS users_completed
      FROM workouts w
      LEFT JOIN workout_exercises we ON w.workout_id = we.workout_id
      LEFT JOIN workout_history wh ON w.workout_id = wh.workout_id
      WHERE w.goal_id = ? AND w.is_active = TRUE
      GROUP BY w.workout_id
      ORDER BY w.created_at DESC
      LIMIT ?
    `;

    return await db.query(sql, [goalId, limit]);
  }

  /**
   * Get Workout Statistics
   */
  static async getStats(workoutId) {
    const sql = `
      SELECT
        w.workout_id,
        w.workout_name,
        COUNT(DISTINCT wh.user_id) AS total_users,
        COUNT(DISTINCT wh.history_id) AS total_completions,
        SUM(CASE WHEN wh.status = 'Completed' THEN 1 ELSE 0 END) AS completed,
        SUM(CASE WHEN wh.status = 'Incomplete' THEN 1 ELSE 0 END) AS incomplete,
        ROUND(SUM(CASE WHEN wh.status = 'Completed' THEN 1 ELSE 0 END) /
          NULLIF(COUNT(*), 0) * 100, 2) AS completion_rate,
        ROUND(AVG(wh.actual_duration_minutes), 1) AS avg_duration,
        ROUND(AVG(wh.actual_calories_burned), 0) AS avg_calories,
        ROUND(AVG(CASE WHEN wh.rating IS NOT NULL THEN wh.rating ELSE 0 END), 2) AS avg_rating
      FROM workouts w
      LEFT JOIN workout_history wh ON w.workout_id = wh.workout_id
      WHERE w.workout_id = ?
      GROUP BY w.workout_id
    `;

    const results = await db.query(sql, [workoutId]);
    return results.length > 0 ? results[0] : null;
  }
}

module.exports = Workout;
