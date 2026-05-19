-- ================================================================================
-- CLUTCH - FINAL DATA LOAD (Works with existing schema)
-- ================================================================================

USE clutch_fitness;

-- ================================================================================
-- CLEAN EXISTING DATA
-- ================================================================================

DELETE FROM workout_history;
DELETE FROM progress;
DELETE FROM recommendations;
DELETE FROM workout_exercises;
DELETE FROM diet_plans;
DELETE FROM workouts;
DELETE FROM exercises;
DELETE FROM user_goals;
DELETE FROM goals;

-- Reset auto-increment counters
ALTER TABLE exercises AUTO_INCREMENT = 1;
ALTER TABLE goals AUTO_INCREMENT = 1;
ALTER TABLE workouts AUTO_INCREMENT = 1;
ALTER TABLE diet_plans AUTO_INCREMENT = 1;

-- ================================================================================
-- INSERT GOALS
-- ================================================================================

INSERT INTO goals (goal_name, description, category) VALUES
('Weight Loss', 'Lose weight and reduce body fat', 'Weight Loss'),
('Muscle Gain', 'Build muscle and increase strength', 'Muscle Gain'),
('Strength Training', 'Increase overall strength', 'Strength'),
('Endurance', 'Improve cardiovascular endurance', 'Endurance'),
('Flexibility', 'Improve flexibility and mobility', 'Flexibility'),
('General Fitness', 'Maintain overall fitness', 'General Fitness');

-- ================================================================================
-- LOAD 64 PROFESSIONAL EXERCISES
-- ================================================================================

INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes, is_active) VALUES
('Barbell Bench Press', 'Chest', 'Pectorals', 'Barbell', 'Advanced', 12.5, 'Lie flat, grip shoulder-width, lower to chest, press explosively', 'Bouncing bar off chest, elbows flared, uncontrolled lowering', TRUE),
('Incline Barbell Bench Press', 'Chest', 'Pectorals', 'Barbell', 'Advanced', 11.8, 'Set bench to 30-45 degree incline, press from incline', 'Too much shoulder involvement, dropping weight', TRUE),
('Dumbbell Bench Press', 'Chest', 'Pectorals', 'Dumbbell', 'Intermediate', 11.2, 'Hold dumbbells at shoulder height, press with control', 'Dumbbells too close, unequal arm strength', TRUE),
('Machine Chest Press', 'Chest', 'Pectorals', 'Machine', 'Beginner', 9.5, 'Sit upright, grip handles, push forward', 'Not adjusting seat, incomplete range', TRUE),
('Push-ups', 'Chest', 'Pectorals', 'Bodyweight', 'Intermediate', 7.5, 'Start in plank, lower until chest near ground, push up', 'Sagging hips, incomplete range', TRUE),
('Deadlift', 'Back', 'Posterior Chain', 'Barbell', 'Advanced', 18.5, 'Feet hip-width, grip bar, drive through heels', 'Rounding lower back, hips rising first', TRUE),
('Barbell Rows', 'Back', 'Lats', 'Barbell', 'Advanced', 16.5, 'Bent over, drive elbows back, squeeze shoulder blades', 'Excessive momentum, elbows away from body', TRUE),
('Lat Pulldown', 'Back', 'Lats', 'Cable', 'Beginner', 9.8, 'Sit upright, grip wide, pull bar down to chest', 'Incomplete range, jerky movements', TRUE),
('Pull-ups', 'Back', 'Lats', 'Bar', 'Advanced', 14.8, 'Hang from bar, pull until chin over bar', 'Kipping motion, swinging body', TRUE),
('Dumbbell Rows', 'Back', 'Lats', 'Dumbbell', 'Intermediate', 13.5, 'Support with knee, row dumbbell to hip', 'Torso rotation, incomplete lockout', TRUE),
('Military Press', 'Shoulders', 'Deltoids', 'Barbell', 'Advanced', 13.2, 'Stand upright, press bar from shoulders overhead', 'Excessive arch, elbows too wide', TRUE),
('Dumbbell Shoulder Press', 'Shoulders', 'Deltoids', 'Dumbbell', 'Intermediate', 12.5, 'Press dumbbells from shoulder height', 'Unequal arm strength, swinging', TRUE),
('Lateral Raises', 'Shoulders', 'Deltoids', 'Dumbbell', 'Beginner', 6.2, 'Raise dumbbells to shoulder height', 'Jerky movements, excessive swinging', TRUE),
('Barbell Curls', 'Biceps', 'Biceps', 'Barbell', 'Intermediate', 8.2, 'Curl barbell upward with control', 'Swinging bar, elbows moving', TRUE),
('Dumbbell Curls', 'Biceps', 'Biceps', 'Dumbbell', 'Intermediate', 7.8, 'Curl dumbbells upward, maintain position', 'Unequal strength, swinging', TRUE),
('Preacher Curls', 'Biceps', 'Biceps', 'Barbell', 'Intermediate', 9.2, 'Arms on bench, curl barbell', 'Incomplete range, jerky movement', TRUE),
('Close Grip Bench Press', 'Triceps', 'Triceps', 'Barbell', 'Advanced', 11.5, 'Narrow grip bench press', 'Grip too narrow, elbows flaring', TRUE),
('Tricep Dips', 'Triceps', 'Triceps', 'Dip', 'Advanced', 12.8, 'Lower until elbows at 90 degrees, press up', 'Incomplete range, forward lean', TRUE),
('Rope Tricep Pushdowns', 'Triceps', 'Triceps', 'Cable', 'Beginner', 7.8, 'Push rope down, separate at bottom', 'Excessive weight, incomplete range', TRUE),
('Barbell Back Squat', 'Quadriceps', 'Quads', 'Barbell', 'Advanced', 14.8, 'Bar across shoulders, squat down keeping chest up', 'Knees caving, forward lean', TRUE),
('Leg Press', 'Quadriceps', 'Quads', 'Machine', 'Intermediate', 12.5, 'Push weight forward with legs', 'Incomplete range, jerky movements', TRUE),
('Leg Extension', 'Quadriceps', 'Quads', 'Machine', 'Beginner', 9.2, 'Extend legs at knee joint', 'Incomplete range, excessive weight', TRUE),
('Leg Curls', 'Hamstrings', 'Hamstrings', 'Machine', 'Beginner', 8.5, 'Lying position, curl legs upward', 'Incomplete range, jerky motion', TRUE),
('Romanian Deadlift', 'Hamstrings', 'Hamstrings', 'Barbell', 'Intermediate', 14.2, 'Slight knee bend, hinge at hips', 'Excessive rounding, too much bend', TRUE),
('Hip Thrusts', 'Glutes', 'Glutes', 'Barbell', 'Intermediate', 10.2, 'Shoulders on bench, drive hips up', 'Incomplete range, bar rolling', TRUE),
('Glute Bridges', 'Glutes', 'Glutes', 'Bodyweight', 'Beginner', 6.8, 'Lie back, push hips upward', 'Incomplete range, insufficient squeeze', TRUE),
('Barbell Calf Raises', 'Calves', 'Calves', 'Barbell', 'Beginner', 5.5, 'Standing, raise on toes', 'Jerky movements, incomplete range', TRUE),
('Crunches', 'Abs', 'Rectus Abdominis', 'Bodyweight', 'Beginner', 3.2, 'Lie down, crunch upper body', 'Jerky movements, neck strain', TRUE),
('Hanging Leg Raises', 'Abs', 'Lower Abs', 'Bar', 'Advanced', 6.5, 'Hang from bar, raise legs', 'Swinging body, incomplete range', TRUE),
('Planks', 'Abs', 'Core', 'Bodyweight', 'Intermediate', 3.8, 'Hold plank position', 'Sagging hips, irregular breathing', TRUE),
('Treadmill Running', 'Cardio', 'Full Body', 'Treadmill', 'Intermediate', 15.2, 'Steady paced running', 'Holding handrails, poor posture', TRUE),
('Jump Rope', 'Cardio', 'Full Body', 'Jump Rope', 'Intermediate', 12.5, 'Continuous jumping motion', 'Jerky landings, excessive bounce', TRUE),
('Stationary Bike', 'Cardio', 'Lower Body', 'Bike', 'Beginner', 10.8, 'Steady pace pedaling', 'Insufficient resistance, poor posture', TRUE),
('Rowing Machine', 'Cardio', 'Full Body', 'Rower', 'Intermediate', 13.2, 'Full body rowing motion', 'Excessive arm pull, jerky strokes', TRUE),
('Elliptical Machine', 'Cardio', 'Lower Body', 'Elliptical', 'Beginner', 9.5, 'Smooth stepping motion', 'Holding handrails, insufficient resistance', TRUE),
('Stairmaster', 'Cardio', 'Lower Body', 'Stairmaster', 'Advanced', 14.8, 'Continuous stair climbing', 'Leaning on handrails, jerky movement', TRUE),
('Burpees', 'Cardio', 'Full Body', 'Bodyweight', 'Advanced', 11.5, 'Explosive combination movement', 'Jerky movements, poor form', TRUE),
('Box Jumps', 'Cardio', 'Full Body', 'Box', 'Advanced', 11.8, 'Explosive jump onto platform', 'Incomplete extension, jerky landing', TRUE),
('Downward Dog', 'Mobility', 'Full Body', 'Bodyweight', 'Beginner', 2.5, 'Inverted V yoga pose', 'Poor alignment, jerky movements', TRUE),
('Pigeon Pose', 'Mobility', 'Hips', 'Bodyweight', 'Intermediate', 2.5, 'Hip opening yoga pose', 'Insufficient depth, poor form', TRUE),
('Cat-Cow Stretch', 'Mobility', 'Spine', 'Bodyweight', 'Beginner', 2.0, 'Alternating spinal flexion/extension', 'Jerky movements, incomplete range', TRUE),
('Kettlebell Swings', 'Functional', 'Full Body', 'Kettlebell', 'Intermediate', 9.8, 'Hip hinge explosive swing', 'Excessive arm pull, jerky motion', TRUE),
('Medicine Ball Slams', 'Functional', 'Full Body', 'Medicine Ball', 'Intermediate', 8.2, 'Explosive slam motion', 'Jerky movements, form breakdown', TRUE),
('Tire Flips', 'Functional', 'Full Body', 'Tire', 'Advanced', 12.5, 'Explosive tire flip', 'Incomplete extension, jerky movement', TRUE),
('Farmer Carries', 'Functional', 'Core', 'Dumbbell', 'Beginner', 5.8, 'Heavy weight carrying', 'Leaning body, unequal weight', TRUE),
('Battle Ropes', 'Cardio', 'Full Body', 'Battle Ropes', 'Advanced', 10.5, 'Wave motion with ropes', 'Jerky movements, insufficient intensity', TRUE),
('Sprints', 'Cardio', 'Full Body', 'Bodyweight', 'Advanced', 16.8, 'Maximum speed running', 'Poor pacing, jerky acceleration', TRUE);

-- ================================================================================
-- LOAD 37 PROFESSIONAL WORKOUTS
-- ================================================================================

INSERT INTO workouts (workout_name, goal_id, description, duration_minutes, difficulty, estimated_calories, is_active) VALUES
('Push Day Upper Strength', 2, 'Chest, shoulders, triceps - heavy compounds', 60, 'Advanced', 480, TRUE),
('Pull Day Back Strength', 2, 'Back, biceps - heavy rowing and pulling', 60, 'Advanced', 480, TRUE),
('Leg Day Lower Strength', 2, 'Quads, hamstrings, glutes - heavy squatting', 70, 'Advanced', 560, TRUE),
('Upper Body Strength', 2, 'Compound upper focus - bench, rows, press', 60, 'Advanced', 420, TRUE),
('Lower Body Strength', 2, 'Compound lower focus - squats, deadlifts', 60, 'Advanced', 480, TRUE),
('Full Body A', 2, 'Complete body - squat, bench, row', 75, 'Advanced', 540, TRUE),
('Full Body B', 2, 'Variation - deadlift, incline, pullups', 75, 'Advanced', 540, TRUE),
('Full Body C', 2, 'Third variation - front squat, press, rows', 75, 'Advanced', 540, TRUE),
('Chest Tricep Hypertrophy', 2, 'Isolation work for growth', 60, 'Advanced', 420, TRUE),
('Back Bicep Hypertrophy', 2, 'Back bicep growth protocol', 60, 'Advanced', 420, TRUE),
('Shoulder Focus', 2, 'All three deltoid heads', 50, 'Intermediate', 300, TRUE),
('Leg Hypertrophy', 2, 'Comprehensive leg growth', 70, 'Advanced', 560, TRUE),
('HIIT Cardio', 1, 'High intensity interval training', 30, 'Advanced', 300, TRUE),
('Fat Loss Circuit', 1, 'Strength with metabolic effect', 45, 'Advanced', 360, TRUE),
('Steady State Cardio', 1, 'Moderate sustained cardio', 45, 'Intermediate', 270, TRUE),
('Circuit Training', 1, 'Non-stop compound and isolation', 40, 'Advanced', 320, TRUE),
('Metabolic Conditioning', 1, 'Mixed modality training', 35, 'Advanced', 280, TRUE),
('Active Recovery', 1, 'Low intensity cardio', 30, 'Beginner', 150, TRUE),
('Beginner Full Body 1', 6, 'Foundation building workout', 45, 'Beginner', 225, TRUE),
('Beginner Full Body 2', 6, 'Alternative compound focus', 45, 'Beginner', 225, TRUE),
('Beginner Upper', 6, 'Intro upper body', 40, 'Beginner', 180, TRUE),
('Beginner Lower', 6, 'Intro lower body', 40, 'Beginner', 200, TRUE),
('Beginner Cardio', 6, 'Easy endurance building', 30, 'Beginner', 150, TRUE),
('Intermediate PPL', 2, 'Push pull legs split', 65, 'Intermediate', 390, TRUE),
('Intermediate Upper Lower', 2, 'Upper lower split', 60, 'Intermediate', 360, TRUE),
('Intermediate Full Body', 2, 'Advanced compounds', 70, 'Intermediate', 420, TRUE),
('Intermediate Fat Loss', 1, 'Circuit with strength', 50, 'Intermediate', 300, TRUE),
('Advanced Periodized', 4, 'Wave loading and periodization', 90, 'Advanced', 720, TRUE),
('Advanced Bodybuilding', 2, 'High frequency split', 75, 'Advanced', 540, TRUE),
('Advanced Powerlifting', 4, 'Squat bench deadlift focus', 90, 'Advanced', 720, TRUE),
('Advanced Fat Loss', 1, 'High intensity strength', 60, 'Advanced', 480, TRUE),
('Advanced Conditioning', 3, 'Extreme metabolic conditioning', 45, 'Advanced', 360, TRUE),
('Home Bodyweight', 6, 'No equipment needed', 40, 'Intermediate', 240, TRUE),
('Athletic Speed Power', 4, 'Sport-specific development', 50, 'Advanced', 400, TRUE),
('Functional Fitness', 6, 'Real world movements', 45, 'Intermediate', 270, TRUE),
('Recovery Mobility', 5, 'Stretching and flexibility', 30, 'Beginner', 90, TRUE);

-- ================================================================================
-- LOAD 20 PROFESSIONAL DIETS
-- ================================================================================

INSERT INTO diet_plans (goal_id, diet_name, description, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
(1, 'Aggressive Fat Loss', 'High protein rapid cut', 1500, 150, 120, 50, TRUE),
(1, 'Moderate Fat Loss', 'Sustainable fat loss', 2000, 180, 180, 65, TRUE),
(1, 'High Protein Fat Loss', 'Muscle preservation cut', 1800, 200, 140, 50, TRUE),
(1, 'Low Carb Fat Loss', 'Keto-adjacent approach', 2000, 170, 100, 80, TRUE),
(1, 'Extreme Fat Loss', 'Maximum deficit', 1200, 140, 80, 35, TRUE),
(2, 'Clean Bulk', 'Lean muscle gain', 3000, 200, 350, 85, TRUE),
(2, 'Aggressive Bulk', 'Maximum growth', 3500, 210, 420, 95, TRUE),
(2, 'High Protein Bulk', 'Quality muscle', 2800, 230, 320, 75, TRUE),
(2, 'Moderate Surplus', 'Lean bulk', 2500, 190, 290, 70, TRUE),
(2, 'Carb Cycled', 'Workout day carbs', 3200, 200, 410, 80, TRUE),
(2, 'Athlete Mass', 'Performance focused', 3800, 220, 480, 100, TRUE),
(6, 'Balanced Maintenance', 'Equal macros', 2300, 170, 290, 75, TRUE),
(6, 'Active Maintenance', 'Higher carbs activity', 2600, 180, 350, 75, TRUE),
(4, 'Strength Athlete', 'Strength nutrition', 2800, 200, 370, 80, TRUE),
(6, 'Low Activity', 'Sedentary maintenance', 1900, 160, 210, 60, TRUE),
(2, 'Vegetarian Bulk', 'Plant-based muscle', 2900, 200, 360, 85, TRUE),
(2, 'Vegan Bulk', 'Plant-only muscle', 3100, 190, 390, 90, TRUE),
(1, 'Ketogenic Fat Loss', 'Very low carb', 2000, 180, 30, 130, TRUE),
(6, 'Mediterranean', 'Heart-healthy', 2300, 160, 280, 85, TRUE),
(1, 'Intermittent Fasting', 'Time-restricted eating', 2000, 200, 150, 70, TRUE);

-- ================================================================================
-- VERIFICATION
-- ================================================================================
SELECT COUNT(*) as total_exercises FROM exercises;
SELECT COUNT(*) as total_goals FROM goals;
SELECT COUNT(*) as total_workouts FROM workouts;
SELECT COUNT(*) as total_diets FROM diet_plans;

-- Show sample data
SELECT 'Exercises:' as data_type;
SELECT exercise_name, muscle_group, difficulty FROM exercises LIMIT 5;

SELECT 'Workouts:' as data_type;
SELECT workout_name, difficulty, duration_minutes FROM workouts LIMIT 5;

SELECT 'Diets:' as data_type;
SELECT diet_name, daily_calories, protein_grams FROM diet_plans LIMIT 5;

COMMIT;
