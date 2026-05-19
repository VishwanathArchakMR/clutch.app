-- ================================================================================
-- CLUTCH - EXTENDED DATABASE SCHEMA FOR ADMIN MANAGEMENT SYSTEM (FIXED)
-- Enhanced 3NF Normalized Schema with Admin Operations, Video Management
-- ================================================================================

USE clutch_fitness;

-- ================================================================================
-- 1. EXERCISE CATEGORIES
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

-- ================================================================================
-- 2. MUSCLE GROUPS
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

-- ================================================================================
-- 3. EQUIPMENT TYPES
-- ================================================================================
CREATE TABLE IF NOT EXISTS equipment_types (
  equipment_id INT AUTO_INCREMENT PRIMARY KEY,
  equipment_name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_is_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================================================================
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

-- ================================================================================
-- 5. ENHANCE EXERCISES TABLE - Add columns one by one
-- ================================================================================

-- Check and add muscle_id column
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS muscle_id INT;
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS primary_equipment_id INT;
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS secondary_equipment VARCHAR(255);
ALTER TABLE exercises ADD COLUMN IF NOT EXISTS reps_range VARCHAR(50);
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

-- Add indexes to exercises
ALTER TABLE exercises ADD INDEX IF NOT EXISTS idx_muscle_id (muscle_id);
ALTER TABLE exercises ADD INDEX IF NOT EXISTS idx_difficulty_level (difficulty_level);
ALTER TABLE exercises ADD INDEX IF NOT EXISTS idx_is_active (is_active);
ALTER TABLE exercises ADD INDEX IF NOT EXISTS idx_popularity_score (popularity_score);

-- ================================================================================
-- 6. WORKOUT CATEGORIES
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

-- ================================================================================
-- 7. ENHANCE WORKOUTS TABLE
-- ================================================================================
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS workout_category_id INT;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS target_muscle_groups VARCHAR(255);
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS total_sets INT;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS total_reps INT;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS rest_period_seconds INT DEFAULT 60;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS intensity_level ENUM('Low', 'Medium', 'High') DEFAULT 'Medium';
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS workout_type ENUM('Strength', 'Cardio', 'Flexibility', 'Mixed') DEFAULT 'Mixed';
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS is_verified BOOLEAN DEFAULT FALSE;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS verified_by INT;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS verification_date TIMESTAMP NULL;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS is_active BOOLEAN DEFAULT TRUE;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS views INT DEFAULT 0;
ALTER TABLE workouts ADD COLUMN IF NOT EXISTS popularity_score INT DEFAULT 0;

-- Add indexes to workouts
ALTER TABLE workouts ADD INDEX IF NOT EXISTS idx_workout_category_id (workout_category_id);
ALTER TABLE workouts ADD INDEX IF NOT EXISTS idx_intensity_level (intensity_level);
ALTER TABLE workouts ADD INDEX IF NOT EXISTS idx_is_active (is_active);
ALTER TABLE workouts ADD INDEX IF NOT EXISTS idx_popularity_score (popularity_score);

-- ================================================================================
-- 8. RECOMMENDATION MAPPINGS TABLE
-- ================================================================================
CREATE TABLE IF NOT EXISTS recommendation_mappings (
  mapping_id INT AUTO_INCREMENT PRIMARY KEY,
  goal VARCHAR(100),
  fitness_level VARCHAR(50),
  bmi_range_min DECIMAL(5, 2),
  bmi_range_max DECIMAL(5, 2),
  workout_id INT,
  diet_id INT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  FOREIGN KEY (workout_id) REFERENCES workouts(workout_id) ON DELETE SET NULL,
  FOREIGN KEY (diet_id) REFERENCES diet_plans(diet_id) ON DELETE SET NULL,
  INDEX idx_goal (goal),
  INDEX idx_fitness_level (fitness_level),
  INDEX idx_is_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================================================================
-- 9. SCHEMA SETUP COMPLETE
-- ================================================================================
-- All tables and columns are now in place for professional fitness platform
-- Ready for seed data import

COMMIT;