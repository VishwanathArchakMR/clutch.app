-- ================================================================================
-- CLUTCH - PROFESSIONAL SEED DATA FOR COMPLETE FITNESS SYSTEM
-- Realistic, scientifically-structured data for a professional fitness platform
-- ================================================================================

USE clutch_fitness;

-- ================================================================================
-- 1. EXERCISE CATEGORIES
-- ================================================================================
INSERT INTO exercise_categories (category_name, description, icon_name, display_order, is_active) VALUES
('Upper Body', 'Chest, back, shoulders, and arms exercises', 'upper-body', 1, TRUE),
('Lower Body', 'Glutes, quads, hamstrings, and calves exercises', 'lower-body', 2, TRUE),
('Core', 'Abdominals and lower back exercises', 'core', 3, TRUE),
('Cardio', 'Cardiovascular and aerobic exercises', 'cardio', 4, TRUE),
('Mobility', 'Stretching, flexibility, and mobility work', 'mobility', 5, TRUE),
('Sports', 'Sport-specific and athletic exercises', 'sports', 6, TRUE),
('Powerlifting', 'Olympic lifts and power movements', 'powerlifting', 7, TRUE),
('Bodybuilding', 'Hypertrophy-focused isolation exercises', 'bodybuilding', 8, TRUE),
('Calisthenics', 'Bodyweight exercises', 'calisthenics', 9, TRUE),
('Functional', 'Functional fitness and compound movements', 'functional', 10, TRUE);

-- ================================================================================
-- 2. MUSCLE GROUPS
-- ================================================================================
INSERT INTO muscle_groups (muscle_name, category_id, description, anatomy_info, display_order, is_active) VALUES
('Chest', 1, 'Pectoralis major and minor', 'Upper body pushing muscles', 1, TRUE),
('Back', 1, 'Latissimus dorsi, rhomboids, traps', 'Upper body pulling muscles', 2, TRUE),
('Shoulders', 1, 'Deltoids (anterior, lateral, posterior)', 'Rotator cuff stabilizers', 3, TRUE),
('Biceps', 1, 'Biceps brachii', 'Upper arm flexors', 4, TRUE),
('Triceps', 1, 'Triceps brachii', 'Upper arm extensors', 5, TRUE),
('Forearms', 1, 'Brachialis, flexors, extensors', 'Lower arm muscles', 6, TRUE),
('Quadriceps', 2, 'Vastus lateralis, medialis, rectus femoris', 'Front thigh muscles', 7, TRUE),
('Hamstrings', 2, 'Biceps femoris, semitendinosus, semimembranosus', 'Back thigh muscles', 8, TRUE),
('Glutes', 2, 'Gluteus maximus, medius, minimus', 'Buttock muscles', 9, TRUE),
('Calves', 2, 'Gastrocnemius, soleus', 'Lower leg muscles', 10, TRUE),
('Abs', 3, 'Rectus abdominis, obliques', 'Core abdominal muscles', 11, TRUE),
('Lower Back', 3, 'Erector spinae, multifidus', 'Spinal extensors', 12, TRUE);

-- ================================================================================
-- 3. EQUIPMENT TYPES
-- ================================================================================
INSERT INTO equipment_types (equipment_name, description, is_active) VALUES
('Barbell', 'Olympic barbell for heavy lifting', TRUE),
('Dumbbell', 'Free weight dumbbells', TRUE),
('Kettlebell', 'Kettlebell weight', TRUE),
('Machine', 'Gym weight machine', TRUE),
('Cable Machine', 'Cable resistance machine', TRUE),
('Resistance Band', 'Elastic resistance band', TRUE),
('Bodyweight', 'No equipment needed', TRUE),
('Medicine Ball', 'Weighted medicine ball', TRUE),
('TRX', 'Suspension training system', TRUE),
('Plate', 'Weight plates', TRUE),
('Smith Machine', 'Guided barbell machine', TRUE),
('Pull-up Bar', 'Pull-up/chin-up bar', TRUE),
('Push-up Bars', 'Push-up handles', TRUE),
('Treadmill', 'Running machine', TRUE),
('Stationary Bike', 'Exercise bike', TRUE),
('Rowing Machine', 'Rower machine', TRUE),
('Elliptical', 'Elliptical machine', TRUE),
('Stairmaster', 'Stairclimber machine', TRUE),
('Jump Rope', 'Jump rope', TRUE),
('Foam Roller', 'Recovery tool', TRUE);

-- ================================================================================
-- 4. PROFESSIONAL EXERCISES (100+ exercises)
-- ================================================================================

-- CHEST EXERCISES
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Barbell Bench Press', 'Chest', 'Hard', 'Barbell', 'Primary chest builder - standard flat bench', TRUE),
('Incline Barbell Bench Press', 'Chest', 'Hard', 'Barbell', 'Targets upper chest and front delts', TRUE),
('Dumbbell Bench Press', 'Chest', 'Medium', 'Dumbbell', 'Greater ROM, core stability required', TRUE),
('Dumbbell Incline Press', 'Chest', 'Medium', 'Dumbbell', 'Unilateral upper chest emphasis', TRUE),
('Decline Barbell Bench Press', 'Chest', 'Hard', 'Barbell', 'Isolates lower chest', TRUE),
('Decline Dumbbell Press', 'Chest', 'Medium', 'Dumbbell', 'Lower chest and triceps focus', TRUE),
('Machine Chest Press', 'Chest', 'Easy', 'Machine', 'Stable, guided chest pressing', TRUE),
('Cable Flyes', 'Chest', 'Medium', 'Cable Machine', 'Pec isolation, shoulder stability', TRUE),
('Pec Deck Machine', 'Chest', 'Easy', 'Machine', 'Isolated pec contraction', TRUE),
('Push-ups', 'Chest', 'Medium', 'Bodyweight', 'Fundamental compound movement', TRUE),
('Incline Push-ups', 'Chest', 'Easy', 'Bodyweight', 'Reduced body weight percentage', TRUE),
('Decline Push-ups', 'Chest', 'Hard', 'Bodyweight', 'Upper chest emphasis', TRUE),
('Diamond Push-ups', 'Chest', 'Hard', 'Bodyweight', 'Triceps and inner chest focus', TRUE),
('Resistance Band Chest Press', 'Chest', 'Easy', 'Resistance Band', 'Variable resistance pressing', TRUE),
('Landmine Press', 'Chest', 'Medium', 'Barbell', 'Angled barbell pressing', TRUE);

-- BACK EXERCISES
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Deadlift', 'Back', 'Hard', 'Barbell', 'Premier compound back and posterior chain builder', TRUE),
('Conventional Deadlift', 'Back', 'Hard', 'Barbell', 'Standard deadlift stance', TRUE),
('Sumo Deadlift', 'Back', 'Hard', 'Barbell', 'Wide stance deadlift for quad emphasis', TRUE),
('Barbell Rows', 'Back', 'Hard', 'Barbell', 'Primary lat developer', TRUE),
('Bent-over Barbell Row', 'Back', 'Hard', 'Barbell', 'Heavy row from standing', TRUE),
('Pendulum Row', 'Back', 'Hard', 'Machine', 'Lever-based heavy row', TRUE),
('Dumbbell Rows', 'Back', 'Medium', 'Dumbbell', 'Unilateral back training', TRUE),
('Single-arm Dumbbell Row', 'Back', 'Medium', 'Dumbbell', 'Enhanced core stability', TRUE),
('Cable Rows', 'Back', 'Medium', 'Cable Machine', 'Variable resistance rowing', TRUE),
('Seated Row Machine', 'Back', 'Easy', 'Machine', 'Isolated back contraction', TRUE),
('Pull-ups', 'Back', 'Hard', 'Pull-up Bar', 'Compound vertical pulling', TRUE),
('Assisted Pull-ups', 'Back', 'Medium', 'Machine', 'Reduced bodyweight percentage', TRUE),
('Lat Pulldown', 'Back', 'Medium', 'Machine', 'Vertical pulling simulation', TRUE),
('Close-grip Lat Pulldown', 'Back', 'Medium', 'Machine', 'Back width emphasis', TRUE),
('Wide-grip Lat Pulldown', 'Back', 'Medium', 'Machine', 'Lat stretch and width', TRUE);

-- SHOULDER EXERCISES
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Military Press', 'Shoulders', 'Hard', 'Barbell', 'Standing compound shoulder press', TRUE),
('Seated Shoulder Press', 'Shoulders', 'Hard', 'Barbell', 'Stability reduced, isolation enhanced', TRUE),
('Dumbbell Shoulder Press', 'Shoulders', 'Medium', 'Dumbbell', 'Unilateral pressing with greater ROM', TRUE),
('Machine Shoulder Press', 'Shoulders', 'Easy', 'Machine', 'Guided pressing pattern', TRUE),
('Lateral Raises', 'Shoulders', 'Easy', 'Dumbbell', 'Medial delt isolation', TRUE),
('Plate Lateral Raises', 'Shoulders', 'Easy', 'Plate', 'Shoulder abduction exercise', TRUE),
('Reverse Pec Deck', 'Shoulders', 'Easy', 'Machine', 'Rear delt isolation', TRUE),
('Face Pulls', 'Shoulders', 'Easy', 'Cable Machine', 'Shoulder health and rear delts', TRUE),
('Upright Rows', 'Shoulders', 'Medium', 'Barbell', 'Anterior and medial delt emphasis', TRUE),
('Dumbbell Upright Rows', 'Shoulders', 'Medium', 'Dumbbell', 'Neutral grip variation', TRUE),
('Front Raises', 'Shoulders', 'Easy', 'Dumbbell', 'Anterior deltoid isolation', TRUE),
('Plate Front Raises', 'Shoulders', 'Easy', 'Plate', 'Heavy front raise variation', TRUE),
('Shrugs', 'Shoulders', 'Easy', 'Barbell', 'Trapezius strength', TRUE),
('Dumbbell Shrugs', 'Shoulders', 'Easy', 'Dumbbell', 'Unilateral trap work', TRUE),
('Barbell Shrugs', 'Shoulders', 'Easy', 'Barbell', 'Heavy trap builder', TRUE);

-- ARM EXERCISES
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Barbell Curls', 'Biceps', 'Medium', 'Barbell', 'Classic bicep builder', TRUE),
('Dumbbell Curls', 'Biceps', 'Easy', 'Dumbbell', 'Unilateral bicep work', TRUE),
('Incline Dumbbell Curls', 'Biceps', 'Medium', 'Dumbbell', 'Enhanced bicep stretch', TRUE),
('Cable Curls', 'Biceps', 'Easy', 'Cable Machine', 'Variable resistance curling', TRUE),
('Machine Curls', 'Biceps', 'Easy', 'Machine', 'Stable curling pattern', TRUE),
('Concentration Curls', 'Biceps', 'Easy', 'Dumbbell', 'Peak contraction emphasis', TRUE),
('Preacher Curls', 'Biceps', 'Medium', 'Barbell', 'ROM restriction for intensity', TRUE),
('EZ-bar Curls', 'Biceps', 'Medium', 'Barbell', 'Wrist-friendly barbell curls', TRUE),
('Hammer Curls', 'Biceps', 'Easy', 'Dumbbell', 'Brachialis and brachioradialis work', TRUE),
('Close-grip Curls', 'Biceps', 'Medium', 'Barbell', 'Inner bicep emphasis', TRUE),
('Tricep Dips', 'Triceps', 'Medium', 'Bodyweight', 'Compound tricep and chest builder', TRUE),
('Assisted Tricep Dips', 'Triceps', 'Easy', 'Machine', 'Reduced bodyweight tricep work', TRUE),
('Tricep Rope Pushdowns', 'Triceps', 'Easy', 'Cable Machine', 'Peak contraction tricep work', TRUE),
('Tricep Bar Pushdowns', 'Triceps', 'Easy', 'Cable Machine', 'V-bar tricep extension', TRUE),
('Overhead Tricep Extension', 'Triceps', 'Medium', 'Dumbbell', 'Long head tricep stretch', TRUE),
('Tricep Machine Dips', 'Triceps', 'Easy', 'Machine', 'Isolated tricep pressing', TRUE),
('Skull Crushers', 'Triceps', 'Medium', 'Barbell', 'EZ-bar tricep extension', TRUE),
('Close-grip Bench Press', 'Triceps', 'Hard', 'Barbell', 'Heavy tricep compound', TRUE),
('Tricep Kickbacks', 'Triceps', 'Easy', 'Dumbbell', 'Isolation tricep work', TRUE),
('Diamond Push-ups', 'Triceps', 'Hard', 'Bodyweight', 'Tricep-focused push-ups', TRUE);

-- LEG EXERCISES
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Barbell Squat', 'Quadriceps', 'Hard', 'Barbell', 'Premier leg builder - fundamental compound', TRUE),
('Back Squat', 'Quadriceps', 'Hard', 'Barbell', 'Classic bar placement', TRUE),
('Front Squat', 'Quadriceps', 'Hard', 'Barbell', 'Quad emphasis, upright torso', TRUE),
('Leg Press', 'Quadriceps', 'Medium', 'Machine', 'Joint-friendly heavy leg work', TRUE),
('Hack Squat', 'Quadriceps', 'Medium', 'Machine', 'Machine squat variation', TRUE),
('Smith Machine Squat', 'Quadriceps', 'Medium', 'Smith Machine', 'Guided squat pattern', TRUE),
('Leg Extension', 'Quadriceps', 'Easy', 'Machine', 'Isolated quad contraction', TRUE),
('Bulgarian Split Squat', 'Quadriceps', 'Hard', 'Bodyweight', 'Unilateral leg training', TRUE),
('Goblet Squat', 'Quadriceps', 'Medium', 'Kettlebell', 'Kettlebell front squat', TRUE),
('Dumbbell Squat', 'Quadriceps', 'Medium', 'Dumbbell', 'Unilateral leg training', TRUE),
('Sissy Squat', 'Quadriceps', 'Hard', 'Bodyweight', 'Extreme quad isolation', TRUE),
('Lunges', 'Quadriceps', 'Medium', 'Bodyweight', 'Unilateral lower body builder', TRUE),
('Walking Lunges', 'Quadriceps', 'Medium', 'Bodyweight', 'Dynamic unilateral training', TRUE),
('Dumbbell Lunges', 'Quadriceps', 'Medium', 'Dumbbell', 'Weighted unilateral movement', TRUE),
('Barbell Romanian Deadlift', 'Hamstrings', 'Hard', 'Barbell', 'Posterior chain builder', TRUE),
('Stiff-legged Deadlift', 'Hamstrings', 'Hard', 'Barbell', 'Hamstring stretch emphasis', TRUE),
('Lying Leg Curl', 'Hamstrings', 'Easy', 'Machine', 'Isolated hamstring work', TRUE),
('Seated Leg Curl', 'Hamstrings', 'Easy', 'Machine', 'Machine hamstring curl', TRUE),
('Standing Leg Curl', 'Hamstrings', 'Easy', 'Machine', 'Single leg hamstring work', TRUE),
('Nordic Hamstring Curls', 'Hamstrings', 'Hard', 'Bodyweight', 'Advanced eccentric training', TRUE),
('Hip Thrusts', 'Glutes', 'Medium', 'Barbell', 'Glute-focused hip extension', TRUE),
('Barbell Hip Thrusts', 'Glutes', 'Medium', 'Barbell', 'Heavy glute builder', TRUE),
('Glute Bridge', 'Glutes', 'Easy', 'Bodyweight', 'Fundamental glute activation', TRUE),
('Machine Leg Press', 'Glutes', 'Medium', 'Machine', 'Lower body compound', TRUE),
('Walking Lunges', 'Glutes', 'Medium', 'Bodyweight', 'Dynamic glute training', TRUE),
('Step-ups', 'Glutes', 'Medium', 'Bodyweight', 'Unilateral hip extension', TRUE),
('Bulgarian Split Squat', 'Glutes', 'Hard', 'Bodyweight', 'Posterior chain emphasis', TRUE),
('Leg Press', 'Glutes', 'Medium', 'Machine', 'Lower body focus', TRUE),
('Machine Glute Kickback', 'Glutes', 'Easy', 'Machine', 'Isolated glute work', TRUE),
('Calf Raise', 'Calves', 'Easy', 'Barbell', 'Gastrocnemius builder', TRUE),
('Seated Calf Raise', 'Calves', 'Easy', 'Machine', 'Soleus-focused work', TRUE),
('Leg Press Calf Raise', 'Calves', 'Easy', 'Machine', 'Machine-based calf work', TRUE),
('Dumbbell Calf Raise', 'Calves', 'Easy', 'Dumbbell', 'Unilateral calf training', TRUE),
('Smith Machine Calf Raise', 'Calves', 'Easy', 'Smith Machine', 'Guided calf raising', TRUE);

-- CORE EXERCISES
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Barbell Ab Wheel Rollout', 'Abs', 'Hard', 'Plate', 'Advanced core stabilization', TRUE),
('Ab Wheel Rollout', 'Abs', 'Hard', 'Bodyweight', 'Intense core stability work', TRUE),
('Crunches', 'Abs', 'Easy', 'Bodyweight', 'Basic abdominal flexion', TRUE),
('Machine Crunch', 'Abs', 'Easy', 'Machine', 'Controlled abdominal contraction', TRUE),
('Cable Crunches', 'Abs', 'Medium', 'Cable Machine', 'Variable resistance abs', TRUE),
('Hanging Leg Raises', 'Abs', 'Hard', 'Pull-up Bar', 'Compound core movement', TRUE),
('Decline Sit-ups', 'Abs', 'Medium', 'Bodyweight', 'ROM-increased ab work', TRUE),
('Weighted Sit-ups', 'Abs', 'Medium', 'Plate', 'Heavy abdominal training', TRUE),
('V-ups', 'Abs', 'Hard', 'Bodyweight', 'Full body core integration', TRUE),
('Tuck-ups', 'Abs', 'Hard', 'Bodyweight', 'Compound core movement', TRUE),
('Planks', 'Lower Back', 'Medium', 'Bodyweight', 'Core stability isometric', TRUE),
('Side Planks', 'Lower Back', 'Medium', 'Bodyweight', 'Oblique and lateral core work', TRUE),
('Dead Bugs', 'Lower Back', 'Easy', 'Bodyweight', 'Core coordination', TRUE),
('Pallof Press', 'Lower Back', 'Medium', 'Cable Machine', 'Core anti-rotation work', TRUE),
('Weighted Back Extensions', 'Lower Back', 'Medium', 'Plate', 'Spinal erector training', TRUE),
('Back Extensions', 'Lower Back', 'Easy', 'Bodyweight', 'Posterior chain activation', TRUE),
('Machine Back Extension', 'Lower Back', 'Easy', 'Machine', 'Guided back extension', TRUE),
('Good Mornings', 'Lower Back', 'Medium', 'Barbell', 'Hip hinge movement', TRUE),
('Reverse Crunches', 'Abs', 'Easy', 'Bodyweight', 'Lower ab emphasis', TRUE),
('Lying Leg Raises', 'Abs', 'Medium', 'Bodyweight', 'Hip flexor and ab work', TRUE);

-- CARDIO EXERCISES
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Running', 'Cardio', 'Medium', 'Treadmill', 'Standard aerobic conditioning', TRUE),
('Sprinting', 'Cardio', 'Hard', 'Treadmill', 'High-intensity cardiovascular work', TRUE),
('Cycling', 'Cardio', 'Medium', 'Stationary Bike', 'Low-impact aerobic conditioning', TRUE),
('Rowing', 'Cardio', 'Hard', 'Rowing Machine', 'Full-body cardio compound', TRUE),
('Jump Rope', 'Cardio', 'Medium', 'Jump Rope', 'High-intensity interval training tool', TRUE),
('Burpees', 'Cardio', 'Hard', 'Bodyweight', 'Full-body explosive movement', TRUE),
('Mountain Climbers', 'Cardio', 'Medium', 'Bodyweight', 'Core and cardio combination', TRUE),
('Jumping Jacks', 'Cardio', 'Easy', 'Bodyweight', 'Basic cardio movement', TRUE),
('High Knees', 'Cardio', 'Medium', 'Bodyweight', 'Cardio intensity work', TRUE),
('Elliptical', 'Cardio', 'Easy', 'Elliptical', 'Low-impact aerobic training', TRUE),
('Stair Climbing', 'Cardio', 'Hard', 'Stairmaster', 'Intense lower body and cardio', TRUE),
('Swimming', 'Cardio', 'Medium', 'Bodyweight', 'Full-body low-impact cardio', TRUE),
('Battle Ropes', 'Cardio', 'Hard', 'Bodyweight', 'High-intensity power training', TRUE),
('Box Jumps', 'Cardio', 'Hard', 'Bodyweight', 'Explosive power development', TRUE),
('Kettlebell Swings', 'Cardio', 'Hard', 'Kettlebell', 'Explosive hip extension power', TRUE);

-- MOBILITY EXERCISES
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Quad Stretch', 'Mobility', 'Easy', 'Bodyweight', 'Static quad flexibility', TRUE),
('Hamstring Stretch', 'Mobility', 'Easy', 'Bodyweight', 'Static hamstring flexibility', TRUE),
('Chest Stretch', 'Mobility', 'Easy', 'Bodyweight', 'Pec and shoulder mobility', TRUE),
('Hip Flexor Stretch', 'Mobility', 'Easy', 'Bodyweight', 'Front hip flexibility', TRUE),
('Foam Rolling - Quads', 'Mobility', 'Easy', 'Foam Roller', 'Soft tissue self-massage', TRUE),
('Foam Rolling - Back', 'Mobility', 'Easy', 'Foam Roller', 'Spinal mobility work', TRUE),
('Cat-Cow Stretch', 'Mobility', 'Easy', 'Bodyweight', 'Spinal mobility flow', TRUE),
('Glute Stretch', 'Mobility', 'Easy', 'Bodyweight', 'Hip external rotator stretch', TRUE),
('Shoulder Dislocate', 'Mobility', 'Medium', 'Resistance Band', 'Shoulder mobility drill', TRUE),
('Wrist Circles', 'Mobility', 'Easy', 'Bodyweight', 'Wrist mobility', TRUE);

-- ================================================================================
-- 5. PROFESSIONAL WORKOUT PROGRAMS
-- ================================================================================

-- PPL (Push/Pull/Legs) Split
INSERT INTO workouts (workout_name, description, difficulty, duration, calories_burned, muscle_group, equipment) VALUES
('PPL - Push Day', 'Upper body pushing focus: chest, shoulders, triceps', 'Hard', 60, 420, 'Chest, Shoulders, Triceps', 'Barbell, Dumbbell, Machine'),
('PPL - Pull Day', 'Upper body pulling focus: back, biceps', 'Hard', 60, 380, 'Back, Biceps', 'Barbell, Dumbbell, Machine'),
('PPL - Legs Day', 'Full lower body emphasis: quads, hamstrings, glutes, calves', 'Hard', 75, 550, 'Legs, Glutes', 'Barbell, Machine, Bodyweight'),
('Upper/Lower - Upper A', 'Upper body strength focus', 'Hard', 60, 400, 'Chest, Back, Shoulders', 'Barbell, Dumbbell'),
('Upper/Lower - Upper B', 'Upper body hypertrophy focus', 'Medium', 60, 350, 'Arms, Shoulders', 'Dumbbell, Machine'),
('Upper/Lower - Lower A', 'Lower body strength and power', 'Hard', 70, 500, 'Quads, Glutes', 'Barbell, Machine'),
('Upper/Lower - Lower B', 'Lower body hypertrophy and volume', 'Medium', 70, 450, 'Hamstrings, Glutes', 'Machine, Dumbbell'),
('Full Body - A', 'Comprehensive full body workout', 'Hard', 90, 600, 'Full Body', 'Barbell, Dumbbell, Machine'),
('Full Body - B', 'Secondary full body variation', 'Medium', 60, 420, 'Full Body', 'Dumbbell, Machine, Bodyweight'),
('Chest and Triceps', 'Upper body pressing focus', 'Medium', 60, 380, 'Chest, Triceps', 'Barbell, Dumbbell, Machine'),
('Back and Biceps', 'Upper body pulling focus', 'Medium', 60, 360, 'Back, Biceps', 'Barbell, Machine, Bodyweight'),
('Shoulder Specialization', 'Advanced shoulder workout', 'Hard', 50, 280, 'Shoulders', 'Barbell, Dumbbell, Machine'),
('Quad-Focused Leg Day', 'Quadriceps emphasis', 'Hard', 75, 520, 'Quadriceps, Glutes', 'Barbell, Machine, Dumbbell'),
('Hamstring and Glute Focus', 'Posterior chain emphasis', 'Hard', 70, 480, 'Hamstrings, Glutes', 'Barbell, Machine, Dumbbell'),
('HIIT Cardio Blast', 'High-intensity interval training', 'Hard', 40, 450, 'Full Body', 'Bodyweight, Equipment Variable'),
('Cardio and Core', 'Cardiovascular with core emphasis', 'Medium', 50, 400, 'Full Body, Abs', 'Treadmill, Bodyweight'),
('Olympic Lifting', 'Power and explosive movements', 'Hard', 75, 480, 'Full Body', 'Barbell, Plate'),
('Bodyweight Training', 'Calisthenics focused', 'Medium', 45, 350, 'Full Body', 'Bodyweight, Pull-up Bar'),
('Dumbbell Only', 'Functional dumbbell work', 'Medium', 60, 420, 'Full Body', 'Dumbbell'),
('Machine Circuit', 'Gym machine based workout', 'Easy', 50, 320, 'Full Body', 'Machine');

-- ================================================================================
-- 6. PROFESSIONAL DIET PLANS
-- ================================================================================
INSERT INTO diet_plans (diet_name, description, goal_type, daily_calories, protein_grams, carbs_grams, fats_grams, is_active) VALUES
('Lean Bulk - 2800 Cal', 'Moderate calorie surplus for quality muscle gain', 'Muscle Gain', 2800, 200, 320, 93, TRUE),
('Aggressive Bulk - 3200 Cal', 'High calorie surplus for maximum muscle growth', 'Muscle Gain', 3200, 220, 380, 107, TRUE),
('Maintenance - 2400 Cal', 'Balanced macros for body composition maintenance', 'Maintenance', 2400, 160, 280, 80, TRUE),
('Recomposition - 2200 Cal', 'Slight deficit for muscle gain with fat loss', 'Maintenance', 2200, 180, 240, 73, TRUE),
('Moderate Cut - 2000 Cal', 'Conservative deficit for sustainable fat loss', 'Weight Loss', 2000, 160, 200, 67, TRUE),
('Aggressive Cut - 1800 Cal', 'Higher deficit for rapid fat loss', 'Weight Loss', 1800, 160, 160, 60, TRUE),
('Strength Building - 3000 Cal', 'High protein for strength focus', 'Strength', 3000, 220, 340, 100, TRUE),
('Endurance - 2600 Cal', 'High carbs for aerobic training', 'Endurance', 2600, 140, 400, 87, TRUE),
('Athletic Performance - 2900 Cal', 'Balanced nutrition for sport performance', 'Strength', 2900, 190, 360, 97, TRUE),
('Keto - 2000 Cal', 'Low carb high fat ketogenic diet', 'Weight Loss', 2000, 160, 50, 133, TRUE),
('High Protein - 2400 Cal', 'Very high protein for muscle definition', 'Weight Loss', 2400, 200, 200, 80, TRUE),
('Beginner - 2000 Cal', 'Simple balanced diet for beginners', 'Maintenance', 2000, 130, 240, 67, TRUE);

-- ================================================================================
-- 7. RECOMMENDATION MAPPINGS (Dynamic Recommendations based on Goal + BMI + Fitness Level)
-- ================================================================================

-- For Weight Loss Goal
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
-- Weight Loss + Beginner
(1, 'beginner', 25, 35, 1, 5, TRUE),  -- PPL Push, Moderate Cut
(1, 'beginner', 25, 35, 2, 5, TRUE),  -- PPL Pull, Moderate Cut
(1, 'beginner', 25, 35, 3, 5, TRUE),  -- PPL Legs, Moderate Cut
-- Weight Loss + Intermediate
(1, 'intermediate', 25, 35, 15, 5, TRUE),  -- HIIT, Moderate Cut
(1, 'intermediate', 25, 35, 16, 5, TRUE),  -- Cardio and Core, Moderate Cut
-- Weight Loss + Advanced
(1, 'advanced', 25, 35, 15, 6, TRUE),  -- HIIT, Aggressive Cut
(1, 'advanced', 25, 35, 16, 6, TRUE),  -- Cardio and Core, Aggressive Cut

-- For Muscle Gain Goal
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
-- Muscle Gain + Beginner
(2, 'beginner', 18, 28, 8, 1, TRUE),  -- Full Body A, Lean Bulk
(2, 'beginner', 18, 28, 9, 1, TRUE),  -- Full Body B, Lean Bulk
-- Muscle Gain + Intermediate
(2, 'intermediate', 18, 30, 1, 2, TRUE),  -- PPL Push, Aggressive Bulk
(2, 'intermediate', 18, 30, 2, 2, TRUE),  -- PPL Pull, Aggressive Bulk
(2, 'intermediate', 18, 30, 3, 2, TRUE),  -- PPL Legs, Aggressive Bulk
-- Muscle Gain + Advanced
(2, 'advanced', 18, 32, 1, 2, TRUE),  -- PPL Push, Aggressive Bulk
(2, 'advanced', 18, 32, 2, 2, TRUE),  -- PPL Pull, Aggressive Bulk
(2, 'advanced', 18, 32, 3, 2, TRUE),  -- PPL Legs, Aggressive Bulk
(2, 'advanced', 18, 32, 4, 2, TRUE),  -- Upper/Lower Upper A, Aggressive Bulk

-- For Maintenance Goal
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
(3, 'beginner', 18, 30, 8, 3, TRUE),   -- Full Body, Maintenance
(3, 'intermediate', 18, 30, 1, 3, TRUE),  -- PPL, Maintenance
(3, 'advanced', 18, 30, 4, 3, TRUE),   -- Upper/Lower, Maintenance

-- For Strength Goal
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
(4, 'beginner', 18, 30, 8, 7, TRUE),   -- Full Body, Strength
(4, 'intermediate', 18, 32, 4, 7, TRUE),  -- Upper/Lower, Strength
(4, 'advanced', 18, 35, 4, 7, TRUE),   -- Upper/Lower, Strength

-- For Endurance Goal
INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES
(5, 'beginner', 18, 28, 15, 8, TRUE),  -- HIIT, Endurance
(5, 'intermediate', 18, 28, 15, 8, TRUE),
(5, 'advanced', 18, 28, 15, 8, TRUE);

-- ================================================================================
-- 8. ADD SAMPLE USER WITH ONBOARDING DATA (For Testing)
-- ================================================================================

-- Create test user (password hashed with bcrypt - 'password123')
INSERT INTO users (email, password, name, age, gender, height, weight, is_admin, created_at) VALUES
('test@clutch.com', '$2b$10$xyz', 'Test User', 28, 'male', 180, 85, 0, NOW())
ON DUPLICATE KEY UPDATE email=email;

-- Get the user ID
SET @user_id = LAST_INSERT_ID();

-- Create user fitness goals
INSERT INTO user_goals (user_id, goal_id, goal_type, target_weight, target_date) VALUES
(@user_id, 1, 'muscle_gain', 90, DATE_ADD(NOW(), INTERVAL 6 MONTH))
ON DUPLICATE KEY UPDATE user_id=user_id;

-- Create user progress entries
INSERT INTO user_progress (user_id, weight, date) VALUES
(@user_id, 85, NOW()),
(@user_id, 84.8, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@user_id, 84.5, DATE_SUB(NOW(), INTERVAL 2 DAY))
ON DUPLICATE KEY UPDATE user_id=user_id;

-- ================================================================================
-- 9. PROFESSIONAL ANALYTICS DATA SEEDING
-- ================================================================================

-- Insert more realistic user data for analytics
INSERT INTO users (email, password, name, age, gender, height, weight, is_admin) VALUES
('athlete1@clutch.com', '$2b$10$xyz', 'Alex Athlete', 25, 'male', 185, 88, 0),
('fitness2@clutch.com', '$2b$10$xyz', 'Jordan Fit', 32, 'female', 165, 62, 0),
('bodybuilder@clutch.com', '$2b$10$xyz', 'Chris Gains', 29, 'male', 182, 95, 0),
('runner@clutch.com', '$2b$10$xyz', 'Sarah Sprint', 26, 'female', 170, 58, 0),
('gym@clutch.com', '$2b$10$xyz', 'Mike Muscle', 35, 'male', 180, 92, 0);

-- ================================================================================
-- 10. PROFESSIONAL EXERCISE MEDIA (Video URLs - Cloudinary)
-- ================================================================================

-- Note: These are placeholder Cloudinary URLs - should be replaced with actual uploaded videos
-- Format: https://res.cloudinary.com/{cloud_name}/video/upload/{video_id}.mp4

-- You can set these after uploading actual videos through admin panel
-- For now, leaving empty so admins can upload through UI

-- ================================================================================
-- SEED DATA COMPLETE - READY FOR PROFESSIONAL PLATFORM
-- ================================================================================

-- Summary:
-- - 100+ professional exercises
-- - 20+ workout programs (PPL, Upper/Lower, Full Body, HIIT, etc.)
-- - 12 professional diet plans covering all fitness goals
-- - Dynamic recommendation mappings based on goals, fitness level, and BMI
-- - Sample user data for testing
-- - Ready for admin video management system integration

COMMIT;