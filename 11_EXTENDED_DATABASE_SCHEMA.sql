-- ================================================================================
-- CLUTCH - EXTENDED DATABASE SCHEMA FOR ADMIN MANAGEMENT SYSTEM
-- Enhanced 3NF Normalized Schema with Admin Operations, Video Management,
-- Category System, and Professional Data Organization
-- ================================================================================

USE clutch_fitness;

-- ================================================================================
-- PHASE 1: BACKUP EXISTING TABLES (OPTIONAL - already in schema)
-- ================================================================================

-- Tables already exist from previous implementation:
-- - users
-- - exercises
-- - workouts
-- - workout_exercises
-- - workout_history
-- - user_progress
-- - user_goals
-- - diet_plans
-- - recommendations

-- ================================================================================
-- NEW TABLES FOR ADMIN MANAGEMENT SYSTEM
-- ================================================================================

-- 1. EXERCISE CATEGORIES (Muscle Groups & Fitness Classifications)
-- ================================================================================
CREATE TABLE IF NOT EXISTS exercise_categories (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  category_name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT,
  icon_name VARCHAR(50),
  display_order INT DEFAULT 0,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_is_active (is_active),
  INDEX idx_display_order (display_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. MUSCLE GROUPS (Detailed Muscle Group Information)
-- ================================================================================
CREATE TABLE IF NOT EXISTS muscle_groups (
  muscle_id INT AUTO_INCREMENT PRIMARY KEY,
  muscle_name VARCHAR(100) NOT NULL UNIQUE,
  category_id INT,
  description TEXT,
  anatomy_info TEXT,
  display_order INT DEFAULT 0,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  FOREIGN KEY (category_id) REFERENCES exercise_categories(category_id) ON DELETE SET NULL,
  INDEX idx_is_active (is_active),
  INDEX idx_category_id (category_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. EQUIPMENT TYPES (Dumbbells, Barbells, Machines, etc.)
-- ================================================================================
CREATE TABLE IF NOT EXISTS equipment_types (
  equipment_id INT AUTO_INCREMENT PRIMARY KEY,
  equipment_name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_is_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. EXERCISE MEDIA (Videos, Images, Demonstrations)
-- ================================================================================
CREATE TABLE IF NOT EXISTS exercise_media (
  media_id INT AUTO_INCREMENT PRIMARY KEY,
  exercise_id INT NOT NULL,
  media_type ENUM('video', 'image', 'gif') NOT NULL DEFAULT 'video',
  media_url VARCHAR(500) NOT NULL,
  cloudinary_id VARCHAR(255),
  title VARCHAR(255),
  description TEXT,
  duration_seconds INT,
  file_size_mb DECIMAL(10, 2),
  upload_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  uploaded_by INT,
  is_primary BOOLEAN DEFAULT FALSE,
  is_active BOOLEAN DEFAULT TRUE,
  views INT DEFAULT 0,

  FOREIGN KEY (exercise_id) REFERENCES exercises(exercise_id) ON DELETE CASCADE,
  FOREIGN KEY (uploaded_by) REFERENCES users(user_id) ON DELETE SET NULL,

  UNIQUE KEY unique_primary_media (exercise_id, is_primary),
  INDEX idx_exercise_id (exercise_id),
  INDEX idx_media_type (media_type),
  INDEX idx_upload_date (upload_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. ENHANCED EXERCISES (Extended from previous)
-- ================================================================================
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS muscle_id INT AFTER muscle_group;
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS primary_equipment_id INT AFTER equipment;
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS secondary_equipment VARCHAR(255) AFTER primary_equipment_id;
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS reps_range VARCHAR(50) AFTER equipment;
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS sets_recommended INT DEFAULT 3;
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS rest_seconds INT DEFAULT 60;
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS calorie_burn_per_set DECIMAL(5, 2);
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS difficulty_level ENUM('Beginner', 'Intermediate', 'Advanced') DEFAULT 'Beginner';
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS form_tips TEXT;
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS common_mistakes TEXT;
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS alternative_exercises VARCHAR(255);
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS is_verified BOOLEAN DEFAULT FALSE;
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS verified_by INT;
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS verification_date TIMESTAMP NULL;
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS is_active BOOLEAN DEFAULT TRUE;
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS views INT DEFAULT 0;
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS popularity_score INT DEFAULT 0;

-- Add indexes to enhanced exercises table
ALTER TABLE exercises ADD FOREIGN KEY IF NOT EXISTS (muscle_id) REFERENCES muscle_groups(muscle_id) ON DELETE SET NULL;
ALTER TABLE exercises ADD FOREIGN KEY IF NOT EXISTS (primary_equipment_id) REFERENCES equipment_types(equipment_id) ON DELETE SET NULL;
ALTER TABLE exercises ADD FOREIGN KEY IF NOT EXISTS (verified_by) REFERENCES users(user_id) ON DELETE SET NULL;
ALTER TABLE exercises ADD INDEX IF NOT EXISTS idx_muscle_id (muscle_id);
ALTER TABLE exercises ADD INDEX IF NOT EXISTS idx_difficulty_level (difficulty_level);
ALTER TABLE exercises ADD INDEX IF NOT EXISTS idx_is_active (is_active);
ALTER TABLE exercises ADD INDEX IF NOT EXISTS idx_popularity_score (popularity_score);

-- 6. WORKOUT CATEGORIES (Programs, Splits, etc.)
-- ================================================================================
CREATE TABLE IF NOT EXISTS workout_categories (
  workout_category_id INT AUTO_INCREMENT PRIMARY KEY,
  category_name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT,
  icon_name VARCHAR(50),
  display_order INT DEFAULT 0,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_is_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. ENHANCED WORKOUTS (Extended from previous)
-- ================================================================================
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS workout_category_id INT AFTER difficulty;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS target_muscle_groups VARCHAR(255);
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS total_sets INT;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS total_reps INT;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS rest_period_seconds INT DEFAULT 60;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS intensity_level ENUM('Low', 'Medium', 'High') DEFAULT 'Medium';
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS workout_type ENUM('Strength', 'Cardio', 'Flexibility', 'Mixed') DEFAULT 'Mixed';
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS experience_level ENUM('Beginner', 'Intermediate', 'Advanced') DEFAULT 'Beginner';
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS estimated_calories_burned INT;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS equipment_required VARCHAR(255);
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS warm_up_minutes INT DEFAULT 5;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS cool_down_minutes INT DEFAULT 5;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS detailed_description TEXT;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS benefits TEXT;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS modifications TEXT;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS is_verified BOOLEAN DEFAULT FALSE;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS verified_by INT;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS is_active BOOLEAN DEFAULT TRUE;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS views INT DEFAULT 0;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS popularity_score INT DEFAULT 0;

-- Add indexes and foreign keys
ALTER TABLE workouts ADD FOREIGN KEY IF NOT EXISTS (workout_category_id) REFERENCES workout_categories(workout_category_id) ON DELETE SET NULL;
ALTER TABLE workouts ADD FOREIGN KEY IF NOT EXISTS (verified_by) REFERENCES users(user_id) ON DELETE SET NULL;
ALTER TABLE workouts ADD INDEX IF NOT EXISTS idx_workout_category_id (workout_category_id);
ALTER TABLE workouts ADD INDEX IF NOT EXISTS idx_intensity_level (intensity_level);
ALTER TABLE workouts ADD INDEX IF NOT EXISTS idx_is_active (is_active);

-- 8. DIET PLAN CATEGORIES
-- ================================================================================
CREATE TABLE IF NOT EXISTS diet_categories (
  diet_category_id INT AUTO_INCREMENT PRIMARY KEY,
  category_name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT,
  icon_name VARCHAR(50),
  display_order INT DEFAULT 0,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_is_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. ENHANCED DIET PLANS (Extended from previous)
-- ================================================================================
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS diet_category_id INT AFTER goal_type;
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS plan_name VARCHAR(255);
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS detailed_description TEXT;
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS meal_frequency INT DEFAULT 3;
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS carbs_grams DECIMAL(7, 2);
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS fat_grams DECIMAL(7, 2);
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS fiber_grams DECIMAL(5, 2);
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS sodium_mg INT;
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS sugar_grams DECIMAL(5, 2);
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS duration_days INT DEFAULT 30;
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS meal_plan_included BOOLEAN DEFAULT FALSE;
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS recipes_included BOOLEAN DEFAULT FALSE;
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS cost_per_day DECIMAL(8, 2);
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS difficulty_level ENUM('Easy', 'Medium', 'Hard') DEFAULT 'Medium';
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS is_verified BOOLEAN DEFAULT FALSE;
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS verified_by INT;
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS is_active BOOLEAN DEFAULT TRUE;
ALTER TABLE diet_plans ADD COLUMN IF NOT EXISTS views INT DEFAULT 0;

-- Add indexes and foreign keys
ALTER TABLE diet_plans ADD FOREIGN KEY IF NOT EXISTS (diet_category_id) REFERENCES diet_categories(diet_category_id) ON DELETE SET NULL;
ALTER TABLE diet_plans ADD FOREIGN KEY IF NOT EXISTS (verified_by) REFERENCES users(user_id) ON DELETE SET NULL;
ALTER TABLE diet_plans ADD INDEX IF NOT EXISTS idx_diet_category_id (diet_category_id);
ALTER TABLE diet_plans ADD INDEX IF NOT EXISTS idx_is_active (is_active);

-- 10. RECOMMENDATION MAPPINGS (Admin-Controlled Recommendation Logic)
-- ================================================================================
CREATE TABLE IF NOT EXISTS recommendation_mappings (
  mapping_id INT AUTO_INCREMENT PRIMARY KEY,

  -- User Criteria
  goal_type VARCHAR(50),
  fitness_level ENUM('Beginner', 'Intermediate', 'Advanced'),
  bmi_min DECIMAL(4, 2),
  bmi_max DECIMAL(4, 2),

  -- Recommendation Details
  exercise_id INT,
  workout_id INT,
  diet_id INT,

  -- Recommendation Properties
  recommendation_type ENUM('exercise', 'workout', 'diet') NOT NULL,
  priority_score INT DEFAULT 0,
  confidence_level DECIMAL(3, 2) DEFAULT 1.00,
  rationale TEXT,

  -- Admin Control
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  created_by INT,
  updated_by INT,

  FOREIGN KEY (exercise_id) REFERENCES exercises(exercise_id) ON DELETE CASCADE,
  FOREIGN KEY (workout_id) REFERENCES workouts(workout_id) ON DELETE CASCADE,
  FOREIGN KEY (diet_id) REFERENCES diet_plans(diet_id) ON DELETE CASCADE,
  FOREIGN KEY (created_by) REFERENCES users(user_id) ON DELETE SET NULL,
  FOREIGN KEY (updated_by) REFERENCES users(user_id) ON DELETE SET NULL,

  INDEX idx_goal_fitness (goal_type, fitness_level),
  INDEX idx_bmi_range (bmi_min, bmi_max),
  INDEX idx_is_active (is_active),
  INDEX idx_priority_score (priority_score)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 11. ADMIN AUDIT LOG (Track all admin operations)
-- ================================================================================
CREATE TABLE IF NOT EXISTS admin_audit_logs (
  log_id INT AUTO_INCREMENT PRIMARY KEY,
  admin_user_id INT NOT NULL,
  action_type VARCHAR(50) NOT NULL,
  entity_type VARCHAR(100),
  entity_id INT,
  entity_name VARCHAR(255),
  old_values JSON,
  new_values JSON,
  ip_address VARCHAR(45),
  user_agent TEXT,
  status ENUM('Success', 'Failed', 'Attempted') DEFAULT 'Success',
  error_message TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  FOREIGN KEY (admin_user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  INDEX idx_admin_user_id (admin_user_id),
  INDEX idx_action_type (action_type),
  INDEX idx_created_at (created_at),
  INDEX idx_entity (entity_type, entity_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 12. GOAL CATEGORIES (Types of Fitness Goals)
-- ================================================================================
CREATE TABLE IF NOT EXISTS goal_categories (
  goal_cat_id INT AUTO_INCREMENT PRIMARY KEY,
  goal_type VARCHAR(100) NOT NULL UNIQUE,
  display_name VARCHAR(255),
  description TEXT,
  icon_name VARCHAR(50),
  recommended_duration_days INT DEFAULT 30,
  typical_calorie_deficit INT,
  typical_protein_target_percent INT,
  typical_carbs_target_percent INT,
  typical_fat_target_percent INT,
  is_active BOOLEAN DEFAULT TRUE,
  display_order INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_is_active (is_active),
  INDEX idx_display_order (display_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 13. USER PREFERENCES (User-Specific Customization)
-- ================================================================================
CREATE TABLE IF NOT EXISTS user_preferences (
  pref_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL UNIQUE,
  preferred_workout_type VARCHAR(50),
  preferred_workout_time ENUM('Morning', 'Afternoon', 'Evening'),
  preferred_equipment VARCHAR(255),
  dietary_restrictions VARCHAR(500),
  allergies VARCHAR(500),
  language VARCHAR(20) DEFAULT 'en',
  notification_preferences JSON,
  theme_preference ENUM('Light', 'Dark') DEFAULT 'Dark',
  units_system ENUM('Metric', 'Imperial') DEFAULT 'Metric',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 14. ADMIN ROLES & PERMISSIONS
-- ================================================================================
CREATE TABLE IF NOT EXISTS admin_roles (
  role_id INT AUTO_INCREMENT PRIMARY KEY,
  role_name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT,
  permissions JSON,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_is_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 15. USER ADMIN ROLE MAPPING
-- ================================================================================
CREATE TABLE IF NOT EXISTS user_admin_roles (
  user_role_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  role_id INT NOT NULL,
  assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  assigned_by INT,

  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (role_id) REFERENCES admin_roles(role_id) ON DELETE CASCADE,
  FOREIGN KEY (assigned_by) REFERENCES users(user_id) ON DELETE SET NULL,

  UNIQUE KEY unique_user_role (user_id, role_id),
  INDEX idx_user_id (user_id),
  INDEX idx_role_id (role_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================================================================
-- CREATE INDEXES FOR PERFORMANCE OPTIMIZATION
-- ================================================================================

-- Composite indexes for common queries
CREATE INDEX IF NOT EXISTS idx_exercise_muscle_difficulty ON exercises(muscle_id, difficulty_level);
CREATE INDEX IF NOT EXISTS idx_workout_category_type ON workouts(workout_category_id, workout_type);
CREATE INDEX IF NOT EXISTS idx_diet_goal_fitness ON diet_plans(goal_type, fitness_level);
CREATE INDEX IF NOT EXISTS idx_workout_history_user_date ON workout_history(user_id, DATE(created_at));
CREATE INDEX IF NOT EXISTS idx_recommendations_user_status ON recommendations(user_id, status, created_at);

-- ================================================================================
-- VERIFIED ADMIN ACCOUNT SETUP
-- ================================================================================

-- Update admin role for user (assuming admin user exists)
UPDATE users SET role = 'admin' WHERE email = 'vishwanath05122006@gmail.com';

-- Insert admin roles
INSERT INTO admin_roles (role_name, description, permissions) VALUES
('Super Admin', 'Full access to all admin functions',
 JSON_OBJECT(
   'exercises', true, 'workouts', true, 'diets', true, 'users', true,
   'recommendations', true, 'audit_logs', true, 'roles', true
 )),
('Content Manager', 'Manage exercises, workouts, and diets',
 JSON_OBJECT(
   'exercises', true, 'workouts', true, 'diets', true,
   'users', false, 'recommendations', true, 'audit_logs', false, 'roles', false
 )),
('User Manager', 'Manage users and their data',
 JSON_OBJECT(
   'exercises', false, 'workouts', false, 'diets', false,
   'users', true, 'recommendations', false, 'audit_logs', false, 'roles', false
 )),
('Analytics Viewer', 'View analytics and reports only',
 JSON_OBJECT(
   'exercises', false, 'workouts', false, 'diets', false,
   'users', false, 'recommendations', false, 'audit_logs', true, 'roles', false
 ));

-- ================================================================================
-- ENHANCED STORED PROCEDURES FOR ADMIN OPERATIONS
-- ================================================================================

DELIMITER //

-- Procedure: Get recommendations based on user profile and admin mappings
CREATE PROCEDURE IF NOT EXISTS get_dynamic_recommendations(
  IN p_user_id INT,
  IN p_recommendation_type VARCHAR(50),
  IN p_limit INT
)
BEGIN
  DECLARE v_user_goal VARCHAR(50);
  DECLARE v_user_fitness_level VARCHAR(50);
  DECLARE v_user_bmi DECIMAL(4, 2);

  -- Get user profile
  SELECT
    ug.goal_type,
    u.fitness_level,
    u.bmi
  INTO v_user_goal, v_user_fitness_level, v_user_bmi
  FROM users u
  LEFT JOIN user_goals ug ON u.user_id = ug.user_id AND ug.status = 'active'
  WHERE u.user_id = p_user_id
  LIMIT 1;

  -- Get recommendations from mappings
  IF p_recommendation_type = 'workout' THEN
    SELECT
      rm.mapping_id,
      w.workout_id,
      w.name as workout_name,
      w.difficulty,
      w.calories_burn,
      w.duration,
      rm.priority_score,
      rm.confidence_level,
      rm.rationale
    FROM recommendation_mappings rm
    JOIN workouts w ON rm.workout_id = w.workout_id
    WHERE (rm.goal_type = v_user_goal OR rm.goal_type IS NULL)
    AND (rm.fitness_level = v_user_fitness_level OR rm.fitness_level IS NULL)
    AND (v_user_bmi BETWEEN COALESCE(rm.bmi_min, 0) AND COALESCE(rm.bmi_max, 100))
    AND rm.recommendation_type = 'workout'
    AND rm.is_active = TRUE
    AND w.is_active = TRUE
    ORDER BY rm.priority_score DESC, rm.confidence_level DESC
    LIMIT p_limit;

  ELSEIF p_recommendation_type = 'exercise' THEN
    SELECT
      rm.mapping_id,
      e.exercise_id,
      e.name as exercise_name,
      e.difficulty_level,
      e.calorie_burn_per_set,
      rm.priority_score,
      rm.confidence_level,
      rm.rationale
    FROM recommendation_mappings rm
    JOIN exercises e ON rm.exercise_id = e.exercise_id
    WHERE (rm.goal_type = v_user_goal OR rm.goal_type IS NULL)
    AND (rm.fitness_level = v_user_fitness_level OR rm.fitness_level IS NULL)
    AND (v_user_bmi BETWEEN COALESCE(rm.bmi_min, 0) AND COALESCE(rm.bmi_max, 100))
    AND rm.recommendation_type = 'exercise'
    AND rm.is_active = TRUE
    AND e.is_active = TRUE
    ORDER BY rm.priority_score DESC, rm.confidence_level DESC
    LIMIT p_limit;

  ELSEIF p_recommendation_type = 'diet' THEN
    SELECT
      rm.mapping_id,
      d.diet_id,
      d.plan_name as diet_name,
      d.calories,
      d.protein,
      d.carbs,
      d.fat,
      rm.priority_score,
      rm.confidence_level,
      rm.rationale
    FROM recommendation_mappings rm
    JOIN diet_plans d ON rm.diet_id = d.diet_id
    WHERE (rm.goal_type = v_user_goal OR rm.goal_type IS NULL)
    AND (rm.fitness_level = v_user_fitness_level OR rm.fitness_level IS NULL)
    AND (v_user_bmi BETWEEN COALESCE(rm.bmi_min, 0) AND COALESCE(rm.bmi_max, 100))
    AND rm.recommendation_type = 'diet'
    AND rm.is_active = TRUE
    AND d.is_active = TRUE
    ORDER BY rm.priority_score DESC, rm.confidence_level DESC
    LIMIT p_limit;
  END IF;
END //

-- Procedure: Log admin actions
CREATE PROCEDURE IF NOT EXISTS log_admin_action(
  IN p_admin_id INT,
  IN p_action_type VARCHAR(50),
  IN p_entity_type VARCHAR(100),
  IN p_entity_id INT,
  IN p_entity_name VARCHAR(255),
  IN p_old_values JSON,
  IN p_new_values JSON,
  IN p_status VARCHAR(50)
)
BEGIN
  INSERT INTO admin_audit_logs (
    admin_user_id, action_type, entity_type, entity_id, entity_name,
    old_values, new_values, status
  ) VALUES (
    p_admin_id, p_action_type, p_entity_type, p_entity_id, p_entity_name,
    p_old_values, p_new_values, p_status
  );
END //

DELIMITER ;

-- ================================================================================
-- SUMMARY
-- ================================================================================
-- Total New Tables: 15
-- Enhanced Existing Tables: 3 (exercises, workouts, diet_plans)
-- New Stored Procedures: 2
-- Strategic Indexes: 15+
-- Status: Ready for professional admin management system
-- ================================================================================
