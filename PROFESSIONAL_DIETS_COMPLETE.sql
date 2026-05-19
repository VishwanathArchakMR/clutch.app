-- ================================================================================
-- CLUTCH - PROFESSIONAL DIET PLANS (20+ plans with macros)
-- Similar to: Nike Training Club, MyFitnessPal, Fitbod, Hevy
-- Scientifically structured nutrition plans with macro breakdowns
-- ================================================================================

USE clutch_fitness;

-- ================================================================================
-- WEIGHT LOSS / FAT LOSS DIETS (5 plans)
-- ================================================================================

-- Aggressive Weight Loss
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Aggressive Fat Loss - 1500 Calories', 'High protein, moderate carbs - rapid fat loss for dedicated athletes', 'Weight Loss', 1500, 150, 120, 50, TRUE);

-- Moderate Weight Loss
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Moderate Fat Loss - 2000 Calories', 'Balanced macro approach - sustainable long-term fat loss', 'Weight Loss', 2000, 180, 180, 65, TRUE);

-- High Protein Fat Loss
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('High Protein Fat Loss - 1800 Calories', 'Very high protein, moderate carbs and fats - muscle preservation during cut', 'Weight Loss', 1800, 200, 140, 50, TRUE);

-- Low Carb Fat Loss
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Low Carb Fat Loss - 2000 Calories', 'Higher fat, lower carbs - keto-adjacent approach', 'Weight Loss', 2000, 170, 100, 80, TRUE);

-- Extreme Fat Loss (Competitive)
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Extreme Fat Loss - 1200 Calories', 'Maximum deficit - for peak week or extreme cases only', 'Weight Loss', 1200, 140, 80, 35, TRUE);

-- ================================================================================
-- MUSCLE GAIN / BULKING DIETS (6 plans)
-- ================================================================================

-- Clean Bulk
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Clean Bulk - 3000 Calories', 'High quality foods, balanced macros - lean muscle gain', 'Muscle Gain', 3000, 200, 350, 85, TRUE);

-- Aggressive Bulk
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Aggressive Bulk - 3500 Calories', 'Higher calories, higher carbs - maximum muscle growth', 'Muscle Gain', 3500, 210, 420, 95, TRUE);

-- High Protein Muscle Gain
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('High Protein Muscle Gain - 2800 Calories', 'Very high protein focus - muscle building with quality', 'Muscle Gain', 2800, 230, 320, 75, TRUE);

-- Moderate Surplus Bulk
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Moderate Surplus Bulk - 2500 Calories', 'Balanced surplus - lean muscle with minimal fat gain', 'Muscle Gain', 2500, 190, 290, 70, TRUE);

-- Post-Workout Carb Loading
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Post-Workout Carb Loading - 3200 Calories', 'Carb cycled - high carbs on workout days', 'Muscle Gain', 3200, 200, 410, 80, TRUE);

-- Athlete Mass Gain
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Athlete Mass Gain - 3800 Calories', 'High calories, performance focused - explosive muscle growth', 'Muscle Gain', 3800, 220, 480, 100, TRUE);

-- ================================================================================
-- MAINTENANCE DIETS (4 plans)
-- ================================================================================

-- Balanced Maintenance
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Balanced Maintenance - 2300 Calories', 'Equal macro ratios - lifestyle sustainability', 'Maintenance', 2300, 170, 290, 75, TRUE);

-- Active Lifestyle Maintenance
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Active Lifestyle Maintenance - 2600 Calories', 'Higher carbs for daily activity - performance focus', 'Maintenance', 2600, 180, 350, 75, TRUE);

-- Strength Athlete Maintenance
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Strength Athlete Maintenance - 2800 Calories', 'Performance nutrition for strength sports', 'Maintenance', 2800, 200, 370, 80, TRUE);

-- Low Activity Maintenance
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Low Activity Maintenance - 1900 Calories', 'Lower calories for sedentary individuals', 'Maintenance', 1900, 160, 210, 60, TRUE);

-- ================================================================================
-- SPECIALIZED DIETS (5 plans)
-- ================================================================================

-- Vegetarian Muscle Gain
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Vegetarian Muscle Gain - 2900 Calories', 'Plant-based muscle building - legumes, dairy, nuts', 'Muscle Gain', 2900, 200, 360, 85, TRUE);

-- Vegan Muscle Gain
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Vegan Muscle Gain - 3100 Calories', 'Plant-based only - soy, legumes, nuts, seeds', 'Muscle Gain', 3100, 190, 390, 90, TRUE);

-- Ketogenic Diet Fat Loss
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Ketogenic Fat Loss - 2000 Calories', 'Very low carb, high fat - ketosis for fat loss', 'Weight Loss', 2000, 180, 30, 130, TRUE);

-- Mediterranean Diet
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Mediterranean Health - 2300 Calories', 'Heart-healthy, balanced nutrition - olive oil, fish, vegetables', 'Maintenance', 2300, 160, 280, 85, TRUE);

-- Intermittent Fasting Fat Loss
INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Intermittent Fasting Fat Loss - 2000 Calories', 'Time-restricted eating window - high protein, flexible timing', 'Weight Loss', 2000, 200, 150, 70, TRUE);

-- ================================================================================
-- VERIFICATION
-- ================================================================================
SELECT COUNT(*) as total_diet_plans FROM diet_plans;
SELECT goal, COUNT(*) as count FROM diet_plans GROUP BY goal ORDER BY count DESC;
SELECT daily_calories, COUNT(*) as count FROM diet_plans GROUP BY daily_calories ORDER BY daily_calories DESC;

-- Show macro breakdowns
SELECT
  diet_name,
  daily_calories,
  protein_grams,
  carbs_grams,
  fats_grams,
  ROUND(((protein_grams * 4) / daily_calories * 100), 1) as protein_percent,
  ROUND(((carbs_grams * 4) / daily_calories * 100), 1) as carbs_percent,
  ROUND(((fats_grams * 9) / daily_calories * 100), 1) as fats_percent
FROM diet_plans
ORDER BY daily_calories DESC;
