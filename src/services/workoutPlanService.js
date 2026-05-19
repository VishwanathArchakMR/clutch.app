const axios = require('axios');
const db = require('../config/database');

const API_NINJAS_BASE = 'https://api.api-ninjas.com/v1/exercises';
const API_NINJAS_KEY = process.env.API_NINJAS_KEY || 'gQF3Q5h0MzPhbqppIInLQWdVckeN4zcvhPyZFesY';

const DAYS = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

class WorkoutPlanService {
  static async ensureTables() {
    await db.query(`
      CREATE TABLE IF NOT EXISTS user_workout_plans (
        plan_id BIGINT PRIMARY KEY AUTO_INCREMENT,
        user_id INT NOT NULL,
        plan_name VARCHAR(255) NOT NULL,
        goal_key VARCHAR(50) NOT NULL,
        experience_level VARCHAR(50) NULL,
        training_intensity VARCHAR(50) NULL,
        equipment_access VARCHAR(100) NULL,
        days_per_week INT NOT NULL DEFAULT 4,
        status VARCHAR(20) NOT NULL DEFAULT 'Active',
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        INDEX idx_user_status (user_id, status)
      )
    `);

    await db.query(`
      CREATE TABLE IF NOT EXISTS user_workout_plan_days (
        day_id BIGINT PRIMARY KEY AUTO_INCREMENT,
        plan_id BIGINT NOT NULL,
        day_name VARCHAR(10) NOT NULL,
        day_order INT NOT NULL,
        workout_id INT NULL,
        focus_area VARCHAR(120) NULL,
        duration_minutes INT NULL,
        difficulty VARCHAR(50) NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        UNIQUE KEY uq_plan_day (plan_id, day_name)
      )
    `);

    await db.query(`
      CREATE TABLE IF NOT EXISTS user_workout_plan_exercises (
        plan_exercise_id BIGINT PRIMARY KEY AUTO_INCREMENT,
        day_id BIGINT NOT NULL,
        sequence_order INT NOT NULL DEFAULT 1,
        exercise_name VARCHAR(255) NOT NULL,
        exercise_type VARCHAR(100) NULL,
        muscle VARCHAR(100) NULL,
        difficulty VARCHAR(50) NULL,
        equipment VARCHAR(100) NULL,
        sets_count INT NOT NULL DEFAULT 3,
        reps_range VARCHAR(20) NOT NULL DEFAULT '8-12',
        thumbnail_url TEXT NULL,
        instructions TEXT NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    `);

    try {
      const indexes = await db.query(`SHOW INDEX FROM user_workout_plans WHERE Key_name = 'uq_user_active_plan'`);
      if (indexes.length) {
        await db.query(`ALTER TABLE user_workout_plans DROP INDEX uq_user_active_plan`);
      }
    } catch (_) {}
  }

  static normalizeGoal(goal = '') {
    const g = String(goal).trim().toLowerCase().replace(/\s+/g, '_');
    const map = {
      weight_loss: ['weight_loss', 'fat_loss', 'lose_weight', 'calorie_deficit'],
      muscle_gain: ['muscle_gain', 'hypertrophy', 'gain_muscle'],
      strength: ['strength', 'power'],
      endurance: ['endurance', 'stamina'],
      flexibility: ['flexibility', 'mobility'],
      stay_fit: ['stay_fit', 'maintenance', 'general_fitness', 'general']
    };
    const hit = Object.entries(map).find(([, vals]) => vals.includes(g));
    return hit ? hit[0] : (g || 'stay_fit');
  }

  static templateForGoal(goalKey, daysPerWeek) {
    const base = {
      weight_loss: ['HIIT Full Body', 'Cardio Conditioning', 'Fat Burn Circuit', 'Core + Mobility', 'HIIT Intervals', 'Recovery Cardio'],
      muscle_gain: ['Push', 'Pull', 'Legs', 'Upper Hypertrophy', 'Lower Hypertrophy', 'Arms + Core'],
      strength: ['Compound Push', 'Compound Pull', 'Heavy Legs', 'Power Upper', 'Power Lower', 'Core + Stability'],
      endurance: ['Stamina Circuit', 'Cardio Base', 'Athletic Conditioning', 'Intervals', 'Tempo Endurance', 'Mobility'],
      flexibility: ['Yoga Flow', 'Mobility Lower', 'Mobility Upper', 'Core Control', 'Stretch + Balance', 'Recovery Flow'],
      stay_fit: ['Full Body A', 'Full Body B', 'Cardio + Core', 'Strength Mix', 'Conditioning', 'Mobility']
    };
    return (base[goalKey] || base.stay_fit).slice(0, Math.max(1, Math.min(6, daysPerWeek)));
  }

  static musclesForFocus(focus, goalKey) {
    const f = String(focus).toLowerCase();
    if (f.includes('push')) return ['chest', 'triceps', 'shoulders'];
    if (f.includes('pull')) return ['lats', 'biceps', 'lower_back'];
    if (f.includes('leg')) return ['quadriceps', 'hamstrings', 'glutes'];
    if (f.includes('cardio')) return ['abdominals', 'quadriceps', 'calves'];
    if (f.includes('core')) return ['abdominals', 'lower_back'];
    if (f.includes('mobility') || f.includes('yoga') || f.includes('stretch')) return ['hamstrings', 'calves', 'lower_back'];
    const fallback = {
      weight_loss: ['abdominals', 'quadriceps', 'glutes'],
      muscle_gain: ['chest', 'back', 'quadriceps'],
      strength: ['quadriceps', 'lower_back', 'chest'],
      endurance: ['quadriceps', 'calves', 'abdominals'],
      flexibility: ['hamstrings', 'lower_back', 'calves'],
      stay_fit: ['chest', 'back', 'quadriceps']
    };
    return fallback[goalKey] || fallback.stay_fit;
  }

  static repsForGoal(goalKey, intensity) {
    const intense = String(intensity || '').toLowerCase();
    if (goalKey === 'strength') return intense.includes('high') ? '3-5' : '4-6';
    if (goalKey === 'weight_loss' || goalKey === 'endurance') return '12-15';
    if (goalKey === 'flexibility') return '30-45s';
    return intense.includes('high') ? '6-10' : '8-12';
  }

  static async fetchExercisesByMuscle(muscle) {
    if (!API_NINJAS_KEY) return [];
    try {
      const res = await axios.get(API_NINJAS_BASE, {
        params: { muscle },
        headers: { 'X-Api-Key': API_NINJAS_KEY },
        timeout: 10000
      });
      return (res.data || []).map((x) => ({
        name: x.name,
        type: x.type,
        muscle: x.muscle,
        difficulty: x.difficulty,
        equipment: x.equipment
      }));
    } catch (_) {
      return [];
    }
  }

  static async fetchFallbackDbExercises(muscles) {
    try {
      const placeholders = muscles.map(() => '?').join(',');
      const rows = await db.query(
        `SELECT exercise_name AS name, body_part AS type, muscle_group AS muscle, difficulty, equipment
         FROM exercises
         WHERE is_active = TRUE AND muscle_group IN (${placeholders})
         ORDER BY created_at DESC
         LIMIT 30`,
        muscles
      );
      return rows || [];
    } catch (_) {
      return [];
    }
  }

  static async pickExercisesForDay(goalKey, focusArea, intensity) {
    const muscles = this.musclesForFocus(focusArea, goalKey);
    const apiResults = await Promise.all(muscles.map((m) => this.fetchExercisesByMuscle(m)));
    const pool = apiResults.flat().filter((x) => x?.name);
    const fallbackPool = pool.length ? pool : await this.fetchFallbackDbExercises(muscles);
    const chosen = fallbackPool.slice(0, 6);
    const reps = this.repsForGoal(goalKey, intensity);
    return chosen.map((x, i) => ({
      sequence_order: i + 1,
      exercise_name: x.name,
      exercise_type: x.type || 'strength',
      muscle: x.muscle || 'general',
      difficulty: x.difficulty || 'intermediate',
      equipment: x.equipment || 'bodyweight',
      sets_count: 3,
      reps_range: reps
    }));
  }

  static async chooseWorkoutsForPlan(goalKey, experience, daysPerWeek) {
    const limit = Math.max(6, daysPerWeek * 2);
    const rows = await db.query(`
      SELECT w.workout_id, w.workout_name, w.duration_minutes, w.difficulty, w.category, g.goal_name
      FROM workouts w
      LEFT JOIN goals g ON g.goal_id = w.goal_id
      WHERE w.is_active = TRUE
      ORDER BY w.created_at DESC
      LIMIT ?
    `, [limit]).catch(() => []);

    const normalizedExp = String(experience || '').toLowerCase();
    const best = (rows || []).filter((w) => {
      const d = String(w.difficulty || '').toLowerCase();
      if (!normalizedExp) return true;
      if (normalizedExp.includes('begin') && d.includes('advanced')) return false;
      return true;
    });
    return best.length ? best : (rows || []);
  }

  static async generateUserWorkoutPlan(userId, { forceRegenerate = false } = {}) {
    await this.ensureTables();

    const profileRows = await db.query(`
      SELECT u.fitness_level, u.workout_frequency, u.available_time_mins, u.workout_preference, u.target_transformation,
             up.intensity_pref, g.goal_name
      FROM users u
      LEFT JOIN user_preferences up ON up.user_id = u.user_id
      LEFT JOIN user_goals ug ON ug.user_id = u.user_id AND ug.status = 'Active'
      LEFT JOIN goals g ON g.goal_id = ug.goal_id
      WHERE u.user_id = ?
      LIMIT 1
    `, [userId]);
    const p = profileRows[0] || {};

    const goalKey = this.normalizeGoal(p.goal_name || p.target_transformation || 'stay_fit');
    const daysPerWeek = Math.max(1, Math.min(6, Number(p.workout_frequency || 4)));
    const experience = p.fitness_level || 'Intermediate';
    const intensity = p.intensity_pref || 'Moderate';
    const equipment = p.workout_preference || 'Mixed';
    const templates = this.templateForGoal(goalKey, daysPerWeek);
    const library = await this.chooseWorkoutsForPlan(goalKey, experience, daysPerWeek);

    if (forceRegenerate) {
      await db.query(`UPDATE user_workout_plans SET status = 'Archived', updated_at = NOW() WHERE user_id = ? AND status = 'Active'`, [userId]);
    } else {
      const existing = await db.query(`SELECT plan_id FROM user_workout_plans WHERE user_id = ? AND status = 'Active' LIMIT 1`, [userId]);
      if (existing.length) return this.getMyPlan(userId);
    }

    const planName = `${daysPerWeek}-Day ${goalKey.replace('_', ' ')} routine`;
    const planInsert = await db.query(`
      INSERT INTO user_workout_plans (user_id, plan_name, goal_key, experience_level, training_intensity, equipment_access, days_per_week, status)
      VALUES (?, ?, ?, ?, ?, ?, ?, 'Active')
    `, [userId, planName, goalKey, experience, intensity, equipment, daysPerWeek]);
    const planId = planInsert.insertId;

    for (let i = 0; i < daysPerWeek; i += 1) {
      const workout = library[i % Math.max(1, library.length)] || {};
      const focus = templates[i] || `Day ${i + 1} Training`;
      const dayInsert = await db.query(`
        INSERT INTO user_workout_plan_days (plan_id, day_name, day_order, workout_id, focus_area, duration_minutes, difficulty)
        VALUES (?, ?, ?, ?, ?, ?, ?)
      `, [
        planId,
        DAYS[i],
        i + 1,
        workout.workout_id || null,
        focus,
        workout.duration_minutes || p.available_time_mins || 45,
        workout.difficulty || experience
      ]);
      const dayId = dayInsert.insertId;

      const exercises = await this.pickExercisesForDay(goalKey, focus, intensity);
      for (const ex of exercises) {
        await db.query(`
          INSERT INTO user_workout_plan_exercises
          (day_id, sequence_order, exercise_name, exercise_type, muscle, difficulty, equipment, sets_count, reps_range)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        `, [
          dayId, ex.sequence_order, ex.exercise_name, ex.exercise_type, ex.muscle,
          ex.difficulty, ex.equipment, ex.sets_count, ex.reps_range
        ]);
      }
    }

    return this.getMyPlan(userId);
  }

  static async getMyPlan(userId) {
    await this.ensureTables();
    let planRows = await db.query(`
      SELECT * FROM user_workout_plans
      WHERE user_id = ? AND status = 'Active'
      ORDER BY updated_at DESC
      LIMIT 1
    `, [userId]);
    if (!planRows.length) {
      return this.generateUserWorkoutPlan(userId, { forceRegenerate: true });
    }
    const plan = planRows[0];
    const days = await db.query(`
      SELECT d.day_id, d.day_name, d.day_order, d.workout_id, d.focus_area, d.duration_minutes, d.difficulty,
             w.workout_name, w.category, w.target_goal
      FROM user_workout_plan_days d
      LEFT JOIN workouts w ON w.workout_id = d.workout_id
      WHERE d.plan_id = ?
      ORDER BY d.day_order ASC
    `, [plan.plan_id]);

    const dayIds = days.map((d) => d.day_id);
    let exercises = [];
    if (dayIds.length) {
      const placeholders = dayIds.map(() => '?').join(',');
      exercises = await db.query(`
        SELECT day_id, sequence_order, exercise_name, exercise_type, muscle, difficulty, equipment, sets_count, reps_range, thumbnail_url
        FROM user_workout_plan_exercises
        WHERE day_id IN (${placeholders})
        ORDER BY day_id, sequence_order
      `, dayIds);
    }

    const byDay = new Map();
    for (const ex of exercises) {
      if (!byDay.has(ex.day_id)) byDay.set(ex.day_id, []);
      byDay.get(ex.day_id).push(ex);
    }

    const enrichedDays = days.map((d) => ({
      ...d,
      exercises: byDay.get(d.day_id) || [],
      total_exercises: (byDay.get(d.day_id) || []).length
    }));

    const allMuscles = new Set(exercises.map((e) => e.muscle).filter(Boolean));
    const allEquipment = [...new Set(exercises.map((e) => e.equipment).filter(Boolean))];

    return {
      plan_id: plan.plan_id,
      plan_name: plan.plan_name,
      goal_key: plan.goal_key,
      days_per_week: plan.days_per_week,
      experience_level: plan.experience_level,
      training_intensity: plan.training_intensity,
      equipment_access: plan.equipment_access,
      days: enrichedDays,
      summary: {
        total_days: enrichedDays.length,
        total_exercises: exercises.length,
        muscle_group_coverage: allMuscles.size,
        equipment_used: allEquipment
      }
    };
  }
}

module.exports = WorkoutPlanService;
