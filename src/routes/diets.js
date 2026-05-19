const express = require('express');
const router  = express.Router();
const { query } = require('../config/database');
const DietRecommendationService = require('../services/dietRecommendationService');

// ============================================================
// GET PERSONALIZED DIET RECOMMENDATIONS FOR LOGGED-IN USER
// Flow: generate_personalized_diet SP → get_user_diet_plan SP
//       → inline goal-matched → proximity-matched → any active
// ============================================================
router.get('/recommended', async (req, res) => {
  try {
    const userId = req.user?.userId;
    const generated = await DietRecommendationService.generateForUser(userId).catch(() => null);
    if (generated?.success && (generated?.data?.length || 0) > 0) {
      return res.json({
        success: true,
        data: generated.data,
        macro_targets: generated.macro_targets || null
      });
    }

    // ── Step 1: Try to (re)generate personalized diet via SP ──
    try {
      await query('CALL generate_personalized_diet(?)', [userId]);
    } catch (_spErr) {
      // SP may not exist yet or user data incomplete — continue
    }

    // ── Step 2: Try to fetch full plan from SP ─────────────────
    let macroTargets  = null;
    let primaryDiet   = null;
    let meals         = [];
    let foodItems     = [];
    let spSucceeded   = false;

    try {
      // CALL returns multiple result sets: [macros, diet, meals, foods]
      const spResult = await query('CALL get_user_diet_plan(?)', [userId]);
      if (Array.isArray(spResult) && spResult.length >= 2) {
        macroTargets = spResult[0]?.[0]  || null;
        primaryDiet  = spResult[1]?.[0]  || null;
        meals        = spResult[2]        || [];
        foodItems    = spResult[3]        || [];
        if (primaryDiet) spSucceeded = true;
      }
    } catch (_spErr) { /* SP not ready */ }

    // ── Step 3: Build enriched list of recommended diets ───────
    let diets = [];

    if (spSucceeded && primaryDiet) {
      // Primary from SP — also pull up to 5 more goal-matched plans
      let mealPlan = null;
      try { mealPlan = primaryDiet.meal_plan ? JSON.parse(primaryDiet.meal_plan) : null; } catch (_) {}
      const cal = primaryDiet.daily_calories || 1;

      diets.push({
        ...primaryDiet,
        macro_targets:    macroTargets,
        meals,
        food_items:       foodItems,
        meal_plan_parsed: mealPlan,
        protein_pct: Math.round((primaryDiet.protein_grams * 4 / cal) * 100),
        carbs_pct:   Math.round((primaryDiet.carbs_grams   * 4 / cal) * 100),
        fats_pct:    Math.round((primaryDiet.fats_grams    * 9 / cal) * 100),
        is_primary:  true,
      });

      // Additional goal-matched plans
      try {
        const extras = await query(`
          SELECT d.diet_id, d.diet_name, d.description, d.daily_calories,
                 d.protein_grams, d.carbs_grams, d.fats_grams, d.meal_count,
                 d.hydration_liters, d.meal_timing, d.nutrition_notes,
                 d.recommended_schedule, d.plan_type, d.meal_plan,
                 g.goal_name, g.goal_id
          FROM diet_plans d
          LEFT JOIN goals g ON d.goal_id = g.goal_id
          WHERE d.is_active = 1 AND d.diet_id != ?
            AND d.goal_id IN (
              SELECT udr.diet_id FROM user_diet_recommendations udr WHERE udr.user_id = ?
              UNION
              SELECT ug.goal_id  FROM user_goals ug WHERE ug.user_id = ? AND ug.status = 'Active'
            )
          ORDER BY d.daily_calories ASC LIMIT 5
        `, [primaryDiet.diet_id, userId, userId]);
        extras.forEach(d => {
          let mealPlan = null;
          try { mealPlan = d.meal_plan ? JSON.parse(d.meal_plan) : null; } catch (_) {}
          const c = d.daily_calories || 1;
          diets.push({ ...d, meal_plan_parsed: mealPlan,
            protein_pct: Math.round((d.protein_grams * 4 / c) * 100),
            carbs_pct:   Math.round((d.carbs_grams   * 4 / c) * 100),
            fats_pct:    Math.round((d.fats_grams    * 9 / c) * 100),
          });
        });
      } catch (_) {}
    }

    // ── Step 4: Fallback — match via user_goals ────────────────
    if (!diets.length) {
      try {
        const rows = await query(`
          SELECT d.diet_id, d.diet_name, d.description, d.daily_calories,
                 d.protein_grams, d.carbs_grams, d.fats_grams, d.meal_count,
                 d.hydration_liters, d.meal_timing, d.nutrition_notes,
                 d.recommended_schedule, d.plan_type, d.meal_plan,
                 g.goal_name, g.goal_id, 1 AS is_recommended
          FROM diet_plans d
          LEFT JOIN goals g ON d.goal_id = g.goal_id
          WHERE d.is_active = 1
            AND d.goal_id IN (
              SELECT ug.goal_id FROM user_goals ug
              WHERE ug.user_id = ? AND ug.status = 'Active'
            )
          ORDER BY d.daily_calories ASC LIMIT 6
        `, [userId]);
        diets = rows;
      } catch (_) {}
    }

    // ── Step 5: Fallback — proximity to 2200 kcal ─────────────
    if (!diets.length) {
      try {
        const rows = await query(`
          SELECT d.diet_id, d.diet_name, d.description, d.daily_calories,
                 d.protein_grams, d.carbs_grams, d.fats_grams, d.meal_count,
                 d.hydration_liters, d.meal_timing, d.nutrition_notes,
                 d.recommended_schedule, d.plan_type, d.meal_plan,
                 g.goal_name, g.goal_id, 1 AS is_recommended
          FROM diet_plans d
          LEFT JOIN goals g ON d.goal_id = g.goal_id
          WHERE d.is_active = 1
          ORDER BY ABS(d.daily_calories - 2200) ASC LIMIT 6
        `);
        diets = rows;
      } catch (_) {}
    }

    // ── Step 6: Absolute fallback — any active plan ────────────
    if (!diets.length) {
      try {
        diets = await query(`
          SELECT diet_id, diet_name, description, daily_calories,
                 protein_grams, carbs_grams, fats_grams, meal_count,
                 NULL AS hydration_liters, NULL AS meal_timing,
                 NULL AS nutrition_notes, NULL AS recommended_schedule,
                 NULL AS plan_type, NULL AS meal_plan,
                 NULL AS goal_name, NULL AS goal_id, 1 AS is_recommended
          FROM diet_plans WHERE is_active = 1 ORDER BY diet_id ASC LIMIT 6
        `);
      } catch (_) {
        try { diets = await query(`SELECT * FROM diet_plans LIMIT 6`); } catch (_2) {}
      }
    }

    // ── Enrich remaining (non-SP) diets ───────────────────────
    const enriched = diets.map(d => {
      if (d.is_primary) return d; // already enriched above
      let mealPlan = null;
      try { mealPlan = d.meal_plan ? JSON.parse(d.meal_plan) : null; } catch (_) {}
      const cal = d.daily_calories || 1;
      return {
        ...d,
        meal_plan_parsed: mealPlan,
        protein_pct: Math.round((d.protein_grams * 4 / cal) * 100),
        carbs_pct:   Math.round((d.carbs_grams   * 4 / cal) * 100),
        fats_pct:    Math.round((d.fats_grams    * 9 / cal) * 100),
      };
    });

    return res.json({ success: true, data: enriched, macro_targets: macroTargets });
  } catch (error) {
    console.error('Error fetching recommended diets:', error);
    return res.status(500).json({ success: false, message: 'Failed to fetch diet recommendations', error: error.message });
  }
});

// ============================================================
// GET ALL DIET PLANS
// ============================================================
router.get('/', async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 10;
    const offset = (page - 1) * limit;

    // Get total count (safe – is_active column may not exist yet)
    let total = 0;
    try {
      const c = await query('SELECT COUNT(*) as total FROM diet_plans WHERE is_active = 1');
      total = c[0].total;
    } catch (_) {
      try { const c = await query('SELECT COUNT(*) as total FROM diet_plans'); total = c[0].total; } catch (_2) {}
    }

    // Get paginated diets with goal information
    // Level 1: full columns including meal_plan, ordered by created_at
    let results;
    try {
      results = await query(`
        SELECT d.diet_id, d.diet_name, d.description, d.daily_calories,
               d.protein_grams, d.carbs_grams, d.fats_grams, d.meal_count,
               d.hydration_liters, d.meal_timing, d.nutrition_notes,
               d.recommended_schedule, d.plan_type, d.meal_plan,
               d.created_at, g.goal_name, g.goal_id
        FROM diet_plans d
        LEFT JOIN goals g ON d.goal_id = g.goal_id
        WHERE d.is_active = 1
        ORDER BY d.created_at DESC
        LIMIT ? OFFSET ?
      `, [limit, offset]);
    } catch (_) {
      // Level 2: without optional columns, ordered by created_at
      try {
        results = await query(`
          SELECT d.diet_id, d.diet_name, d.description, d.daily_calories,
                 d.protein_grams, d.carbs_grams, d.fats_grams, d.meal_count,
                 d.meal_plan,
                 NULL AS hydration_liters, NULL AS meal_timing,
                 NULL AS nutrition_notes, NULL AS recommended_schedule, NULL AS plan_type,
                 d.created_at, g.goal_name, g.goal_id
          FROM diet_plans d
          LEFT JOIN goals g ON d.goal_id = g.goal_id
          WHERE d.is_active = 1
          ORDER BY d.created_at DESC
          LIMIT ? OFFSET ?
        `, [limit, offset]);
      } catch (_2) {
        // Level 3: bare — no created_at, no is_active filter
        try {
          results = await query(`
            SELECT diet_id, diet_name, description, daily_calories,
                   protein_grams, carbs_grams, fats_grams, meal_count,
                   NULL AS hydration_liters, NULL AS meal_timing,
                   NULL AS nutrition_notes, NULL AS recommended_schedule,
                   NULL AS plan_type, NULL AS meal_plan,
                   NULL AS goal_name, NULL AS goal_id
            FROM diet_plans
            ORDER BY diet_id ASC
            LIMIT ? OFFSET ?
          `, [limit, offset]);
        } catch (_3) {
          results = [];
        }
      }
    }

    // Calculate macro percentages + parse meal_plan JSON
    const diets = results.map(diet => {
      let mealPlanParsed = null;
      try { mealPlanParsed = diet.meal_plan ? JSON.parse(diet.meal_plan) : null; } catch (_) {}
      const cal = diet.daily_calories || 1;
      return {
        ...diet,
        meal_plan_parsed: mealPlanParsed,
        protein_percentage: Math.round((diet.protein_grams * 4 / cal) * 100),
        carbs_percentage:   Math.round((diet.carbs_grams   * 4 / cal) * 100),
        fats_percentage:    Math.round((diet.fats_grams    * 9 / cal) * 100),
      };
    });

    res.json({
      success: true,
      data: diets,
      pagination: {
        page,
        limit,
        total,
        pages: Math.ceil(total / limit)
      }
    });
  } catch (error) {
    console.error('Error fetching diets:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch diet plans',
      error: error.message
    });
  }
});

// ============================================================
// GET DIET BY ID
// ============================================================
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;

    const sql = `
      SELECT
        d.diet_id,
        d.diet_name,
        d.description,
        d.daily_calories,
        d.protein_grams,
        d.carbs_grams,
        d.fats_grams,
        d.meal_count,
        d.meal_plan,
        d.hydration_liters,
        d.meal_timing,
        d.nutrition_notes,
        d.recommended_schedule,
        d.plan_type,
        d.created_at,
        g.goal_name,
        g.goal_id
      FROM diet_plans d
      LEFT JOIN goals g ON d.goal_id = g.goal_id
      WHERE d.diet_id = ? AND d.is_active = 1
    `;

    let results;
    try {
      results = await query(sql, [id]);
    } catch (_err) {
      const fallbackSql = `
        SELECT
          d.diet_id,
          d.diet_name,
          d.description,
          d.daily_calories,
          d.protein_grams,
          d.carbs_grams,
          d.fats_grams,
          d.meal_count,
          d.meal_plan,
          NULL AS hydration_liters,
          NULL AS meal_timing,
          NULL AS nutrition_notes,
          NULL AS recommended_schedule,
          NULL AS plan_type,
          d.created_at,
          g.goal_name,
          g.goal_id
        FROM diet_plans d
        LEFT JOIN goals g ON d.goal_id = g.goal_id
        WHERE d.diet_id = ? AND d.is_active = 1
      `;
      results = await query(fallbackSql, [id]);
    }

    if (!results || results.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Diet plan not found'
      });
    }

    const diet = results[0];
    diet.protein_percentage = Math.round((diet.protein_grams * 4 / diet.daily_calories) * 100);
    diet.carbs_percentage = Math.round((diet.carbs_grams * 4 / diet.daily_calories) * 100);
    diet.fats_percentage = Math.round((diet.fats_grams * 9 / diet.daily_calories) * 100);

    res.json({
      success: true,
      data: diet
    });
  } catch (error) {
    console.error('Error fetching diet:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch diet plan',
      error: error.message
    });
  }
});

// ============================================================
// CREATE NEW DIET PLAN
// ============================================================
router.post('/', async (req, res) => {
  try {
    const { diet_name, description, daily_calories, protein_grams, carbs_grams, fats_grams, meal_count, goal_id } = req.body;

    // Validation
    if (!diet_name || !daily_calories || !protein_grams || !carbs_grams || !fats_grams || !goal_id) {
      return res.status(400).json({
        success: false,
        message: 'Missing required fields'
      });
    }

    const sql = `
      INSERT INTO diet_plans (
        diet_name,
        description,
        daily_calories,
        protein_grams,
        carbs_grams,
        fats_grams,
        meal_count,
        goal_id,
        is_active
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1)
    `;

    const results = await query(sql, [
      diet_name,
      description || null,
      daily_calories,
      protein_grams,
      carbs_grams,
      fats_grams,
      meal_count || 3,
      goal_id
    ]);

    res.status(201).json({
      success: true,
      message: 'Diet plan created successfully',
      data: {
        diet_id: results.insertId,
        diet_name
      }
    });
  } catch (error) {
    console.error('Error creating diet:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to create diet plan',
      error: error.message
    });
  }
});

module.exports = router;

