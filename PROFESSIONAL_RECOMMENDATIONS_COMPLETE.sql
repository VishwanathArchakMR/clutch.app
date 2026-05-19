-- ================================================================================
-- CLUTCH - INTELLIGENT RECOMMENDATION MAPPINGS
-- SQL-based recommendation engine (NOT AI)
-- Matches users to appropriate exercises, workouts, and diets
-- ================================================================================

USE clutch_fitness;

-- ================================================================================
-- RECOMMENDATION LOGIC:
-- Based on: Goal + Fitness Level + BMI Range + Experience
-- Returns: Best matching workouts and diets
-- ================================================================================

-- ================================================================================
-- 1. WEIGHT LOSS / FAT LOSS RECOMMENDATIONS
-- ================================================================================

-- Weight Loss + Beginner
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Weight Loss', 'Beginner', 25.0, 40.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Beginner Cardio Program'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Moderate Fat Loss - 2000 Calories'), TRUE);

INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Weight Loss', 'Beginner', 25.0, 40.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Steady State Cardio Session'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Moderate Fat Loss - 2000 Calories'), TRUE);

-- Weight Loss + Intermediate
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Weight Loss', 'Intermediate', 24.0, 35.0, (SELECT workout_id FROM workouts WHERE workout_name = 'HIIT Cardio Blast'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'High Protein Fat Loss - 1800 Calories'), TRUE);

INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Weight Loss', 'Intermediate', 24.0, 35.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Fat Loss Strength Circuit'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'High Protein Fat Loss - 1800 Calories'), TRUE);

INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Weight Loss', 'Intermediate', 24.0, 35.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Circuit Training Fat Loss'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Moderate Fat Loss - 2000 Calories'), TRUE);

-- Weight Loss + Advanced
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Weight Loss', 'Advanced', 20.0, 30.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Advanced Fat Loss Protocol'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'High Protein Fat Loss - 1800 Calories'), TRUE);

INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Weight Loss', 'Advanced', 20.0, 30.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Advanced Conditioning Program'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Aggressive Fat Loss - 1500 Calories'), TRUE);

-- ================================================================================
-- 2. MUSCLE GAIN RECOMMENDATIONS
-- ================================================================================

-- Muscle Gain + Beginner
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Muscle Gain', 'Beginner', 18.5, 25.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Beginner Full Body Day 1'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Moderate Surplus Bulk - 2500 Calories'), TRUE);

INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Muscle Gain', 'Beginner', 18.5, 25.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Beginner Full Body Day 2'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Moderate Surplus Bulk - 2500 Calories'), TRUE);

-- Muscle Gain + Intermediate
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Muscle Gain', 'Intermediate', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Intermediate Push Pull Legs'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Clean Bulk - 3000 Calories'), TRUE);

INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Muscle Gain', 'Intermediate', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Intermediate Upper Lower Split'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Clean Bulk - 3000 Calories'), TRUE);

INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Muscle Gain', 'Intermediate', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Push Day - Upper Body Strength'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'High Protein Muscle Gain - 2800 Calories'), TRUE);

-- Muscle Gain + Advanced
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Muscle Gain', 'Advanced', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Advanced Bodybuilding Split'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Aggressive Bulk - 3500 Calories'), TRUE);

INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Muscle Gain', 'Advanced', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Chest & Tricep Hypertrophy'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Clean Bulk - 3000 Calories'), TRUE);

INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Muscle Gain', 'Advanced', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Back & Bicep Hypertrophy'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Clean Bulk - 3000 Calories'), TRUE);

-- ================================================================================
-- 3. STRENGTH TRAINING RECOMMENDATIONS
-- ================================================================================

-- Strength + Beginner
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Strength', 'Beginner', 18.5, 26.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Beginner Full Body Day 1'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Balanced Maintenance - 2300 Calories'), TRUE);

-- Strength + Intermediate
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Strength', 'Intermediate', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Intermediate Full Body Strength'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Strength Athlete Maintenance - 2800 Calories'), TRUE);

-- Strength + Advanced
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Strength', 'Advanced', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Advanced Periodized Strength'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Clean Bulk - 3000 Calories'), TRUE);

INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Strength', 'Advanced', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Advanced Powerlifting Program'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Athlete Mass Gain - 3800 Calories'), TRUE);

-- ================================================================================
-- 4. GENERAL FITNESS RECOMMENDATIONS
-- ================================================================================

-- General Fitness + Beginner
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('General Fitness', 'Beginner', 18.5, 30.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Beginner Full Body Day 1'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Balanced Maintenance - 2300 Calories'), TRUE);

-- General Fitness + Intermediate
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('General Fitness', 'Intermediate', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Intermediate Upper Lower Split'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Active Lifestyle Maintenance - 2600 Calories'), TRUE);

INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('General Fitness', 'Intermediate', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Functional Fitness Program'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Active Lifestyle Maintenance - 2600 Calories'), TRUE);

-- General Fitness + Advanced
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('General Fitness', 'Advanced', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Advanced Athletic Training'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Strength Athlete Maintenance - 2800 Calories'), TRUE);

-- ================================================================================
-- 5. ENDURANCE RECOMMENDATIONS
-- ================================================================================

-- Endurance + Intermediate
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Endurance', 'Intermediate', 18.5, 26.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Steady State Cardio Session'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Active Lifestyle Maintenance - 2600 Calories'), TRUE);

-- Endurance + Advanced
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Endurance', 'Advanced', 18.5, 26.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Advanced Conditioning Program'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Strength Athlete Maintenance - 2800 Calories'), TRUE);

-- ================================================================================
-- 6. FLEXIBILITY & MOBILITY RECOMMENDATIONS
-- ================================================================================

-- Recovery for all levels
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Flexibility', 'Beginner', 18.5, 40.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Recovery & Mobility Program'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Balanced Maintenance - 2300 Calories'), TRUE);

INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Flexibility', 'Intermediate', 18.5, 40.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Recovery & Mobility Program'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Active Lifestyle Maintenance - 2600 Calories'), TRUE);

INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Flexibility', 'Advanced', 18.5, 40.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Recovery & Mobility Program'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Strength Athlete Maintenance - 2800 Calories'), TRUE);

-- ================================================================================
-- VERIFICATION
-- ================================================================================
SELECT COUNT(*) as total_recommendations FROM recommendation_mappings;
SELECT goal, fitness_level, COUNT(*) as count FROM recommendation_mappings GROUP BY goal, fitness_level ORDER BY goal, fitness_level;

-- Show sample recommendations
SELECT
  r.goal,
  r.fitness_level,
  CONCAT(r.bmi_range_min, ' - ', r.bmi_range_max) as bmi_range,
  w.workout_name,
  d.diet_name,
  d.daily_calories
FROM recommendation_mappings r
LEFT JOIN workouts w ON r.workout_id = w.workout_id
LEFT JOIN diet_plans d ON r.diet_id = d.diet_id
LIMIT 20;
