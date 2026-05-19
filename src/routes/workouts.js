const express = require('express');
const router = express.Router();
const { query } = require('../config/database');
const RecommendationService = require('../services/recommendationService');
const WorkoutPlanService = require('../services/workoutPlanService');
const axios = require('axios');

const API_NINJAS_BASE = 'https://api.api-ninjas.com/v1/exercises';
const API_NINJAS_KEY = process.env.API_NINJAS_KEY || 'gQF3Q5h0MzPhbqppIInLQWdVckeN4zcvhPyZFesY';
const EXPLORE_MUSCLES = ['chest', 'biceps', 'triceps', 'quadriceps', 'hamstrings', 'abdominals', 'shoulders', 'lats', 'lower_back', 'calves', 'glutes'];

const mapCategory = (ex) => {
  const muscle = String(ex.muscle || '').toLowerCase();
  const type = String(ex.type || '').toLowerCase();
  const equipment = String(ex.equipment || '').toLowerCase();

  if (type.includes('plyometrics') || type.includes('cardio')) return 'HIIT';
  if (type.includes('powerlifting') || type.includes('strength')) return 'Strength';
  if (type.includes('stretching') || type.includes('yoga')) return 'Mobility';
  if (equipment.includes('body only') || equipment.includes('bodyweight')) return 'Bodyweight';
  if (equipment.includes('none') || equipment.includes('body')) return 'Home Workout';
  if (['chest', 'biceps', 'triceps', 'shoulders', 'lats'].includes(muscle)) return 'Upper/Lower';
  if (['quadriceps', 'hamstrings', 'glutes', 'calves'].includes(muscle)) return 'Upper/Lower';
  if (['abdominals', 'lower_back'].includes(muscle)) return 'Full Body';
  return 'Full Body';
};

const normalizeExploreRow = (row, idx = 0) => ({
  id: row.id || row.cache_id || `api-${idx + 1}`,
  name: row.name || row.exercise_name,
  type: row.type || row.exercise_type || 'strength',
  muscle: row.muscle || row.muscle_group || 'general',
  difficulty: row.difficulty || 'intermediate',
  equipment: row.equipment || 'bodyweight',
  category: row.category || mapCategory(row)
});

async function ensureExploreCacheTable() {
  await query(`
    CREATE TABLE IF NOT EXISTS exercise_api_cache (
      cache_id BIGINT PRIMARY KEY AUTO_INCREMENT,
      name VARCHAR(255) NOT NULL,
      exercise_type VARCHAR(100) NULL,
      muscle VARCHAR(100) NULL,
      difficulty VARCHAR(50) NULL,
      equipment VARCHAR(100) NULL,
      category VARCHAR(80) NULL,
      source VARCHAR(40) DEFAULT 'api_ninjas',
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
      UNIQUE KEY uq_cache_identity (name, muscle, equipment)
    )
  `);
}

async function fetchAndCacheExploreExercises() {
  const merged = [];
  for (const muscle of EXPLORE_MUSCLES) {
    try {
      const res = await axios.get(API_NINJAS_BASE, {
        params: { muscle },
        headers: { 'X-Api-Key': API_NINJAS_KEY },
        timeout: 9000
      });
      const rows = (res.data || []).map((e) => ({
        name: e.name,
        type: e.type,
        muscle: e.muscle,
        difficulty: e.difficulty,
        equipment: e.equipment,
        category: mapCategory(e)
      })).filter((e) => e.name);
      merged.push(...rows);
    } catch (_) {
      // continue with other muscles
    }
  }

  if (!merged.length) return [];

  for (const e of merged) {
    await query(
      `INSERT INTO exercise_api_cache (name, exercise_type, muscle, difficulty, equipment, category, source)
       VALUES (?, ?, ?, ?, ?, ?, 'api_ninjas')
       ON DUPLICATE KEY UPDATE
         exercise_type = VALUES(exercise_type),
         difficulty = VALUES(difficulty),
         category = VALUES(category),
         updated_at = NOW()`,
      [e.name, e.type || null, e.muscle || null, e.difficulty || null, e.equipment || null, e.category || 'Full Body']
    );
  }

  return merged;
}

// ============================================================
// GET PERSONALIZED MY PLAN (weekly split)
// ============================================================
router.get('/my-plan', async (req, res) => {
  try {
    const userId = req.user.userId;
    const plan = await WorkoutPlanService.getMyPlan(userId);
    return res.json({ success: true, data: plan });
  } catch (error) {
    console.error('Error fetching my plan:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch my workout plan', error: error.message });
  }
});

// ============================================================
// REGENERATE PERSONALIZED MY PLAN
// ============================================================
router.post('/my-plan/regenerate', async (req, res) => {
  try {
    const userId = req.user.userId;
    const plan = await WorkoutPlanService.generateUserWorkoutPlan(userId, { forceRegenerate: true });
    return res.json({ success: true, message: 'Workout plan regenerated', data: plan });
  } catch (error) {
    console.error('Error regenerating plan:', error);
    return res.status(500).json({ success: false, message: 'Failed to regenerate workout plan', error: error.message });
  }
});

// ============================================================
// GET EXPLORE LIBRARY (global exercises/workout catalog)
// ============================================================
router.get('/explore-library', async (req, res) => {
  try {
    const q = String(req.query.q || '').trim().toLowerCase();
    const category = String(req.query.category || 'All');
    const difficulty = String(req.query.difficulty || '');
    const type = String(req.query.type || '');

    await ensureExploreCacheTable();

    let rows = [];
    const stale = await query(`
      SELECT COUNT(*) AS cnt
      FROM exercise_api_cache
      WHERE updated_at >= DATE_SUB(NOW(), INTERVAL 6 HOUR)
    `).catch(() => [{ cnt: 0 }]);

    if ((stale[0]?.cnt || 0) === 0) {
      await fetchAndCacheExploreExercises();
    }

    rows = await query(`
      SELECT cache_id, name, exercise_type AS type, muscle, difficulty, equipment, category
      FROM exercise_api_cache
      ORDER BY updated_at DESC
      LIMIT 500
    `).catch(() => []);

    // If API/cache failed, use local DB exercises as fallback
    if (!rows.length) {
      rows = await query(`
        SELECT exercise_id AS cache_id, exercise_name AS name, body_part AS type, muscle_group AS muscle, difficulty, equipment, 'Full Body' AS category
        FROM exercises
        WHERE is_active = TRUE
        ORDER BY created_at DESC
        LIMIT 500
      `).catch(() => []);
    }

    const normalized = rows.map(normalizeExploreRow).filter((r) => r.name);
    const filtered = normalized.filter((r) => {
      const hitQ = !q || r.name.toLowerCase().includes(q) || r.muscle.toLowerCase().includes(q) || r.type.toLowerCase().includes(q);
      const hitCat = category === 'All' || r.category === category;
      const hitDiff = !difficulty || r.difficulty === difficulty;
      const hitType = !type || r.type === type;
      return hitQ && hitCat && hitDiff && hitType;
    });

    return res.json({ success: true, data: filtered });
  } catch (error) {
    console.error('Explore library error:', error);
    return res.status(500).json({ success: false, message: 'Failed to load explore library', error: error.message });
  }
});

// ============================================================
// GET ALL WORKOUTS
// ============================================================
router.get('/', async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 10;
    const offset = (page - 1) * limit;

    // Get total count (safe – is_active may not exist yet)
    let total = 0;
    try {
      const c = await query('SELECT COUNT(*) as total FROM workouts WHERE is_active = 1');
      total = c[0].total;
    } catch (_) {
      try { const c = await query('SELECT COUNT(*) as total FROM workouts'); total = c[0].total; } catch (_2) {}
    }

    // Get paginated workouts with goal information
    const sql = `
      SELECT
        w.workout_id,
        w.workout_name,
        w.description,
        w.duration_minutes,
        w.difficulty,
        w.estimated_calories,
        w.workout_video_url AS video_url,
        w.thumbnail_url,
        w.category,
        w.target_goal,
        w.fitness_level,
        w.created_at,
        g.goal_name,
        g.goal_id,
        COUNT(DISTINCT we.exercise_id) as exercise_count
      FROM workouts w
      LEFT JOIN goals g ON w.goal_id = g.goal_id
      LEFT JOIN workout_exercises we ON w.workout_id = we.workout_id
      WHERE w.is_active = 1
      GROUP BY
        w.workout_id, w.workout_name, w.description, w.duration_minutes,
        w.difficulty, w.estimated_calories, w.workout_video_url, w.thumbnail_url,
        w.category, w.target_goal, w.fitness_level, w.created_at, g.goal_name, g.goal_id
      ORDER BY w.created_at DESC
      LIMIT ? OFFSET ?
    `;

    let results;
    try {
      results = await query(sql, [limit, offset]);
    } catch (_err) {
      // Fallback when professional columns are not yet migrated
      const fallbackSql = `
        SELECT
          w.workout_id,
          w.workout_name,
          w.description,
          w.duration_minutes,
          w.difficulty,
          w.estimated_calories,
          NULL AS video_url,
          NULL AS thumbnail_url,
          NULL AS category,
          NULL AS target_goal,
          NULL AS fitness_level,
          w.created_at,
          g.goal_name,
          g.goal_id,
          COUNT(DISTINCT we.exercise_id) as exercise_count
        FROM workouts w
        LEFT JOIN goals g ON w.goal_id = g.goal_id
        LEFT JOIN workout_exercises we ON w.workout_id = we.workout_id
        WHERE w.is_active = 1
        GROUP BY
          w.workout_id, w.workout_name, w.description, w.duration_minutes,
          w.difficulty, w.estimated_calories, w.created_at, g.goal_name, g.goal_id
        ORDER BY w.created_at DESC
        LIMIT ? OFFSET ?
      `;
      results = await query(fallbackSql, [limit, offset]);
    }

    res.json({
      success: true,
      data: results,
      pagination: {
        page,
        limit,
        total,
        pages: Math.ceil(total / limit)
      }
    });
  } catch (error) {
    console.error('Error fetching workouts:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch workouts',
      error: error.message
    });
  }
});

// ============================================================
// GET WORKOUT BY ID
// ============================================================
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const userId = req.user?.userId;

    // Get workout details
    const workoutSql = `
      SELECT
        w.workout_id,
        w.workout_name,
        w.description,
        w.duration_minutes,
        w.difficulty,
        w.estimated_calories,
        w.workout_video_url AS video_url,
        w.thumbnail_url,
        w.category,
        w.target_goal,
        w.fitness_level,
        w.created_at,
        g.goal_name,
        g.goal_id
      FROM workouts w
      LEFT JOIN goals g ON w.goal_id = g.goal_id
      WHERE w.workout_id = ? AND w.is_active = 1
    `;

    let workoutResults;
    try {
      workoutResults = await query(workoutSql, [id]);
    } catch (_err) {
      const fallbackWorkoutSql = `
        SELECT
          w.workout_id,
          w.workout_name,
          w.description,
          w.duration_minutes,
          w.difficulty,
          w.estimated_calories,
          NULL AS video_url,
          NULL AS thumbnail_url,
          NULL AS category,
          NULL AS target_goal,
          NULL AS fitness_level,
          w.created_at,
          g.goal_name,
          g.goal_id
        FROM workouts w
        LEFT JOIN goals g ON w.goal_id = g.goal_id
        WHERE w.workout_id = ? AND w.is_active = 1
      `;
      workoutResults = await query(fallbackWorkoutSql, [id]);
    }

    if (!workoutResults || workoutResults.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Workout not found'
      });
    }

    const workout = workoutResults[0];

    // Get exercises in this workout
    const exercisesSql = `
      SELECT
        e.exercise_id,
        e.exercise_name,
        e.muscle_group,
        e.body_part,
        e.equipment,
        e.difficulty,
        we.sets,
        we.reps,
        we.rest_time_seconds,
        we.sequence_order
      FROM workout_exercises we
      JOIN exercises e ON we.exercise_id = e.exercise_id
      WHERE we.workout_id = ?
      ORDER BY we.sequence_order ASC
    `;

    let exercises = await query(exercisesSql, [id]);
    if ((!exercises || exercises.length === 0) && userId) {
      const mapped = await RecommendationService.getMappedExercisesForWorkout(userId, Number(id));
      exercises = (mapped || []).map((ex, idx) => ({
        exercise_id: `mapped-${idx + 1}`,
        exercise_name: ex.name,
        muscle_group: ex.muscle,
        body_part: ex.type,
        equipment: ex.equipment,
        difficulty: ex.difficulty,
        sets: 3,
        reps: '10-12',
        rest_time_seconds: 60,
        sequence_order: idx + 1
      }));
    }

    res.json({
      success: true,
      data: {
        ...workout,
        exercises
      }
    });
  } catch (error) {
    console.error('Error fetching workout:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch workout',
      error: error.message
    });
  }
});

// ============================================================
// CREATE NEW WORKOUT
// ============================================================
router.post('/', async (req, res) => {
  try {
    const { workout_name, description, duration_minutes, difficulty, estimated_calories, goal_id, exercises } = req.body;

    // Validation
    if (!workout_name || !duration_minutes || !goal_id) {
      return res.status(400).json({
        success: false,
        message: 'Missing required fields'
      });
    }

    const sql = `
      INSERT INTO workouts (
        workout_name,
        description,
        duration_minutes,
        difficulty,
        estimated_calories,
        goal_id,
        is_active
      ) VALUES (?, ?, ?, ?, ?, ?, 1)
    `;

    const results = await query(sql, [
      workout_name,
      description || null,
      duration_minutes,
      difficulty || 'Intermediate',
      estimated_calories || 0,
      goal_id
    ]);

    const workoutId = results.insertId;

    // Add exercises if provided
    if (exercises && Array.isArray(exercises) && exercises.length > 0) {
      for (let i = 0; i < exercises.length; i++) {
        const { exercise_id, sets, reps, rest_time_seconds } = exercises[i];
        if (exercise_id) {
          await query(
            'INSERT INTO workout_exercises (workout_id, exercise_id, sequence_order, sets, reps, rest_time_seconds) VALUES (?, ?, ?, ?, ?, ?)',
            [workoutId, exercise_id, i + 1, sets || 3, reps || 10, rest_time_seconds || 60]
          );
        }
      }
    }

    res.status(201).json({
      success: true,
      message: 'Workout created successfully',
      data: {
        workout_id: workoutId,
        workout_name
      }
    });
  } catch (error) {
    console.error('Error creating workout:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to create workout',
      error: error.message
    });
  }
});

module.exports = router;
