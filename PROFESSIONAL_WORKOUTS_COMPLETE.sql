-- ================================================================================
-- CLUTCH - PROFESSIONAL WORKOUT PLANS (30+ programs)
-- Similar to: Nike Training Club, Hevy, JEFIT, MyFitnessPal, Fitbod, Freeletics
-- Scientifically structured progressive workout programs
-- ================================================================================

USE clutch_fitness;

-- ================================================================================
-- STRENGTH TRAINING WORKOUTS (8 programs)
-- ================================================================================

-- Push Pull Legs (PPL) Split - 6 day program
INSERT INTO workouts (workout_name, description, goal, difficulty, duration, target_muscle_groups, total_sets, intensity_level, workout_type, is_active) VALUES
('Push Day - Upper Body Strength', 'Focus on chest, shoulders, triceps - heavy compound lifts with volume', 'Muscle Gain', 'Hard', 60, 'Chest, Shoulders, Triceps', 15, 'High', 'Strength', TRUE),
('Pull Day - Back & Bicep Strength', 'Focus on back, biceps, rear delts - heavy rowing and pulling', 'Muscle Gain', 'Hard', 60, 'Back, Biceps, Shoulders', 15, 'High', 'Strength', TRUE),
('Leg Day - Lower Body Strength', 'Focus on quads, hamstrings, glutes - heavy squatting and hip hinge', 'Muscle Gain', 'Hard', 70, 'Quadriceps, Glutes, Hamstrings', 15, 'High', 'Strength', TRUE),

-- Upper Lower Split
INSERT INTO workouts (workout_name, description, goal, difficulty, duration, target_muscle_groups, total_sets, intensity_level, workout_type, is_active) VALUES
('Upper Body Strength Day', 'Compound upper body focus - bench press, rows, overhead press', 'Muscle Gain', 'Hard', 60, 'Chest, Back, Shoulders, Arms', 14, 'High', 'Strength', TRUE),
('Lower Body Strength Day', 'Compound lower body focus - squats, deadlifts, lunges', 'Muscle Gain', 'Hard', 60, 'Quadriceps, Glutes, Hamstrings', 12, 'High', 'Strength', TRUE),

-- Full Body Programs
INSERT INTO workouts (workout_name, description, goal, difficulty, duration, target_muscle_groups, total_sets, intensity_level, workout_type, is_active) VALUES
('Full Body Strength - Workout A', 'Compound movements hitting all muscle groups - squat, bench, row', 'Muscle Gain', 'Hard', 75, 'Full Body', 15, 'High', 'Strength', TRUE),
('Full Body Strength - Workout B', 'Variation full body - deadlift, incline press, pullups', 'Muscle Gain', 'Hard', 75, 'Full Body', 15, 'High', 'Strength', TRUE),
('Full Body Strength - Workout C', 'Third variation - front squat, overhead press, bent rows', 'Muscle Gain', 'Hard', 75, 'Full Body', 15, 'High', 'Strength', TRUE);

-- ================================================================================
-- HYPERTROPHY / MUSCLE GAIN WORKOUTS (8 programs)
-- ================================================================================
INSERT INTO workouts (workout_name, description, goal, difficulty, duration, target_muscle_groups, total_sets, intensity_level, workout_type, is_active) VALUES
('Chest & Tricep Hypertrophy', 'Isolation and compound work for chest and tricep growth', 'Muscle Gain', 'Hard', 60, 'Chest, Triceps', 18, 'High', 'Hypertrophy', TRUE),
('Back & Bicep Hypertrophy', 'Comprehensive back and bicep growth protocol', 'Muscle Gain', 'Hard', 60, 'Back, Biceps', 18, 'High', 'Hypertrophy', TRUE),
('Shoulder Hypertrophy Focus', 'Dedicated shoulder growth - all three deltoid heads', 'Muscle Gain', 'Medium', 50, 'Shoulders', 16, 'High', 'Hypertrophy', TRUE),
('Leg Hypertrophy Program', 'Comprehensive leg growth - quads, hamstrings, glutes, calves', 'Muscle Gain', 'Hard', 70, 'Quadriceps, Glutes, Hamstrings, Calves', 20, 'High', 'Hypertrophy', TRUE),
('Arms Specialization Program', 'Dedicated bicep and tricep growth protocol', 'Muscle Gain', 'Medium', 45, 'Biceps, Triceps', 14, 'High', 'Hypertrophy', TRUE),
('Chest Specialization Program', 'Dedicated chest growth - horizontal pressing emphasis', 'Muscle Gain', 'Hard', 55, 'Chest', 16, 'High', 'Hypertrophy', TRUE),
('Back Thickness Program', 'Dedicated back growth - thickness and width', 'Muscle Gain', 'Hard', 60, 'Back', 18, 'High', 'Hypertrophy', TRUE),
('Glute Specialization Program', 'Dedicated glute growth - hip thrust and squat emphasis', 'Muscle Gain', 'Medium', 50, 'Glutes', 14, 'High', 'Hypertrophy', TRUE);

-- ================================================================================
-- WEIGHT LOSS / FAT LOSS WORKOUTS (6 programs)
-- ================================================================================
INSERT INTO workouts (workout_name, description, goal, difficulty, duration, target_muscle_groups, total_sets, intensity_level, workout_type, is_active) VALUES
('HIIT Cardio Blast', 'High intensity interval training - maximum calorie burn', 'Weight Loss', 'Hard', 30, 'Full Body', 10, 'High', 'HIIT', TRUE),
('Fat Loss Strength Circuit', 'Compound strength with high volume - metabolic effect', 'Weight Loss', 'Hard', 45, 'Full Body', 12, 'High', 'Strength', TRUE),
('Steady State Cardio Session', 'Moderate intensity sustained cardio - fat oxidation', 'Weight Loss', 'Medium', 45, 'Cardio', 5, 'Medium', 'Cardio', TRUE),
('Circuit Training Fat Loss', 'Non-stop circuit of compound and isolation - heart rate elevation', 'Weight Loss', 'Hard', 40, 'Full Body', 15, 'High', 'Cardio', TRUE),
('Metabolic Conditioning Workout', 'Mixed modality training - kettlebells, dumbbells, bodyweight', 'Weight Loss', 'Hard', 35, 'Full Body', 12, 'High', 'Mixed', TRUE),
('Active Recovery Cardio', 'Low intensity cardio for recovery days', 'Weight Loss', 'Easy', 30, 'Cardio', 3, 'Low', 'Cardio', TRUE);

-- ================================================================================
-- BEGINNER PROGRAMS (5 programs)
-- ================================================================================
INSERT INTO workouts (workout_name, description, goal, difficulty, duration, target_muscle_groups, total_sets, intensity_level, workout_type, is_active) VALUES
('Beginner Full Body Day 1', 'Easy compound movements - building foundation', 'General Fitness', 'Easy', 45, 'Full Body', 10, 'Low', 'Strength', TRUE),
('Beginner Full Body Day 2', 'Alternative compounds - squat, press, row focus', 'General Fitness', 'Easy', 45, 'Full Body', 10, 'Low', 'Strength', TRUE),
('Beginner Upper Body', 'Introductory upper body - bench press and pullups', 'General Fitness', 'Easy', 40, 'Chest, Back, Shoulders, Arms', 9, 'Low', 'Strength', TRUE),
('Beginner Lower Body', 'Introductory lower body - squats and lunges', 'General Fitness', 'Easy', 40, 'Quadriceps, Glutes, Hamstrings', 8, 'Low', 'Strength', TRUE),
('Beginner Cardio Program', 'Easy paced cardio - building endurance base', 'General Fitness', 'Easy', 30, 'Cardio', 3, 'Low', 'Cardio', TRUE);

-- ================================================================================
-- INTERMEDIATE PROGRAMS (5 programs)
-- ================================================================================
INSERT INTO workouts (workout_name, description, goal, difficulty, duration, target_muscle_groups, total_sets, intensity_level, workout_type, is_active) VALUES
('Intermediate Upper Lower Split', 'Progressive upper lower split with increased volume', 'Muscle Gain', 'Medium', 60, 'Full Body', 13, 'Medium', 'Strength', TRUE),
('Intermediate Push Pull Legs', 'PPL split with increased intensity and volume', 'Muscle Gain', 'Medium', 65, 'Full Body', 16, 'Medium', 'Strength', TRUE),
('Intermediate Full Body Strength', 'Advanced full body with 3-4 compound lifts per session', 'Muscle Gain', 'Medium', 70, 'Full Body', 14, 'Medium', 'Strength', TRUE),
('Intermediate Fat Loss Program', 'Circuit style training with strength emphasis', 'Weight Loss', 'Medium', 50, 'Full Body', 12, 'Medium', 'Mixed', TRUE),
('Intermediate Athletic Training', 'Sport-specific conditioning and strength', 'Strength', 'Medium', 55, 'Full Body', 12, 'Medium', 'Mixed', TRUE);

-- ================================================================================
-- ADVANCED PROGRAMS (6 programs)
-- ================================================================================
INSERT INTO workouts (workout_name, description, goal, difficulty, duration, target_muscle_groups, total_sets, intensity_level, workout_type, is_active) VALUES
('Advanced Periodized Strength', 'Wave loading and periodization - peak performance', 'Strength', 'Hard', 90, 'Full Body', 18, 'High', 'Strength', TRUE),
('Advanced Bodybuilding Split', 'High frequency body split - 5-6 days per week', 'Muscle Gain', 'Hard', 75, 'Full Body', 20, 'High', 'Hypertrophy', TRUE),
('Advanced Powerlifting Program', 'Squat, bench, deadlift focus - competition prep', 'Strength', 'Hard', 90, 'Full Body', 18, 'High', 'Strength', TRUE),
('Advanced Fat Loss Protocol', 'High intensity with strategic strength work', 'Weight Loss', 'Hard', 60, 'Full Body', 15, 'High', 'Mixed', TRUE),
('Advanced Conditioning Program', 'Extreme metabolic conditioning - elite athletes', 'Endurance', 'Hard', 45, 'Full Body', 12, 'High', 'HIIT', TRUE),
('Advanced Olympic Lifting', 'Clean and jerk, snatch, and associated exercises', 'Strength', 'Hard', 75, 'Full Body', 14, 'High', 'Strength', TRUE);

-- ================================================================================
-- SPECIALIZED PROGRAMS (4 programs)
-- ================================================================================
INSERT INTO workouts (workout_name, description, goal, difficulty, duration, target_muscle_groups, total_sets, intensity_level, workout_type, is_active) VALUES
('Home Workouts No Equipment', 'Bodyweight only - perfect for home training', 'General Fitness', 'Medium', 40, 'Full Body', 10, 'Medium', 'Strength', TRUE),
('Athlete Speed & Power Training', 'Sport-specific power and explosiveness development', 'Strength', 'Hard', 50, 'Full Body', 12, 'High', 'Mixed', TRUE),
('Functional Fitness Program', 'Real world movement patterns - kettlebells, medicine balls', 'General Fitness', 'Medium', 45, 'Full Body', 12, 'Medium', 'Mixed', TRUE),
('Recovery & Mobility Program', 'Active recovery, stretching, flexibility work', 'Flexibility', 'Easy', 30, 'Full Body', 5, 'Low', 'Flexibility', TRUE);

-- ================================================================================
-- VERIFICATION
-- ================================================================================
SELECT COUNT(*) as total_workouts FROM workouts;
SELECT difficulty, COUNT(*) as count FROM workouts GROUP BY difficulty ORDER BY count DESC;
SELECT goal, COUNT(*) as count FROM workouts GROUP BY goal ORDER BY count DESC;
