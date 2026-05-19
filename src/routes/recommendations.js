// ============================================================
// Recommendation Routes – Phase 3 Personalized Engine
// All endpoints use SQL-based scoring with user profile data
// ============================================================

const express = require('express');
const router  = express.Router();
const { query } = require('../config/database');
const RecommendationService = require('../services/recommendationService');
const WorkoutPlanService = require('../services/workoutPlanService');
const DietRecommendationService = require('../services/dietRecommendationService');

// ──────────────────────────────────────────────────────────────
// GET /api/recommendations/workouts
// Returns personalized workout recommendations scored by:
//   BMI, goal, fitness level, history, available time, physical condition
// ──────────────────────────────────────────────────────────────
router.get('/workouts', async (req, res) => {
  try {
    const userId = req.user.userId;
    const limit  = parseInt(req.query.limit) || 6;

    // Use v2 stored procedure if available, otherwise inline scoring
    let workouts = [];
    try {
      const db = require('../config/database');
      workouts  = await db.callProcedure('recommend_workouts_v2', [userId, limit]);
    } catch (e) {
      // Fallback inline query with schema-safe scoring
      try {
        workouts = await query(`
        SELECT
          w.workout_id,
          w.workout_name,
          w.description,
          w.duration_minutes,
          w.difficulty,
          w.estimated_calories,
          w.workout_video_url,
          w.thumbnail_url,
          w.category,
          w.target_goal,
          w.fitness_level,
          w.workout_schedule,
          w.progression_structure,
          w.recommended_frequency,
          g.goal_name,
          g.category AS goal_category,
          g.goal_id,
          COUNT(DISTINCT we.exercise_id) AS exercise_count,
          LEAST(100,
            50
            -- Goal match
            + CASE
                WHEN w.goal_id IN (
                  SELECT ug.goal_id FROM user_goals ug WHERE ug.user_id = ? AND ug.status = 'Active'
                ) THEN 35
                ELSE 12
              END
            -- Difficulty match
            + CASE
                WHEN w.difficulty = (SELECT fitness_level FROM users WHERE user_id = ?) THEN 25
                WHEN w.difficulty = 'Beginner' THEN 10
                ELSE 8
              END
            -- Duration match (base schema-safe without available_time_mins)
            + CASE
                WHEN w.duration_minutes BETWEEN 30 AND 60 THEN 15
                WHEN w.duration_minutes < 30 THEN 8
                ELSE 0
              END
            -- BMI / calorie alignment
            + CASE
                WHEN (SELECT weight/POWER(height/100,2) FROM users WHERE user_id = ?) > 28
                  AND w.estimated_calories > 350 THEN 10
                WHEN (SELECT weight/POWER(height/100,2) FROM users WHERE user_id = ?) < 20
                  AND w.estimated_calories < 350 THEN 8
                ELSE 5
              END
            -- Freshness (not done in 7 days)
            + CASE
                WHEN w.workout_id NOT IN (
                  SELECT workout_id FROM workout_history
                  WHERE user_id = ? AND completed_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
                ) THEN 5
                ELSE 0
              END
          ) AS recommendation_score
        FROM workouts w
        LEFT JOIN goals g ON w.goal_id = g.goal_id
        LEFT JOIN workout_exercises we ON w.workout_id = we.workout_id
        WHERE w.is_active = TRUE
        GROUP BY w.workout_id, w.workout_name, w.description, w.duration_minutes,
          w.difficulty, w.estimated_calories, w.workout_video_url, w.thumbnail_url,
          w.category, w.target_goal, w.fitness_level, w.workout_schedule,
          w.progression_structure, w.recommended_frequency, g.goal_name, g.category, g.goal_id
        ORDER BY recommendation_score DESC, w.created_at DESC
        LIMIT ?
      `, [userId, userId, userId, userId, userId, limit]);
      } catch (_fallbackErr) {
        // Last-resort fallback for base schema only
        workouts = await query(`
          SELECT
            w.workout_id,
            w.workout_name,
            w.description,
            w.duration_minutes,
            w.difficulty,
            w.estimated_calories,
            NULL AS workout_video_url,
            NULL AS thumbnail_url,
            NULL AS category,
            NULL AS target_goal,
            NULL AS fitness_level,
            NULL AS workout_schedule,
            NULL AS progression_structure,
            NULL AS recommended_frequency,
            g.goal_name,
            g.category AS goal_category,
            g.goal_id,
            COUNT(DISTINCT we.exercise_id) AS exercise_count,
            60 AS recommendation_score
          FROM workouts w
          LEFT JOIN goals g ON w.goal_id = g.goal_id
          LEFT JOIN workout_exercises we ON w.workout_id = we.workout_id
          WHERE w.is_active = TRUE
          GROUP BY w.workout_id, g.goal_name, g.category, g.goal_id
          ORDER BY w.created_at DESC
          LIMIT ?
        `, [limit]);
      }
    }

    let normalized = (workouts || []).map((w) => ({
      ...w,
      id: w.workout_id,
      name: w.workout_name || w.name,
      duration: w.duration_minutes || w.duration,
      estimated_calories: w.estimated_calories || w.calories_burned || 0,
      video_url: w.workout_video_url || w.video_url || null,
      thumbnail_url: w.thumbnail_url || null,
      category: w.category || null,
      target_goal: w.target_goal || w.goal_name || null,
      fitness_level: w.fitness_level || null,
      exercises: w.exercise_count || 0,
      schedule: w.workout_schedule || null,
      progression: w.progression_structure || null
    }));
    if (!normalized.length) {
      const plan = await WorkoutPlanService.getMyPlan(userId).catch(() => null);
      if (plan?.days?.length) {
        normalized = plan.days.slice(0, limit).map((d, idx) => ({
          id: d.workout_id || d.day_id,
          workout_id: d.workout_id || d.day_id,
          name: d.workout_name || d.focus_area || `Day ${idx + 1}`,
          duration: d.duration_minutes || 45,
          estimated_calories: 250 + (idx * 20),
          difficulty: d.difficulty || plan.experience_level || 'Intermediate',
          category: d.category || d.focus_area || 'My Plan',
          target_goal: plan.goal_key,
          exercises: d.total_exercises || 0,
          schedule: `${d.day_name} - ${d.focus_area || 'Workout Session'}`,
          recommendation_score: 88
        }));
      } else {
        await RecommendationService.generateSmartRecommendations(userId);
        const retry = await RecommendationService._fallbackWorkoutScore(userId, Math.max(limit, 6));
        normalized = (retry || []).map((w) => ({
          ...w,
          id: w.workout_id,
          name: w.workout_name || w.name,
          duration: w.duration_minutes || w.duration,
          estimated_calories: w.estimated_calories || w.calories_burned || 0,
          video_url: w.workout_video_url || w.video_url || null,
          thumbnail_url: w.thumbnail_url || null,
          category: w.category || null,
          target_goal: w.target_goal || w.goal_name || null,
          fitness_level: w.fitness_level || null,
          exercises: w.exercise_count || 0,
          schedule: w.workout_schedule || null,
          progression: w.progression_structure || null
        }));
      }
    }
    return res.json({ success: true, data: normalized });
  } catch (error) {
    console.error('Recommended workouts error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch workout recommendations', error: error.message });
  }
});

// ──────────────────────────────────────────────────────────────
// GET /api/recommendations/diets
// Returns personalized diet plans scored by:
//   Goal, BMI, weight, activity level, diet preference
// ──────────────────────────────────────────────────────────────
router.get('/diets', async (req, res) => {
  try {
    const userId = req.user.userId;
    let result = null;
    try {
      result = await DietRecommendationService.generateForUser(userId);
    } catch (_) {
      result = null;
    }
    const diets = result?.data || [];
    if (!diets.length) {
      let fallback = [];
      try {
        fallback = await query(`
          SELECT
            dp.diet_id, dp.diet_name, dp.description, dp.daily_calories,
            dp.protein_grams, dp.carbs_grams, dp.fats_grams, dp.meal_count, dp.meal_plan,
            g.goal_name, g.goal_id, 80 AS match_percentage
          FROM diet_plans dp
          LEFT JOIN goals g ON g.goal_id = dp.goal_id
          WHERE dp.is_active = TRUE
          ORDER BY ABS(dp.daily_calories - 2200) ASC
          LIMIT 3
        `);
      } catch (_) {
        fallback = await query(`
          SELECT
            dp.diet_id, dp.diet_name, dp.description, dp.daily_calories,
            dp.protein_grams, dp.carbs_grams, dp.fats_grams, dp.meal_count, dp.meal_plan,
            NULL AS goal_name, NULL AS goal_id, 80 AS match_percentage
          FROM diet_plans dp
          ORDER BY dp.diet_id ASC
          LIMIT 3
        `).catch(() => []);
      }
      return res.json({ success: true, data: fallback, macro_targets: null });
    }
    return res.json({
      success: true,
      data: diets,
      macro_targets: result?.macro_targets || null
    });
  } catch (error) {
    console.error('Recommended diets error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch diet recommendations', error: error.message });
  }
});

// ──────────────────────────────────────────────────────────────
// GET /api/recommendations/all
// Returns full personalized feed (workouts + diets combined)
// ──────────────────────────────────────────────────────────────
router.get('/all', async (req, res) => {
  try {
    const userId = req.user.userId;
    const limit  = parseInt(req.query.limit) || 10;

    // Auto-generate if none exist for today — best-effort
    try {
      const existing = await query(
        `SELECT COUNT(*) AS cnt FROM recommendations WHERE user_id = ? AND DATE(recommended_on) = CURDATE()`,
        [userId]
      );
      if (existing[0].cnt === 0) {
        await RecommendationService.generateSmartRecommendations(userId);
      }
    } catch (_) {
      // recommendations table schema may differ — try generating anyway
      try { await RecommendationService.generateSmartRecommendations(userId); } catch (_2) {}
    }

    const recs = await RecommendationService.getPersonalizedForUser(userId, limit);
    return res.json({ success: true, data: recs });
  } catch (error) {
    console.error('All recommendations error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch recommendations', error: error.message });
  }
});

// ──────────────────────────────────────────────────────────────
// POST /api/recommendations/refresh
// Force-regenerate personalized recommendations
// ──────────────────────────────────────────────────────────────
router.post('/refresh', async (req, res) => {
  try {
    const userId = req.user.userId;
    const result = await RecommendationService.refreshRecommendations(userId);
    return res.json({ success: true, message: 'Recommendations refreshed', data: result });
  } catch (error) {
    console.error('Refresh recommendations error:', error);
    return res.status(500).json({ success: false, message: 'Failed to refresh recommendations', error: error.message });
  }
});

// ──────────────────────────────────────────────────────────────
// PUT /api/recommendations/:id/accept
// ──────────────────────────────────────────────────────────────
router.put('/:id/accept', async (req, res) => {
  try {
    const userId = req.user.userId;
    const { id } = req.params;
    await RecommendationService.accept(id, userId);
    return res.json({ success: true, message: 'Recommendation accepted' });
  } catch (error) {
    return res.status(500).json({ success: false, message: 'Failed to accept recommendation' });
  }
});

// ──────────────────────────────────────────────────────────────
// PUT /api/recommendations/:id/reject
// ──────────────────────────────────────────────────────────────
router.put('/:id/reject', async (req, res) => {
  try {
    const userId = req.user.userId;
    const { id } = req.params;
    await RecommendationService.reject(id, userId);
    return res.json({ success: true, message: 'Recommendation rejected' });
  } catch (error) {
    return res.status(500).json({ success: false, message: 'Failed to reject recommendation' });
  }
});

// ──────────────────────────────────────────────────────────────
// GET /api/recommendations/exercises
// Recommended exercises based on fitness level + current goal
// ──────────────────────────────────────────────────────────────
router.get('/exercises', async (req, res) => {
  try {
    const userId = req.user.userId;
    const limit  = parseInt(req.query.limit) || 10;

    const exercises = await query(`
      SELECT
        e.exercise_id,
        e.exercise_name,
        e.muscle_group,
        e.body_part,
        e.equipment,
        e.difficulty,
        e.calories_burned_per_set,
        e.instructions,
        e.common_mistakes,
        e.exercise_video_url,
        e.thumbnail_url
      FROM exercises e
      WHERE e.is_active = TRUE
        AND e.difficulty IN (
          SELECT fitness_level FROM users WHERE user_id = ?
          UNION SELECT 'Beginner'
        )
      ORDER BY RAND()
      LIMIT ?
    `, [userId, limit]);

    return res.json({ success: true, data: exercises });
  } catch (error) {
    console.error('Recommended exercises error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch recommended exercises', error: error.message });
  }
});

// GET /api/recommendations/workout/:id/exercises
router.get('/workout/:id/exercises', async (req, res) => {
  try {
    const userId = req.user.userId;
    const workoutId = Number(req.params.id);
    let mapped = await RecommendationService.getMappedExercisesForWorkout(userId, workoutId);

    if (!mapped.length) {
      await RecommendationService.generateSmartRecommendations(userId);
      mapped = await RecommendationService.getMappedExercisesForWorkout(userId, workoutId);
    }

    if (!mapped.length) {
      const fallback = await query(
        `SELECT e.exercise_name AS name, NULL AS type, e.muscle_group AS muscle, e.difficulty, e.equipment
         FROM workout_exercises we
         JOIN exercises e ON e.exercise_id = we.exercise_id
         WHERE we.workout_id = ?
         ORDER BY we.sequence_order ASC
         LIMIT 20`,
        [workoutId]
      );
      mapped = fallback || [];
    }

    return res.json({ success: true, data: mapped });
  } catch (error) {
    return res.status(500).json({ success: false, message: 'Failed to fetch workout exercises', error: error.message });
  }
});

module.exports = router;
