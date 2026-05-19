-- ============================================================
-- CLUTCH - FITNESS MANAGEMENT & WORKOUT RECOMMENDATION SYSTEM
-- Database Schema (Normalized 3NF)
-- ============================================================

-- Create Database
DROP DATABASE IF EXISTS clutch_fitness;
CREATE DATABASE clutch_fitness CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE clutch_fitness;

-- ============================================================
-- 1. USERS TABLE
-- ============================================================
CREATE TABLE users (
  user_id INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  age INT CHECK (age >= 13 AND age <= 120),
  gender ENUM('Male', 'Female', 'Other') NOT NULL,
  height DECIMAL(5, 2) NOT NULL COMMENT 'Height in cm',
  weight DECIMAL(5, 2) NOT NULL COMMENT 'Weight in kg',
  bmi DECIMAL(5, 2) GENERATED ALWAYS AS (
    ROUND(weight / POWER(height / 100, 2), 2)
  ) STORED NOT NULL COMMENT 'Auto-calculated BMI',
  fitness_level ENUM('Beginner', 'Intermediate', 'Advanced', 'Expert') DEFAULT 'Beginner',
  is_admin BOOLEAN DEFAULT FALSE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  INDEX idx_email (email),
  INDEX idx_fitness_level (fitness_level),
  INDEX idx_is_admin (is_admin),
  INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 2. GOALS TABLE (Reference Table)
-- ============================================================
CREATE TABLE goals (
  goal_id INT PRIMARY KEY AUTO_INCREMENT,
  goal_name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT NOT NULL,
  category ENUM('Weight Loss', 'Muscle Gain', 'Endurance', 'Strength', 'Flexibility', 'General Fitness') NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_category (category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 3. USER_GOALS TABLE (Junction Table for Many-to-Many)
-- ============================================================
CREATE TABLE user_goals (
  user_goal_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  goal_id INT NOT NULL,
  target_weight DECIMAL(5, 2) COMMENT 'Target weight in kg (optional)',
  start_date DATE NOT NULL,
  end_date DATE,
  status ENUM('Active', 'Completed', 'Paused', 'Abandoned') DEFAULT 'Active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (goal_id) REFERENCES goals(goal_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  UNIQUE KEY unique_active_goal (user_id, goal_id, status),
  INDEX idx_user_id (user_id),
  INDEX idx_goal_id (goal_id),
  INDEX idx_status (status),
  INDEX idx_start_date (start_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 4. EXERCISES TABLE
-- ============================================================
CREATE TABLE exercises (
  exercise_id INT PRIMARY KEY AUTO_INCREMENT,
  exercise_name VARCHAR(100) NOT NULL UNIQUE,
  muscle_group VARCHAR(50) NOT NULL,
  body_part VARCHAR(100) NOT NULL,
  equipment VARCHAR(100) NOT NULL,
  difficulty ENUM('Beginner', 'Intermediate', 'Advanced') NOT NULL DEFAULT 'Beginner',
  calories_burned_per_set DECIMAL(5, 2) NOT NULL,
  duration_seconds INT COMMENT 'Average duration per set in seconds',
  exercise_video_url VARCHAR(500) COMMENT 'MP4 video URL',
  thumbnail_url VARCHAR(500) COMMENT 'Exercise thumbnail image URL',
  instructions TEXT NOT NULL,
  common_mistakes TEXT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_muscle_group (muscle_group),
  INDEX idx_body_part (body_part),
  INDEX idx_difficulty (difficulty),
  INDEX idx_equipment (equipment)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 5. WORKOUTS TABLE
-- ============================================================
CREATE TABLE workouts (
  workout_id INT PRIMARY KEY AUTO_INCREMENT,
  workout_name VARCHAR(100) NOT NULL,
  goal_id INT NOT NULL,
  description TEXT,
  duration_minutes INT NOT NULL,
  difficulty ENUM('Beginner', 'Intermediate', 'Advanced') NOT NULL DEFAULT 'Intermediate',
  estimated_calories DECIMAL(7, 2) NOT NULL,
  is_custom BOOLEAN DEFAULT FALSE,
  created_by_user_id INT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  FOREIGN KEY (goal_id) REFERENCES goals(goal_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (created_by_user_id) REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
  INDEX idx_goal_id (goal_id),
  INDEX idx_difficulty (difficulty),
  INDEX idx_created_by_user_id (created_by_user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 6. WORKOUT_EXERCISES TABLE (Many-to-Many)
-- ============================================================
CREATE TABLE workout_exercises (
  workout_exercise_id INT PRIMARY KEY AUTO_INCREMENT,
  workout_id INT NOT NULL,
  exercise_id INT NOT NULL,
  sequence_order INT NOT NULL,
  sets INT NOT NULL CHECK (sets > 0),
  reps INT NOT NULL CHECK (reps > 0),
  rest_time_seconds INT DEFAULT 60,
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  FOREIGN KEY (workout_id) REFERENCES workouts(workout_id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (exercise_id) REFERENCES exercises(exercise_id) ON DELETE CASCADE ON UPDATE CASCADE,
  UNIQUE KEY unique_workout_exercise (workout_id, exercise_id),
  INDEX idx_workout_id (workout_id),
  INDEX idx_exercise_id (exercise_id),
  INDEX idx_sequence_order (sequence_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 7. DIET_PLANS TABLE
-- ============================================================
CREATE TABLE diet_plans (
  diet_id INT PRIMARY KEY AUTO_INCREMENT,
  goal_id INT NOT NULL,
  diet_name VARCHAR(100) NOT NULL,
  description TEXT,
  daily_calories INT NOT NULL,
  protein_grams DECIMAL(6, 2) NOT NULL,
  carbs_grams DECIMAL(6, 2) NOT NULL,
  fats_grams DECIMAL(6, 2) NOT NULL,
  meal_count INT DEFAULT 3,
  meal_plan JSON COMMENT 'JSON structure for meals',
  is_custom BOOLEAN DEFAULT FALSE,
  created_by_user_id INT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  FOREIGN KEY (goal_id) REFERENCES goals(goal_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (created_by_user_id) REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
  INDEX idx_goal_id (goal_id),
  INDEX idx_daily_calories (daily_calories)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 8. RECOMMENDATIONS TABLE
-- ============================================================
CREATE TABLE recommendations (
  recommendation_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  workout_id INT,
  diet_id INT,
  recommendation_score DECIMAL(5, 2) COMMENT 'Score 0-100 based on compatibility',
  reason TEXT,
  recommendation_type ENUM('Workout', 'Diet', 'Combined') NOT NULL,
  is_accepted BOOLEAN DEFAULT FALSE,
  is_viewed BOOLEAN DEFAULT FALSE,
  recommended_on TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  expires_at TIMESTAMP,

  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (workout_id) REFERENCES workouts(workout_id) ON DELETE SET NULL ON UPDATE CASCADE,
  FOREIGN KEY (diet_id) REFERENCES diet_plans(diet_id) ON DELETE SET NULL ON UPDATE CASCADE,
  INDEX idx_user_id (user_id),
  INDEX idx_recommendation_score (recommendation_score DESC),
  INDEX idx_is_viewed (is_viewed),
  INDEX idx_recommended_on (recommended_on DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 9. PROGRESS TABLE
-- ============================================================
CREATE TABLE progress (
  progress_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  weight DECIMAL(5, 2) NOT NULL COMMENT 'Weight in kg',
  body_fat_percentage DECIMAL(5, 2) COMMENT 'Body fat percentage',
  calories_burned INT COMMENT 'Calories burned that day',
  water_intake_liters DECIMAL(4, 2) DEFAULT 0,
  workout_completed BOOLEAN DEFAULT FALSE,
  workout_duration_minutes INT,
  notes TEXT,
  date_logged DATE NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
  UNIQUE KEY unique_user_date (user_id, date_logged),
  INDEX idx_user_id (user_id),
  INDEX idx_date_logged (date_logged),
  INDEX idx_weight (weight)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 10. WORKOUT_HISTORY TABLE
-- ============================================================
CREATE TABLE workout_history (
  history_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  workout_id INT NOT NULL,
  status ENUM('Completed', 'Incomplete', 'Skipped') DEFAULT 'Incomplete',
  actual_duration_minutes INT,
  actual_calories_burned DECIMAL(7, 2),
  difficulty_felt ENUM('Easy', 'Moderate', 'Hard') COMMENT 'User feedback',
  rating INT CHECK (rating >= 1 AND rating <= 5),
  notes TEXT,
  completed_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (workout_id) REFERENCES workouts(workout_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  INDEX idx_user_id (user_id),
  INDEX idx_workout_id (workout_id),
  INDEX idx_status (status),
  INDEX idx_completed_at (completed_at),
  INDEX idx_user_completed_at (user_id, completed_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 11. ADMINS TABLE
-- ============================================================
CREATE TABLE admins (
  admin_id INT PRIMARY KEY AUTO_INCREMENT,
  email VARCHAR(100) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  full_name VARCHAR(100),
  role ENUM('Super Admin', 'Content Manager', 'Support') DEFAULT 'Support',
  is_active BOOLEAN DEFAULT TRUE,
  last_login TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  INDEX idx_email (email),
  INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- SAMPLE DATA INSERTION
-- ============================================================

-- Insert Goals
INSERT INTO goals (goal_name, description, category) VALUES
('Weight Loss 5kg', 'Lose 5 kg in 12 weeks', 'Weight Loss'),
('Muscle Building', 'Build lean muscle mass', 'Muscle Gain'),
('Endurance Training', 'Improve cardiovascular endurance', 'Endurance'),
('Strength Training', 'Increase overall strength', 'Strength'),
('Flexibility & Mobility', 'Improve flexibility and range of motion', 'Flexibility'),
('General Fitness', 'Maintain overall fitness', 'General Fitness');

-- Insert Sample Exercises (with modern fitness video URLs and thumbnails)
INSERT INTO exercises (
  exercise_name, muscle_group, body_part, equipment, difficulty,
  calories_burned_per_set, duration_seconds, exercise_video_url,
  thumbnail_url, instructions, common_mistakes
) VALUES
('Push-ups', 'Chest, Triceps', 'Upper Body', 'Bodyweight', 'Beginner', 8.5, 45,
  'https://example.com/videos/pushups.mp4', 'https://example.com/thumbs/pushups.jpg',
  'Place hands shoulder-width apart, lower body until chest nearly touches floor, push back up.',
  'Sagging hips, incomplete range of motion, incorrect hand positioning'),

('Squats', 'Legs, Glutes', 'Lower Body', 'Bodyweight', 'Beginner', 12.0, 50,
  'https://example.com/videos/squats.mp4', 'https://example.com/thumbs/squats.jpg',
  'Stand with feet shoulder-width apart, lower hips back and down, keep chest up, return to start.',
  'Knees caving in, leaning forward, incomplete depth'),

('Deadlifts', 'Back, Legs', 'Full Body', 'Barbell', 'Advanced', 15.5, 60,
  'https://example.com/videos/deadlifts.mp4', 'https://example.com/thumbs/deadlifts.jpg',
  'Start with bar over mid-foot, grip just outside legs, drive through heels to stand.',
  'Rounded back, bar away from body, jerky movements'),

('Bench Press', 'Chest, Triceps, Shoulders', 'Upper Body', 'Barbell', 'Intermediate', 14.0, 55,
  'https://example.com/videos/benchpress.mp4', 'https://example.com/thumbs/benchpress.jpg',
  'Lie on bench with feet flat, lower bar to chest, press back up explosively.',
  'Flaring elbows too much, bouncing bar, inadequate leg drive'),

('Running 5km', 'Legs, Cardio', 'Full Body', 'None', 'Intermediate', 50.0, 1800,
  'https://example.com/videos/running.mp4', 'https://example.com/thumbs/running.jpg',
  'Maintain steady pace, keep posture upright, land midfoot.',
  'Over-striding, excessive bouncing, tense shoulders'),

('Plank Hold', 'Core', 'Core', 'Bodyweight', 'Beginner', 5.0, 60,
  'https://example.com/videos/plank.mp4', 'https://example.com/thumbs/plank.jpg',
  'Support body on forearms and toes, keep hips level, maintain neutral spine.',
  'Sagging hips, raised hips, holding breath'),

('Pull-ups', 'Back, Biceps', 'Upper Body', 'Pull-up Bar', 'Advanced', 10.5, 40,
  'https://example.com/videos/pullups.mp4', 'https://example.com/thumbs/pullups.jpg',
  'Grip bar with hands slightly wider than shoulder width, pull body up until chin over bar.',
  'Partial range of motion, swinging, incorrect grip'),

('Lunges', 'Legs, Glutes', 'Lower Body', 'Bodyweight', 'Intermediate', 9.0, 50,
  'https://example.com/videos/lunges.mp4', 'https://example.com/thumbs/lunges.jpg',
  'Step forward, lower hips until both knees bent at 90 degrees, push back to start.',
  'Front knee past toes, rear knee striking floor, leaning forward');

-- Insert Sample Workouts
INSERT INTO workouts (
  workout_name, goal_id, description, duration_minutes,
  difficulty, estimated_calories, created_at
) VALUES
('Beginner Full Body Workout', 1, 'Full body workout for beginners', 45, 'Beginner', 300, NOW()),
('Intermediate Upper Body', 2, 'Focus on chest and back', 60, 'Intermediate', 400, NOW()),
('Advanced Strength Training', 4, 'High intensity strength training', 90, 'Advanced', 550, NOW()),
('Cardio & Core', 3, 'Cardio combined with core work', 45, 'Intermediate', 450, NOW()),
('Leg Day Workout', 2, 'Intense lower body workout', 75, 'Intermediate', 500, NOW());

-- Insert Workout Exercises
INSERT INTO workout_exercises (
  workout_id, exercise_id, sequence_order, sets, reps, rest_time_seconds, notes
) VALUES
(1, 1, 1, 3, 12, 60, 'Warm up first'),
(1, 2, 2, 3, 15, 90, 'Control the descent'),
(1, 7, 3, 3, 8, 120, 'Assisted if needed'),
(2, 4, 1, 4, 8, 120, 'Heavy weight'),
(2, 7, 2, 3, 10, 90, 'Full range of motion'),
(3, 3, 1, 5, 5, 180, 'Maximum weight'),
(4, 6, 1, 3, 60, 60, 'Seconds hold'),
(4, 5, 2, 1, 1, 0, '5km distance'),
(5, 2, 1, 4, 12, 90, 'Deep squats'),
(5, 8, 2, 3, 12, 60, 'Walking lunges');

-- Insert Sample Diet Plans
INSERT INTO diet_plans (
  goal_id, diet_name, description, daily_calories,
  protein_grams, carbs_grams, fats_grams, meal_count
) VALUES
(1, 'Low Calorie Weight Loss', 'Calorie deficit diet for weight loss', 1800, 130, 180, 50, 3),
(2, 'High Protein Muscle Builder', 'High protein for muscle gain', 2800, 200, 280, 90, 4),
(3, 'Balanced Endurance Diet', 'Balanced macros for endurance', 2400, 140, 320, 70, 3),
(4, 'Power Building Strength', 'High calorie, high protein', 3200, 220, 350, 100, 4);

-- Insert Sample Users
INSERT INTO users (
  name, email, password, age, gender, height, weight, fitness_level
) VALUES
('John Doe', 'john@example.com', '$2b$10$mock_hashed_password_1', 28, 'Male', 175, 85, 'Beginner'),
('Jane Smith', 'jane@example.com', '$2b$10$mock_hashed_password_2', 26, 'Female', 165, 65, 'Intermediate'),
('Mike Johnson', 'mike@example.com', '$2b$10$mock_hashed_password_3', 35, 'Male', 180, 95, 'Advanced'),
('Sarah Wilson', 'sarah@example.com', '$2b$10$mock_hashed_password_4', 24, 'Female', 162, 58, 'Beginner');

-- Insert Sample User Goals
INSERT INTO user_goals (user_id, goal_id, target_weight, start_date, status) VALUES
(1, 1, 75, '2026-05-01', 'Active'),
(2, 2, 65, '2026-05-01', 'Active'),
(3, 4, 90, '2026-05-05', 'Active'),
(4, 1, 55, '2026-05-10', 'Active');

-- Insert Sample Admin
INSERT INTO admins (email, password, full_name, role) VALUES
('admin@clutch.com', '$2b$10$mock_hashed_password_admin', 'Admin User', 'Super Admin');

-- ============================================================
-- CREATE INDEXES FOR OPTIMIZATION
-- ============================================================

-- Indexes already created in table definitions
-- Additional optimization indexes
ALTER TABLE progress ADD INDEX idx_user_weight (user_id, weight);
ALTER TABLE workout_history ADD INDEX idx_user_status (user_id, status);
ALTER TABLE recommendations ADD INDEX idx_user_workout (user_id, workout_id);

COMMIT;
