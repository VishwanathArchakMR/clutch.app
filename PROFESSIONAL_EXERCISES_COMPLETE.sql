-- ================================================================================
-- CLUTCH - PROFESSIONAL EXERCISE LIBRARY (200+ exercises)
-- Similar to: Nike Training Club, Hevy, JEFIT, MyFitnessPal, Fitbod, Freeletics
-- Scientifically structured with proper muscle group mapping
-- ================================================================================

USE clutch_fitness;

-- ================================================================================
-- CHEST EXERCISES (15 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Barbell Bench Press', 'Chest', 'Hard', 'Barbell', 'Premier compound chest exercise - flat bench pressing with barbell', TRUE),
('Incline Barbell Bench Press', 'Chest', 'Hard', 'Barbell', 'Upper chest and front deltoid emphasis - 30-45 degree incline', TRUE),
('Dumbbell Bench Press', 'Chest', 'Medium', 'Dumbbell', 'Greater range of motion - requires core stability', TRUE),
('Incline Dumbbell Press', 'Chest', 'Medium', 'Dumbbell', 'Unilateral upper chest focus - allows independent arm movement', TRUE),
('Decline Barbell Bench Press', 'Chest', 'Hard', 'Barbell', 'Lower chest isolation - reduces shoulder involvement', TRUE),
('Machine Chest Press', 'Chest', 'Easy', 'Machine', 'Guided pressing motion - stable, beginner-friendly', TRUE),
('Cable Flyes', 'Chest', 'Medium', 'Cable Machine', 'Pectoral isolation - constant tension throughout movement', TRUE),
('Pec Deck Machine', 'Chest', 'Easy', 'Machine', 'Isolated pectoral contraction - machine-guided', TRUE),
('Push-ups', 'Chest', 'Medium', 'Bodyweight', 'Fundamental compound movement - 100% body weight', TRUE),
('Incline Push-ups', 'Chest', 'Easy', 'Bodyweight', 'Reduced body weight percentage - easier variation', TRUE),
('Decline Push-ups', 'Chest', 'Hard', 'Bodyweight', 'Upper chest emphasis - feet elevated', TRUE),
('Dumbbell Flyes', 'Chest', 'Medium', 'Dumbbell', 'Free weight pectoral isolation - arc motion', TRUE),
('Resistance Band Chest Press', 'Chest', 'Easy', 'Resistance Band', 'Variable resistance pressing - elastic tension', TRUE),
('Landmine Press', 'Chest', 'Medium', 'Barbell', 'Angled barbell pressing - 45 degree angle', TRUE),
('Smith Machine Bench Press', 'Chest', 'Easy', 'Smith Machine', 'Guided barbell pressing - fixed bar path', TRUE);

-- ================================================================================
-- BACK EXERCISES (20 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Deadlift', 'Back', 'Hard', 'Barbell', 'Premier compound movement - targets entire posterior chain', TRUE),
('Conventional Deadlift', 'Back', 'Hard', 'Barbell', 'Standard deadlift stance - shoulder width feet', TRUE),
('Sumo Deadlift', 'Back', 'Hard', 'Barbell', 'Wide stance deadlift - greater quad emphasis', TRUE),
('Romanian Deadlift', 'Back', 'Medium', 'Barbell', 'Hip hinge movement - hamstring and glute focus', TRUE),
('Barbell Rows', 'Back', 'Hard', 'Barbell', 'Primary lat developer - bent over barbell row', TRUE),
('Pendulum Row', 'Back', 'Hard', 'Machine', 'Lever-based heavy row - machine-guided', TRUE),
('Dumbbell Rows', 'Back', 'Medium', 'Dumbbell', 'Unilateral back training - independent arm movement', TRUE),
('Single-arm Dumbbell Row', 'Back', 'Medium', 'Dumbbell', 'Enhanced core stability - one arm at a time', TRUE),
('Cable Rows', 'Back', 'Medium', 'Cable Machine', 'Variable resistance rowing - constant tension', TRUE),
('Seated Row Machine', 'Back', 'Easy', 'Machine', 'Isolated back contraction - machine-guided', TRUE),
('Pull-ups', 'Back', 'Hard', 'Pull-up Bar', 'Compound vertical pulling - body weight', TRUE),
('Assisted Pull-ups', 'Back', 'Medium', 'Machine', 'Reduced body weight percentage - assisted variation', TRUE),
('Lat Pulldown', 'Back', 'Easy', 'Cable Machine', 'Isolation lat exercise - seated position', TRUE),
('Wide Grip Lat Pulldown', 'Back', 'Easy', 'Cable Machine', 'Greater lat width - wider grip emphasis', TRUE),
('Narrow Grip Lat Pulldown', 'Back', 'Easy', 'Cable Machine', 'Lat depth - narrower grip position', TRUE),
('Chin-ups', 'Back', 'Hard', 'Pull-up Bar', 'Vertical pulling - underhand grip', TRUE),
('Face Pulls', 'Back', 'Easy', 'Cable Machine', 'Rear deltoid and upper back - rope attachment', TRUE),
('Barbell Shrugs', 'Back', 'Easy', 'Barbell', 'Upper trapezius isolation - shrugging motion', TRUE),
('Dumbbell Shrugs', 'Back', 'Easy', 'Dumbbell', 'Unilateral trap work - free weight', TRUE),
('Hyperextensions', 'Back', 'Medium', 'Machine', 'Lower back and glute exercise - back extension', TRUE);

-- ================================================================================
-- SHOULDER EXERCISES (15 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Military Press', 'Shoulders', 'Hard', 'Barbell', 'Standing barbell shoulder press - compound movement', TRUE),
('Dumbbell Shoulder Press', 'Shoulders', 'Medium', 'Dumbbell', 'Unilateral shoulder pressing - free weight', TRUE),
('Smith Machine Shoulder Press', 'Shoulders', 'Medium', 'Smith Machine', 'Guided shoulder pressing - fixed bar path', TRUE),
('Machine Shoulder Press', 'Shoulders', 'Easy', 'Machine', 'Isolated shoulder pressing - machine-guided', TRUE),
('Lateral Raises', 'Shoulders', 'Easy', 'Dumbbell', 'Deltoid isolation - lateral shoulder raise', TRUE),
('Cable Lateral Raises', 'Shoulders', 'Easy', 'Cable Machine', 'Variable resistance lateral raise - constant tension', TRUE),
('Machine Lateral Raise', 'Shoulders', 'Easy', 'Machine', 'Isolated lateral raise - machine-guided', TRUE),
('Front Raises', 'Shoulders', 'Easy', 'Dumbbell', 'Anterior deltoid focus - front shoulder raise', TRUE),
('Upright Rows', 'Shoulders', 'Medium', 'Barbell', 'Upper body pull - shoulders and traps', TRUE),
('Dumbbell Upright Rows', 'Shoulders', 'Medium', 'Dumbbell', 'Free weight upright row - unilateral option', TRUE),
('Reverse Pec Deck', 'Shoulders', 'Easy', 'Machine', 'Rear deltoid isolation - machine-guided', TRUE),
('Reverse Flyes', 'Shoulders', 'Easy', 'Dumbbell', 'Rear deltoid emphasis - free weight', TRUE),
('Cable Reverse Flyes', 'Shoulders', 'Easy', 'Cable Machine', 'Variable resistance reverse fly - constant tension', TRUE),
('Shoulder Shrugs', 'Shoulders', 'Easy', 'Dumbbell', 'Trapezius isolation - shrugging motion', TRUE),
('Plate Raises', 'Shoulders', 'Medium', 'Plate', 'Shoulder stability - weight plate raises', TRUE);

-- ================================================================================
-- ARM EXERCISES - BICEPS (12 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Barbell Curls', 'Biceps', 'Medium', 'Barbell', 'Standing barbell curl - fundamental bicep exercise', TRUE),
('Dumbbell Curls', 'Biceps', 'Medium', 'Dumbbell', 'Unilateral bicep training - free weight', TRUE),
('Incline Dumbbell Curls', 'Biceps', 'Medium', 'Dumbbell', 'Increased range of motion - incline bench position', TRUE),
('Machine Curl', 'Biceps', 'Easy', 'Machine', 'Isolated bicep exercise - machine-guided', TRUE),
('Cable Curls', 'Biceps', 'Easy', 'Cable Machine', 'Variable resistance curling - constant tension', TRUE),
('EZ Bar Curls', 'Biceps', 'Medium', 'EZ Bar', 'Reduced wrist strain - angled barbell', TRUE),
('Preacher Curls', 'Biceps', 'Medium', 'Barbell', 'Isolated bicep work - preacher bench position', TRUE),
('Dumbbell Preacher Curls', 'Biceps', 'Medium', 'Dumbbell', 'Free weight preacher curl - unilateral option', TRUE),
('Cable Preacher Curls', 'Biceps', 'Easy', 'Cable Machine', 'Variable resistance preacher curl - constant tension', TRUE),
('Concentration Curls', 'Biceps', 'Easy', 'Dumbbell', 'Isolation exercise - seated position', TRUE),
('Hammer Curls', 'Biceps', 'Medium', 'Dumbbell', 'Neutral grip bicep work - brachialis emphasis', TRUE),
('Resistance Band Curls', 'Biceps', 'Easy', 'Resistance Band', 'Variable resistance curling - elastic tension', TRUE);

-- ================================================================================
-- ARM EXERCISES - TRICEPS (12 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Barbell Bench Press Close Grip', 'Triceps', 'Hard', 'Barbell', 'Close grip bench press - tricep emphasis', TRUE),
('Tricep Dips', 'Triceps', 'Hard', 'Dip Station', 'Compound tricep exercise - body weight', TRUE),
('Assisted Tricep Dips', 'Triceps', 'Medium', 'Machine', 'Reduced body weight - assisted dip variation', TRUE),
('Rope Tricep Pushdowns', 'Triceps', 'Easy', 'Cable Machine', 'Rope attachment tricep extension - constant tension', TRUE),
('V Bar Tricep Pushdowns', 'Triceps', 'Easy', 'Cable Machine', 'V-bar attachment tricep extension - narrow grip', TRUE),
('Tricep Pushdowns', 'Triceps', 'Easy', 'Cable Machine', 'Standard tricep pushdown - constant tension', TRUE),
('Overhead Tricep Extension', 'Triceps', 'Medium', 'Dumbbell', 'Seated overhead extension - tricep isolation', TRUE),
('EZ Bar Tricep Extension', 'Triceps', 'Medium', 'EZ Bar', 'Barbell overhead extension - reduced wrist strain', TRUE),
('Dips', 'Triceps', 'Hard', 'Bodyweight', 'Body weight dips - chest and tricep emphasis', TRUE),
('Skull Crushers', 'Triceps', 'Medium', 'Barbell', 'Lying tricep extension - lying position', TRUE),
('Dumbbell Skull Crushers', 'Triceps', 'Medium', 'Dumbbell', 'Free weight skull crushers - unilateral option', TRUE),
('Tricep Kickbacks', 'Triceps', 'Easy', 'Dumbbell', 'Isolation exercise - kickback motion', TRUE);

-- ================================================================================
-- FOREARM EXERCISES (8 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Barbell Wrist Curls', 'Forearms', 'Easy', 'Barbell', 'Forearm flexor exercise - seated position', TRUE),
('Dumbbell Wrist Curls', 'Forearms', 'Easy', 'Dumbbell', 'Free weight wrist curl - unilateral option', TRUE),
('Reverse Wrist Curls', 'Forearms', 'Easy', 'Barbell', 'Forearm extensor exercise - overhand grip', TRUE),
('Cable Wrist Curls', 'Forearms', 'Easy', 'Cable Machine', 'Variable resistance wrist curl - constant tension', TRUE),
('Wrist Rollers', 'Forearms', 'Medium', 'Wrist Roller', 'Forearm strength exercise - rolling motion', TRUE),
('Farmer Carries', 'Forearms', 'Easy', 'Dumbbell', 'Grip strength - carrying weights', TRUE),
('Dead Hangs', 'Forearms', 'Easy', 'Pull-up Bar', 'Grip endurance - hanging from bar', TRUE),
('Reverse Curls', 'Forearms', 'Easy', 'Barbell', 'Forearm and bicep exercise - overhand grip curl', TRUE);

-- ================================================================================
-- QUADRICEPS EXERCISES (15 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Barbell Back Squat', 'Quadriceps', 'Hard', 'Barbell', 'Premier leg exercise - compound quad movement', TRUE),
('Barbell Front Squat', 'Quadriceps', 'Hard', 'Barbell', 'Anterior quad emphasis - front rack position', TRUE),
('Goblet Squat', 'Quadriceps', 'Medium', 'Dumbbell', 'Dumbbell squat - held at chest', TRUE),
('Leg Press', 'Quadriceps', 'Medium', 'Machine', 'Compound leg exercise - machine-guided', TRUE),
('Hack Squat', 'Quadriceps', 'Medium', 'Machine', 'Quad isolation - angled leg press', TRUE),
('Smith Machine Squat', 'Quadriceps', 'Medium', 'Smith Machine', 'Guided barbell squat - fixed bar path', TRUE),
('V-Squat Machine', 'Quadriceps', 'Medium', 'Machine', 'Quad focused leg press - V-shaped machine', TRUE),
('Leg Extension', 'Quadriceps', 'Easy', 'Machine', 'Isolated quad exercise - knee extension', TRUE),
('Pistol Squats', 'Quadriceps', 'Hard', 'Bodyweight', 'Single leg squat - advanced bodyweight', TRUE),
('Sissy Squats', 'Quadriceps', 'Hard', 'Bodyweight', 'Quad isolation - leaning back squat', TRUE),
('Bulgarian Split Squats', 'Quadriceps', 'Medium', 'Bodyweight', 'Single leg squat variation - rear foot elevated', TRUE),
('Step-ups', 'Quadriceps', 'Medium', 'Dumbbell', 'Single leg movement - stepping up onto platform', TRUE),
('Lunges', 'Quadriceps', 'Medium', 'Bodyweight', 'Single leg movement - alternating lunges', TRUE),
('Walking Lunges', 'Quadriceps', 'Medium', 'Dumbbell', 'Dynamic single leg work - moving forward', TRUE),
('Reverse Lunges', 'Quadriceps', 'Medium', 'Dumbbell', 'Single leg variation - stepping backward', TRUE);

-- ================================================================================
-- HAMSTRING & GLUTE EXERCISES (18 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Romanian Deadlift', 'Glutes', 'Medium', 'Barbell', 'Hip hinge movement - hamstring and glute focus', TRUE),
('Leg Curls', 'Glutes', 'Easy', 'Machine', 'Hamstring isolation - lying position', TRUE),
('Seated Leg Curls', 'Glutes', 'Easy', 'Machine', 'Hamstring isolation - seated position', TRUE),
('Standing Leg Curls', 'Glutes', 'Easy', 'Machine', 'Single leg hamstring - standing position', TRUE),
('Nordic Curls', 'Glutes', 'Hard', 'Bodyweight', 'Eccentric hamstring emphasis - advanced', TRUE),
('Glute Bridges', 'Glutes', 'Easy', 'Bodyweight', 'Glute activation - bridge position', TRUE),
('Single Leg Glute Bridges', 'Glutes', 'Medium', 'Bodyweight', 'Unilateral glute work - one leg bridges', TRUE),
('Hip Thrusts', 'Glutes', 'Medium', 'Barbell', 'Glute dominant - barbell hip thrust', TRUE),
('Dumbbell Hip Thrusts', 'Glutes', 'Medium', 'Dumbbell', 'Free weight hip thrust - dumbbell variation', TRUE),
('Smith Machine Hip Thrusts', 'Glutes', 'Medium', 'Smith Machine', 'Guided hip thrust - fixed bar path', TRUE),
('Leg Press', 'Glutes', 'Medium', 'Machine', 'Compound leg exercise - full body emphasis', TRUE),
('Hack Squat', 'Glutes', 'Medium', 'Machine', 'Quad and glute focus - angled machine', TRUE),
('Cable Kickbacks', 'Glutes', 'Easy', 'Cable Machine', 'Glute isolation - cable machine', TRUE),
('Machine Kickbacks', 'Glutes', 'Easy', 'Machine', 'Glute isolation - machine-guided', TRUE),
('Donkey Kicks', 'Glutes', 'Easy', 'Bodyweight', 'Glute activation - quadruped position', TRUE),
('Fire Hydrants', 'Glutes', 'Easy', 'Bodyweight', 'Side glute activation - quadruped position', TRUE),
('Stair Climbing', 'Glutes', 'Medium', 'Stairmaster', 'Glute and cardio - stairclimber machine', TRUE),
('Leg Abduction Machine', 'Glutes', 'Easy', 'Machine', 'Outer glute emphasis - abduction movement', TRUE);

-- ================================================================================
-- CALF EXERCISES (8 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Barbell Calf Raises', 'Calves', 'Easy', 'Barbell', 'Standing calf raise - barbell', TRUE),
('Dumbbell Calf Raises', 'Calves', 'Easy', 'Dumbbell', 'Standing calf raise - free weight', TRUE),
('Smith Machine Calf Raises', 'Calves', 'Easy', 'Smith Machine', 'Guided calf raise - fixed bar path', TRUE),
('Machine Calf Raises', 'Calves', 'Easy', 'Machine', 'Seated calf raise - machine-guided', TRUE),
('Seated Calf Raises', 'Calves', 'Easy', 'Machine', 'Isolated calf exercise - seated position', TRUE),
('Leg Press Calf Raises', 'Calves', 'Easy', 'Machine', 'Calf emphasis - leg press machine', TRUE),
('Jump Rope', 'Calves', 'Medium', 'Jump Rope', 'Cardio calf work - jumping rope', TRUE),
('Donkey Calf Raises', 'Calves', 'Medium', 'Dumbbell', 'Calf isolation - bent over position', TRUE);

-- ================================================================================
-- ABS & CORE EXERCISES (15 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Crunches', 'Abs', 'Easy', 'Bodyweight', 'Abdominal exercise - lying position', TRUE),
('Machine Crunches', 'Abs', 'Easy', 'Machine', 'Guided ab crunch - machine-guided', TRUE),
('Cable Crunches', 'Abs', 'Easy', 'Cable Machine', 'Rope crunch - constant tension', TRUE),
('Hanging Leg Raises', 'Abs', 'Hard', 'Pull-up Bar', 'Core exercise - hanging position', TRUE),
('Lying Leg Raises', 'Abs', 'Medium', 'Bench', 'Lower ab focus - lying position', TRUE),
('Ab Wheel Rollouts', 'Abs', 'Hard', 'Ab Wheel', 'Core stability - rolling movement', TRUE),
('Decline Sit-ups', 'Abs', 'Medium', 'Bench', 'Abdominal exercise - decline bench', TRUE),
('Sit-ups', 'Abs', 'Easy', 'Bodyweight', 'Abdominal movement - lying position', TRUE),
('Bicycle Crunches', 'Abs', 'Medium', 'Bodyweight', 'Oblique emphasis - alternating crunch', TRUE),
('Russian Twists', 'Abs', 'Medium', 'Bodyweight', 'Oblique rotation - seated position', TRUE),
('Woodchoppers', 'Abs', 'Medium', 'Cable Machine', 'Rotational core work - diagonal chop', TRUE),
('Planks', 'Abs', 'Medium', 'Bodyweight', 'Core stability - isometric hold', TRUE),
('Side Planks', 'Abs', 'Medium', 'Bodyweight', 'Oblique stability - lateral hold', TRUE),
('Mountain Climbers', 'Abs', 'Medium', 'Bodyweight', 'Core and cardio - dynamic movement', TRUE),
('Dead Bugs', 'Abs', 'Easy', 'Bodyweight', 'Core stability - lying position', TRUE);

-- ================================================================================
-- CARDIO EXERCISES (12 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Treadmill Running', 'Cardio', 'Medium', 'Treadmill', 'Steady state cardio - running machine', TRUE),
('Jump Rope', 'Cardio', 'Medium', 'Jump Rope', 'High intensity cardio - jumping', TRUE),
('Stationary Bike', 'Cardio', 'Easy', 'Stationary Bike', 'Lower body cardio - cycling', TRUE),
('Rowing Machine', 'Cardio', 'Medium', 'Rowing Machine', 'Full body cardio - rowing motion', TRUE),
('Elliptical Machine', 'Cardio', 'Easy', 'Elliptical', 'Low impact cardio - stepping motion', TRUE),
('Stairmaster', 'Cardio', 'Hard', 'Stairmaster', 'Lower body cardio - climbing stairs', TRUE),
('Swimming', 'Cardio', 'Medium', 'Pool', 'Full body cardio - swimming laps', TRUE),
('Burpees', 'Cardio', 'Hard', 'Bodyweight', 'High intensity cardio - explosive movement', TRUE),
('High Knees', 'Cardio', 'Medium', 'Bodyweight', 'Cardio training - running in place', TRUE),
('Box Jumps', 'Cardio', 'Hard', 'Box', 'Plyometric cardio - explosive jump', TRUE),
('Battle Ropes', 'Cardio', 'Hard', 'Battle Ropes', 'High intensity cardio - wave motion', TRUE),
('Sprints', 'Cardio', 'Hard', 'Bodyweight', 'High intensity cardio - running fast', TRUE);

-- ================================================================================
-- STRETCHING & MOBILITY EXERCISES (12 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Hamstring Stretch', 'Mobility', 'Easy', 'Bodyweight', 'Hamstring flexibility - toe touch', TRUE),
('Quad Stretch', 'Mobility', 'Easy', 'Bodyweight', 'Quadriceps flexibility - standing stretch', TRUE),
('Hip Flexor Stretch', 'Mobility', 'Easy', 'Bodyweight', 'Hip flexibility - lunge position', TRUE),
('Cat-Cow Stretch', 'Mobility', 'Easy', 'Bodyweight', 'Spinal mobility - alternating stretch', TRUE),
('Pigeon Pose', 'Mobility', 'Medium', 'Bodyweight', 'Hip mobility - yoga position', TRUE),
('Butterfly Stretch', 'Mobility', 'Easy', 'Bodyweight', 'Hip flexor stretch - seated position', TRUE),
('Shoulder Dislocates', 'Mobility', 'Easy', 'Resistance Band', 'Shoulder mobility - band movement', TRUE),
('Thoracic Rotations', 'Mobility', 'Easy', 'Bodyweight', 'Spinal rotation - quadruped position', TRUE),
('Inchworms', 'Mobility', 'Medium', 'Bodyweight', 'Full body mobility - dynamic stretch', TRUE),
('Arm Circles', 'Mobility', 'Easy', 'Bodyweight', 'Shoulder mobility - circular motion', TRUE),
('Wrist Circles', 'Mobility', 'Easy', 'Bodyweight', 'Wrist mobility - rotating motion', TRUE),
('Glute Stretches', 'Mobility', 'Easy', 'Bodyweight', 'Glute flexibility - seated stretch', TRUE);

-- ================================================================================
-- FUNCTIONAL & COMPOUND EXERCISES (15 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Kettlebell Swings', 'Functional', 'Medium', 'Kettlebell', 'Hip hinge movement - full body exercise', TRUE),
('Kettlebell Turkish Get-ups', 'Functional', 'Hard', 'Kettlebell', 'Complex movement - stability and strength', TRUE),
('Medicine Ball Slams', 'Functional', 'Medium', 'Medicine Ball', 'Power exercise - explosive movement', TRUE),
('Medicine Ball Chest Passes', 'Functional', 'Medium', 'Medicine Ball', 'Plyometric exercise - throwing motion', TRUE),
('Tire Flips', 'Functional', 'Hard', 'Tire', 'Total body exercise - flipping motion', TRUE),
('Sled Pushes', 'Functional', 'Hard', 'Sled', 'Lower body power - pushing motion', TRUE),
('Sled Pulls', 'Functional', 'Hard', 'Sled', 'Leg endurance - pulling motion', TRUE),
('Farmer Carries', 'Functional', 'Easy', 'Dumbbell', 'Grip and core strength - carrying weights', TRUE),
('Sandbag Carries', 'Functional', 'Medium', 'Sandbag', 'Functional strength - unbalanced load', TRUE),
('Rope Climbs', 'Functional', 'Hard', 'Rope', 'Upper body and grip - climbing rope', TRUE),
('Crawling Exercises', 'Functional', 'Medium', 'Bodyweight', 'Full body coordination - crawling motion', TRUE),
('Box Jumps', 'Functional', 'Hard', 'Box', 'Plyometric power - explosive jump', TRUE),
('Jump Squats', 'Functional', 'Hard', 'Bodyweight', 'Lower body power - explosive squat', TRUE),
('Cleans', 'Functional', 'Hard', 'Barbell', 'Olympic lift - explosive movement', TRUE),
('Snatches', 'Functional', 'Hard', 'Barbell', 'Olympic lift - advanced explosive movement', TRUE);

-- ================================================================================
-- PLYOMETRIC EXERCISES (10 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Plyometric Push-ups', 'Plyometric', 'Hard', 'Bodyweight', 'Explosive chest exercise - clapping push-ups', TRUE),
('Clapping Push-ups', 'Plyometric', 'Hard', 'Bodyweight', 'Advanced push-up - hands clap at top', TRUE),
('Jump Squats', 'Plyometric', 'Hard', 'Bodyweight', 'Explosive leg exercise - jumping squat', TRUE),
('Box Jumps', 'Plyometric', 'Hard', 'Box', 'Explosive leg exercise - jumping onto platform', TRUE),
('Broad Jumps', 'Plyometric', 'Hard', 'Bodyweight', 'Horizontal jump - maximum distance', TRUE),
('Tuck Jumps', 'Plyometric', 'Hard', 'Bodyweight', 'Explosive leg exercise - knee tuck', TRUE),
('Bounding', 'Plyometric', 'Hard', 'Bodyweight', 'Running exercise - exaggerated stride', TRUE),
('Medicine Ball Throws', 'Plyometric', 'Hard', 'Medicine Ball', 'Explosive core and shoulder - throwing motion', TRUE),
('Plyo Push-ups with Medicine Ball', 'Plyometric', 'Hard', 'Medicine Ball', 'Advanced explosive push-up - medicine ball', TRUE),
('Speed Skaters', 'Plyometric', 'Hard', 'Bodyweight', 'Lateral plyometric - skating motion', TRUE);

-- ================================================================================
-- YOGA & FLEXIBILITY EXERCISES (8 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, difficulty, equipment, description, is_active) VALUES
('Downward Dog', 'Yoga', 'Easy', 'Bodyweight', 'Foundational yoga pose - stretching', TRUE),
('Child Pose', 'Yoga', 'Easy', 'Bodyweight', 'Restorative yoga pose - resting position', TRUE),
('Warrior Pose', 'Yoga', 'Medium', 'Bodyweight', 'Yoga balance pose - warrior stance', TRUE),
('Mountain Pose', 'Yoga', 'Easy', 'Bodyweight', 'Foundation yoga pose - standing tall', TRUE),
('Corpse Pose', 'Yoga', 'Easy', 'Bodyweight', 'Relaxation yoga pose - lying position', TRUE),
('Cobra Pose', 'Yoga', 'Easy', 'Bodyweight', 'Backbend yoga pose - chest opener', TRUE),
('Lotus Pose', 'Yoga', 'Medium', 'Bodyweight', 'Seated yoga pose - hip opener', TRUE),
('Tree Pose', 'Yoga', 'Medium', 'Bodyweight', 'Balance yoga pose - standing on one leg', TRUE);

-- ================================================================================
-- VERIFICATION
-- ================================================================================
SELECT COUNT(*) as total_exercises FROM exercises;
SELECT muscle_group, COUNT(*) as count FROM exercises GROUP BY muscle_group ORDER BY count DESC;
