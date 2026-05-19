-- Runtime-safe professional seed extension for local dev
USE clutch_fitness;

-- Goals baseline
INSERT INTO goals (goal_name, description, category)
SELECT * FROM (
  SELECT 'Fat Loss Pro 12W' AS goal_name, 'Structured fat-loss program' AS description, 'Weight Loss' AS category UNION ALL
  SELECT 'Lean Muscle Builder', 'Progressive overload lean mass plan', 'Muscle Gain' UNION ALL
  SELECT 'Athletic Conditioning', 'Strength + endurance hybrid', 'General Fitness'
) AS t
WHERE NOT EXISTS (SELECT 1 FROM goals g WHERE g.goal_name = t.goal_name);

-- Exercises (professional-style)
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes, is_active)
SELECT * FROM (
  SELECT 'Romanian Deadlift' AS exercise_name, 'Hamstrings, Glutes' AS muscle_group, 'Lower Body' AS body_part, 'Barbell' AS equipment, 'Intermediate' AS difficulty, 14.5 AS calories_burned_per_set, 60 AS duration_seconds, 'Hinge at hips with neutral spine and controlled eccentric.' AS instructions, 'Rounding lower back, excessive knee bend' AS common_mistakes, TRUE AS is_active UNION ALL
  SELECT 'Bulgarian Split Squat', 'Quads, Glutes', 'Lower Body', 'Dumbbell', 'Intermediate', 12.5, 55, 'Rear foot elevated, descend under control and drive through front foot.', 'Knee cave, torso collapse', TRUE UNION ALL
  SELECT 'Lat Pulldown', 'Lats, Biceps', 'Upper Body', 'Machine', 'Beginner', 9.0, 50, 'Pull bar to upper chest while depressing scapula.', 'Using momentum, partial range', TRUE UNION ALL
  SELECT 'Seated Cable Row', 'Back, Rear Delts', 'Upper Body', 'Cable', 'Beginner', 8.5, 45, 'Brace core and pull handles to lower ribs.', 'Shoulder shrugging, hyperextension', TRUE UNION ALL
  SELECT 'Incline Dumbbell Press', 'Chest, Shoulders', 'Upper Body', 'Dumbbell', 'Intermediate', 11.0, 55, 'Press dumbbells from upper chest with stable shoulder blades.', 'Flaring elbows excessively', TRUE UNION ALL
  SELECT 'Air Bike Intervals', 'Cardio', 'Full Body', 'Machine', 'Advanced', 30.0, 300, 'Alternate hard and easy intervals with controlled cadence.', 'Going all-out every set', TRUE
) AS t
WHERE NOT EXISTS (SELECT 1 FROM exercises e WHERE e.exercise_name = t.exercise_name);

-- Workouts
INSERT INTO workouts (workout_name, goal_id, description, duration_minutes, difficulty, estimated_calories, is_custom, is_active)
SELECT t.workout_name, g.goal_id, t.description, t.duration_minutes, t.difficulty, t.estimated_calories, FALSE, TRUE
FROM (
  SELECT 'Upper Strength A', 'Lean Muscle Builder' AS goal_name, 'Upper body compound hypertrophy split', 55 AS duration_minutes, 'Intermediate' AS difficulty, 420 AS estimated_calories UNION ALL
  SELECT 'Lower Strength B', 'Lean Muscle Builder', 'Lower body posterior-chain emphasis', 60, 'Intermediate', 470 UNION ALL
  SELECT 'Conditioning Circuit', 'Fat Loss Pro 12W', 'Metabolic circuit with progressive density', 40, 'Advanced', 520
) t
JOIN goals g ON g.goal_name = t.goal_name
WHERE NOT EXISTS (SELECT 1 FROM workouts w WHERE w.workout_name = t.workout_name);

-- Workout mappings
INSERT INTO workout_exercises (workout_id, exercise_id, sequence_order, sets, reps, rest_time_seconds, notes)
SELECT w.workout_id, e.exercise_id, m.sequence_order, m.sets, m.reps, m.rest_sec, m.notes
FROM (
  SELECT 'Upper Strength A' AS workout_name, 'Lat Pulldown' AS exercise_name, 1 AS sequence_order, 4 AS sets, 10 AS reps, 75 AS rest_sec, 'Controlled tempo' AS notes UNION ALL
  SELECT 'Upper Strength A', 'Incline Dumbbell Press', 2, 4, 8, 90, 'Add load weekly' UNION ALL
  SELECT 'Upper Strength A', 'Seated Cable Row', 3, 3, 12, 60, 'Focus squeeze' UNION ALL
  SELECT 'Lower Strength B', 'Romanian Deadlift', 1, 4, 8, 120, 'Keep lats tight' UNION ALL
  SELECT 'Lower Strength B', 'Bulgarian Split Squat', 2, 3, 10, 75, 'Each leg' UNION ALL
  SELECT 'Conditioning Circuit', 'Air Bike Intervals', 1, 6, 1, 30, '45s hard / 75s easy'
) m
JOIN workouts w ON w.workout_name = m.workout_name
JOIN exercises e ON e.exercise_name = m.exercise_name
WHERE NOT EXISTS (
  SELECT 1 FROM workout_exercises we
  WHERE we.workout_id = w.workout_id AND we.exercise_id = e.exercise_id
);

-- Diet plans
INSERT INTO diet_plans (goal_id, diet_name, description, daily_calories, protein_grams, carbs_grams, fats_grams, meal_count, meal_plan, is_custom, is_active)
SELECT g.goal_id, t.diet_name, t.description, t.calories, t.protein, t.carbs, t.fats, 4, t.meal_plan, FALSE, TRUE
FROM (
  SELECT 'Performance Cut 2100' AS diet_name, 'High-protein fat-loss plan', 'Fat Loss Pro 12W' AS goal_name, 2100 AS calories, 180 AS protein, 185 AS carbs, 70 AS fats,
         JSON_OBJECT('breakfast','Egg whites + oats','lunch','Chicken rice bowl','snack','Greek yogurt + berries','dinner','Salmon + veggies') AS meal_plan UNION ALL
  SELECT 'Lean Bulk 2850', 'Controlled surplus hypertrophy plan', 'Lean Muscle Builder', 2850, 195, 320, 85,
         JSON_OBJECT('breakfast','Eggs + toast','lunch','Beef + potatoes','snack','Protein shake + banana','dinner','Pasta + chicken') UNION ALL
  SELECT 'Athletic Recomp 2450', 'Balanced high-performance plan', 'Athletic Conditioning', 2450, 170, 255, 78,
         JSON_OBJECT('breakfast','Omelet + fruit','lunch','Turkey wrap','snack','Cottage cheese','dinner','Rice + tofu bowl')
) t
JOIN goals g ON g.goal_name = t.goal_name
WHERE NOT EXISTS (SELECT 1 FROM diet_plans d WHERE d.diet_name = t.diet_name);

-- Optional recommendation mapping (extended schema)
SET @has_map := (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = 'recommendation_mappings');
SET @sql := IF(@has_map > 0,
  'INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active)
   SELECT g.goal_name, ''Intermediate'', 18.5, 29.9, w.workout_id, d.diet_id, TRUE
   FROM goals g
   JOIN workouts w ON w.goal_id = g.goal_id
   JOIN diet_plans d ON d.goal_id = g.goal_id
   WHERE g.goal_name IN (''Fat Loss Pro 12W'',''Lean Muscle Builder'',''Athletic Conditioning'')
   AND NOT EXISTS (
      SELECT 1 FROM recommendation_mappings rm
      WHERE rm.goal = g.goal_name AND rm.workout_id = w.workout_id AND rm.diet_id = d.diet_id
   );',
  'SELECT 1;');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
