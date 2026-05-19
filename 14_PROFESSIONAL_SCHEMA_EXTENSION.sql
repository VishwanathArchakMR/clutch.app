-- Workout and diet professional schema extension (MySQL-compatible)
USE clutch_fitness;

SET @db := DATABASE();

-- ---------- workouts columns ----------
SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND COLUMN_NAME='category')=0,
'ALTER TABLE workouts ADD COLUMN category VARCHAR(100) NULL', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND COLUMN_NAME='target_goal')=0,
'ALTER TABLE workouts ADD COLUMN target_goal VARCHAR(100) NULL', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND COLUMN_NAME='fitness_level')=0,
'ALTER TABLE workouts ADD COLUMN fitness_level VARCHAR(50) NULL', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND COLUMN_NAME='workout_schedule')=0,
'ALTER TABLE workouts ADD COLUMN workout_schedule TEXT NULL', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND COLUMN_NAME='progression_structure')=0,
'ALTER TABLE workouts ADD COLUMN progression_structure TEXT NULL', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND COLUMN_NAME='recommended_frequency')=0,
'ALTER TABLE workouts ADD COLUMN recommended_frequency VARCHAR(50) NULL', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND COLUMN_NAME='workout_video_url')=0,
'ALTER TABLE workouts ADD COLUMN workout_video_url VARCHAR(500) NULL', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND COLUMN_NAME='thumbnail_url')=0,
'ALTER TABLE workouts ADD COLUMN thumbnail_url VARCHAR(500) NULL', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

-- ---------- diet_plans columns ----------
SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='diet_plans' AND COLUMN_NAME='hydration_liters')=0,
'ALTER TABLE diet_plans ADD COLUMN hydration_liters DECIMAL(4,2) NULL', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='diet_plans' AND COLUMN_NAME='meal_timing')=0,
'ALTER TABLE diet_plans ADD COLUMN meal_timing TEXT NULL', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='diet_plans' AND COLUMN_NAME='nutrition_notes')=0,
'ALTER TABLE diet_plans ADD COLUMN nutrition_notes TEXT NULL', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='diet_plans' AND COLUMN_NAME='recommended_schedule')=0,
'ALTER TABLE diet_plans ADD COLUMN recommended_schedule TEXT NULL', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

SET @q := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='diet_plans' AND COLUMN_NAME='plan_type')=0,
'ALTER TABLE diet_plans ADD COLUMN plan_type VARCHAR(100) NULL', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

-- ---------- indexes ----------
SET @q := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND INDEX_NAME='idx_workout_category')=0,
'ALTER TABLE workouts ADD INDEX idx_workout_category (category)', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

SET @q := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND INDEX_NAME='idx_workout_target_goal')=0,
'ALTER TABLE workouts ADD INDEX idx_workout_target_goal (target_goal)', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

SET @q := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='workouts' AND INDEX_NAME='idx_workout_fitness_level')=0,
'ALTER TABLE workouts ADD INDEX idx_workout_fitness_level (fitness_level)', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

SET @q := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=@db AND TABLE_NAME='diet_plans' AND INDEX_NAME='idx_diet_plan_type')=0,
'ALTER TABLE diet_plans ADD INDEX idx_diet_plan_type (plan_type)', 'SELECT 1'); PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;
