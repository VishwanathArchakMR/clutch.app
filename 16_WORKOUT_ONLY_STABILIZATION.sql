USE clutch_fitness;

SET @db := DATABASE();

-- Ensure workout extension columns exist
SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND COLUMN_NAME='category')=0,'ALTER TABLE workouts ADD COLUMN category VARCHAR(100) NULL','SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;
SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND COLUMN_NAME='target_goal')=0,'ALTER TABLE workouts ADD COLUMN target_goal VARCHAR(100) NULL','SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;
SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND COLUMN_NAME='fitness_level')=0,'ALTER TABLE workouts ADD COLUMN fitness_level VARCHAR(50) NULL','SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;
SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND COLUMN_NAME='workout_schedule')=0,'ALTER TABLE workouts ADD COLUMN workout_schedule TEXT NULL','SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;
SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND COLUMN_NAME='progression_structure')=0,'ALTER TABLE workouts ADD COLUMN progression_structure TEXT NULL','SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;
SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND COLUMN_NAME='recommended_frequency')=0,'ALTER TABLE workouts ADD COLUMN recommended_frequency VARCHAR(50) NULL','SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;
SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND COLUMN_NAME='workout_video_url')=0,'ALTER TABLE workouts ADD COLUMN workout_video_url VARCHAR(500) NULL','SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;
SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND COLUMN_NAME='thumbnail_url')=0,'ALTER TABLE workouts ADD COLUMN thumbnail_url VARCHAR(500) NULL','SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

-- Admin backfill helper (edit email before run if needed)
UPDATE users SET is_admin = 1 WHERE email = 'vishwanath05122006@gmail.com';

-- Canonical goal rows
INSERT INTO goals (goal_name, description, category)
SELECT * FROM (
  SELECT 'Weight Loss' AS goal_name, 'Structured fat loss protocol' AS description, 'Weight Loss' AS category UNION ALL
  SELECT 'Muscle Gain', 'Hypertrophy-focused progression', 'Muscle Gain' UNION ALL
  SELECT 'Strength', 'Progressive strength development', 'Strength' UNION ALL
  SELECT 'Endurance', 'Cardio and conditioning system', 'Endurance' UNION ALL
  SELECT 'Flexibility', 'Mobility and movement quality', 'Flexibility' UNION ALL
  SELECT 'Stay Fit', 'General fitness and lifestyle health', 'General Fitness'
) t
WHERE NOT EXISTS (SELECT 1 FROM goals g WHERE g.goal_name = t.goal_name);

-- Workout dataset (idempotent)
INSERT INTO workouts (workout_name, goal_id, description, duration_minutes, difficulty, estimated_calories, category, target_goal, fitness_level, workout_schedule, progression_structure, recommended_frequency, workout_video_url, thumbnail_url, is_active)
SELECT t.workout_name, g.goal_id, t.description, t.duration_minutes, t.difficulty, t.estimated_calories, t.category, t.target_goal, t.fitness_level, t.workout_schedule, t.progression_structure, t.recommended_frequency, t.workout_video_url, t.thumbnail_url, TRUE
FROM (
  SELECT 'Push Pull Legs Classic' AS workout_name, 'Muscle Gain' AS goal_name, 'PPL split for hypertrophy and strength' AS description, 65 AS duration_minutes, 'Intermediate' AS difficulty, 540 AS estimated_calories, 'Push Pull Legs' AS category, 'Muscle Gain' AS target_goal, 'Intermediate' AS fitness_level, 'Mon Push / Wed Pull / Fri Legs' AS workout_schedule, 'Add 2.5-5% load biweekly' AS progression_structure, '3x/week' AS recommended_frequency, NULL AS workout_video_url, NULL AS thumbnail_url UNION ALL
  SELECT 'Upper Lower Split Pro', 'Strength', 'Upper-lower periodized split', 70, 'Intermediate', 560, 'Upper Lower Split', 'Strength', 'Intermediate', 'Mon Upper / Tue Lower / Thu Upper / Fri Lower', 'Top set + backoff progression', '4x/week', NULL, NULL UNION ALL
  SELECT 'Full Body Foundation', 'Stay Fit', 'Balanced full-body routine', 50, 'Beginner', 380, 'Full Body Workout', 'Stay Fit', 'Beginner', 'Mon / Wed / Fri', 'Technique then volume progression', '3x/week', NULL, NULL UNION ALL
  SELECT 'HIIT Fat Loss Engine', 'Weight Loss', 'Interval fat-loss conditioning', 40, 'Advanced', 620, 'HIIT Programs', 'Weight Loss', 'Advanced', 'Mon / Wed / Fri', 'Increase rounds from 6 to 10', '3x/week', NULL, NULL UNION ALL
  SELECT 'Cardio Endurance Builder', 'Endurance', 'Aerobic base and tempo work', 55, 'Intermediate', 500, 'Cardio Programs', 'Endurance', 'Intermediate', 'Tue / Thu / Sat', 'Time-in-zone progression', '3x/week', NULL, NULL UNION ALL
  SELECT 'Mobility Restore Flow', 'Flexibility', 'Mobility and recovery flow', 35, 'Beginner', 180, 'Mobility Training', 'Flexibility', 'Beginner', 'Daily short sessions', 'Increase range and hold time', '5x/week', NULL, NULL
) t
JOIN goals g ON g.goal_name = t.goal_name
WHERE NOT EXISTS (SELECT 1 FROM workouts w WHERE w.workout_name = t.workout_name);

