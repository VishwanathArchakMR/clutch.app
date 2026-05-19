-- ============================================================
-- CLUTCH_QUICK_MIGRATION.sql
-- Run this ONCE in MySQL / phpMyAdmin / TablePlus to fix all 500 errors
-- Safe to run repeatedly — skips columns/tables that already exist
-- ============================================================

-- Helper procedure to add columns only if they don't exist (MySQL 5.7+ compatible)
DROP PROCEDURE IF EXISTS _AddCol;
DELIMITER //
CREATE PROCEDURE _AddCol(IN tbl VARCHAR(100), IN col VARCHAR(100), IN def TEXT)
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = tbl AND COLUMN_NAME = col
  ) THEN
    SET @sql = CONCAT('ALTER TABLE `', tbl, '` ADD COLUMN `', col, '` ', def);
    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
  END IF;
END //
DELIMITER ;

-- ── users table: add Phase 3 extended fields ──────────────────
CALL _AddCol('users', 'physical_condition',    'VARCHAR(50)  DEFAULT NULL');
CALL _AddCol('users', 'medical_limitations',   'TEXT         DEFAULT NULL');
CALL _AddCol('users', 'workout_preference',    'VARCHAR(50)  DEFAULT NULL');
CALL _AddCol('users', 'workout_frequency',     'INT          DEFAULT NULL');
CALL _AddCol('users', 'available_time_mins',   'INT          DEFAULT NULL');
CALL _AddCol('users', 'target_transformation', 'VARCHAR(100) DEFAULT NULL');
CALL _AddCol('users', 'timeline_weeks',        'INT          DEFAULT NULL');
CALL _AddCol('users', 'onboarding_completed',  'TINYINT(1)   DEFAULT 0');
CALL _AddCol('users', 'profile_score',         'INT          DEFAULT 0');
CALL _AddCol('users', 'current_streak',        'INT          DEFAULT 0');
CALL _AddCol('users', 'longest_streak',        'INT          DEFAULT 0');

-- ── diet_plans table: add missing fields if needed ────────────
CALL _AddCol('diet_plans', 'is_active', 'TINYINT(1) DEFAULT 1');
CALL _AddCol('diet_plans', 'goal_id',   'INT DEFAULT NULL');
CALL _AddCol('diet_plans', 'meal_count','INT DEFAULT 3');

-- ── Create user_preferences table ────────────────────────────
CREATE TABLE IF NOT EXISTS user_preferences (
  preference_id          INT AUTO_INCREMENT PRIMARY KEY,
  user_id                INT NOT NULL UNIQUE,
  diet_type              VARCHAR(50)   DEFAULT NULL,
  food_allergies         TEXT          DEFAULT NULL,
  preferred_session_time VARCHAR(20)   DEFAULT NULL,
  intensity_pref         VARCHAR(30)   DEFAULT NULL,
  hydration_goal_liters  DECIMAL(3,1)  DEFAULT 2.5,
  created_at             TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at             TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id)  REFERENCES users(user_id) ON DELETE CASCADE
);

-- ── Create workout_history table ──────────────────────────────
CREATE TABLE IF NOT EXISTS workout_history (
  history_id             INT AUTO_INCREMENT PRIMARY KEY,
  user_id                INT NOT NULL,
  workout_id             INT NOT NULL,
  status                 ENUM('Completed','Incomplete','Skipped') DEFAULT 'Completed',
  actual_duration_minutes INT DEFAULT NULL,
  actual_calories_burned INT DEFAULT NULL,
  difficulty_felt        ENUM('Too Easy','Just Right','Too Hard') DEFAULT NULL,
  rating                 TINYINT       DEFAULT NULL,
  notes                  TEXT          DEFAULT NULL,
  completed_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  created_at             TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_wh_user      (user_id),
  INDEX idx_wh_workout   (workout_id),
  FOREIGN KEY (user_id)  REFERENCES users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (workout_id) REFERENCES workouts(workout_id) ON DELETE CASCADE
);

-- ── Create progress table if missing ─────────────────────────
CREATE TABLE IF NOT EXISTS progress (
  progress_id                INT AUTO_INCREMENT PRIMARY KEY,
  user_id                    INT NOT NULL,
  date_logged                DATE NOT NULL,
  weight                     DECIMAL(5,2) DEFAULT NULL,
  body_fat_percentage        DECIMAL(4,1) DEFAULT NULL,
  calories_consumed          INT          DEFAULT NULL,
  calories_burned            INT          DEFAULT NULL,
  water_intake_liters        DECIMAL(3,1) DEFAULT NULL,
  workout_completed          TINYINT(1)   DEFAULT 0,
  workout_duration_minutes   INT          DEFAULT NULL,
  notes                      TEXT         DEFAULT NULL,
  created_at                 TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_user_date    (user_id, date_logged),
  FOREIGN KEY (user_id)      REFERENCES users(user_id) ON DELETE CASCADE
);

-- ── recommendations table: add expires_at if missing ─────────
CALL _AddCol('recommendations', 'expires_at',          'TIMESTAMP NULL DEFAULT NULL');
CALL _AddCol('recommendations', 'recommendation_score', 'INT DEFAULT 50');
CALL _AddCol('recommendations', 'reason',               'TEXT DEFAULT NULL');
CALL _AddCol('recommendations', 'diet_id',              'INT DEFAULT NULL');

-- Clean up helper
DROP PROCEDURE IF EXISTS _AddCol;

SELECT 'Migration complete — restart your backend server now.' AS status;
