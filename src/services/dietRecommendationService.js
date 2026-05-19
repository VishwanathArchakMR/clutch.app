const db = require('../config/database');

const GOAL_ALIASES = {
  weight_loss: ['weight_loss', 'fat_loss', 'lose_weight', 'slim_down', 'slim', 'cut'],
  muscle_gain: ['muscle_gain', 'lean_muscle', 'hypertrophy', 'gain_muscle'],
  strength: ['strength', 'power'],
  endurance: ['endurance', 'stamina', 'conditioning'],
  flexibility: ['flexibility', 'mobility'],
  stay_fit: ['stay_fit', 'maintenance', 'general_fitness', 'overall_health']
};

const DEFAULT_MEAL_LIBRARY = {
  protein: ['chicken', 'eggs', 'fish', 'paneer', 'tofu', 'greek yogurt', 'milk', 'dal', 'soy', 'beans', 'whey protein if needed'],
  carbs: ['rice', 'oats', 'potatoes', 'sweet potatoes', 'whole grains', 'fruits', 'millets'],
  fats: ['nuts', 'seeds', 'peanut butter', 'olive oil', 'ghee in moderation', 'fatty fish']
};

class DietRecommendationService {
  static normalizeGoal(raw = '') {
    const key = String(raw).trim().toLowerCase().replace(/\s+/g, '_');
    const hit = Object.entries(GOAL_ALIASES).find(([, vals]) => vals.includes(key));
    return hit ? hit[0] : 'stay_fit';
  }

  static dietTypeSafe(raw = '') {
    const v = String(raw || '').trim();
    const allowed = ['Omnivore', 'Vegetarian', 'Vegan', 'Pescatarian', 'Keto', 'Paleo'];
    return allowed.includes(v) ? v : 'Omnivore';
  }

  static async ensureDietSchema() {
    await db.query(`
      CREATE TABLE IF NOT EXISTS macro_targets (
        macro_target_id BIGINT PRIMARY KEY AUTO_INCREMENT,
        user_id INT NOT NULL,
        goal_key VARCHAR(50) NOT NULL,
        daily_calories INT NOT NULL,
        protein_grams DECIMAL(7,2) NOT NULL,
        carbs_grams DECIMAL(7,2) NOT NULL,
        fats_grams DECIMAL(7,2) NOT NULL,
        source VARCHAR(50) DEFAULT 'engine_v1',
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        UNIQUE KEY uq_macro_user_goal (user_id, goal_key)
      )
    `);

    await db.query(`
      CREATE TABLE IF NOT EXISTS hydration_targets (
        hydration_target_id BIGINT PRIMARY KEY AUTO_INCREMENT,
        user_id INT NOT NULL,
        liters_per_day DECIMAL(5,2) NOT NULL,
        reason VARCHAR(255) NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        UNIQUE KEY uq_hydration_user (user_id)
      )
    `);

    await db.query(`
      CREATE TABLE IF NOT EXISTS user_diet_recommendations (
        user_diet_recommendation_id BIGINT PRIMARY KEY AUTO_INCREMENT,
        user_id INT NOT NULL,
        diet_id INT NULL,
        goal_key VARCHAR(50) NOT NULL,
        diet_type VARCHAR(50) NOT NULL,
        recommendation_score DECIMAL(6,2) NOT NULL DEFAULT 80,
        notes TEXT NULL,
        is_active BOOLEAN DEFAULT TRUE,
        is_primary BOOLEAN DEFAULT FALSE,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        KEY idx_user_active (user_id, is_active),
        KEY idx_user_primary (user_id, is_primary)
      )
    `);

    await db.query(`
      CREATE TABLE IF NOT EXISTS meal_recommendations (
        meal_recommendation_id BIGINT PRIMARY KEY AUTO_INCREMENT,
        user_id INT NOT NULL,
        diet_id INT NULL,
        meal_slot VARCHAR(50) NOT NULL,
        meal_name VARCHAR(255) NOT NULL,
        meal_description TEXT NULL,
        calories INT NULL,
        protein_grams DECIMAL(7,2) NULL,
        carbs_grams DECIMAL(7,2) NULL,
        fats_grams DECIMAL(7,2) NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        KEY idx_user_diet_slot (user_id, diet_id, meal_slot)
      )
    `);

    await db.query(`
      CREATE TABLE IF NOT EXISTS diet_recommendation_mappings (
        mapping_id BIGINT PRIMARY KEY AUTO_INCREMENT,
        goal_key VARCHAR(50) NOT NULL,
        diet_type VARCHAR(50) NOT NULL,
        calorie_adjustment INT NOT NULL DEFAULT 0,
        protein_ratio DECIMAL(4,3) NOT NULL DEFAULT 0.30,
        carb_ratio DECIMAL(4,3) NOT NULL DEFAULT 0.40,
        fat_ratio DECIMAL(4,3) NOT NULL DEFAULT 0.30,
        is_active BOOLEAN DEFAULT TRUE,
        UNIQUE KEY uq_goal_diet_type (goal_key, diet_type)
      )
    `);
  }

  static async seedDietMappings() {
    const rows = [
      ['weight_loss', 'Omnivore', -350, 0.35, 0.35, 0.30],
      ['muscle_gain', 'Omnivore', 250, 0.30, 0.45, 0.25],
      ['strength', 'Omnivore', 120, 0.30, 0.40, 0.30],
      ['endurance', 'Omnivore', 80, 0.25, 0.50, 0.25],
      ['flexibility', 'Omnivore', 0, 0.25, 0.40, 0.35],
      ['stay_fit', 'Omnivore', 0, 0.28, 0.42, 0.30],

      ['weight_loss', 'Vegetarian', -320, 0.34, 0.36, 0.30],
      ['muscle_gain', 'Vegetarian', 220, 0.30, 0.44, 0.26],
      ['strength', 'Vegetarian', 100, 0.29, 0.41, 0.30],
      ['endurance', 'Vegetarian', 50, 0.24, 0.51, 0.25],
      ['flexibility', 'Vegetarian', 0, 0.25, 0.40, 0.35],
      ['stay_fit', 'Vegetarian', 0, 0.28, 0.42, 0.30],

      ['weight_loss', 'Vegan', -300, 0.33, 0.37, 0.30],
      ['muscle_gain', 'Vegan', 180, 0.29, 0.46, 0.25],
      ['strength', 'Vegan', 80, 0.28, 0.42, 0.30],
      ['endurance', 'Vegan', 70, 0.23, 0.52, 0.25],
      ['flexibility', 'Vegan', 0, 0.24, 0.41, 0.35],
      ['stay_fit', 'Vegan', 0, 0.27, 0.43, 0.30],

      ['weight_loss', 'Pescatarian', -340, 0.35, 0.35, 0.30],
      ['muscle_gain', 'Pescatarian', 230, 0.31, 0.44, 0.25],
      ['strength', 'Pescatarian', 110, 0.30, 0.40, 0.30],
      ['endurance', 'Pescatarian', 80, 0.25, 0.50, 0.25],
      ['flexibility', 'Pescatarian', 0, 0.25, 0.40, 0.35],
      ['stay_fit', 'Pescatarian', 0, 0.28, 0.42, 0.30],

      ['weight_loss', 'Keto', -350, 0.35, 0.10, 0.55],
      ['muscle_gain', 'Keto', 180, 0.32, 0.10, 0.58],
      ['strength', 'Keto', 100, 0.30, 0.12, 0.58],
      ['endurance', 'Keto', 50, 0.28, 0.15, 0.57],
      ['flexibility', 'Keto', 0, 0.27, 0.12, 0.61],
      ['stay_fit', 'Keto', 0, 0.29, 0.12, 0.59],

      ['weight_loss', 'Paleo', -320, 0.34, 0.28, 0.38],
      ['muscle_gain', 'Paleo', 210, 0.31, 0.36, 0.33],
      ['strength', 'Paleo', 90, 0.30, 0.35, 0.35],
      ['endurance', 'Paleo', 70, 0.27, 0.40, 0.33],
      ['flexibility', 'Paleo', 0, 0.26, 0.35, 0.39],
      ['stay_fit', 'Paleo', 0, 0.28, 0.36, 0.36]
    ];

    for (const r of rows) {
      await db.query(`
        INSERT INTO diet_recommendation_mappings
          (goal_key, diet_type, calorie_adjustment, protein_ratio, carb_ratio, fat_ratio, is_active)
        VALUES (?, ?, ?, ?, ?, ?, TRUE)
        ON DUPLICATE KEY UPDATE
          calorie_adjustment = VALUES(calorie_adjustment),
          protein_ratio = VALUES(protein_ratio),
          carb_ratio = VALUES(carb_ratio),
          fat_ratio = VALUES(fat_ratio),
          is_active = TRUE
      `, r);
    }
  }

  static estimateBmr(weightKg, heightCm, age = 25, gender = 'Male') {
    const g = String(gender || 'Male').toLowerCase();
    const base = 10 * weightKg + 6.25 * heightCm - 5 * age;
    return base + (g === 'female' ? -161 : 5);
  }

  static activityMultiplier(workoutFrequency, availableTimeMins, intensityPref) {
    const wf = Number(workoutFrequency || 3);
    const mins = Number(availableTimeMins || 45);
    const intensity = String(intensityPref || 'Moderate').toLowerCase();
    let mult = 1.35;
    if (wf >= 5) mult += 0.15;
    else if (wf >= 3) mult += 0.08;
    if (mins >= 60) mult += 0.07;
    if (intensity.includes('high')) mult += 0.08;
    if (intensity.includes('low')) mult -= 0.05;
    return Math.max(1.2, Math.min(1.8, mult));
  }

  static roundMacro(v) {
    return Math.max(0, Math.round(Number(v || 0)));
  }

  static buildMeals(goalKey, dietType, calories, protein, carbs, fats) {
    const slots = ['breakfast', 'lunch', 'snack', 'dinner', 'post_workout'];
    const split = [0.25, 0.30, 0.10, 0.25, 0.10];
    const base = {
      breakfast: 'oats + milk/curd + eggs or paneer',
      lunch: 'rice/roti + dal + chicken/paneer/tofu + vegetables',
      snack: 'banana + peanut butter or yogurt + nuts or sprouts',
      dinner: 'protein source + carbs + vegetables',
      post_workout: 'protein-rich meal or shake'
    };

    const veganSwap = dietType === 'Vegan';
    const mealObj = {};
    const rows = [];
    slots.forEach((slot, idx) => {
      const c = this.roundMacro(calories * split[idx]);
      const p = this.roundMacro(protein * split[idx]);
      const cb = this.roundMacro(carbs * split[idx]);
      const ft = this.roundMacro(fats * split[idx]);
      let text = base[slot];
      if (veganSwap) {
        text = text
          .replace(/milk\/curd/g, 'soy milk/plant yogurt')
          .replace(/eggs or paneer/g, 'tofu')
          .replace(/chicken\/paneer\/tofu/g, 'tofu/tempeh/beans')
          .replace(/protein-rich meal or shake/g, 'plant-protein meal or shake');
      }
      mealObj[slot] = {
        name: slot.replace('_', ' ').replace(/\b\w/g, (x) => x.toUpperCase()),
        time: slot === 'breakfast' ? '8:00 AM' : slot === 'lunch' ? '1:00 PM' : slot === 'snack' ? '5:00 PM' : slot === 'dinner' ? '8:00 PM' : '9:30 PM',
        meal: text,
        calories: c,
        protein: p,
        carbs: cb,
        fats: ft
      };
      rows.push({
        meal_slot: slot,
        meal_name: mealObj[slot].name,
        meal_description: text,
        calories: c,
        protein_grams: p,
        carbs_grams: cb,
        fats_grams: ft
      });
    });
    return { mealObj, rows };
  }

  static async getUserContext(userId) {
    let user = {};
    try {
      const rows = await db.query(`
        SELECT
          u.user_id, u.age, u.gender, u.height, u.weight, u.fitness_level,
          u.physical_condition, u.workout_frequency, u.available_time_mins, u.target_transformation,
          up.diet_type, up.intensity_pref, up.food_allergies, up.hydration_goal_liters
        FROM users u
        LEFT JOIN user_preferences up ON up.user_id = u.user_id
        WHERE u.user_id = ?
        LIMIT 1
      `, [userId]);
      user = rows[0] || {};
    } catch (_) {
      const rows = await db.query(`
        SELECT
          u.user_id, u.age, u.gender, u.height, u.weight, u.fitness_level,
          u.physical_condition, u.workout_frequency, u.available_time_mins, u.target_transformation
        FROM users u
        WHERE u.user_id = ?
        LIMIT 1
      `, [userId]);
      user = rows[0] || {};
    }

    let goalRows = [];
    try {
      goalRows = await db.query(`
        SELECT g.goal_name
        FROM user_goals ug
        JOIN goals g ON g.goal_id = ug.goal_id
        WHERE ug.user_id = ? AND ug.status = 'Active'
        ORDER BY ug.start_date DESC
        LIMIT 1
      `, [userId]);
    } catch (_) {}

    const rawGoal = goalRows[0]?.goal_name || user.target_transformation || 'stay_fit';
    const goalKey = this.normalizeGoal(rawGoal);
    return { ...user, goalKey, dietType: this.dietTypeSafe(user.diet_type) };
  }

  static async getGoalId(goalKey) {
    try {
      const goals = await db.query(`SELECT goal_id, goal_name, category FROM goals`);
      for (const g of goals) {
        if (this.normalizeGoal(g.goal_name) === goalKey || this.normalizeGoal(g.category || '') === goalKey) return g.goal_id;
      }
    } catch (_) {}
    return null;
  }

  static async upsertTargets(userId, goalKey, dailyCalories, protein, carbs, fats, hydrationLiters) {
    await db.query(`
      INSERT INTO macro_targets (user_id, goal_key, daily_calories, protein_grams, carbs_grams, fats_grams, source)
      VALUES (?, ?, ?, ?, ?, ?, 'engine_v1')
      ON DUPLICATE KEY UPDATE
        daily_calories = VALUES(daily_calories),
        protein_grams = VALUES(protein_grams),
        carbs_grams = VALUES(carbs_grams),
        fats_grams = VALUES(fats_grams),
        source = 'engine_v1',
        updated_at = NOW()
    `, [userId, goalKey, dailyCalories, protein, carbs, fats]);

    await db.query(`
      INSERT INTO hydration_targets (user_id, liters_per_day, reason)
      VALUES (?, ?, ?)
      ON DUPLICATE KEY UPDATE
        liters_per_day = VALUES(liters_per_day),
        reason = VALUES(reason),
        updated_at = NOW()
    `, [userId, hydrationLiters, 'Based on body weight, workout frequency, and training intensity']);
  }

  static async pickDietPlans(goalKey, dailyCalories) {
    const goalId = await this.getGoalId(goalKey);
    let rows = [];
    if (goalId) {
      rows = await db.query(`
        SELECT diet_id, diet_name, description, daily_calories, protein_grams, carbs_grams, fats_grams, meal_count,
               hydration_liters, meal_timing, nutrition_notes, recommended_schedule
        FROM diet_plans
        WHERE is_active = TRUE AND goal_id = ?
        ORDER BY ABS(daily_calories - ?) ASC
        LIMIT 3
      `, [goalId, dailyCalories]).catch(async () => {
        return db.query(`
          SELECT diet_id, diet_name, description, daily_calories, protein_grams, carbs_grams, fats_grams, meal_count,
                 NULL AS hydration_liters, NULL AS meal_timing, NULL AS nutrition_notes, NULL AS recommended_schedule
          FROM diet_plans
          WHERE goal_id = ?
          ORDER BY ABS(daily_calories - ?) ASC
          LIMIT 3
        `, [goalId, dailyCalories]).catch(() => []);
      });
    }
    if (!rows.length) {
      rows = await db.query(`
        SELECT diet_id, diet_name, description, daily_calories, protein_grams, carbs_grams, fats_grams, meal_count,
               hydration_liters, meal_timing, nutrition_notes, recommended_schedule
        FROM diet_plans
        WHERE is_active = TRUE
        ORDER BY ABS(daily_calories - ?) ASC
        LIMIT 3
      `, [dailyCalories]).catch(async () => {
        return db.query(`
          SELECT diet_id, diet_name, description, daily_calories, protein_grams, carbs_grams, fats_grams, meal_count,
                 NULL AS hydration_liters, NULL AS meal_timing, NULL AS nutrition_notes, NULL AS recommended_schedule
          FROM diet_plans
          ORDER BY ABS(daily_calories - ?) ASC
          LIMIT 3
        `, [dailyCalories]).catch(() => []);
      });
    }
    return rows;
  }

  static buildGoalGuidance(goalKey) {
    const guides = {
      weight_loss: 'Calorie deficit with high satiety meals and protein-first structure.',
      muscle_gain: 'Calorie surplus with hypertrophy-support protein and progressive carb timing.',
      strength: 'Performance-focused nutrition with recovery meals around heavy sessions.',
      endurance: 'Glycogen-supporting carbs and hydration-centric fuel strategy.',
      flexibility: 'Balanced anti-inflammatory nutrition and hydration for mobility work.',
      stay_fit: 'Maintenance calories with balanced meals for sustainable fitness.'
    };
    return guides[goalKey] || guides.stay_fit;
  }

  static async assignUserPlans(userId, goalKey, dietType, plans, defaultNotes) {
    await db.query(`UPDATE user_diet_recommendations SET is_active = FALSE, is_primary = FALSE WHERE user_id = ?`, [userId]).catch(() => {});
    for (let i = 0; i < plans.length; i += 1) {
      const p = plans[i];
      await db.query(`
        INSERT INTO user_diet_recommendations
          (user_id, diet_id, goal_key, diet_type, recommendation_score, notes, is_active, is_primary)
        VALUES (?, ?, ?, ?, ?, ?, TRUE, ?)
      `, [userId, p.diet_id || null, goalKey, dietType, 90 - (i * 4), defaultNotes, i === 0]);
    }
  }

  static async upsertMeals(userId, plan, rows) {
    if (!plan?.diet_id) return;
    await db.query(`DELETE FROM meal_recommendations WHERE user_id = ? AND diet_id = ?`, [userId, plan.diet_id]).catch(() => {});
    for (const r of rows) {
      await db.query(`
        INSERT INTO meal_recommendations
          (user_id, diet_id, meal_slot, meal_name, meal_description, calories, protein_grams, carbs_grams, fats_grams)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
      `, [userId, plan.diet_id, r.meal_slot, r.meal_name, r.meal_description, r.calories, r.protein_grams, r.carbs_grams, r.fats_grams]);
    }
  }

  static async generateForUser(userId) {
    await this.ensureDietSchema();
    await this.seedDietMappings();

    const ctx = await this.getUserContext(userId);
    const goalKey = ctx.goalKey || 'stay_fit';
    const dietType = this.dietTypeSafe(ctx.dietType);

    const bmr = this.estimateBmr(Number(ctx.weight || 70), Number(ctx.height || 170), Number(ctx.age || 25), ctx.gender || 'Male');
    const activity = this.activityMultiplier(ctx.workout_frequency, ctx.available_time_mins, ctx.intensity_pref);
    const tdee = bmr * activity;

    const mapping = (await db.query(`
      SELECT calorie_adjustment, protein_ratio, carb_ratio, fat_ratio
      FROM diet_recommendation_mappings
      WHERE goal_key = ? AND diet_type = ? AND is_active = TRUE
      LIMIT 1
    `, [goalKey, dietType]).catch(() => []))[0] || { calorie_adjustment: 0, protein_ratio: 0.30, carb_ratio: 0.40, fat_ratio: 0.30 };

    const dailyCalories = this.roundMacro(tdee + Number(mapping.calorie_adjustment || 0));
    const protein = this.roundMacro((dailyCalories * Number(mapping.protein_ratio || 0.30)) / 4);
    const carbs = this.roundMacro((dailyCalories * Number(mapping.carb_ratio || 0.40)) / 4);
    const fats = this.roundMacro((dailyCalories * Number(mapping.fat_ratio || 0.30)) / 9);
    const hydrationLiters = Math.max(2, Number(((Number(ctx.weight || 70) * 0.035) + (Number(ctx.workout_frequency || 3) * 0.15)).toFixed(2)));

    await this.upsertTargets(userId, goalKey, dailyCalories, protein, carbs, fats, hydrationLiters);

    let plans = await this.pickDietPlans(goalKey, dailyCalories);
    if (!plans.length) {
      const { mealObj } = this.buildMeals(goalKey, dietType, dailyCalories, protein, carbs, fats);
      const guidance = this.buildGoalGuidance(goalKey);
      const goalId = await this.getGoalId(goalKey);
      await db.query(`
        INSERT INTO diet_plans
          (goal_id, diet_name, description, daily_calories, protein_grams, carbs_grams, fats_grams, meal_count, meal_plan, is_active)
        VALUES (?, ?, ?, ?, ?, ?, ?, 5, ?, TRUE)
      `, [
        goalId,
        `Personalized ${goalKey.replace('_', ' ')} Plan`,
        `${guidance} Diet type: ${dietType}.`,
        dailyCalories,
        protein,
        carbs,
        fats,
        JSON.stringify(mealObj)
      ]).catch(() => {});
      plans = await this.pickDietPlans(goalKey, dailyCalories);
    }

    if (!plans.length) return { success: false, data: [], macro_targets: null };

    const defaultNotes = `${this.buildGoalGuidance(goalKey)} Protein sources: ${DEFAULT_MEAL_LIBRARY.protein.join(', ')}. Carbs: ${DEFAULT_MEAL_LIBRARY.carbs.join(', ')}. Fats: ${DEFAULT_MEAL_LIBRARY.fats.join(', ')}.`;
    await this.assignUserPlans(userId, goalKey, dietType, plans, defaultNotes);

    const hydrated = [];
    for (let i = 0; i < plans.length; i += 1) {
      const p = plans[i];
      const planCalories = Number(p.daily_calories || dailyCalories);
      const planProtein = Number(p.protein_grams || protein);
      const planCarbs = Number(p.carbs_grams || carbs);
      const planFats = Number(p.fats_grams || fats);
      const built = this.buildMeals(goalKey, dietType, planCalories, planProtein, planCarbs, planFats);
      await this.upsertMeals(userId, p, built.rows);

      let mealPlanParsed = built.mealObj;
      try {
        if (p.meal_plan) {
          mealPlanParsed = typeof p.meal_plan === 'string' ? JSON.parse(p.meal_plan) : p.meal_plan;
        }
      } catch (_) {}

      hydrated.push({
        ...p,
        goal_name: goalKey.replace('_', ' '),
        match_percentage: Math.max(75, 92 - (i * 4)),
        hydration_liters: p.hydration_liters || hydrationLiters,
        nutrition_notes: p.nutrition_notes || defaultNotes,
        meal_plan_parsed: mealPlanParsed,
        meal_plan: JSON.stringify(mealPlanParsed),
        meal_count: p.meal_count || 5,
        is_primary: i === 0,
        protein_pct: planCalories > 0 ? Math.round((planProtein * 4 / planCalories) * 100) : 0,
        carbs_pct: planCalories > 0 ? Math.round((planCarbs * 4 / planCalories) * 100) : 0,
        fats_pct: planCalories > 0 ? Math.round((planFats * 9 / planCalories) * 100) : 0
      });
    }

    return {
      success: true,
      data: hydrated,
      macro_targets: {
        daily_calories: dailyCalories,
        protein_grams: protein,
        carbs_grams: carbs,
        fats_grams: fats,
        hydration_liters: hydrationLiters,
        goal_key: goalKey,
        diet_type: dietType
      }
    };
  }
}

module.exports = DietRecommendationService;
