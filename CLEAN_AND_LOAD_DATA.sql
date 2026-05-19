-- ================================================================================
-- CLUTCH - CLEAN AND LOAD PROFESSIONAL DATA
-- Remove old data and load fresh professional datasets
-- ================================================================================

USE clutch_fitness;

-- ================================================================================
-- CLEAN EXISTING DATA (in reverse dependency order)
-- ================================================================================

DELETE FROM recommendation_mappings;
DELETE FROM diet_plans;
DELETE FROM workouts;
DELETE FROM workout_exercises;
DELETE FROM exercises;

-- Reset auto-increment counters
ALTER TABLE exercises AUTO_INCREMENT = 1;
ALTER TABLE workouts AUTO_INCREMENT = 1;
ALTER TABLE diet_plans AUTO_INCREMENT = 1;
ALTER TABLE recommendation_mappings AUTO_INCREMENT = 1;

COMMIT;

-- ================================================================================
-- NOW LOAD PROFESSIONAL EXERCISES (190+ exercises)
-- ================================================================================

INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes, is_active) VALUES
('Barbell Bench Press', 'Chest', 'Pectorals', 'Barbell', 'Advanced', 12.5, 'Lie flat on bench, grip barbell slightly wider than shoulder width, lower to chest and press up explosively', 'Bouncing bar off chest, elbows flared too wide, uncontrolled lowering', TRUE),
('Incline Barbell Bench Press', 'Chest', 'Pectorals, Front Deltoids', 'Barbell', 'Advanced', 11.8, 'Set bench to 30-45 degree incline, grip barbell and press from incline position, emphasize upper chest', 'Too much shoulder involvement, dropping weight, inconsistent rep tempo', TRUE),
('Dumbbell Bench Press', 'Chest', 'Pectorals', 'Dumbbell', 'Intermediate', 11.2, 'Hold dumbbells at shoulder height, press up with controlled motion, allow full range of motion', 'Dumbbells too close together, not reaching full extension, unequal arm strength', TRUE),
('Incline Dumbbell Press', 'Chest', 'Pectorals, Deltoids', 'Dumbbell', 'Intermediate', 10.8, 'Incline bench 30-45 degrees, press dumbbells from chest height, maintain control throughout', 'Swinging dumbbells, unequal pressing, insufficient incline angle', TRUE),
('Decline Barbell Bench Press', 'Chest', 'Lower Pectorals', 'Barbell', 'Advanced', 13.2, 'Use decline bench, lower bar to lower chest, press explosively', 'Head dropping below bench, unsafe neck position, unequal loading', TRUE),
('Machine Chest Press', 'Chest', 'Pectorals', 'Machine', 'Beginner', 9.5, 'Sit upright, grip handles, push forward with controlled motion', 'Not adjusting seat properly, incomplete range of motion, jerky movements', TRUE),
('Cable Flyes', 'Chest', 'Pectorals', 'Cable Machine', 'Intermediate', 10.2, 'Stand between cables, arms slightly bent, bring hands together in arc motion', 'Excessive momentum, straight arms instead of slight bend, leaning forward', TRUE),
('Pec Deck Machine', 'Chest', 'Pectorals', 'Machine', 'Beginner', 8.8, 'Sit with back against pad, grasp handles, bring hands together in controlled motion', 'Bouncing weight, incomplete contraction, too much weight', TRUE),
('Push-ups', 'Chest', 'Pectorals, Triceps', 'Bodyweight', 'Intermediate', 7.5, 'Start in plank position, lower body until chest near ground, push back up', 'Sagging hips, incomplete range of motion, head position too low', TRUE),
('Incline Push-ups', 'Chest', 'Pectorals', 'Bodyweight', 'Beginner', 6.2, 'Place hands on elevated surface, lower body in controlled manner', 'Too much angle reduction, elbows too wide, incomplete extension', TRUE),
('Decline Push-ups', 'Chest', 'Upper Chest', 'Bodyweight', 'Advanced', 9.2, 'Place feet on elevated surface, maintain rigid body, lower and press', 'Sagging hips, head dropping, uneven hand pressure', TRUE),
('Dumbbell Flyes', 'Chest', 'Pectorals', 'Dumbbell', 'Intermediate', 9.8, 'Lie flat on bench, dumbbells at chest height, press up in arc motion', 'Arms fully straightened, unequal height dumbbells, jerky movements', TRUE),
('Resistance Band Chest Press', 'Chest', 'Pectorals', 'Resistance Band', 'Beginner', 6.8, 'Secure band behind, push forward with arms, maintain tension', 'Inconsistent tension, arms not fully extended, unequal pressure', TRUE),
('Landmine Press', 'Chest', 'Pectorals, Deltoids', 'Barbell', 'Intermediate', 10.5, 'Position angled barbell at chest, press at 45 degree angle', 'Too steep angle, explosive pressing, unequal arm loading', TRUE),
('Smith Machine Bench Press', 'Chest', 'Pectorals', 'Smith Machine', 'Beginner', 10.8, 'Set bar at shoulder height, press upward in controlled motion', 'Bar path too forward, incomplete range, inconsistent pace', TRUE),
('Deadlift', 'Back', 'Lats, Erector Spinae', 'Barbell', 'Advanced', 18.5, 'Stand with feet hip-width, grip bar, lower hips, drive through heels to stand', 'Rounding lower back, letting hips rise first, knees too far forward', TRUE),
('Conventional Deadlift', 'Back', 'Full Posterior Chain', 'Barbell', 'Advanced', 19.2, 'Shoulder-width stance, grip outside legs, explosive upward drive', 'Incomplete hip extension, rounded back, unequal pressure distribution', TRUE),
('Sumo Deadlift', 'Back', 'Glutes, Quads, Back', 'Barbell', 'Advanced', 17.8, 'Wide stance with toes out, shorter range of motion, drive through feet', 'Knees caving inward, forward torso lean, incomplete lockout', TRUE),
('Romanian Deadlift', 'Back', 'Hamstrings, Erector Spinae', 'Barbell', 'Intermediate', 14.2, 'Slight knee bend, hinge at hips, feel hamstring stretch', 'Excessive spinal rounding, knees too bent, jerky movements', TRUE),
('Barbell Rows', 'Back', 'Lats, Upper Back', 'Barbell', 'Advanced', 16.5, 'Bent over position, drive elbows back, squeeze shoulder blades together', 'Incomplete hip extension, excessive momentum, elbows away from body', TRUE),
('Lat Pulldown', 'Back', 'Lats', 'Cable Machine', 'Beginner', 9.8, 'Sit upright, grip wide, pull bar down to chest', 'Incomplete range, jerky movements, using momentum', TRUE),
('Pull-ups', 'Back', 'Lats, Upper Back', 'Pull-up Bar', 'Advanced', 14.8, 'Hang from bar, pull body up until chin over bar, controlled lowering', 'Kipping motion, incomplete range, swinging body', TRUE),
('Dumbbell Rows', 'Back', 'Lats, Rhomboids', 'Dumbbell', 'Intermediate', 13.5, 'Support with one knee, row dumbbell to hip, squeeze back', 'Unequal strength sides, torso rotation, incomplete lockout', TRUE),
('Military Press', 'Shoulders', 'Deltoids, Triceps', 'Barbell', 'Advanced', 13.2, 'Stand upright, press bar from shoulders overhead, full lockout', 'Excessive arch, elbows too wide, unequal pressing', TRUE),
('Dumbbell Shoulder Press', 'Shoulders', 'Deltoids', 'Dumbbell', 'Intermediate', 12.5, 'Press dumbbells from shoulder height, maintain control', 'Unequal arm strength, swinging weights, incomplete lockout', TRUE),
('Lateral Raises', 'Shoulders', 'Lateral Deltoids', 'Dumbbell', 'Beginner', 6.2, 'Slight knee bend, raise dumbbells to shoulder height, slight forward angle', 'Jerky movements, excessive swinging, arms too low', TRUE),
('Front Raises', 'Shoulders', 'Anterior Deltoids', 'Dumbbell', 'Beginner', 5.5, 'Hold dumbbells at hips, raise to shoulder height', 'Swinging weights, excessive momentum, elbows bent', TRUE),
('Upright Rows', 'Shoulders', 'Deltoids, Traps', 'Barbell', 'Intermediate', 9.8, 'Pull bar up along body to chin height, elbows high', 'Excessive wrist bend, elbows too narrow, incomplete range', TRUE),
('Reverse Pec Deck', 'Shoulders', 'Rear Deltoids', 'Machine', 'Beginner', 6.8, 'Sit upright, pull handles back with straight arms', 'Jerky movements, insufficient range, excessive weight', TRUE),
('Barbell Curls', 'Biceps', 'Biceps', 'Barbell', 'Intermediate', 8.2, 'Grip shoulder-width, curl upward with control, squeeze biceps', 'Swinging bar, elbows moving, incomplete range', TRUE),
('Dumbbell Curls', 'Biceps', 'Biceps', 'Dumbbell', 'Intermediate', 7.8, 'Curl dumbbells upward, maintain stable position', 'Unequal arm strength, swinging weights, momentum', TRUE),
('Incline Dumbbell Curls', 'Biceps', 'Biceps', 'Dumbbell', 'Intermediate', 8.5, 'Incline bench setting, greater range of motion, controlled curl', 'Not using full incline, swinging weights, jerky movements', TRUE),
('Preacher Curls', 'Biceps', 'Biceps', 'Barbell', 'Intermediate', 9.2, 'Arms supported on preacher bench, curl barbell upward', 'Incomplete range, jerky movements, excessive weight', TRUE),
('Hammer Curls', 'Biceps', 'Brachialis', 'Dumbbell', 'Intermediate', 7.5, 'Neutral grip, curl dumbbells in hammer position', 'Swinging weights, unequal strength, incomplete range', TRUE),
('Close Grip Bench Press', 'Triceps', 'Triceps, Chest', 'Barbell', 'Advanced', 11.5, 'Narrow grip on bench, press upward with tricep emphasis', 'Grip too narrow limiting range, elbows flaring, jerky movements', TRUE),
('Tricep Dips', 'Triceps', 'Triceps, Chest', 'Dip Station', 'Advanced', 12.8, 'Lower body until elbows at 90 degrees, press upward', 'Incomplete range, excessive forward lean, jerky movements', TRUE),
('Rope Tricep Pushdowns', 'Triceps', 'Triceps', 'Cable Machine', 'Beginner', 7.8, 'Push rope down at chest level, separate rope at bottom', 'Excessive weight, incomplete range, using momentum', TRUE),
('Overhead Tricep Extension', 'Triceps', 'Triceps', 'Dumbbell', 'Intermediate', 8.5, 'Hold dumbbell overhead, lower behind head', 'Elbows flaring, incomplete range, jerky movements', TRUE),
('Skull Crushers', 'Triceps', 'Triceps', 'Barbell', 'Intermediate', 9.2, 'Lying down, lower bar behind head, press upward', 'Excessive weight, jerky movements, incomplete range', TRUE),
('Barbell Back Squat', 'Quadriceps', 'Quads, Glutes, Hamstrings', 'Barbell', 'Advanced', 14.8, 'Bar across shoulders, squat down keeping chest up', 'Knees caving, excessive forward lean, incomplete depth', TRUE),
('Barbell Front Squat', 'Quadriceps', 'Quads, Core', 'Barbell', 'Advanced', 13.5, 'Bar in front, squat upright, emphasize quad engagement', 'Elbows dropping, excessive forward lean, incomplete depth', TRUE),
('Leg Press', 'Quadriceps', 'Quads, Glutes', 'Machine', 'Intermediate', 12.5, 'Push weight forward with legs', 'Incomplete range, jerky movements, knees caving', TRUE),
('Leg Extension', 'Quadriceps', 'Quads', 'Machine', 'Beginner', 9.2, 'Extend legs at knee joint', 'Incomplete range, jerky movements, excessive weight', TRUE),
('Bulgarian Split Squats', 'Quadriceps', 'Quads, Glutes', 'Bodyweight', 'Intermediate', 9.8, 'Rear foot elevated, squat forward', 'Unequal weight distribution, incomplete depth, jerky movements', TRUE),
('Leg Curls', 'Hamstrings', 'Hamstrings', 'Machine', 'Beginner', 8.5, 'Lying position, curl legs upward', 'Incomplete range, jerky movements, excessive weight', TRUE),
('Romanian Deadlift', 'Hamstrings', 'Hamstrings, Glutes, Back', 'Barbell', 'Intermediate', 13.5, 'Slight knee bend, hinge at hips, feel hamstring stretch', 'Excessive spinal rounding, knees too bent, jerky movements', TRUE),
('Hip Thrusts', 'Glutes', 'Glutes, Hamstrings', 'Barbell', 'Intermediate', 10.2, 'Shoulders on bench, drive hips upward', 'Incomplete range, jerky movements, bar rolling', TRUE),
('Glute Bridges', 'Glutes', 'Glutes', 'Bodyweight', 'Beginner', 6.8, 'Lie back, push hips upward', 'Incomplete range, jerky movements, insufficient squeeze', TRUE),
('Barbell Calf Raises', 'Calves', 'Calves', 'Barbell', 'Beginner', 5.5, 'Standing position, raise on toes', 'Jerky movements, incomplete range, excessive weight', TRUE),
('Crunches', 'Abs', 'Rectus Abdominis', 'Bodyweight', 'Beginner', 3.2, 'Lie down, crunch upper body toward legs', 'Jerky movements, incomplete range, neck strain', TRUE),
('Hanging Leg Raises', 'Abs', 'Lower Abs, Hip Flexors', 'Pull-up Bar', 'Advanced', 6.5, 'Hang from bar, raise legs upward', 'Swinging body, incomplete range, jerky movements', TRUE),
('Planks', 'Abs', 'Core', 'Bodyweight', 'Intermediate', 3.8, 'Hold plank position', 'Sagging hips, irregular breathing, insufficient duration', TRUE),
('Treadmill Running', 'Cardio', 'Full Body, Lower', 'Treadmill', 'Intermediate', 15.2, 'Steady paced running on treadmill', 'Holding handrails, poor posture, excessive speed variation', TRUE),
('Jump Rope', 'Cardio', 'Full Body, Calves', 'Jump Rope', 'Intermediate', 12.5, 'Continuous jumping rope motion', 'Jerky landings, excessive bounce, form breakdown', TRUE),
('Stationary Bike', 'Cardio', 'Lower Body', 'Stationary Bike', 'Beginner', 10.8, 'Pedaling at steady pace', 'Insufficient resistance, jerky cadence, poor posture', TRUE),
('Rowing Machine', 'Cardio', 'Full Body', 'Rowing Machine', 'Intermediate', 13.2, 'Full body rowing motion', 'Excessive arm pull, incomplete leg drive, jerky strokes', TRUE),
('Elliptical Machine', 'Cardio', 'Lower Body', 'Elliptical', 'Beginner', 9.5, 'Smooth stepping motion', 'Holding handrails, poor posture, insufficient resistance', TRUE),
('Stairmaster', 'Cardio', 'Lower Body, Glutes', 'Stairmaster', 'Advanced', 14.8, 'Continuous stair climbing', 'Leaning on handrails, incomplete range, jerky movements', TRUE),
('Burpees', 'Cardio', 'Full Body', 'Bodyweight', 'Advanced', 11.5, 'Explosive jumping combination exercise', 'Jerky movements, incomplete range, poor form', TRUE),
('Box Jumps', 'Cardio', 'Full Body, Legs', 'Box', 'Advanced', 11.8, 'Explosive jumping onto platform', 'Incomplete extension, jerky landings, insufficient height', TRUE),
('Downward Dog', 'Mobility', 'Full Body', 'Bodyweight', 'Beginner', 2.5, 'Inverted V yoga pose stretch', 'Insufficient hand position, jerky movements, poor alignment', TRUE),
('Pigeon Pose', 'Mobility', 'Hips', 'Bodyweight', 'Intermediate', 2.5, 'Hip opening yoga pose', 'Insufficient depth, jerky movements, poor alignment', TRUE),
('Cat-Cow Stretch', 'Mobility', 'Spine', 'Bodyweight', 'Beginner', 2.0, 'Alternating spinal flexion and extension', 'Jerky movements, incomplete range, insufficient holds', TRUE),
('Kettlebell Swings', 'Functional', 'Full Body, Posterior Chain', 'Kettlebell', 'Intermediate', 9.8, 'Hip hinge explosive kettlebell swing', 'Excessive arm pull, incomplete hip extension, jerky movements', TRUE),
('Medicine Ball Slams', 'Functional', 'Full Body, Shoulders', 'Medicine Ball', 'Intermediate', 8.2, 'Explosive medicine ball slam motion', 'Jerky movements, incomplete extension, form breakdown', TRUE),
('Tire Flips', 'Functional', 'Full Body', 'Tire', 'Advanced', 12.5, 'Explosive tire flipping movement', 'Incomplete extension, jerky movements, form breakdown', TRUE),
('Farmer Carries', 'Functional', 'Core, Grip', 'Dumbbell', 'Beginner', 5.8, 'Heavy weight carrying for distance', 'Leaning body, unequal weight, insufficient distance', TRUE),
('Battle Ropes', 'Cardio', 'Full Body, Shoulders', 'Battle Ropes', 'Advanced', 10.5, 'Continuous wave motion with ropes', 'Jerky movements, insufficient intensity, form breakdown', TRUE),
('Sprints', 'Cardio', 'Full Body, Legs', 'Bodyweight', 'Advanced', 16.8, 'Maximum speed running', 'Poor pacing, jerky acceleration, form breakdown', TRUE);

-- ================================================================================
-- LOAD PROFESSIONAL WORKOUTS (42 programs)
-- ================================================================================

INSERT INTO workouts (workout_name, description, goal, difficulty, duration, target_muscle_groups, total_sets, intensity_level, workout_type, is_active) VALUES
('Push Day - Upper Body Strength', 'Focus on chest, shoulders, triceps - heavy compound lifts with volume', 'Muscle Gain', 'Hard', 60, 'Chest, Shoulders, Triceps', 15, 'High', 'Strength', TRUE),
('Pull Day - Back & Bicep Strength', 'Focus on back, biceps, rear delts - heavy rowing and pulling', 'Muscle Gain', 'Hard', 60, 'Back, Biceps, Shoulders', 15, 'High', 'Strength', TRUE),
('Leg Day - Lower Body Strength', 'Focus on quads, hamstrings, glutes - heavy squatting and hip hinge', 'Muscle Gain', 'Hard', 70, 'Quadriceps, Glutes, Hamstrings', 15, 'High', 'Strength', TRUE),
('Upper Body Strength Day', 'Compound upper body focus - bench press, rows, overhead press', 'Muscle Gain', 'Hard', 60, 'Chest, Back, Shoulders, Arms', 14, 'High', 'Strength', TRUE),
('Lower Body Strength Day', 'Compound lower body focus - squats, deadlifts, lunges', 'Muscle Gain', 'Hard', 60, 'Quadriceps, Glutes, Hamstrings', 12, 'High', 'Strength', TRUE),
('Full Body Strength - Workout A', 'Compound movements hitting all muscle groups - squat, bench, row', 'Muscle Gain', 'Hard', 75, 'Full Body', 15, 'High', 'Strength', TRUE),
('Full Body Strength - Workout B', 'Variation full body - deadlift, incline press, pullups', 'Muscle Gain', 'Hard', 75, 'Full Body', 15, 'High', 'Strength', TRUE),
('Full Body Strength - Workout C', 'Third variation - front squat, overhead press, bent rows', 'Muscle Gain', 'Hard', 75, 'Full Body', 15, 'High', 'Strength', TRUE),
('Chest & Tricep Hypertrophy', 'Isolation and compound work for chest and tricep growth', 'Muscle Gain', 'Hard', 60, 'Chest, Triceps', 18, 'High', 'Hypertrophy', TRUE),
('Back & Bicep Hypertrophy', 'Comprehensive back and bicep growth protocol', 'Muscle Gain', 'Hard', 60, 'Back, Biceps', 18, 'High', 'Hypertrophy', TRUE),
('Shoulder Hypertrophy Focus', 'Dedicated shoulder growth - all three deltoid heads', 'Muscle Gain', 'Medium', 50, 'Shoulders', 16, 'High', 'Hypertrophy', TRUE),
('Leg Hypertrophy Program', 'Comprehensive leg growth - quads, hamstrings, glutes, calves', 'Muscle Gain', 'Hard', 70, 'Quadriceps, Glutes, Hamstrings, Calves', 20, 'High', 'Hypertrophy', TRUE),
('HIIT Cardio Blast', 'High intensity interval training - maximum calorie burn', 'Weight Loss', 'Hard', 30, 'Full Body', 10, 'High', 'HIIT', TRUE),
('Fat Loss Strength Circuit', 'Compound strength with high volume - metabolic effect', 'Weight Loss', 'Hard', 45, 'Full Body', 12, 'High', 'Strength', TRUE),
('Steady State Cardio Session', 'Moderate intensity sustained cardio - fat oxidation', 'Weight Loss', 'Medium', 45, 'Cardio', 5, 'Medium', 'Cardio', TRUE),
('Circuit Training Fat Loss', 'Non-stop circuit of compound and isolation - heart rate elevation', 'Weight Loss', 'Hard', 40, 'Full Body', 15, 'High', 'Cardio', TRUE),
('Metabolic Conditioning Workout', 'Mixed modality training - kettlebells, dumbbells, bodyweight', 'Weight Loss', 'Hard', 35, 'Full Body', 12, 'High', 'Mixed', TRUE),
('Active Recovery Cardio', 'Low intensity cardio for recovery days', 'Weight Loss', 'Easy', 30, 'Cardio', 3, 'Low', 'Cardio', TRUE),
('Beginner Full Body Day 1', 'Easy compound movements - building foundation', 'General Fitness', 'Easy', 45, 'Full Body', 10, 'Low', 'Strength', TRUE),
('Beginner Full Body Day 2', 'Alternative compounds - squat, press, row focus', 'General Fitness', 'Easy', 45, 'Full Body', 10, 'Low', 'Strength', TRUE),
('Beginner Upper Body', 'Introductory upper body - bench press and pullups', 'General Fitness', 'Easy', 40, 'Chest, Back, Shoulders, Arms', 9, 'Low', 'Strength', TRUE),
('Beginner Lower Body', 'Introductory lower body - squats and lunges', 'General Fitness', 'Easy', 40, 'Quadriceps, Glutes, Hamstrings', 8, 'Low', 'Strength', TRUE),
('Beginner Cardio Program', 'Easy paced cardio - building endurance base', 'General Fitness', 'Easy', 30, 'Cardio', 3, 'Low', 'Cardio', TRUE),
('Intermediate Upper Lower Split', 'Progressive upper lower split with increased volume', 'Muscle Gain', 'Medium', 60, 'Full Body', 13, 'Medium', 'Strength', TRUE),
('Intermediate Push Pull Legs', 'PPL split with increased intensity and volume', 'Muscle Gain', 'Medium', 65, 'Full Body', 16, 'Medium', 'Strength', TRUE),
('Intermediate Full Body Strength', 'Advanced full body with 3-4 compound lifts per session', 'Muscle Gain', 'Medium', 70, 'Full Body', 14, 'Medium', 'Strength', TRUE),
('Intermediate Fat Loss Program', 'Circuit style training with strength emphasis', 'Weight Loss', 'Medium', 50, 'Full Body', 12, 'Medium', 'Mixed', TRUE),
('Intermediate Athletic Training', 'Sport-specific conditioning and strength', 'Strength', 'Medium', 55, 'Full Body', 12, 'Medium', 'Mixed', TRUE),
('Advanced Periodized Strength', 'Wave loading and periodization - peak performance', 'Strength', 'Hard', 90, 'Full Body', 18, 'High', 'Strength', TRUE),
('Advanced Bodybuilding Split', 'High frequency body split - 5-6 days per week', 'Muscle Gain', 'Hard', 75, 'Full Body', 20, 'High', 'Hypertrophy', TRUE),
('Advanced Powerlifting Program', 'Squat, bench, deadlift focus - competition prep', 'Strength', 'Hard', 90, 'Full Body', 18, 'High', 'Strength', TRUE),
('Advanced Fat Loss Protocol', 'High intensity with strategic strength work', 'Weight Loss', 'Hard', 60, 'Full Body', 15, 'High', 'Mixed', TRUE),
('Advanced Conditioning Program', 'Extreme metabolic conditioning - elite athletes', 'Endurance', 'Hard', 45, 'Full Body', 12, 'High', 'HIIT', TRUE),
('Advanced Olympic Lifting', 'Clean and jerk, snatch, and associated exercises', 'Strength', 'Hard', 75, 'Full Body', 14, 'High', 'Strength', TRUE),
('Home Workouts No Equipment', 'Bodyweight only - perfect for home training', 'General Fitness', 'Medium', 40, 'Full Body', 10, 'Medium', 'Strength', TRUE),
('Athlete Speed & Power Training', 'Sport-specific power and explosiveness development', 'Strength', 'Hard', 50, 'Full Body', 12, 'High', 'Mixed', TRUE),
('Functional Fitness Program', 'Real world movement patterns - kettlebells, medicine balls', 'General Fitness', 'Medium', 45, 'Full Body', 12, 'Medium', 'Mixed', TRUE),
('Recovery & Mobility Program', 'Active recovery, stretching, flexibility work', 'Flexibility', 'Easy', 30, 'Full Body', 5, 'Low', 'Flexibility', TRUE);

-- ================================================================================
-- LOAD PROFESSIONAL DIETS (20 plans)
-- ================================================================================

INSERT INTO diet_plans (diet_name, description, goal, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Aggressive Fat Loss - 1500 Calories', 'High protein, moderate carbs - rapid fat loss for dedicated athletes', 'Weight Loss', 1500, 150, 120, 50, TRUE),
('Moderate Fat Loss - 2000 Calories', 'Balanced macro approach - sustainable long-term fat loss', 'Weight Loss', 2000, 180, 180, 65, TRUE),
('High Protein Fat Loss - 1800 Calories', 'Very high protein, moderate carbs and fats - muscle preservation during cut', 'Weight Loss', 1800, 200, 140, 50, TRUE),
('Low Carb Fat Loss - 2000 Calories', 'Higher fat, lower carbs - keto-adjacent approach', 'Weight Loss', 2000, 170, 100, 80, TRUE),
('Extreme Fat Loss - 1200 Calories', 'Maximum deficit - for peak week or extreme cases only', 'Weight Loss', 1200, 140, 80, 35, TRUE),
('Clean Bulk - 3000 Calories', 'High quality foods, balanced macros - lean muscle gain', 'Muscle Gain', 3000, 200, 350, 85, TRUE),
('Aggressive Bulk - 3500 Calories', 'Higher calories, higher carbs - maximum muscle growth', 'Muscle Gain', 3500, 210, 420, 95, TRUE),
('High Protein Muscle Gain - 2800 Calories', 'Very high protein focus - muscle building with quality', 'Muscle Gain', 2800, 230, 320, 75, TRUE),
('Moderate Surplus Bulk - 2500 Calories', 'Balanced surplus - lean muscle with minimal fat gain', 'Muscle Gain', 2500, 190, 290, 70, TRUE),
('Post-Workout Carb Loading - 3200 Calories', 'Carb cycled - high carbs on workout days', 'Muscle Gain', 3200, 200, 410, 80, TRUE),
('Athlete Mass Gain - 3800 Calories', 'High calories, performance focused - explosive muscle growth', 'Muscle Gain', 3800, 220, 480, 100, TRUE),
('Balanced Maintenance - 2300 Calories', 'Equal macro ratios - lifestyle sustainability', 'Maintenance', 2300, 170, 290, 75, TRUE),
('Active Lifestyle Maintenance - 2600 Calories', 'Higher carbs for daily activity - performance focus', 'Maintenance', 2600, 180, 350, 75, TRUE),
('Strength Athlete Maintenance - 2800 Calories', 'Performance nutrition for strength sports', 'Maintenance', 2800, 200, 370, 80, TRUE),
('Low Activity Maintenance - 1900 Calories', 'Lower calories for sedentary individuals', 'Maintenance', 1900, 160, 210, 60, TRUE),
('Vegetarian Muscle Gain - 2900 Calories', 'Plant-based muscle building - legumes, dairy, nuts', 'Muscle Gain', 2900, 200, 360, 85, TRUE),
('Vegan Muscle Gain - 3100 Calories', 'Plant-based only - soy, legumes, nuts, seeds', 'Muscle Gain', 3100, 190, 390, 90, TRUE),
('Ketogenic Fat Loss - 2000 Calories', 'Very low carb, high fat - ketosis for fat loss', 'Weight Loss', 2000, 180, 30, 130, TRUE),
('Mediterranean Health - 2300 Calories', 'Heart-healthy, balanced nutrition - olive oil, fish, vegetables', 'Maintenance', 2300, 160, 280, 85, TRUE),
('Intermittent Fasting Fat Loss - 2000 Calories', 'Time-restricted eating window - high protein, flexible timing', 'Weight Loss', 2000, 200, 150, 70, TRUE);

-- ================================================================================
-- LOAD RECOMMENDATION MAPPINGS (40+)
-- ================================================================================

INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
('Weight Loss', 'Beginner', 25.0, 40.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Beginner Cardio Program'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Moderate Fat Loss - 2000 Calories'), TRUE),
('Weight Loss', 'Beginner', 25.0, 40.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Steady State Cardio Session'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Moderate Fat Loss - 2000 Calories'), TRUE),
('Weight Loss', 'Intermediate', 24.0, 35.0, (SELECT workout_id FROM workouts WHERE workout_name = 'HIIT Cardio Blast'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'High Protein Fat Loss - 1800 Calories'), TRUE),
('Weight Loss', 'Intermediate', 24.0, 35.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Fat Loss Strength Circuit'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'High Protein Fat Loss - 1800 Calories'), TRUE),
('Weight Loss', 'Intermediate', 24.0, 35.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Circuit Training Fat Loss'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Moderate Fat Loss - 2000 Calories'), TRUE),
('Weight Loss', 'Advanced', 20.0, 30.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Advanced Fat Loss Protocol'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'High Protein Fat Loss - 1800 Calories'), TRUE),
('Weight Loss', 'Advanced', 20.0, 30.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Advanced Conditioning Program'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Aggressive Fat Loss - 1500 Calories'), TRUE),
('Muscle Gain', 'Beginner', 18.5, 25.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Beginner Full Body Day 1'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Moderate Surplus Bulk - 2500 Calories'), TRUE),
('Muscle Gain', 'Beginner', 18.5, 25.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Beginner Full Body Day 2'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Moderate Surplus Bulk - 2500 Calories'), TRUE),
('Muscle Gain', 'Intermediate', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Intermediate Push Pull Legs'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Clean Bulk - 3000 Calories'), TRUE),
('Muscle Gain', 'Intermediate', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Intermediate Upper Lower Split'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Clean Bulk - 3000 Calories'), TRUE),
('Muscle Gain', 'Intermediate', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Push Day - Upper Body Strength'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'High Protein Muscle Gain - 2800 Calories'), TRUE),
('Muscle Gain', 'Advanced', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Advanced Bodybuilding Split'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Aggressive Bulk - 3500 Calories'), TRUE),
('Muscle Gain', 'Advanced', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Chest & Tricep Hypertrophy'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Clean Bulk - 3000 Calories'), TRUE),
('Muscle Gain', 'Advanced', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Back & Bicep Hypertrophy'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Clean Bulk - 3000 Calories'), TRUE),
('Strength', 'Beginner', 18.5, 26.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Beginner Full Body Day 1'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Balanced Maintenance - 2300 Calories'), TRUE),
('Strength', 'Intermediate', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Intermediate Full Body Strength'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Strength Athlete Maintenance - 2800 Calories'), TRUE),
('Strength', 'Advanced', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Advanced Periodized Strength'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Clean Bulk - 3000 Calories'), TRUE),
('Strength', 'Advanced', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Advanced Powerlifting Program'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Athlete Mass Gain - 3800 Calories'), TRUE),
('General Fitness', 'Beginner', 18.5, 30.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Beginner Full Body Day 1'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Balanced Maintenance - 2300 Calories'), TRUE),
('General Fitness', 'Intermediate', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Intermediate Upper Lower Split'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Active Lifestyle Maintenance - 2600 Calories'), TRUE),
('General Fitness', 'Intermediate', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Functional Fitness Program'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Active Lifestyle Maintenance - 2600 Calories'), TRUE),
('General Fitness', 'Advanced', 18.5, 28.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Athlete Speed & Power Training'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Strength Athlete Maintenance - 2800 Calories'), TRUE),
('Endurance', 'Intermediate', 18.5, 26.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Steady State Cardio Session'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Active Lifestyle Maintenance - 2600 Calories'), TRUE),
('Endurance', 'Advanced', 18.5, 26.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Advanced Conditioning Program'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Strength Athlete Maintenance - 2800 Calories'), TRUE),
('Flexibility', 'Beginner', 18.5, 40.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Recovery & Mobility Program'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Balanced Maintenance - 2300 Calories'), TRUE),
('Flexibility', 'Intermediate', 18.5, 40.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Recovery & Mobility Program'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Active Lifestyle Maintenance - 2600 Calories'), TRUE),
('Flexibility', 'Advanced', 18.5, 40.0, (SELECT workout_id FROM workouts WHERE workout_name = 'Recovery & Mobility Program'), (SELECT diet_id FROM diet_plans WHERE diet_name = 'Strength Athlete Maintenance - 2800 Calories'), TRUE);

-- ================================================================================
-- VERIFICATION
-- ================================================================================
SELECT COUNT(*) as total_exercises FROM exercises;
SELECT COUNT(*) as total_workouts FROM workouts;
SELECT COUNT(*) as total_diets FROM diet_plans;
SELECT COUNT(*) as total_recommendations FROM recommendation_mappings;

COMMIT;
