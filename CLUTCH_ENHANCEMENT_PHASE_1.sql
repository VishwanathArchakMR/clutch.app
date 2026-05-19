-- ============================================================
-- CLUTCH ENHANCEMENT PHASE 1: Enhanced Database Schema
-- ============================================================
-- This script enhances the existing database with:
-- 1. Extended user profile fields for detailed onboarding
-- 2. Daily progress tracking table
-- 3. Meal plans and nutrition details
-- 4. Workout types and categories
-- 5. Video management fields
-- 6. Recommendation mapping logic
-- ============================================================

USE clutch_fitness;

-- ============================================================
-- 1. ALTER USERS TABLE - Add detailed onboarding fields
-- ============================================================
ALTER TABLE users ADD COLUMN (
  workout_frequency_per_week INT DEFAULT NULL COMMENT 'Days per week user can workout',
  body_condition VARCHAR(50) DEFAULT NULL COMMENT 'Sedentary, Lightly Active, Moderately Active, Very Active',
  medical_limitations TEXT DEFAULT NULL COMMENT 'Any medical conditions or limitations',
  target_body_type VARCHAR(100) DEFAULT NULL COMMENT 'Lean, Athletic, Muscular, etc.',
  workout_preference VARCHAR(100) DEFAULT NULL COMMENT 'Gym, Home, Both, Outdoor',
  available_workout_time INT DEFAULT NULL COMMENT 'Minutes per workout session',
  expected_timeline_weeks INT DEFAULT NULL COMMENT 'Expected timeline to achieve goal',
  has_completed_onboarding BOOLEAN DEFAULT FALSE,
  body_fat_percentage DECIMAL(5, 2) DEFAULT NULL COMMENT 'Current body fat percentage',
  chest_measurement DECIMAL(5, 2) DEFAULT NULL COMMENT 'Chest circumference in cm',
  waist_measurement DECIMAL(5, 2) DEFAULT NULL COMMENT 'Waist circumference in cm',
  hip_measurement DECIMAL(5, 2) DEFAULT NULL COMMENT 'Hip circumference in cm',
  arm_measurement DECIMAL(5, 2) DEFAULT NULL COMMENT 'Arm circumference in cm',
  thigh_measurement DECIMAL(5, 2) DEFAULT NULL COMMENT 'Thigh circumference in cm',
  last_progress_update TIMESTAMP DEFAULT NULL,
  profile_completion_percentage INT DEFAULT 0
);

-- ============================================================
-- 2. CREATE WORKOUT_TYPES TABLE - Category reference
-- ============================================================
CREATE TABLE IF NOT EXISTS workout_types (
  type_id INT PRIMARY KEY AUTO_INCREMENT,
  type_name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT,
  icon_name VARCHAR(50),
  color_code VARCHAR(7),
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_type_name (type_name),
  INDEX idx_is_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 3. ALTER WORKOUTS TABLE - Add categorization fields
-- ============================================================
ALTER TABLE workouts ADD COLUMN (
  type_id INT DEFAULT NULL COMMENT 'Reference to workout_types',
  target_muscle_groups VARCHAR(500) DEFAULT NULL COMMENT 'Comma-separated muscle groups',
  intensity_level ENUM('Low', 'Moderate', 'High', 'Very High') DEFAULT 'Moderate',
  workout_style VARCHAR(100) DEFAULT NULL COMMENT 'PPL, Upper/Lower, Full Body, HIIT, etc.',
  equipment_needed VARCHAR(500) DEFAULT NULL COMMENT 'Required equipment',
  rest_period_seconds INT DEFAULT 60,
  is_beginner_friendly BOOLEAN DEFAULT FALSE,
  video_url VARCHAR(500) DEFAULT NULL COMMENT 'Workout preview video',
  thumbnail_url VARCHAR(500) DEFAULT NULL,
  added_by_admin_id INT DEFAULT NULL,
  view_count INT DEFAULT 0,
  rating DECIMAL(3, 2) DEFAULT NULL,
  rating_count INT DEFAULT 0,
  FOREIGN KEY (type_id) REFERENCES workout_types(type_id) ON DELETE SET NULL,
  FOREIGN KEY (added_by_admin_id) REFERENCES admins(admin_id) ON DELETE SET NULL
);

-- ============================================================
-- 4. CREATE DAILY_PROGRESS TABLE - Detailed daily tracking
-- ============================================================
CREATE TABLE IF NOT EXISTS daily_progress (
  daily_progress_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  progress_date DATE NOT NULL,
  weight DECIMAL(5, 2) DEFAULT NULL COMMENT 'Weight in kg',
  body_fat_percentage DECIMAL(5, 2) DEFAULT NULL,
  water_intake_liters DECIMAL(4, 2) DEFAULT 0,
  calories_consumed INT DEFAULT NULL,
  calories_burned INT DEFAULT NULL,
  net_calories INT DEFAULT NULL COMMENT 'Consumed - Burned',
  workouts_completed INT DEFAULT 0,
  diet_plans_completed INT DEFAULT 0,
  workout_consistency_percentage INT DEFAULT 0 COMMENT '0-100%',
  notes TEXT,
  mood ENUM('Great', 'Good', 'Average', 'Poor') DEFAULT NULL,
  energy_level INT DEFAULT NULL COMMENT '1-10 scale',
  sleep_hours DECIMAL(3, 1) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  UNIQUE KEY unique_user_date (user_id, progress_date),
  INDEX idx_user_id (user_id),
  INDEX idx_progress_date (progress_date),
  INDEX idx_weight (weight),
  INDEX idx_body_fat (body_fat_percentage)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 5. CREATE MEALS TABLE - Detailed meal planning
-- ============================================================
CREATE TABLE IF NOT EXISTS meals (
  meal_id INT PRIMARY KEY AUTO_INCREMENT,
  meal_name VARCHAR(100) NOT NULL,
  meal_type ENUM('Breakfast', 'Lunch', 'Dinner', 'Snack', 'Pre-Workout', 'Post-Workout') NOT NULL,
  description TEXT,
  calories INT NOT NULL,
  protein_grams DECIMAL(6, 2) NOT NULL,
  carbs_grams DECIMAL(6, 2) NOT NULL,
  fats_grams DECIMAL(6, 2) NOT NULL,
  ingredients TEXT NOT NULL COMMENT 'JSON format or comma-separated',
  prep_time_minutes INT,
  difficulty ENUM('Easy', 'Medium', 'Hard') DEFAULT 'Easy',
  cuisine_type VARCHAR(50) DEFAULT NULL COMMENT 'Indian, Western, Asian, etc.',
  is_vegetarian BOOLEAN DEFAULT FALSE,
  is_vegan BOOLEAN DEFAULT FALSE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_meal_type (meal_type),
  INDEX idx_calories (calories),
  INDEX idx_meal_name (meal_name),
  INDEX idx_is_vegetarian (is_vegetarian),
  INDEX idx_is_vegan (is_vegan)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 6. ALTER DIET_PLANS TABLE - Add meal and nutrition details
-- ============================================================
ALTER TABLE diet_plans ADD COLUMN (
  diet_type VARCHAR(100) DEFAULT NULL COMMENT 'Low Calorie, High Protein, Keto, etc.',
  target_bmr INT DEFAULT NULL COMMENT 'Target Basal Metabolic Rate',
  fiber_grams DECIMAL(6, 2) DEFAULT NULL,
  sodium_mg INT DEFAULT NULL,
  meal_timing JSON DEFAULT NULL COMMENT 'Meal times structure',
  hydration_recommendation VARCHAR(100) DEFAULT NULL,
  supplements_recommended TEXT DEFAULT NULL,
  difficulty ENUM('Easy', 'Medium', 'Hard') DEFAULT 'Medium',
  is_beginner_friendly BOOLEAN DEFAULT FALSE,
  success_rate_percentage INT DEFAULT NULL COMMENT 'Based on user feedback',
  video_url VARCHAR(500) DEFAULT NULL COMMENT 'Diet tutorial video',
  thumbnail_url VARCHAR(500) DEFAULT NULL,
  added_by_admin_id INT DEFAULT NULL,
  view_count INT DEFAULT 0,
  rating DECIMAL(3, 2) DEFAULT NULL,
  rating_count INT DEFAULT 0,
  FOREIGN KEY (added_by_admin_id) REFERENCES admins(admin_id) ON DELETE SET NULL
);

-- ============================================================
-- 7. CREATE DIET_PLAN_MEALS JUNCTION TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS diet_plan_meals (
  diet_plan_meal_id INT PRIMARY KEY AUTO_INCREMENT,
  diet_id INT NOT NULL,
  meal_id INT NOT NULL,
  meal_type ENUM('Breakfast', 'Lunch', 'Dinner', 'Snack', 'Pre-Workout', 'Post-Workout') NOT NULL,
  day_of_week INT DEFAULT NULL COMMENT '1-7 for rotation, NULL for all days',
  sequence_order INT NOT NULL COMMENT 'Order in the meal plan',
  portion_size_grams INT DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  FOREIGN KEY (diet_id) REFERENCES diet_plans(diet_id) ON DELETE CASCADE,
  FOREIGN KEY (meal_id) REFERENCES meals(meal_id) ON DELETE RESTRICT,
  UNIQUE KEY unique_diet_meal (diet_id, meal_id, meal_type),
  INDEX idx_diet_id (diet_id),
  INDEX idx_meal_id (meal_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 8. CREATE RECOMMENDATION_MAPPINGS TABLE
-- ============================================================
-- This table defines which workouts/diets match specific user profiles
-- Used by stored procedures to generate dynamic recommendations
CREATE TABLE IF NOT EXISTS recommendation_mappings (
  mapping_id INT PRIMARY KEY AUTO_INCREMENT,
  goal_id INT NOT NULL,
  fitness_level VARCHAR(50) NOT NULL COMMENT 'Beginner, Intermediate, Advanced, Expert',
  bmi_min DECIMAL(5, 2) DEFAULT NULL,
  bmi_max DECIMAL(5, 2) DEFAULT NULL,
  age_min INT DEFAULT NULL,
  age_max INT DEFAULT NULL,
  body_condition VARCHAR(50) DEFAULT NULL,
  workout_frequency_min INT DEFAULT NULL,
  workout_frequency_max INT DEFAULT NULL,
  recommended_workout_id INT DEFAULT NULL,
  recommended_diet_id INT DEFAULT NULL,
  priority INT DEFAULT 50 COMMENT '0-100, higher = better match',
  reason TEXT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  FOREIGN KEY (goal_id) REFERENCES goals(goal_id) ON DELETE CASCADE,
  FOREIGN KEY (recommended_workout_id) REFERENCES workouts(workout_id) ON DELETE SET NULL,
  FOREIGN KEY (recommended_diet_id) REFERENCES diet_plans(diet_id) ON DELETE SET NULL,
  INDEX idx_goal_id (goal_id),
  INDEX idx_fitness_level (fitness_level),
  INDEX idx_priority (priority DESC),
  INDEX idx_bmi_range (bmi_min, bmi_max),
  INDEX idx_age_range (age_min, age_max),
  INDEX idx_is_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 9. CREATE USER_ONBOARDING_PROGRESS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS user_onboarding_progress (
  onboarding_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL UNIQUE,
  step_1_basic_info BOOLEAN DEFAULT FALSE COMMENT 'Name, Email, Password',
  step_2_physical_profile BOOLEAN DEFAULT FALSE COMMENT 'Height, Weight, Age, Gender',
  step_3_fitness_profile BOOLEAN DEFAULT FALSE COMMENT 'Fitness Level, Body Condition',
  step_4_goals BOOLEAN DEFAULT FALSE COMMENT 'Select fitness goals',
  step_5_preferences BOOLEAN DEFAULT FALSE COMMENT 'Workout preferences, time, frequency',
  step_6_medical BOOLEAN DEFAULT FALSE COMMENT 'Medical limitations',
  all_steps_completed BOOLEAN DEFAULT FALSE,
  completion_date TIMESTAMP DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  INDEX idx_all_completed (all_steps_completed)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 10. CREATE ADMIN_ACTIVITY_LOG TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS admin_activity_log (
  log_id INT PRIMARY KEY AUTO_INCREMENT,
  admin_id INT NOT NULL,
  action_type VARCHAR(100) NOT NULL COMMENT 'Create, Update, Delete, Upload, Publish',
  entity_type VARCHAR(100) NOT NULL COMMENT 'Exercise, Workout, Diet, Video, etc.',
  entity_id INT DEFAULT NULL,
  entity_name VARCHAR(255) DEFAULT NULL,
  changes JSON DEFAULT NULL COMMENT 'What was changed',
  ip_address VARCHAR(45) DEFAULT NULL,
  user_agent TEXT DEFAULT NULL,
  timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  FOREIGN KEY (admin_id) REFERENCES admins(admin_id) ON DELETE SET NULL,
  INDEX idx_admin_id (admin_id),
  INDEX idx_action_type (action_type),
  INDEX idx_entity_type (entity_type),
  INDEX idx_timestamp (timestamp DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 11. CREATE SYSTEM_NOTIFICATIONS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS system_notifications (
  notification_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  notification_type VARCHAR(100) NOT NULL COMMENT 'Profile Incomplete, Motivation, Achievement, etc.',
  title VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  action_url VARCHAR(500) DEFAULT NULL,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  expires_at TIMESTAMP DEFAULT NULL,

  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  INDEX idx_user_id (user_id),
  INDEX idx_is_read (is_read),
  INDEX idx_notification_type (notification_type),
  INDEX idx_created_at (created_at DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 12. Insert Workout Types
-- ============================================================
INSERT INTO workout_types (type_name, description, icon_name, color_code) VALUES
('Push Pull Legs', 'Split routine focusing on push, pull, and leg days', 'dumbbell', '#FF6B6B'),
('Upper Lower Split', 'Divide workouts between upper and lower body', 'muscle', '#4ECDC4'),
('Full Body', 'Complete body workout in each session', 'activity', '#45B7D1'),
('HIIT', 'High Intensity Interval Training for cardio and burn', 'zap', '#FFA502'),
('Cardio', 'Cardiovascular endurance training', 'heart', '#FF1744'),
('Strength', 'Compound lifts and heavy resistance training', 'target', '#9C27B0'),
('Hypertrophy', 'Muscle building and size development', 'layers', '#00BCD4'),
('Mobility', 'Flexibility and range of motion improvement', 'move', '#76FF03'),
('Functional', 'Functional fitness and real-world movement', 'shield', '#3F51B5'),
('Sports Specific', 'Training for specific sports performance', 'trophy', '#FF9800'),
('Core', 'Abdominal and core strength training', 'hexagon', '#E91E63'),
('Plyometric', 'Explosive power and athletic development', 'lightning', '#00E5FF'),
('Yoga', 'Flexibility, balance, and mindfulness', 'wind', '#8BC34A'),
('Stretching', 'Static and dynamic stretching routines', 'share-2', '#CDDC39'),
('Active Recovery', 'Low intensity recovery and light movement', 'refresh-cw', '#00BCD4');

-- ============================================================
-- 13. Insert Reference Data - Goals (Enhanced)
-- ============================================================
INSERT INTO goals (goal_name, description, category) VALUES
('Weight Loss 5kg', 'Lose 5 kg in 12 weeks', 'Weight Loss'),
('Weight Loss 10kg', 'Lose 10 kg in 16 weeks', 'Weight Loss'),
('Fat Loss with Muscle Retention', 'Reduce body fat while maintaining muscle', 'Weight Loss'),
('Muscle Building Lean', 'Build lean muscle without excessive fat', 'Muscle Gain'),
('Muscle Building Bulk', 'Aggressive muscle building phase', 'Muscle Gain'),
('Strength Training', 'Increase overall strength and power', 'Strength'),
('Endurance Training', 'Improve cardiovascular endurance', 'Endurance'),
('Athletic Conditioning', 'Sport-specific athletic development', 'Strength'),
('Flexibility & Mobility', 'Improve flexibility and range of motion', 'Flexibility'),
('General Fitness', 'Maintain overall fitness and health', 'General Fitness'),
('Lean Body Transformation', 'Achieve lean athletic physique', 'Weight Loss'),
('Functional Fitness', 'Improve functional movement patterns', 'Strength'),
('Staying Fit & Active', 'Maintain current fitness level', 'General Fitness'),
('Post-Injury Rehabilitation', 'Recovery and rehabilitation training', 'General Fitness'),
('Weight Gain Muscle', 'Healthy weight gain through muscle building', 'Muscle Gain');

-- ============================================================
-- 14. Confirm table creations completed
-- ============================================================
SELECT 'PHASE 1: Database Schema Enhancement - COMPLETED' as status;
SELECT '✓ Users table enhanced with onboarding fields' as step;
SELECT '✓ Workout types reference table created' as step;
SELECT '✓ Daily progress tracking system created' as step;
SELECT '✓ Meal plans and nutrition system created' as step;
SELECT '✓ Recommendation mapping system created' as step;
SELECT '✓ Admin activity logging system created' as step;
SELECT '✓ System notifications for user engagement' as step;
