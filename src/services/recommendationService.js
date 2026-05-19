// ============================================================
// Recommendation Service – Phase 3 Personalized Engine
// Full SQL-based scoring using BMI, goals, fitness level,
// workout history, physical condition, and user preferences
// ============================================================

const db             = require('../config/database');
const Recommendation = require('../models/Recommendation');
const axios = require('axios');

const API_NINJAS_BASE = 'https://api.api-ninjas.com/v1/exercises';
const API_NINJAS_KEY = process.env.API_NINJAS_KEY || 'gQF3Q5h0MzPhbqppIInLQWdVckeN4zcvhPyZFesY';

class RecommendationService {
  static _normalizeGoal(goal = '') {
    return String(goal).trim().toLowerCase().replace(/\s+/g, '_');
  }

  static _goalAliases() {
    return {
      weight_loss: ['weight_loss', 'fat_loss', 'lose_weight', 'calorie_deficit'],
      muscle_gain: ['muscle_gain', 'hypertrophy', 'gain_muscle'],
      strength: ['strength', 'power'],
      endurance: ['endurance', 'stamina', 'conditioning'],
      flexibility: ['flexibility', 'mobility'],
      stay_fit: ['stay_fit', 'maintenance', 'general_fitness']
    };
  }

  static _toCanonicalGoal(rawGoal = '') {
    const normalized = this._normalizeGoal(rawGoal);
    const hit = Object.entries(this._goalAliases()).find(([, aliases]) => aliases.includes(normalized));
    return hit ? hit[0] : normalized || 'stay_fit';
  }

  static async ensureExerciseMappingTable() {
    await db.query(`
      CREATE TABLE IF NOT EXISTS workout_external_exercises (
        mapping_id BIGINT PRIMARY KEY AUTO_INCREMENT,
        user_id INT NOT NULL,
        workout_id INT NOT NULL,
        exercise_name VARCHAR(255) NOT NULL,
        exercise_type VARCHAR(100) NULL,
        muscle VARCHAR(100) NULL,
        difficulty VARCHAR(50) NULL,
        equipment VARCHAR(100) NULL,
        source VARCHAR(50) DEFAULT 'api_ninjas',
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        UNIQUE KEY uq_user_workout_exercise (user_id, workout_id, exercise_name)
      )
    `);
  }

  static _muscleLookupForGoal(goal) {
    const map = {
      weight_loss: ['abdominals', 'quadriceps', 'glutes', 'hamstrings'],
      muscle_gain: ['chest', 'biceps', 'triceps', 'lats', 'quadriceps'],
      strength: ['lower_back', 'quadriceps', 'chest', 'shoulders'],
      endurance: ['quadriceps', 'hamstrings', 'calves', 'abdominals'],
      flexibility: ['abdominals', 'lower_back', 'hamstrings', 'calves'],
      stay_fit: ['chest', 'back', 'quadriceps', 'abdominals']
    };
    return map[goal] || map.stay_fit;
  }

  static async _fetchExercisesByMuscle(muscle) {
    const response = await axios.get(API_NINJAS_BASE, {
      params: { muscle },
      headers: { 'X-Api-Key': API_NINJAS_KEY },
      timeout: 12000
    });
    return (response.data || []).map((ex) => ({
      name: ex.name,
      type: ex.type,
      muscle: ex.muscle,
      difficulty: ex.difficulty,
      equipment: ex.equipment
    }));
  }

  static async ensureWorkoutExerciseMappings(userId, workouts, canonicalGoal) {
    if (!workouts?.length) return;
    if (!API_NINJAS_KEY) return;

    try {
      await this.ensureExerciseMappingTable();
      const muscles = this._muscleLookupForGoal(canonicalGoal);
      const fetched = await Promise.allSettled(muscles.map((m) => this._fetchExercisesByMuscle(m)));
      const pool = fetched
        .filter((r) => r.status === 'fulfilled')
        .flatMap((r) => r.value)
        .filter((ex) => ex?.name);
      if (!pool.length) return;

      for (const workout of workouts) {
        const wid = workout.workout_id;
        const selected = pool.slice(0, 8);
        for (const ex of selected) {
          await db.query(
            `INSERT IGNORE INTO workout_external_exercises
             (user_id, workout_id, exercise_name, exercise_type, muscle, difficulty, equipment)
             VALUES (?, ?, ?, ?, ?, ?, ?)`,
            [userId, wid, ex.name, ex.type || null, ex.muscle || null, ex.difficulty || null, ex.equipment || null]
          );
        }
      }
    } catch (e) {
      console.warn('Exercise mapping generation warning:', e.message);
    }
  }

  // ──────────────────────────────────────────────────────────
  // Generate personalized recommendations for a user
  // Uses stored procedure recommend_workouts_v2 if available,
  // falls back to inline SQL scoring
  // ──────────────────────────────────────────────────────────
  static async generateSmartRecommendations(userId) {
    try {
      const userRows = await db.query(`
        SELECT u.user_id, u.fitness_level, u.physical_condition, u.workout_frequency, u.available_time_mins, u.workout_preference,
               u.target_transformation, u.weight, u.height, up.intensity_pref
        FROM users u
        LEFT JOIN user_preferences up ON up.user_id = u.user_id
        WHERE u.user_id = ?
      `, [userId]);
      const user = userRows[0] || {};
      const goalRows = await db.query(`
        SELECT g.goal_name
        FROM user_goals ug
        JOIN goals g ON g.goal_id = ug.goal_id
        WHERE ug.user_id = ? AND ug.status = 'Active'
        ORDER BY ug.start_date DESC
        LIMIT 1
      `, [userId]).catch(() => []);
      const canonicalGoal = this._toCanonicalGoal(goalRows[0]?.goal_name || user.target_transformation || 'stay_fit');

      // 1. Clean stale unviewed recommendations (>30 days) – best-effort
      try {
        await db.query(
          `DELETE FROM recommendations
           WHERE user_id = ? AND is_viewed = FALSE
           AND recommended_on < DATE_SUB(NOW(), INTERVAL 30 DAY)`,
          [userId]
        );
      } catch (_) { /* recommendations table columns may differ – ignore */ }

      // 2. Skip if user already has fresh recommendations today – best-effort
      try {
        const existing = await db.query(
          `SELECT COUNT(*) AS cnt FROM recommendations
           WHERE user_id = ? AND DATE(recommended_on) = CURDATE()`,
          [userId]
        );
        if (existing[0].cnt >= 3) {
          return { success: true, skipped: true, reason: 'Fresh recommendations already exist' };
        }
      } catch (_) { /* continue even if check fails */ }

      // 3. Generate workout recommendations via v2 stored procedure
      let workoutRecs = [];
      try {
        workoutRecs = await db.callProcedure('recommend_workouts_v2', [userId, 5]);
      } catch (e) {
        // Fallback: inline scoring query (handles missing user_goals / workout_history)
        workoutRecs = await this._fallbackWorkoutScore(userId, 5);
      }

      // 4. Store workout recommendations – best-effort each
      for (const rec of workoutRecs) {
        try {
          await db.query(`
            INSERT IGNORE INTO recommendations
              (user_id, workout_id, diet_id, recommendation_score, reason, recommendation_type, expires_at)
            VALUES (?, ?, NULL, ?, ?, 'Workout', DATE_ADD(NOW(), INTERVAL 30 DAY))
          `, [
            userId,
            rec.workout_id,
            Math.round(rec.recommendation_score || 60),
            this._buildWorkoutReason(rec)
          ]);
        } catch (_) { /* skip individual insert failures */ }
      }

      // 5. Generate diet recommendations via v2 stored procedure
      let dietRecs = [];
      try {
        dietRecs = await db.callProcedure('generate_diet_plan_v2', [userId]);
      } catch (e) {
        dietRecs = await this._fallbackDietPlan(userId);
      }

      if (dietRecs && dietRecs.length > 0) {
        const diet = dietRecs[0];
        try {
          await db.query(`
            INSERT IGNORE INTO recommendations
              (user_id, workout_id, diet_id, recommendation_score, reason, recommendation_type, expires_at)
            VALUES (?, NULL, ?, ?, ?, 'Diet', DATE_ADD(NOW(), INTERVAL 30 DAY))
          `, [
            userId,
            diet.diet_id,
            Math.round(diet.match_percentage || 85),
            `Matched to your ${diet.goal_name || 'fitness'} goal – ${diet.daily_calories} kcal/day (${Math.round(diet.match_percentage || 85)}% match)`
          ]);
        } catch (_) { /* skip diet insert failure */ }
      }

      await this.ensureWorkoutExerciseMappings(userId, workoutRecs, canonicalGoal);

      return {
        success: true,
        workoutRecommendations: workoutRecs.length,
        dietRecommendations:    dietRecs.length,
        analysis: {
          bmi: user.height && user.weight ? Number((user.weight / Math.pow(user.height / 100, 2)).toFixed(2)) : null,
          goal: canonicalGoal,
          fitness_level: user.fitness_level || null,
          physical_condition: user.physical_condition || null,
          equipment_access: user.workout_preference || null,
          session_duration: user.available_time_mins || null,
          workout_days: user.workout_frequency || null,
          training_intensity: user.intensity_pref || null
        }
      };
    } catch (error) {
      console.error('Recommendation generation error:', error);
      // Return graceful failure instead of throwing – callers should not 500
      return { success: false, error: error.message, workoutRecommendations: 0, dietRecommendations: 0 };
    }
  }

  // ──────────────────────────────────────────────────────────
  // Get personalized recommendations for display
  // Grouped by type with workout and diet details joined
  // ──────────────────────────────────────────────────────────
  static async getPersonalizedForUser(userId, limit = 10) {
    let rows = [];

    // Level 1: full query with goals.category
    try {
      rows = await db.query(`
        SELECT
          r.recommendation_id,
          r.recommendation_type,
          r.recommendation_score,
          r.reason,
          r.is_accepted,
          r.is_viewed,
          r.recommended_on,
          r.expires_at,
          w.workout_id,
          w.workout_name,
          w.description           AS workout_description,
          w.duration_minutes,
          w.difficulty,
          w.estimated_calories,
          gw.goal_name            AS workout_goal,
          gw.category             AS workout_goal_category,
          (SELECT COUNT(*) FROM workout_exercises WHERE workout_id = w.workout_id) AS exercise_count,
          dp.diet_id,
          dp.diet_name,
          dp.description          AS diet_description,
          dp.daily_calories,
          dp.protein_grams,
          dp.carbs_grams,
          dp.fats_grams,
          dp.meal_count,
          dp.meal_plan,
          gd.goal_name            AS diet_goal
        FROM recommendations r
        LEFT JOIN workouts   w  ON r.workout_id = w.workout_id
        LEFT JOIN goals      gw ON w.goal_id    = gw.goal_id
        LEFT JOIN diet_plans dp ON r.diet_id    = dp.diet_id
        LEFT JOIN goals      gd ON dp.goal_id   = gd.goal_id
        WHERE r.user_id   = ?
          AND (r.expires_at IS NULL OR r.expires_at > NOW())
        ORDER BY r.recommendation_score DESC, r.recommended_on DESC
        LIMIT ?
      `, [userId, limit]);
    } catch (_) {
      // Level 2: without goals.category (column may not exist)
      try {
        rows = await db.query(`
          SELECT
            r.recommendation_id,
            r.recommendation_type,
            r.recommendation_score,
            r.reason,
            r.is_accepted,
            r.is_viewed,
            r.recommended_on,
            r.expires_at,
            w.workout_id,
            w.workout_name,
            w.description           AS workout_description,
            w.duration_minutes,
            w.difficulty,
            w.estimated_calories,
            gw.goal_name            AS workout_goal,
            NULL                    AS workout_goal_category,
            0                       AS exercise_count,
            dp.diet_id,
            dp.diet_name,
            dp.description          AS diet_description,
            dp.daily_calories,
            dp.protein_grams,
            dp.carbs_grams,
            dp.fats_grams,
            dp.meal_count,
            NULL AS meal_plan,
            gd.goal_name            AS diet_goal
          FROM recommendations r
          LEFT JOIN workouts   w  ON r.workout_id = w.workout_id
          LEFT JOIN goals      gw ON w.goal_id    = gw.goal_id
          LEFT JOIN diet_plans dp ON r.diet_id    = dp.diet_id
          LEFT JOIN goals      gd ON dp.goal_id   = gd.goal_id
          WHERE r.user_id = ?
          ORDER BY r.recommendation_score DESC, r.recommended_on DESC
          LIMIT ?
        `, [userId, limit]);
      } catch (_2) {
        rows = [];
      }
    }

    // Add macro percentages for diet entries
    return rows.map(r => {
      if (r.recommendation_type === 'Diet' && r.daily_calories > 0) {
        r.protein_pct = Math.round((r.protein_grams * 4) / r.daily_calories * 100);
        r.carbs_pct   = Math.round((r.carbs_grams   * 4) / r.daily_calories * 100);
        r.fats_pct    = Math.round((r.fats_grams     * 9) / r.daily_calories * 100);
      }
      return r;
    });
  }

  // ──────────────────────────────────────────────────────────
  // On-demand: force fresh recommendations
  // Called from dashboard "Refresh Recommendations" button
  // ──────────────────────────────────────────────────────────
  static async refreshRecommendations(userId) {
    // Delete all unviewed recs for this user first
    await db.query(
      `DELETE FROM recommendations WHERE user_id = ? AND is_viewed = FALSE`,
      [userId]
    );
    return this.generateSmartRecommendations(userId);
  }

  static async getMappedExercisesForWorkout(userId, workoutId) {
    try {
      await this.ensureExerciseMappingTable();
      const rows = await db.query(
        `SELECT exercise_name AS name, exercise_type AS type, muscle, difficulty, equipment
         FROM workout_external_exercises
         WHERE user_id = ? AND workout_id = ?
         ORDER BY mapping_id DESC
         LIMIT 20`,
        [userId, workoutId]
      );
      return rows;
    } catch (_) {
      return [];
    }
  }

  // ──────────────────────────────────────────────────────────
  // Fallback workout scorer (used if stored procedure fails)
  // 3 levels: full scoring → fitness_level only → bare list
  // ──────────────────────────────────────────────────────────
  static async _fallbackWorkoutScore(userId, limit) {
    // Level 1: full scoring with user_goals + workout_history
    try {
      const sql = `
        SELECT
          w.workout_id,
          w.workout_name,
          g.goal_name,
          g.category AS goal_category,
          w.difficulty,
          w.duration_minutes,
          w.estimated_calories,
          w.description,
          LEAST(100,
            50
            + CASE WHEN w.goal_id IN (SELECT goal_id FROM user_goals WHERE user_id = ? AND status='Active')
                   THEN 35 ELSE 10 END
            + CASE WHEN w.difficulty = (SELECT fitness_level FROM users WHERE user_id = ?)
                   THEN 25 ELSE 10 END
            + CASE WHEN w.workout_id NOT IN (
                     SELECT workout_id FROM workout_history
                     WHERE user_id = ? AND completed_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
                   ) THEN 10 ELSE 0 END
          ) AS recommendation_score
        FROM workouts w
        LEFT JOIN goals g ON w.goal_id = g.goal_id
        WHERE w.is_active = TRUE
        ORDER BY recommendation_score DESC, w.created_at DESC
        LIMIT ?
      `;
      return await db.query(sql, [userId, userId, userId, limit]);
    } catch (_) {}

    // Level 2: fitness_level match only (no user_goals / workout_history)
    try {
      const sql = `
        SELECT
          w.workout_id,
          w.workout_name,
          g.goal_name,
          g.category AS goal_category,
          w.difficulty,
          w.duration_minutes,
          w.estimated_calories,
          w.description,
          LEAST(100,
            50
            + CASE WHEN w.difficulty = (SELECT fitness_level FROM users WHERE user_id = ?)
                   THEN 25 ELSE 10 END
            + CASE WHEN w.duration_minutes BETWEEN 30 AND 60 THEN 15 ELSE 5 END
          ) AS recommendation_score
        FROM workouts w
        LEFT JOIN goals g ON w.goal_id = g.goal_id
        WHERE w.is_active = TRUE
        ORDER BY recommendation_score DESC, w.created_at DESC
        LIMIT ?
      `;
      return await db.query(sql, [userId, limit]);
    } catch (_) {}

    // Level 3: bare list, no scoring needed (base schema only)
    try {
      return await db.query(`
        SELECT
          w.workout_id,
          w.workout_name,
          g.goal_name,
          NULL AS goal_category,
          w.difficulty,
          w.duration_minutes,
          w.estimated_calories,
          w.description,
          65 AS recommendation_score
        FROM workouts w
        LEFT JOIN goals g ON w.goal_id = g.goal_id
        WHERE w.is_active = TRUE
        ORDER BY w.created_at DESC
        LIMIT ?
      `, [limit]);
    } catch (_) {}

    return []; // absolute last resort
  }

  // ──────────────────────────────────────────────────────────
  // Fallback diet plan selector
  // 3 levels: goal-matched → bare active list → empty
  // ──────────────────────────────────────────────────────────
  static async _fallbackDietPlan(userId) {
    // Level 1: goal-matched via user_goals
    try {
      const sql = `
        SELECT
          dp.diet_id, dp.diet_name, dp.description,
          dp.daily_calories, dp.protein_grams, dp.carbs_grams, dp.fats_grams,
          dp.meal_count, dp.meal_plan,
          g.goal_name,
          85.0 AS match_percentage
        FROM diet_plans dp
        LEFT JOIN goals g ON dp.goal_id = g.goal_id
        WHERE dp.is_active = TRUE
          AND (dp.goal_id IN (SELECT goal_id FROM user_goals WHERE user_id = ? AND status='Active')
               OR dp.goal_id IS NULL)
        ORDER BY ABS(dp.daily_calories - 2000) ASC
        LIMIT 3
      `;
      return await db.query(sql, [userId]);
    } catch (_) {}

    // Level 2: any active diet, sorted by proximity to 2000 kcal
    try {
      return await db.query(`
        SELECT
          dp.diet_id, dp.diet_name, dp.description,
          dp.daily_calories, dp.protein_grams, dp.carbs_grams, dp.fats_grams,
          dp.meal_count, dp.meal_plan,
          g.goal_name,
          80.0 AS match_percentage
        FROM diet_plans dp
        LEFT JOIN goals g ON dp.goal_id = g.goal_id
        WHERE dp.is_active = TRUE
        ORDER BY ABS(dp.daily_calories - 2000) ASC
        LIMIT 3
      `);
    } catch (_) {}

    // Level 3: absolute bare fallback (no is_active column check)
    try {
      return await db.query(`
        SELECT
          dp.diet_id, dp.diet_name, dp.description,
          dp.daily_calories, dp.protein_grams, dp.carbs_grams, dp.fats_grams,
          dp.meal_count, NULL AS meal_plan,
          g.goal_name,
          75.0 AS match_percentage
        FROM diet_plans dp
        LEFT JOIN goals g ON dp.goal_id = g.goal_id
        ORDER BY dp.diet_id ASC
        LIMIT 3
      `);
    } catch (_) {}

    return [];
  }

  // ──────────────────────────────────────────────────────────
  // Build a human-readable reason string for workout recs
  // ──────────────────────────────────────────────────────────
  static _buildWorkoutReason(rec) {
    const parts = [];
    if (rec.goal_name)   parts.push(`aligned with your ${rec.goal_name} goal`);
    if (rec.difficulty)  parts.push(`${rec.difficulty} level`);
    if (rec.duration_minutes) parts.push(`${rec.duration_minutes} min session`);
    if (rec.estimated_calories) parts.push(`~${Math.round(rec.estimated_calories)} kcal`);
    return parts.length ? `Recommended: ${parts.join(', ')}` : 'Personalized for your profile';
  }

  // ──────────────────────────────────────────────────────────
  // Accept / Reject recommendation
  // ──────────────────────────────────────────────────────────
  static async accept(recId, userId) {
    await db.query(
      `UPDATE recommendations SET is_accepted = TRUE, is_viewed = TRUE WHERE recommendation_id = ? AND user_id = ?`,
      [recId, userId]
    );
    return { success: true };
  }

  static async reject(recId, userId) {
    await db.query(
      `UPDATE recommendations SET is_accepted = FALSE, is_viewed = TRUE WHERE recommendation_id = ? AND user_id = ?`,
      [recId, userId]
    );
    return { success: true };
  }

  // ──────────────────────────────────────────────────────────
  // Analytics: recommendation performance over N days
  // ──────────────────────────────────────────────────────────
  static async getAnalytics(days = 90) {
    const sql = `
      SELECT
        recommendation_type,
        COUNT(*)          AS total_generated,
        SUM(is_viewed)    AS total_viewed,
        SUM(is_accepted)  AS total_accepted,
        ROUND(SUM(is_viewed)   / NULLIF(COUNT(*), 0) * 100, 1) AS view_rate,
        ROUND(SUM(is_accepted) / NULLIF(SUM(is_viewed), 0) * 100, 1) AS accept_rate,
        ROUND(AVG(recommendation_score), 1) AS avg_score
      FROM recommendations
      WHERE recommended_on >= DATE_SUB(NOW(), INTERVAL ? DAY)
      GROUP BY recommendation_type
    `;
    const top = `
      SELECT
        COALESCE(w.workout_name, dp.diet_name) AS item_name,
        r.recommendation_type,
        COUNT(*) AS times_recommended,
        SUM(r.is_accepted) AS times_accepted,
        ROUND(AVG(r.recommendation_score), 1) AS avg_score
      FROM recommendations r
      LEFT JOIN workouts   w  ON r.workout_id = w.workout_id
      LEFT JOIN diet_plans dp ON r.diet_id    = dp.diet_id
      WHERE r.recommended_on >= DATE_SUB(NOW(), INTERVAL ? DAY)
      GROUP BY r.workout_id, r.diet_id
      ORDER BY times_accepted DESC, times_recommended DESC
      LIMIT 10
    `;
    const [performance, topItems] = await Promise.all([
      db.query(sql, [days]),
      db.query(top, [days])
    ]);
    return { performance, topItems };
  }

  // ──────────────────────────────────────────────────────────
  // Clean expired recommendations
  // ──────────────────────────────────────────────────────────
  static async cleanupExpired() {
    const result = await db.query(
      `DELETE FROM recommendations WHERE expires_at IS NOT NULL AND expires_at < NOW()`
    );
    return { deletedCount: result.affectedRows };
  }
}

module.exports = RecommendationService;
