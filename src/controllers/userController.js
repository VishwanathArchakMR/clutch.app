// ============================================================
// User Controller – Enhanced with profile completion, onboarding,
// preferences, and extended profile fields
// ============================================================

const User    = require('../models/User');
const db      = require('../config/database');
const DietRecommendationService = require('../services/dietRecommendationService');

// ─────────────────────────────────────────────────────────────
// GET /api/users/profile
// ─────────────────────────────────────────────────────────────
exports.getProfile = async (req, res) => {
  try {
    const userId  = req.user.userId;
    const profile = await User.getProfileWithStats(userId);
    if (!profile) return res.status(404).json({ success: false, message: 'User not found' });

    const score = await User.calculateProfileScore(userId);

    // Missing fields — guard against columns that may not exist yet
    const missing = [];
    if (!profile.height)                                   missing.push('height');
    if (!profile.weight)                                   missing.push('weight');
    if (!profile.age)                                      missing.push('age');
    if (!profile.gender)                                   missing.push('gender');
    if (profile.physical_condition !== undefined && !profile.physical_condition) missing.push('physical_condition');
    if (profile.workout_preference  !== undefined && !profile.workout_preference)  missing.push('workout_preference');
    if (profile.onboarding_completed !== undefined && !profile.onboarding_completed) missing.push('onboarding');

    return res.status(200).json({
      success: true,
      data: {
        ...profile,
        profile_score:    score,
        missing_fields:   missing,
        profile_complete: missing.length === 0,
        bmi: profile.calculated_bmi || profile.bmi || null
      }
    });
  } catch (error) {
    console.error('Get profile error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch profile', error: error.message });
  }
};

// ─────────────────────────────────────────────────────────────
// PUT /api/users/profile  (basic fields)
// ─────────────────────────────────────────────────────────────
exports.updateProfile = async (req, res) => {
  try {
    const userId = req.user.userId;
    const { name, age, gender, height, weight, fitness_level } = req.body;

    const updated = await User.update(userId, { name, age, gender, height, weight, fitness_level });

    // Recalculate profile score
    const score = await User.calculateProfileScore(userId);

    return res.status(200).json({
      success: true,
      message: 'Profile updated successfully',
      data: { ...updated, profile_score: score }
    });
  } catch (error) {
    console.error('Update profile error:', error);
    return res.status(500).json({ success: false, message: 'Failed to update profile' });
  }
};

// ─────────────────────────────────────────────────────────────
// PUT /api/users/profile/extended  (new fields)
// ─────────────────────────────────────────────────────────────
exports.updateExtendedProfile = async (req, res) => {
  try {
    const userId = req.user.userId;
    const {
      physical_condition,
      medical_limitations,
      workout_preference,
      workout_frequency,
      available_time_mins,
      target_transformation,
      timeline_weeks
    } = req.body;

    const sql = `
      UPDATE users SET
        physical_condition   = COALESCE(?, physical_condition),
        medical_limitations  = COALESCE(?, medical_limitations),
        workout_preference   = COALESCE(?, workout_preference),
        workout_frequency    = COALESCE(?, workout_frequency),
        available_time_mins  = COALESCE(?, available_time_mins),
        target_transformation = COALESCE(?, target_transformation),
        timeline_weeks       = COALESCE(?, timeline_weeks),
        updated_at           = NOW()
      WHERE user_id = ?
    `;
    await db.query(sql, [
      physical_condition, medical_limitations, workout_preference,
      workout_frequency, available_time_mins, target_transformation,
      timeline_weeks, userId
    ]);

    const score = await User.calculateProfileScore(userId);
    const updated = await User.getProfileWithStats(userId);

    return res.status(200).json({
      success: true,
      message: 'Extended profile updated successfully',
      data: { ...updated, profile_score: score }
    });
  } catch (error) {
    console.error('Update extended profile error:', error);
    return res.status(500).json({ success: false, message: 'Failed to update extended profile' });
  }
};

// ─────────────────────────────────────────────────────────────
// GET /api/users/preferences
// ─────────────────────────────────────────────────────────────
exports.getPreferences = async (req, res) => {
  try {
    const userId = req.user.userId;
    const rows = await db.query('SELECT * FROM user_preferences WHERE user_id = ?', [userId]);
    if (!rows.length) {
      try { await db.query('INSERT IGNORE INTO user_preferences (user_id) VALUES (?)', [userId]); } catch (e) {}
      return res.status(200).json({ success: true, data: { user_id: userId } });
    }
    return res.status(200).json({ success: true, data: rows[0] });
  } catch (error) {
    // user_preferences table may not exist yet — return empty gracefully
    console.warn('getPreferences (table may not exist yet):', error.message);
    return res.status(200).json({ success: true, data: { user_id: req.user.userId } });
  }
};

// ─────────────────────────────────────────────────────────────
// PUT /api/users/preferences
// ─────────────────────────────────────────────────────────────
exports.updatePreferences = async (req, res) => {
  try {
    const userId = req.user.userId;
    const {
      diet_type,
      food_allergies,
      preferred_session_time,
      intensity_pref,
      rest_days_pref,
      hydration_goal_liters
    } = req.body;

    const sql = `
      INSERT INTO user_preferences (user_id, diet_type, food_allergies, preferred_session_time, intensity_pref, rest_days_pref, hydration_goal_liters)
      VALUES (?, ?, ?, ?, ?, ?, ?)
      ON DUPLICATE KEY UPDATE
        diet_type              = COALESCE(VALUES(diet_type), diet_type),
        food_allergies         = COALESCE(VALUES(food_allergies), food_allergies),
        preferred_session_time = COALESCE(VALUES(preferred_session_time), preferred_session_time),
        intensity_pref         = COALESCE(VALUES(intensity_pref), intensity_pref),
        rest_days_pref         = COALESCE(VALUES(rest_days_pref), rest_days_pref),
        hydration_goal_liters  = COALESCE(VALUES(hydration_goal_liters), hydration_goal_liters),
        updated_at             = NOW()
    `;
    await db.query(sql, [
      userId, diet_type, food_allergies, preferred_session_time,
      intensity_pref, rest_days_pref, hydration_goal_liters
    ]);

    const score = await User.calculateProfileScore(userId);

    return res.status(200).json({
      success: true,
      message: 'Preferences saved',
      data: { profile_score: score }
    });
  } catch (error) {
    console.error('Update preferences error:', error);
    return res.status(500).json({ success: false, message: 'Failed to update preferences' });
  }
};

// ─────────────────────────────────────────────────────────────
// POST /api/users/onboarding
// Saves all onboarding data and marks onboarding_completed = TRUE
// Triggers recommendations generation automatically
// ─────────────────────────────────────────────────────────────
exports.completeOnboarding = async (req, res) => {
  try {
    const userId = req.user.userId;
    const {
      fitness_goal, target_transformation, timeline_weeks,
      workouts_per_week, available_time_mins,
      equipment_access, workout_preference,
      experience_level, fitness_level,
      physical_condition, medical_limitations,
      diet_type, food_allergies, intensity_pref
    } = req.body;

    // 1. Try extended UPDATE first; fall back to basic if new columns missing
    try {
      await db.query(`
        UPDATE users SET
          fitness_level         = COALESCE(?, fitness_level),
          physical_condition    = COALESCE(?, physical_condition),
          medical_limitations   = COALESCE(?, medical_limitations),
          workout_preference    = COALESCE(?, workout_preference),
          workout_frequency     = COALESCE(?, workout_frequency),
          available_time_mins   = COALESCE(?, available_time_mins),
          target_transformation = COALESCE(?, target_transformation),
          timeline_weeks        = COALESCE(?, timeline_weeks),
          onboarding_completed  = TRUE,
          updated_at            = NOW()
        WHERE user_id = ?
      `, [
        experience_level || fitness_level || null,
        physical_condition || null,
        medical_limitations || null,
        workout_preference || equipment_access || null,
        workouts_per_week ? parseInt(workouts_per_week) : null,
        available_time_mins ? parseInt(available_time_mins) : null,
        target_transformation || null,
        timeline_weeks ? parseInt(timeline_weeks) : null,
        userId
      ]);
    } catch (e) {
      // New columns don't exist yet - still persist onboarding completion
      console.warn('Extended onboarding update failed, using basic update:', e.message);
      await db.query(
        'UPDATE users SET fitness_level = COALESCE(?, fitness_level), onboarding_completed = TRUE, updated_at = NOW() WHERE user_id = ?',
        [experience_level || fitness_level || null, userId]
      );
    }

    // Ensure onboarding completion flag is set in all schema variants
    try {
      await db.query('UPDATE users SET onboarding_completed = TRUE, updated_at = NOW() WHERE user_id = ?', [userId]);
    } catch (_) {}
    // 2. Upsert user preferences (graceful if table missing)
    try {
      await db.query(`
        INSERT INTO user_preferences (user_id, diet_type, food_allergies, intensity_pref)
        VALUES (?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE
          diet_type      = COALESCE(VALUES(diet_type), diet_type),
          food_allergies = COALESCE(VALUES(food_allergies), food_allergies),
          intensity_pref = COALESCE(VALUES(intensity_pref), intensity_pref),
          updated_at     = NOW()
      `, [userId, diet_type || null, food_allergies || null, intensity_pref || null]);
    } catch (e) { console.warn('Preferences table not ready:', e.message); }

    // 3. Resolve goal_id by goal name/category (avoid hardcoded ids)
    let goalId = null;
    const normalizeGoal = (v = '') => String(v).trim().toLowerCase().replace(/\s+/g, '_');
    const goalAliases = {
      weight_loss: ['weight_loss', 'fat_loss', 'lose_weight'],
      muscle_gain: ['muscle_gain', 'hypertrophy', 'gain_muscle'],
      strength: ['strength'],
      endurance: ['endurance', 'stamina'],
      flexibility: ['flexibility', 'mobility'],
      stay_fit: ['stay_fit', 'maintenance', 'general', 'general_fitness']
    };
    const toCanonicalGoal = (value = "") => {
      const key = normalizeGoal(value);
      const hit = Object.entries(goalAliases).find(([, vals]) => vals.includes(key));
      return hit ? hit[0] : key;
    };
    const canonicalGoal = toCanonicalGoal(fitness_goal);
    let goalRows = [];
    try {
      goalRows = await db.query('SELECT goal_id, goal_name, category FROM goals');
    } catch (_) {
      try {
        // category column may not exist yet — select without it
        goalRows = (await db.query('SELECT goal_id, goal_name FROM goals')).map(g => ({ ...g, category: null }));
      } catch (_2) { /* goals table issue — skip goal resolution */ }
    }

    for (const g of goalRows || []) {
      if (toCanonicalGoal(g.goal_name) === canonicalGoal || toCanonicalGoal(g.category || '') === canonicalGoal) {
        goalId = g.goal_id;
        break;
      }
    }

    if (goalId) {
      // Deactivate existing goals + set new goal — graceful if user_goals table missing
      try {
        await db.query(
          `UPDATE user_goals SET status = 'Paused' WHERE user_id = ? AND status = 'Active'`,
          [userId]
        );
        await db.query(`
          INSERT IGNORE INTO user_goals (user_id, goal_id, start_date, status)
          VALUES (?, ?, CURDATE(), 'Active')
          ON DUPLICATE KEY UPDATE status = 'Active', start_date = CURDATE()
        `, [userId, goalId]);
      } catch (e) {
        console.warn('user_goals update skipped (table may not exist yet):', e.message);
      }
    }

    // 4. Calculate BMI and profile score
    let bmiResult = null;
    try { bmiResult = await User.calculateBMI(userId); } catch (_) {}
    const score = await User.calculateProfileScore(userId);

    // 5. Persist onboarding analysis snapshot
    const bmiValue = bmiResult?.bmi || null;
    const canonicalGoalKey = canonicalGoal || normalizeGoal(fitness_goal);
    const analysis = {
      bmi: bmiValue,
      goal: canonicalGoalKey,
      fitness_level: experience_level || fitness_level || null,
      physical_condition: physical_condition || null,
      equipment_access: equipment_access || null,
      session_duration: available_time_mins ? parseInt(available_time_mins) : null,
      workout_days: workouts_per_week ? parseInt(workouts_per_week) : null,
      training_intensity: intensity_pref || null
    };
    try {
      await db.query(`
        CREATE TABLE IF NOT EXISTS user_onboarding_analysis (
          analysis_id BIGINT PRIMARY KEY AUTO_INCREMENT,
          user_id INT NOT NULL,
          analysis_json JSON NOT NULL,
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
          UNIQUE KEY uq_user_analysis (user_id)
        )
      `);
      await db.query(
        `INSERT INTO user_onboarding_analysis (user_id, analysis_json)
         VALUES (?, ?)
         ON DUPLICATE KEY UPDATE analysis_json = VALUES(analysis_json), updated_at = NOW()`,
        [userId, JSON.stringify(analysis)]
      );
    } catch (e) {
      console.warn('onboarding analysis snapshot skipped:', e.message);
    }

    // 6. Auto-generate personalized diet recommendations first
    const dietGeneration = await DietRecommendationService.generateForUser(userId).catch(e => {
      console.warn('Diet generation warning:', e.message);
      return { success: false };
    });

    // 7. Auto-generate personalized recommendations and workout plan
    const RecommendationService = require('../services/recommendationService');
    const WorkoutPlanService = require('../services/workoutPlanService');
    const recGeneration = await RecommendationService.generateSmartRecommendations(userId).catch(e => {
      console.warn('Auto-recommendation warning:', e.message);
      return { success: false };
    });
    const workoutPlan = await WorkoutPlanService.generateUserWorkoutPlan(userId, { forceRegenerate: true }).catch(e => {
      console.warn('Workout plan generation warning:', e.message);
      return null;
    });

    return res.status(200).json({
      success: true,
      message: 'Onboarding completed! Your personalized plan is ready.',
      data: {
        profile_score: score,
        goal_set: !!goalId,
        bmi: bmiValue,
        analysis,
        diet_recommendations: dietGeneration?.data?.length || 0,
        recommendations: recGeneration,
        workout_plan_ready: !!workoutPlan,
        workout_plan_days: workoutPlan?.summary?.total_days || 0
      }
    });
  } catch (error) {
    console.error('Complete onboarding error:', error);
    return res.status(500).json({ success: false, message: 'Onboarding failed', error: error.message });
  }
};

// ─────────────────────────────────────────────────────────────
// GET /api/users/stats
// ─────────────────────────────────────────────────────────────
exports.getStats = async (req, res) => {
  try {
    const userId = req.user.userId;
    const stats  = await User.getUserStats(userId);
    if (!stats) return res.status(404).json({ success: false, message: 'User stats not found' });
    return res.status(200).json({ success: true, data: stats });
  } catch (error) {
    console.error('Get stats error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch statistics' });
  }
};

// ─────────────────────────────────────────────────────────────
// GET /api/users/profile-score
// ─────────────────────────────────────────────────────────────
exports.getProfileScore = async (req, res) => {
  try {
    const userId = req.user.userId;
    const score  = await User.calculateProfileScore(userId);

    const user = await User.findById(userId);
    const missing = [];
    if (!user.height)             missing.push({ field: 'height',             label: 'Height',                 section: 'basic' });
    if (!user.weight)             missing.push({ field: 'weight',             label: 'Weight',                 section: 'basic' });
    if (!user.age)                missing.push({ field: 'age',                label: 'Age',                    section: 'basic' });
    if (!user.gender)             missing.push({ field: 'gender',             label: 'Gender',                 section: 'basic' });
    if (!user.physical_condition) missing.push({ field: 'physical_condition', label: 'Physical Condition',     section: 'health' });
    if (!user.workout_preference) missing.push({ field: 'workout_preference', label: 'Workout Preference',     section: 'fitness' });
    if (!user.workout_frequency)  missing.push({ field: 'workout_frequency',  label: 'Workout Frequency',      section: 'fitness' });
    if (!user.available_time_mins)missing.push({ field: 'available_time_mins','label': 'Available Time (mins)', section: 'fitness' });
    if (!user.timeline_weeks)     missing.push({ field: 'timeline_weeks',     label: 'Goal Timeline',          section: 'goals' });
    if (!user.onboarding_completed) missing.push({ field: 'onboarding',       label: 'Complete Onboarding',    section: 'onboarding' });

    return res.status(200).json({
      success: true,
      data: {
        profile_score: score,
        missing_fields: missing,
        profile_complete: score >= 90
      }
    });
  } catch (error) {
    console.error('Get profile score error:', error);
    return res.status(500).json({ success: false, message: 'Failed to calculate profile score' });
  }
};

// ─────────────────────────────────────────────────────────────
// GET /api/users/goals
// ─────────────────────────────────────────────────────────────
exports.getUserGoals = async (req, res) => {
  try {
    const userId = req.user.userId;
    const goals  = await User.getActiveGoals(userId);
    return res.status(200).json({ success: true, data: goals });
  } catch (error) {
    console.error('Get user goals error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch goals' });
  }
};

// ─────────────────────────────────────────────────────────────
// GET /api/users/progress
// ─────────────────────────────────────────────────────────────
exports.getProgressLogs = async (req, res) => {
  try {
    const userId = req.user.userId;
    const limit  = Math.min(parseInt(req.query.limit) || 100, 500);
    const offset = parseInt(req.query.offset) || 0;

    const Progress = require('../models/Progress');
    const logs = await Progress.getByUser(userId, limit, offset);
    return res.status(200).json({ success: true, data: logs, pagination: { limit, offset } });
  } catch (error) {
    console.error('Get progress logs error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch progress logs' });
  }
};

// ─────────────────────────────────────────────────────────────
// POST /api/users/calculate-bmi
// ─────────────────────────────────────────────────────────────
exports.calculateBMI = async (req, res) => {
  try {
    const userId = req.user.userId;
    const result = await User.calculateBMI(userId);
    return res.status(200).json({ success: true, data: result });
  } catch (error) {
    console.error('Calculate BMI error:', error);
    return res.status(500).json({ success: false, message: 'Failed to calculate BMI' });
  }
};

// ─────────────────────────────────────────────────────────────
// DELETE /api/users/account
// ─────────────────────────────────────────────────────────────
exports.deactivateAccount = async (req, res) => {
  try {
    const userId = req.user.userId;
    await User.deactivate(userId);
    return res.status(200).json({ success: true, message: 'Account deactivated successfully' });
  } catch (error) {
    console.error('Deactivate account error:', error);
    return res.status(500).json({ success: false, message: 'Failed to deactivate account' });
  }
};

// ─────────────────────────────────────────────────────────────
// ADMIN: GET /api/users  (all users)
// ─────────────────────────────────────────────────────────────
exports.getAllUsers = async (req, res) => {
  try {
    const limit   = Math.min(parseInt(req.query.limit) || 50, 500);
    const offset  = parseInt(req.query.offset) || 0;
    const filters = {
      fitness_level: req.query.fitness_level,
      is_active:     req.query.is_active,
      search:        req.query.search
    };
    const users = await User.getAllUsers(limit, offset, filters);
    return res.status(200).json({ success: true, data: users, pagination: { limit, offset } });
  } catch (error) {
    console.error('Get users error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch users' });
  }
};

// ─────────────────────────────────────────────────────────────
// ADMIN: GET /api/users/:id
// ─────────────────────────────────────────────────────────────
exports.getUserById = async (req, res) => {
  try {
    const { id } = req.params;
    const user   = await User.findById(id);
    if (!user) return res.status(404).json({ success: false, message: 'User not found' });
    delete user.password;
    return res.status(200).json({ success: true, data: user });
  } catch (error) {
    console.error('Get user error:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch user' });
  }
};

// ─────────────────────────────────────────────────────────────
// ADMIN: PUT /api/users/:id
// ─────────────────────────────────────────────────────────────
exports.updateUser = async (req, res) => {
  try {
    const { id }  = req.params;
    const updated = await User.update(id, req.body);
    return res.status(200).json({ success: true, message: 'User updated successfully', data: updated });
  } catch (error) {
    console.error('Update user error:', error);
    return res.status(500).json({ success: false, message: 'Failed to update user' });
  }
};
