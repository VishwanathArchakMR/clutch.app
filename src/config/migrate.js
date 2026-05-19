// ============================================================
// AUTO-MIGRATION – runs at server startup
// Safely adds missing columns and tables without touching
// existing data. Fully idempotent – safe to run many times.
// ============================================================

const db = require('./database');

// Helper: add a column only if it doesn't exist yet
async function addCol(table, column, definition) {
  try {
    const rows = await db.query(
      `SELECT COUNT(*) AS n FROM information_schema.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND COLUMN_NAME = ?`,
      [table, column]
    );
    if (rows[0].n === 0) {
      await db.query(`ALTER TABLE \`${table}\` ADD COLUMN \`${column}\` ${definition}`);
      console.log(`  [migrate] + ${table}.${column}`);
    }
  } catch (e) {
    console.warn(`  [migrate] Could not add ${table}.${column}: ${e.message}`);
  }
}

// Helper: create table only if it doesn't exist
async function createTable(name, sql) {
  try {
    await db.query(`CREATE TABLE IF NOT EXISTS \`${name}\` (${sql})`);
    console.log(`  [migrate] table ${name} OK`);
  } catch (e) {
    console.warn(`  [migrate] Could not create ${name}: ${e.message}`);
  }
}

// Helper: add index only if it doesn't exist
async function addIndex(table, indexName, sql) {
  try {
    const rows = await db.query(
      `SELECT COUNT(*) AS n FROM information_schema.STATISTICS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND INDEX_NAME = ?`,
      [table, indexName]
    );
    if (rows[0].n === 0) {
      await db.query(`ALTER TABLE \`${table}\` ADD ${sql}`);
    }
  } catch (e) { /* ignore */ }
}

async function runMigrations() {
  console.log('[migrate] Running auto-migrations…');
  try {

    // ── users table ──────────────────────────────────────────
    await addCol('users', 'physical_condition',    'VARCHAR(50)  DEFAULT NULL');
    await addCol('users', 'medical_limitations',   'TEXT         DEFAULT NULL');
    await addCol('users', 'workout_preference',    'VARCHAR(100) DEFAULT NULL');
    await addCol('users', 'workout_frequency',     'INT          DEFAULT NULL');
    await addCol('users', 'available_time_mins',   'INT          DEFAULT NULL');
    await addCol('users', 'target_transformation', 'VARCHAR(100) DEFAULT NULL');
    await addCol('users', 'timeline_weeks',        'INT          DEFAULT NULL');
    await addCol('users', 'onboarding_completed',  'TINYINT(1)   DEFAULT 0');
    await addCol('users', 'profile_score',         'INT          DEFAULT 0');
    await addCol('users', 'current_streak',        'INT          DEFAULT 0');
    await addCol('users', 'longest_streak',        'INT          DEFAULT 0');

    // ── goals table ───────────────────────────────────────────
    await addCol('goals', 'category', "VARCHAR(100) DEFAULT NULL");

    // ── workouts table ────────────────────────────────────────
    await addCol('workouts', 'is_active',             'TINYINT(1)   DEFAULT 1');
    await addCol('workouts', 'category',              'VARCHAR(100) DEFAULT NULL');
    await addCol('workouts', 'target_goal',           'VARCHAR(100) DEFAULT NULL');
    await addCol('workouts', 'fitness_level',         'VARCHAR(50)  DEFAULT NULL');
    await addCol('workouts', 'workout_schedule',      'TEXT         DEFAULT NULL');
    await addCol('workouts', 'progression_structure', 'TEXT         DEFAULT NULL');
    await addCol('workouts', 'recommended_frequency', 'VARCHAR(50)  DEFAULT NULL');
    await addCol('workouts', 'workout_video_url',     'TEXT         DEFAULT NULL');
    await addCol('workouts', 'thumbnail_url',         'TEXT         DEFAULT NULL');
    await addCol('workouts', 'updated_at',            'DATETIME     DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP');

    // ── workout_exercises table ───────────────────────────────
    await addCol('workout_exercises', 'notes', 'TEXT DEFAULT NULL');

    // ── exercises table ───────────────────────────────────────
    await addCol('exercises', 'is_active',           'TINYINT(1)   DEFAULT 1');
    await addCol('exercises', 'body_part',           'VARCHAR(100) DEFAULT NULL');
    await addCol('exercises', 'common_mistakes',     'TEXT         DEFAULT NULL');
    await addCol('exercises', 'exercise_video_url',  'TEXT         DEFAULT NULL');
    await addCol('exercises', 'thumbnail_url',       'TEXT         DEFAULT NULL');
    await addCol('exercises', 'duration_seconds',    'INT          DEFAULT NULL');
    await addCol('exercises', 'calories_burned_per_set', 'INT      DEFAULT 0');

    // ── diet_plans table ──────────────────────────────────────
    await addCol('diet_plans', 'is_active',            'TINYINT(1)    DEFAULT 1');
    await addCol('diet_plans', 'goal_id',              'INT           DEFAULT NULL');
    await addCol('diet_plans', 'meal_count',           'INT           DEFAULT 3');
    await addCol('diet_plans', 'meal_plan',            'TEXT          DEFAULT NULL');
    await addCol('diet_plans', 'hydration_liters',     'DECIMAL(4,1)  DEFAULT NULL');
    await addCol('diet_plans', 'meal_timing',          'TEXT          DEFAULT NULL');
    await addCol('diet_plans', 'nutrition_notes',      'TEXT          DEFAULT NULL');
    await addCol('diet_plans', 'recommended_schedule', 'TEXT          DEFAULT NULL');
    await addCol('diet_plans', 'plan_type',            'VARCHAR(50)   DEFAULT NULL');
    await addCol('diet_plans', 'updated_at',           'DATETIME      DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP');

    // ── recommendations table ─────────────────────────────────
    await addCol('recommendations', 'expires_at',           'DATETIME DEFAULT NULL');
    await addCol('recommendations', 'recommendation_score', 'INT      DEFAULT 0');
    await addCol('recommendations', 'reason',               'TEXT     DEFAULT NULL');
    await addCol('recommendations', 'diet_id',              'INT      DEFAULT NULL');
    await addCol('recommendations', 'recommendation_type',  "VARCHAR(20) DEFAULT 'Workout'");

    // ── user_preferences table ────────────────────────────────
    await createTable('user_preferences', `
      preference_id          INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
      user_id                INT          NOT NULL UNIQUE,
      diet_type              VARCHAR(50)  DEFAULT NULL,
      food_allergies         TEXT         DEFAULT NULL,
      preferred_session_time VARCHAR(20)  DEFAULT NULL,
      intensity_pref         VARCHAR(30)  DEFAULT NULL,
      rest_days_pref         INT          DEFAULT NULL,
      hydration_goal_liters  DECIMAL(4,1) DEFAULT NULL,
      created_at             DATETIME     DEFAULT CURRENT_TIMESTAMP,
      updated_at             DATETIME     DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP
    `);

    // ── workout_history table ─────────────────────────────────
    await createTable('workout_history', `
      history_id           INT      NOT NULL AUTO_INCREMENT PRIMARY KEY,
      user_id              INT      NOT NULL,
      workout_id           INT      DEFAULT NULL,
      completed_at         DATETIME DEFAULT CURRENT_TIMESTAMP,
      duration_minutes     INT      DEFAULT NULL,
      actual_calories_burned INT    DEFAULT NULL,
      notes                TEXT     DEFAULT NULL,
      created_at           DATETIME DEFAULT CURRENT_TIMESTAMP
    `);
    await addIndex('workout_history', 'idx_wh_user', 'INDEX idx_wh_user (user_id)');
    await addIndex('workout_history', 'idx_wh_completed', 'INDEX idx_wh_completed (completed_at)');

    // ── user_goals table ──────────────────────────────────────
    await createTable('user_goals', `
      user_goal_id INT         NOT NULL AUTO_INCREMENT PRIMARY KEY,
      user_id      INT         NOT NULL,
      goal_id      INT         NOT NULL,
      start_date   DATE        DEFAULT NULL,
      target_date  DATE        DEFAULT NULL,
      status       VARCHAR(20) DEFAULT 'Active',
      created_at   DATETIME    DEFAULT CURRENT_TIMESTAMP,
      UNIQUE KEY uq_user_goal (user_id, goal_id)
    `);

    // ── macro_targets table ───────────────────────────────────
    await createTable('macro_targets', `
      target_id        INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
      user_id          INT          NOT NULL UNIQUE,
      goal_type        VARCHAR(50)  DEFAULT NULL,
      daily_calories   INT          DEFAULT NULL,
      protein_grams    DECIMAL(6,1) DEFAULT NULL,
      carbs_grams      DECIMAL(6,1) DEFAULT NULL,
      fats_grams       DECIMAL(6,1) DEFAULT NULL,
      hydration_liters DECIMAL(4,1) DEFAULT NULL,
      bmi              DECIMAL(5,2) DEFAULT NULL,
      bmr              DECIMAL(8,2) DEFAULT NULL,
      tdee             DECIMAL(8,2) DEFAULT NULL,
      created_at       DATETIME     DEFAULT CURRENT_TIMESTAMP,
      updated_at       DATETIME     DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP
    `);
    await addIndex('macro_targets', 'idx_mt_user', 'INDEX idx_mt_user (user_id)');

    // ── user_diet_recommendations table ───────────────────────
    await createTable('user_diet_recommendations', `
      rec_id      INT         NOT NULL AUTO_INCREMENT PRIMARY KEY,
      user_id     INT         NOT NULL,
      diet_id     INT         NOT NULL,
      goal_type   VARCHAR(50) DEFAULT NULL,
      assigned_at DATETIME    DEFAULT CURRENT_TIMESTAMP,
      is_active   TINYINT(1)  DEFAULT 1,
      UNIQUE KEY uq_user_diet (user_id, diet_id)
    `);
    await addIndex('user_diet_recommendations', 'idx_udr_user', 'INDEX idx_udr_user (user_id)');

    // ── meal_recommendations table ────────────────────────────
    await createTable('meal_recommendations', `
      meal_rec_id   INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
      diet_id       INT          NOT NULL,
      meal_type     VARCHAR(50)  NOT NULL,
      meal_name     VARCHAR(100) DEFAULT NULL,
      meal_time     VARCHAR(20)  DEFAULT NULL,
      description   TEXT         DEFAULT NULL,
      calories      INT          DEFAULT NULL,
      protein_grams DECIMAL(6,1) DEFAULT NULL,
      carbs_grams   DECIMAL(6,1) DEFAULT NULL,
      fats_grams    DECIMAL(6,1) DEFAULT NULL,
      recipe_notes  TEXT         DEFAULT NULL,
      sort_order    INT          DEFAULT 0,
      created_at    DATETIME     DEFAULT CURRENT_TIMESTAMP
    `);
    await addIndex('meal_recommendations', 'idx_mr_diet', 'INDEX idx_mr_diet (diet_id)');

    // ── diet_food_items table ─────────────────────────────────
    await createTable('diet_food_items', `
      food_item_id  INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
      diet_id       INT          NOT NULL,
      category      VARCHAR(30)  NOT NULL,
      food_name     VARCHAR(100) NOT NULL,
      serving_size  VARCHAR(50)  DEFAULT NULL,
      calories      INT          DEFAULT NULL,
      protein_grams DECIMAL(6,1) DEFAULT NULL,
      carbs_grams   DECIMAL(6,1) DEFAULT NULL,
      fats_grams    DECIMAL(6,1) DEFAULT NULL,
      notes         TEXT         DEFAULT NULL,
      created_at    DATETIME     DEFAULT CURRENT_TIMESTAMP
    `);
    await addIndex('diet_food_items', 'idx_dfi_diet', 'INDEX idx_dfi_diet (diet_id)');

    // ── progress table ────────────────────────────────────────
    await createTable('progress', `
      progress_id   INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
      user_id       INT          NOT NULL,
      weight        DECIMAL(5,2) DEFAULT NULL,
      body_fat_pct  DECIMAL(4,1) DEFAULT NULL,
      notes         TEXT         DEFAULT NULL,
      logged_at     DATETIME     DEFAULT CURRENT_TIMESTAMP
    `);
    await addIndex('progress', 'idx_progress_user', 'INDEX idx_progress_user (user_id)');

    // ── Backfill is_active = 1 where NULL ────────────────────
    try {
      await db.query(`UPDATE workouts   SET is_active = 1 WHERE is_active IS NULL`);
      await db.query(`UPDATE exercises  SET is_active = 1 WHERE is_active IS NULL`);
      await db.query(`UPDATE diet_plans SET is_active = 1 WHERE is_active IS NULL`);
    } catch (e) { /* ignore */ }

    console.log('[migrate] Auto-migration complete ✓');
  } catch (e) {
    console.error('[migrate] Migration error (server will continue):', e.message);
  }
}

module.exports = { runMigrations };
