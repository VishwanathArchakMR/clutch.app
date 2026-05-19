// ============================================================
// Diet Plan Model - Database Operations
// ============================================================

const db = require('../config/database');

class DietPlan {
  /**
   * Create Diet Plan
   */
  static async create(dietData) {
    const {
      goal_id, diet_name, description, daily_calories,
      protein_grams, carbs_grams, fats_grams, meal_count,
      meal_plan, created_by_user_id
    } = dietData;

    const sql = `
      INSERT INTO diet_plans (
        goal_id, diet_name, description, daily_calories,
        protein_grams, carbs_grams, fats_grams, meal_count,
        meal_plan, created_by_user_id
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `;

    const result = await db.query(sql, [
      goal_id, diet_name, description, daily_calories,
      protein_grams, carbs_grams, fats_grams, meal_count,
      meal_plan ? JSON.stringify(meal_plan) : null,
      created_by_user_id || null
    ]);

    return {
      diet_id: result.insertId,
      ...dietData
    };
  }

  /**
   * Get All Diet Plans
   */
  static async getAll(filters = {}, limit = 100, offset = 0) {
    let sql = `
      SELECT d.*, g.goal_name
      FROM diet_plans d
      JOIN goals g ON d.goal_id = g.goal_id
      WHERE d.is_active = TRUE
    `;
    const params = [];

    if (filters.goal_id) {
      sql += ' AND d.goal_id = ?';
      params.push(filters.goal_id);
    }

    if (filters.calorie_range) {
      const [min, max] = filters.calorie_range;
      sql += ' AND d.daily_calories BETWEEN ? AND ?';
      params.push(min, max);
    }

    sql += ' ORDER BY d.daily_calories LIMIT ? OFFSET ?';
    params.push(limit, offset);

    return await db.query(sql, params);
  }

  /**
   * Get Diet Plan by ID
   */
  static async getById(dietId) {
    const sql = `
      SELECT d.*, g.goal_name
      FROM diet_plans d
      JOIN goals g ON d.goal_id = g.goal_id
      WHERE d.diet_id = ?
    `;

    const results = await db.query(sql, [dietId]);
    if (results.length > 0 && results[0].meal_plan) {
      results[0].meal_plan = JSON.parse(results[0].meal_plan);
    }
    return results.length > 0 ? results[0] : null;
  }

  /**
   * Get Diet Plans by Goal
   */
  static async getByGoal(goalId) {
    const sql = `
      SELECT * FROM diet_plans
      WHERE goal_id = ? AND is_active = TRUE
      ORDER BY daily_calories
    `;

    return await db.query(sql, [goalId]);
  }

  /**
   * Get Recommended Diet for User
   */
  static async getRecommended(userId) {
    const sql = 'CALL generate_diet_plan(?)';
    const result = await db.callProcedure('generate_diet_plan', [userId]);
    return result[0] || null;
  }

  /**
   * Update Diet Plan
   */
  static async update(dietId, updates) {
    const allowed = [
      'diet_name', 'description', 'daily_calories',
      'protein_grams', 'carbs_grams', 'fats_grams', 'meal_count', 'meal_plan'
    ];

    const fields = [];
    const values = [];

    for (const [key, value] of Object.entries(updates)) {
      if (allowed.includes(key) && value !== undefined) {
        fields.push(`${key} = ?`);
        if (key === 'meal_plan') {
          values.push(JSON.stringify(value));
        } else {
          values.push(value);
        }
      }
    }

    if (fields.length === 0) return this.getById(dietId);

    fields.push('updated_at = NOW()');
    values.push(dietId);
    const sql = `UPDATE diet_plans SET ${fields.join(', ')} WHERE diet_id = ?`;

    await db.query(sql, values);
    return this.getById(dietId);
  }

  /**
   * Deactivate Diet Plan
   */
  static async deactivate(dietId) {
    const sql = 'UPDATE diet_plans SET is_active = FALSE WHERE diet_id = ?';
    await db.query(sql, [dietId]);
  }

  /**
   * Get Popular Diet Plans
   */
  static async getPopular(limit = 10) {
    const sql = `
      SELECT
        d.*,
        g.goal_name,
        COUNT(DISTINCT r.user_id) AS recommended_count,
        SUM(CASE WHEN r.is_accepted THEN 1 ELSE 0 END) AS accepted_count
      FROM diet_plans d
      JOIN goals g ON d.goal_id = g.goal_id
      LEFT JOIN recommendations r ON d.diet_id = r.diet_id
      WHERE d.is_active = TRUE
      GROUP BY d.diet_id
      HAVING recommended_count > 0
      ORDER BY accepted_count DESC, recommended_count DESC
      LIMIT ?
    `;

    return await db.query(sql, [limit]);
  }

  /**
   * Calculate Macro Distribution
   */
  static async getMacroDistribution(dietId) {
    const diet = await this.getById(dietId);
    if (!diet) return null;

    const totalCalories = diet.daily_calories;
    const proteinCalories = diet.protein_grams * 4;
    const carbsCalories = diet.carbs_grams * 4;
    const fatsCalories = diet.fats_grams * 9;

    return {
      diet_id: dietId,
      daily_calories: totalCalories,
      macros: {
        protein: {
          grams: diet.protein_grams,
          calories: proteinCalories,
          percentage: Math.round((proteinCalories / totalCalories) * 100)
        },
        carbs: {
          grams: diet.carbs_grams,
          calories: carbsCalories,
          percentage: Math.round((carbsCalories / totalCalories) * 100)
        },
        fats: {
          grams: diet.fats_grams,
          calories: fatsCalories,
          percentage: Math.round((fatsCalories / totalCalories) * 100)
        }
      }
    };
  }

  /**
   * Get Diet Plan Effectiveness
   */
  static async getEffectiveness(dietId) {
    const sql = `
      SELECT
        d.diet_id,
        d.diet_name,
        COUNT(DISTINCT r.user_id) AS total_users,
        SUM(CASE WHEN r.is_accepted THEN 1 ELSE 0 END) AS accepted_count,
        ROUND(SUM(CASE WHEN r.is_accepted THEN 1 ELSE 0 END) /
          NULLIF(COUNT(*), 0) * 100, 2) AS acceptance_rate,
        ROUND(AVG(r.recommendation_score), 2) AS avg_score
      FROM diet_plans d
      LEFT JOIN recommendations r ON d.diet_id = r.diet_id
      WHERE d.diet_id = ?
      GROUP BY d.diet_id
    `;

    const results = await db.query(sql, [dietId]);
    return results.length > 0 ? results[0] : null;
  }
}

module.exports = DietPlan;
