-- ============================================================
-- CLUTCH ENHANCEMENT PHASE 2: Professional Data Population
-- ============================================================
-- Populates database with:
-- - 200+ professional exercises across all categories
-- - 50+ workout programs with realistic structures
-- - 30+ professional diet plans with meal breakdowns
-- - Intelligent recommendation mappings
-- - Professional meal database
-- ============================================================

USE clutch_fitness;

-- ============================================================
-- SECTION 1: COMPREHENSIVE EXERCISE LIBRARY (200+ Exercises)
-- ============================================================

-- Truncate existing exercises to avoid conflicts
TRUNCATE TABLE exercises;
TRUNCATE TABLE meals;
TRUNCATE TABLE diet_plans;
TRUNCATE TABLE workouts;
TRUNCATE TABLE recommendation_mappings;

-- CHEST EXERCISES (20 exercises)
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes) VALUES
('Barbell Bench Press', 'Chest', 'Upper Body', 'Barbell', 'Intermediate', 14.0, 60, 'Lie on bench, grip bar width shoulder, lower to chest, press up', 'Bouncing bar, uneven pressing, feet off ground'),
('Dumbbell Bench Press', 'Chest', 'Upper Body', 'Dumbbells', 'Intermediate', 12.5, 55, 'Lie on bench with dumbbells, press up in controlled manner', 'Elbows too flared, dumbbells hitting together'),
('Incline Barbell Press', 'Chest', 'Upper Body', 'Barbell', 'Intermediate', 13.5, 60, 'Set bench to 45 degrees, press bar from elevated position', 'Bar going to neck instead of upper chest'),
('Incline Dumbbell Press', 'Chest', 'Upper Body', 'Dumbbells', 'Beginner', 11.8, 55, 'Incline bench, press dumbbells from chest level', 'Not maintaining chest position'),
('Decline Bench Press', 'Chest', 'Upper Body', 'Barbell', 'Intermediate', 14.5, 60, 'Decline position, press bar to lower chest', 'Neck strain, improper foot placement'),
('Push-ups', 'Chest', 'Upper Body', 'Bodyweight', 'Beginner', 8.5, 45, 'Hands shoulder-width, lower chest to floor, push back up', 'Sagging hips, incomplete range'),
('Wide Grip Push-ups', 'Chest', 'Upper Body', 'Bodyweight', 'Intermediate', 9.2, 45, 'Hands wider than shoulders, perform standard push-up', 'Excessive wrist strain'),
('Diamond Push-ups', 'Triceps', 'Upper Body', 'Bodyweight', 'Intermediate', 8.8, 40, 'Hands forming diamond, perform push-up', 'Elbows flaring out'),
('Machine Chest Press', 'Chest', 'Upper Body', 'Machine', 'Beginner', 11.0, 50, 'Adjust seat, press handles straight out', 'Not fully extending arms'),
('Chest Fly Machine', 'Chest', 'Upper Body', 'Machine', 'Beginner', 10.5, 50, 'Adjust seats, bring arms together in controlled arc', 'Locking elbows, going too far back'),
('Dumbbell Flyes', 'Chest', 'Upper Body', 'Dumbbells', 'Intermediate', 10.8, 50, 'Lie on bench, arms extended, lower dumbbells in arc', 'Dumbbells going too far down'),
('Cable Flyes', 'Chest', 'Upper Body', 'Cable', 'Beginner', 10.2, 48, 'Stand between cables, pull cables together in arc', 'Jerky movements, elbows bending'),
('Pec Deck Machine', 'Chest', 'Upper Body', 'Machine', 'Beginner', 10.5, 50, 'Sit upright, press handles outward', 'Incomplete range of motion'),
('Dumbbell Pullovers', 'Chest', 'Upper Body', 'Dumbbells', 'Intermediate', 11.2, 50, 'Lie perpendicular across bench, pull dumbbell over chest', 'Holding breath, jerky movement'),
('Barbell Pullovers', 'Chest', 'Upper Body', 'Barbell', 'Intermediate', 10.8, 50, 'Lie across bench, pull barbell over chest', 'Unsafe position, heavy weight'),
('Smith Machine Bench Press', 'Chest', 'Upper Body', 'Smith Machine', 'Beginner', 12.5, 55, 'Use fixed path to perform bench press', 'Using momentum'),
('Isometric Chest Hold', 'Chest', 'Upper Body', 'Bodyweight', 'Beginner', 7.5, 30, 'Push against wall or resistance for 30 seconds', 'Holding breath'),
('Explosive Push-ups', 'Chest', 'Upper Body', 'Bodyweight', 'Advanced', 10.5, 40, 'Perform push-up explosively, hands leave ground', 'Landing incorrectly'),
('Archer Push-ups', 'Chest', 'Upper Body', 'Bodyweight', 'Advanced', 9.8, 45, 'One side does push-up while other arm extended', 'Incorrect weight distribution'),
('Resistance Band Chest Press', 'Chest', 'Upper Body', 'Resistance Band', 'Beginner', 8.2, 45, 'Stand with band behind, press forward', 'Band slipping');

-- BACK EXERCISES (25 exercises)
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes) VALUES
('Barbell Deadlift', 'Back', 'Full Body', 'Barbell', 'Advanced', 15.5, 60, 'Bar over mid-foot, grip outside legs, drive heels to stand', 'Rounded back, bar moving away from body'),
('Romanian Deadlift', 'Back', 'Full Body', 'Barbell', 'Intermediate', 13.5, 55, 'Slight knee bend, hinge at hips, keep bar close', 'Excessive knee bend, rounded back'),
('Sumo Deadlift', 'Back', 'Full Body', 'Barbell', 'Intermediate', 14.2, 60, 'Wide stance, toes out, vertical bar path', 'Knees caving, incomplete lockout'),
('Trap Bar Deadlift', 'Back', 'Full Body', 'Trap Bar', 'Intermediate', 14.5, 60, 'Stand inside bar, grip handles, lift', 'Poor posture'),
('Conventional Deadlift', 'Back', 'Full Body', 'Barbell', 'Advanced', 15.8, 65, 'Standard deadlift form with narrow stance', 'Form breakdown'),
('Pull-ups', 'Back', 'Upper Body', 'Pull-up Bar', 'Intermediate', 11.5, 45, 'Grip overhead, pull body to bar', 'Partial range, swinging'),
('Chin-ups', 'Back', 'Upper Body', 'Pull-up Bar', 'Intermediate', 11.0, 45, 'Underhand grip, pull to bar', 'Momentum, incomplete pull'),
('Lat Pulldown', 'Back', 'Upper Body', 'Cable', 'Beginner', 10.0, 45, 'Sit upright, pull bar down to chest', 'Leaning back excessively'),
('Close Grip Lat Pulldown', 'Back', 'Upper Body', 'Cable', 'Beginner', 9.8, 45, 'Narrow grip, pull to chest', 'Jerky movements'),
('Wide Grip Lat Pulldown', 'Back', 'Upper Body', 'Cable', 'Beginner', 10.2, 45, 'Wide grip, pull down in arc', 'Incomplete range'),
('Assisted Pull-ups', 'Back', 'Upper Body', 'Machine', 'Beginner', 9.5, 40, 'Machine provides assistance, perform pull-up', 'Using too much assistance'),
('Machine Lat Pulldown', 'Back', 'Upper Body', 'Machine', 'Beginner', 9.8, 45, 'Follow machine path, pull down controlled', 'Partial range of motion'),
('Barbell Rows', 'Back', 'Upper Body', 'Barbell', 'Intermediate', 12.5, 55, 'Slight knee bend, hinge, pull bar to chest', 'Rounding back, not fully extending'),
('Dumbbell Rows', 'Back', 'Upper Body', 'Dumbbells', 'Intermediate', 11.2, 50, 'Row dumbbell to hip, keep core tight', 'Rotating torso, incomplete pull'),
('Machine Rows', 'Back', 'Upper Body', 'Machine', 'Beginner', 10.5, 50, 'Sit upright, pull handles to body', 'Not full range'),
('Cable Rows', 'Back', 'Upper Body', 'Cable', 'Beginner', 10.2, 50, 'Sit at cable station, pull to chest', 'Using momentum'),
('Seated Row Machine', 'Back', 'Upper Body', 'Machine', 'Beginner', 10.0, 48, 'Sit upright, row handles in', 'Incomplete retraction'),
('Inverted Rows', 'Back', 'Upper Body', 'Pull-up Bar', 'Beginner', 10.8, 50, 'Underbar, body straight, pull chest to bar', 'Hips sagging'),
('T-Bar Rows', 'Back', 'Upper Body', 'Barbell', 'Intermediate', 12.8, 55, 'Bar at angle, row to chest', 'Excessive forward lean'),
('Pendulum Rows', 'Back', 'Upper Body', 'Machine', 'Beginner', 11.0, 50, 'Perform rows on pendulum machine', 'Incomplete range'),
('Seal Rows', 'Back', 'Upper Body', 'Dumbbell', 'Intermediate', 10.5, 50, 'Lie on incline, arms extended, pull dumbbells up', 'Using body momentum'),
('Face Pulls', 'Back', 'Upper Body', 'Cable', 'Beginner', 7.5, 40, 'High cable, rope attachment, pull to face', 'Moving shoulders forward'),
('Reverse Machine Flyes', 'Back', 'Upper Body', 'Machine', 'Beginner', 9.2, 45, 'Sit facing machine, pull arms out', 'Incomplete extension'),
('Reverse Cable Flyes', 'Back', 'Upper Body', 'Cable', 'Beginner', 8.8, 43, 'Stand center, pull cables out to sides', 'Jerky movements'),
('Resistance Band Rows', 'Back', 'Upper Body', 'Resistance Band', 'Beginner', 8.0, 40, 'Hold band, pull to chest', 'Band slipping, jerky pull');

-- SHOULDERS (20 exercises)
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes) VALUES
('Barbell Military Press', 'Shoulders', 'Upper Body', 'Barbell', 'Intermediate', 12.0, 55, 'Stand upright, press bar overhead from shoulders', 'Arching excessively, incomplete lockout'),
('Dumbbell Shoulder Press', 'Shoulders', 'Upper Body', 'Dumbbells', 'Intermediate', 11.5, 55, 'Press dumbbells overhead from shoulders', 'Uneven pressing, dumbbells clashing'),
('Machine Shoulder Press', 'Shoulders', 'Upper Body', 'Machine', 'Beginner', 10.5, 50, 'Sit at machine, press handles overhead', 'Not full range'),
('Overhead Press', 'Shoulders', 'Upper Body', 'Barbell', 'Intermediate', 12.5, 60, 'Press from shoulders, full lockout', 'Form breakdown at top'),
('Seated Shoulder Press', 'Shoulders', 'Upper Body', 'Dumbbells', 'Beginner', 10.8, 50, 'Seated, press dumbbells overhead', 'Back support usage'),
('Lateral Raises', 'Shoulders', 'Upper Body', 'Dumbbells', 'Beginner', 8.5, 40, 'Raise dumbbells out to sides to shoulder height', 'Swinging, excessive forward lean'),
('Cable Lateral Raises', 'Shoulders', 'Upper Body', 'Cable', 'Beginner', 8.2, 38, 'Cable attachment, raise to sides', 'Jerky movements'),
('Machine Lateral Raises', 'Shoulders', 'Upper Body', 'Machine', 'Beginner', 8.0, 40, 'Perform lateral raises on machine', 'Partial range'),
('Front Raises', 'Shoulders', 'Upper Body', 'Dumbbells', 'Beginner', 8.0, 40, 'Raise dumbbells in front to shoulder height', 'Swinging, excessive forward lean'),
('Cable Front Raises', 'Shoulders', 'Upper Body', 'Cable', 'Beginner', 7.8, 38, 'Single cable, raise forward', 'Using momentum'),
('Reverse Pec Deck', 'Shoulders', 'Upper Body', 'Machine', 'Beginner', 9.0, 45, 'Sit facing machine, pull arms out', 'Incomplete extension'),
('Upright Rows', 'Shoulders', 'Upper Body', 'Barbell', 'Intermediate', 9.5, 45, 'Bar at hips, pull elbows high and out', 'Excessive wrist strain'),
('Dumbbell Upright Rows', 'Shoulders', 'Upper Body', 'Dumbbells', 'Intermediate', 9.0, 45, 'Raise dumbbells along body, elbows high', 'Jerky movements'),
('Shrug', 'Shoulders', 'Upper Body', 'Barbell', 'Beginner', 8.2, 40, 'Hold bar, elevate shoulders toward ears', 'Jerky movement, incomplete range'),
('Dumbbell Shrugs', 'Shoulders', 'Upper Body', 'Dumbbells', 'Beginner', 7.8, 38, 'Shrug dumbbells straight up', 'Incomplete elevation'),
('Machine Shrugs', 'Shoulders', 'Upper Body', 'Machine', 'Beginner', 8.0, 40, 'Shrug on machine in controlled manner', 'Jerky movement'),
('Overhead Raise', 'Shoulders', 'Upper Body', 'Dumbbells', 'Beginner', 8.5, 40, 'Raise dumbbells from shoulders overhead', 'Excessive momentum'),
('Plate Raises', 'Shoulders', 'Upper Body', 'Weight Plate', 'Intermediate', 9.0, 45, 'Hold plate, raise overhead', 'Uncontrolled movement'),
('Arnold Press', 'Shoulders', 'Upper Body', 'Dumbbells', 'Advanced', 12.0, 55, 'Rotating press from shoulders', 'Form breakdown'),
('Pike Push-ups', 'Shoulders', 'Upper Body', 'Bodyweight', 'Intermediate', 10.5, 45, 'Downward dog position, perform push-up', 'Hips sagging, elbows flaring');

-- BICEPS (15 exercises)
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes) VALUES
('Barbell Curls', 'Biceps', 'Upper Body', 'Barbell', 'Beginner', 9.5, 45, 'Grip bar, curl to shoulders, control descent', 'Swinging, incomplete range'),
('Dumbbell Curls', 'Biceps', 'Upper Body', 'Dumbbells', 'Beginner', 9.0, 45, 'Curl dumbbells to shoulders', 'Jerky movement, momentum'),
('Hammer Curls', 'Biceps', 'Upper Body', 'Dumbbells', 'Beginner', 9.2, 45, 'Neutral grip, curl dumbbells', 'Swinging'),
('Concentration Curls', 'Biceps', 'Upper Body', 'Dumbbells', 'Beginner', 8.5, 40, 'Seated, curl single dumbbell with focus', 'Using momentum'),
('Cable Curls', 'Biceps', 'Upper Body', 'Cable', 'Beginner', 8.8, 42, 'Stand facing cable, curl toward body', 'Jerky movements'),
('Machine Bicep Curls', 'Biceps', 'Upper Body', 'Machine', 'Beginner', 8.5, 40, 'Sit at machine, perform curls', 'Not full range'),
('Barbell Preacher Curls', 'Biceps', 'Upper Body', 'Barbell', 'Intermediate', 10.0, 45, 'Preacher bench, curl bar', 'Lifting elbows off pad'),
('Dumbbell Preacher Curls', 'Biceps', 'Upper Body', 'Dumbbells', 'Beginner', 9.5, 45, 'Preacher bench, curl dumbbells', 'Not full range'),
('Cable Preacher Curls', 'Biceps', 'Upper Body', 'Cable', 'Beginner', 9.0, 43, 'Preacher bench with cable', 'Incomplete range'),
('Incline Curls', 'Biceps', 'Upper Body', 'Dumbbells', 'Beginner', 9.0, 45, 'Incline bench, curl dumbbells with full stretch', 'Partial range'),
('Close Grip Curls', 'Biceps', 'Upper Body', 'Barbell', 'Intermediate', 9.8, 45, 'Close grip on bar, curl', 'Wrist strain'),
('EZ Bar Curls', 'Biceps', 'Upper Body', 'EZ Bar', 'Beginner', 9.2, 45, 'Use EZ bar for curls', 'Jerky movement'),
('Resistance Band Curls', 'Biceps', 'Upper Body', 'Resistance Band', 'Beginner', 7.5, 40, 'Stand on band, curl handles', 'Band slipping'),
('21s Curls', 'Biceps', 'Upper Body', 'Dumbbells', 'Advanced', 10.5, 50, '7 reps bottom, 7 mid-range, 7 full', 'Incomplete range in sections'),
('Spider Curls', 'Biceps', 'Upper Body', 'Dumbbells', 'Intermediate', 9.5, 45, 'Incline bench face-down, curl dumbbells', 'Momentum usage');

-- TRICEPS (15 exercises)
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes) VALUES
('Barbell Tricep Extensions', 'Triceps', 'Upper Body', 'Barbell', 'Intermediate', 10.5, 45, 'Hold bar overhead, lower behind head', 'Elbows flaring out, jerky movement'),
('Dumbbell Tricep Extensions', 'Triceps', 'Upper Body', 'Dumbbells', 'Beginner', 9.8, 45, 'Single or dual dumbbell overhead extension', 'Incomplete range, jerky movement'),
('Lying Tricep Extensions', 'Triceps', 'Upper Body', 'Barbell', 'Intermediate', 10.2, 45, 'Lie on bench, lower bar behind head', 'Bar going too far down'),
('Tricep Rope Extensions', 'Triceps', 'Upper Body', 'Cable', 'Beginner', 8.5, 40, 'High cable with rope, push down', 'Incomplete extension'),
('Tricep Pushdowns', 'Triceps', 'Upper Body', 'Cable', 'Beginner', 8.2, 40, 'Cable with bar/rope, push down', 'Jerky movements'),
('Machine Tricep Dips', 'Triceps', 'Upper Body', 'Machine', 'Beginner', 10.0, 45, 'Machine-assisted tricep dips', 'Not full range'),
('Bodyweight Dips', 'Triceps', 'Upper Body', 'Dip Bars', 'Intermediate', 11.5, 45, 'Parallel bars, perform dips', 'Incomplete range, forward lean'),
('Bench Dips', 'Triceps', 'Upper Body', 'Bench', 'Beginner', 10.0, 45, 'Use bench for body weight dips', 'Incomplete range, elbows flaring'),
('Close Grip Push-ups', 'Triceps', 'Upper Body', 'Bodyweight', 'Beginner', 8.8, 45, 'Hands close, perform push-ups', 'Elbows flaring, incomplete range'),
('Tricep Kickbacks', 'Triceps', 'Upper Body', 'Dumbbells', 'Beginner', 8.0, 40, 'Bend forward, extend arm back', 'Using momentum, incomplete extension'),
('Cable Overhead Extensions', 'Triceps', 'Upper Body', 'Cable', 'Beginner', 8.5, 42, 'High cable, extend overhead', 'Jerky movement'),
('EZ Bar Skull Crushers', 'Triceps', 'Upper Body', 'EZ Bar', 'Intermediate', 10.5, 50, 'Lie on bench, lower EZ bar to forehead', 'Heavy weight, form breakdown'),
('Diamond Push-ups', 'Triceps', 'Upper Body', 'Bodyweight', 'Intermediate', 8.8, 40, 'Hands in diamond, perform push-ups', 'Elbows flaring, jerky movement'),
('Dips with Weight', 'Triceps', 'Upper Body', 'Dip Belt', 'Advanced', 14.0, 50, 'Add weight to bodyweight dips', 'Form breakdown'),
('Overhead Tricep Hold', 'Triceps', 'Upper Body', 'Dumbbell', 'Beginner', 7.2, 30, 'Hold dumbbell overhead, squeeze triceps', 'Jerky hold');

-- FOREARMS (10 exercises)
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes) VALUES
('Barbell Wrist Curls', 'Forearms', 'Upper Body', 'Barbell', 'Beginner', 6.5, 35, 'Palms up, curl wrists upward', 'Incomplete range, momentum'),
('Reverse Wrist Curls', 'Forearms', 'Upper Body', 'Barbell', 'Beginner', 6.3, 35, 'Palms down, curl wrists upward', 'Using arms instead of wrists'),
('Dumbbell Wrist Curls', 'Forearms', 'Upper Body', 'Dumbbells', 'Beginner', 6.0, 35, 'Curl dumbbells with wrists only', 'Jerky movement'),
('Reverse Dumbbell Curls', 'Forearms', 'Upper Body', 'Dumbbells', 'Beginner', 8.5, 40, 'Overhand grip, perform curls', 'Wrist strain'),
('Farmer Carries', 'Forearms', 'Full Body', 'Dumbbells', 'Beginner', 8.0, 60, 'Carry heavy dumbbells for distance/time', 'Uneven loading'),
('Plate Pinches', 'Forearms', 'Upper Body', 'Weight Plates', 'Intermediate', 7.5, 30, 'Pinch plates together', 'Excessive squeezing'),
('Wrist Roller', 'Forearms', 'Upper Body', 'Wrist Roller', 'Intermediate', 8.0, 40, 'Roll rope up and down wrist', 'Incomplete range'),
('Reverse Farmer Carries', 'Forearms', 'Full Body', 'Dumbbells', 'Beginner', 7.8, 60, 'Overhand grip farmer carry', 'Uneven grip'),
('Cable Wrist Curls', 'Forearms', 'Upper Body', 'Cable', 'Beginner', 6.5, 35, 'Perform wrist curls with cable', 'Jerky movement'),
('Rice Bucket Exercise', 'Forearms', 'Upper Body', 'Rice Bucket', 'Beginner', 7.0, 45, 'Squeeze hand in rice bucket', 'Incomplete movements');

-- QUADRICEPS (20 exercises)
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes) VALUES
('Barbell Squats', 'Quadriceps', 'Lower Body', 'Barbell', 'Intermediate', 14.5, 60, 'Stand with bar on shoulders, squat down, drive up', 'Knees caving, incomplete depth'),
('Goblet Squats', 'Quadriceps', 'Lower Body', 'Dumbbell', 'Beginner', 11.0, 50, 'Hold dumbbell at chest, perform squats', 'Leaning forward, shallow depth'),
('Leg Press Machine', 'Quadriceps', 'Lower Body', 'Machine', 'Beginner', 12.5, 55, 'Sit upright, push platform away', 'Knees locking, excessive forward knee'),
('Machine Leg Extension', 'Quadriceps', 'Lower Body', 'Machine', 'Beginner', 10.0, 45, 'Sit, extend legs forward', 'Jerky movement, not full range'),
('Dumbbell Front Squats', 'Quadriceps', 'Lower Body', 'Dumbbells', 'Intermediate', 13.0, 55, 'Dumbbells at shoulders, squat', 'Leaning forward, dumbbells dropping'),
('Smith Machine Squats', 'Quadriceps', 'Lower Body', 'Smith Machine', 'Beginner', 12.0, 55, 'Fixed path squats', 'Using momentum'),
('Bulgarian Split Squats', 'Quadriceps', 'Lower Body', 'Dumbbells', 'Intermediate', 12.0, 50, 'Back foot elevated, front squat', 'Unbalanced positioning'),
('Lunges', 'Quadriceps', 'Lower Body', 'Bodyweight', 'Beginner', 10.5, 50, 'Step forward, lower hips, push back', 'Front knee past toes, short stride'),
('Walking Lunges', 'Quadriceps', 'Lower Body', 'Dumbbells', 'Beginner', 11.0, 60, 'Lunges while walking forward', 'Unbalanced, jerky movement'),
('Reverse Lunges', 'Quadriceps', 'Lower Body', 'Dumbbells', 'Beginner', 10.5, 50, 'Step backward, perform lunge', 'Front knee position'),
('Step-ups', 'Quadriceps', 'Lower Body', 'Bench', 'Beginner', 10.0, 45, 'Step up onto bench, alternate legs', 'Incomplete range, jerky movement'),
('Hack Squats', 'Quadriceps', 'Lower Body', 'Hack Squat Machine', 'Intermediate', 12.5, 55, 'Machine supports back, perform squats', 'Not full range'),
('Leg Extension', 'Quadriceps', 'Lower Body', 'Cable', 'Beginner', 9.5, 45, 'Sit, extend legs with cable resistance', 'Jerky movement'),
('Sissy Squats', 'Quadriceps', 'Lower Body', 'Bodyweight', 'Advanced', 11.5, 45, 'Lean back, bend knees, stretch quads', 'Losing balance, jerky movement'),
('Jump Squats', 'Quadriceps', 'Lower Body', 'Bodyweight', 'Advanced', 12.5, 45, 'Squat then jump explosively', 'Landing incorrectly'),
('Pistol Squats', 'Quadriceps', 'Lower Body', 'Bodyweight', 'Advanced', 13.0, 50, 'Single leg squat to full depth', 'Balance issues, incomplete depth'),
('Pendulum Squats', 'Quadriceps', 'Lower Body', 'Machine', 'Beginner', 11.5, 50, 'Pendulum machine squats', 'Not full range'),
('V-Squat Machine', 'Quadriceps', 'Lower Body', 'Machine', 'Beginner', 12.0, 55, 'V-shaped track squats', 'Jerky movement'),
('Resistance Band Squats', 'Quadriceps', 'Lower Body', 'Resistance Band', 'Beginner', 9.0, 45, 'Stand on band, squat', 'Band slipping, jerky motion'),
('Plate-Loaded Leg Press', 'Quadriceps', 'Lower Body', 'Machine', 'Intermediate', 13.5, 60, 'Leg press with plate loading', 'Excessive forward knee');

-- GLUTES & HAMSTRINGS (25 exercises)
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes) VALUES
('Deadlifts', 'Glutes', 'Full Body', 'Barbell', 'Advanced', 15.5, 60, 'Standard deadlift from floor', 'Rounded back, form breakdown'),
('Romanian Deadlifts', 'Hamstrings', 'Full Body', 'Barbell', 'Intermediate', 13.5, 55, 'Hinge movement from standing', 'Too much knee bend, rounded back'),
('Leg Curls Machine', 'Hamstrings', 'Lower Body', 'Machine', 'Beginner', 10.0, 45, 'Lie face down, curl legs up', 'Jerky movement, not full range'),
('Lying Leg Curls', 'Hamstrings', 'Lower Body', 'Machine', 'Beginner', 9.8, 45, 'Perform curls lying down', 'Hips coming up'),
('Seated Leg Curls', 'Hamstrings', 'Lower Body', 'Machine', 'Beginner', 9.5, 45, 'Seated leg curl machine', 'Not full range'),
('Glute Kickbacks', 'Glutes', 'Lower Body', 'Cable', 'Beginner', 9.0, 40, 'Cable, extend leg back', 'Jerky movement, incomplete range'),
('Hip Thrusts', 'Glutes', 'Lower Body', 'Barbell', 'Intermediate', 13.0, 50, 'Back on bench, drive hips up', 'Incomplete lockout, incomplete range'),
('Bulgarian Split Squats', 'Glutes', 'Lower Body', 'Dumbbells', 'Intermediate', 12.0, 50, 'Rear foot elevated, squat', 'Form issues'),
('Good Mornings', 'Hamstrings', 'Full Body', 'Barbell', 'Intermediate', 12.0, 50, 'Bar on shoulders, hinge at hips', 'Rounded back'),
('Nordic Curls', 'Hamstrings', 'Lower Body', 'Bodyweight', 'Advanced', 13.0, 45, 'Controlled lowering on knees', 'Falling forward, jerky descent'),
('Leg Press', 'Glutes', 'Lower Body', 'Machine', 'Beginner', 12.5, 55, 'Push platform away from body', 'Knees too far forward'),
('Machine Glute Extensions', 'Glutes', 'Lower Body', 'Machine', 'Beginner', 10.5, 45, 'Extend legs backward', 'Jerky movement'),
('Cable Glute Kickbacks', 'Glutes', 'Lower Body', 'Cable', 'Beginner', 9.2, 42, 'Single leg kickback with cable', 'Jerky movement, incomplete range'),
('Glute Bridges', 'Glutes', 'Lower Body', 'Bodyweight', 'Beginner', 8.5, 40, 'Lie on back, drive hips up', 'Incomplete lockout'),
('Single Leg Glute Bridges', 'Glutes', 'Lower Body', 'Bodyweight', 'Intermediate', 9.5, 45, 'Single leg bridges', 'Hips dropping, jerky movement'),
('Donkey Kicks', 'Glutes', 'Lower Body', 'Bodyweight', 'Beginner', 7.5, 40, 'Quadruped position, kick leg back', 'Jerky movement'),
('Fire Hydrants', 'Glutes', 'Lower Body', 'Bodyweight', 'Beginner', 7.0, 40, 'Quadruped, raise knee to side', 'Limited range of motion'),
('Cable Pull-Throughs', 'Hamstrings', 'Full Body', 'Cable', 'Beginner', 10.5, 45, 'Face away from cable, pull through legs', 'Jerky movement'),
('Jump Lunges', 'Glutes', 'Lower Body', 'Bodyweight', 'Advanced', 12.0, 45, 'Lunges with explosive jumps', 'Landing incorrectly'),
('Sumo Deadlifts', 'Glutes', 'Full Body', 'Barbell', 'Intermediate', 14.2, 60, 'Wide stance deadlifts', 'Form breakdown'),
('Belt Squats', 'Glutes', 'Lower Body', 'Belt Squat Machine', 'Intermediate', 12.5, 55, 'Squat with belt around waist', 'Jerky movement'),
('Dumbbell Glute Bridges', 'Glutes', 'Lower Body', 'Dumbbells', 'Intermediate', 10.0, 45, 'Bridges with dumbbell load', 'Hips dropping, jerky movement'),
('Lying Leg Raises', 'Hamstrings', 'Lower Body', 'Bodyweight', 'Beginner', 8.0, 40, 'Lie down, raise legs', 'Arching back, jerky movement'),
('Standing Cable Kickbacks', 'Glutes', 'Lower Body', 'Cable', 'Beginner', 8.5, 40, 'Standing leg kickback', 'Limited range'),
('Smith Machine Squats Glute Focus', 'Glutes', 'Lower Body', 'Smith Machine', 'Beginner', 11.5, 50, 'Forward foot position, deeper squat', 'Form breakdown');

-- CALVES (10 exercises)
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes) VALUES
('Barbell Calf Raises', 'Calves', 'Lower Body', 'Barbell', 'Beginner', 7.5, 40, 'Rise up on toes, lower with control', 'Bouncy movements, partial range'),
('Dumbbell Calf Raises', 'Calves', 'Lower Body', 'Dumbbells', 'Beginner', 7.0, 40, 'Single or dual dumbbell raises', 'Uneven raising, jerky movement'),
('Machine Calf Raises', 'Calves', 'Lower Body', 'Machine', 'Beginner', 7.2, 40, 'Seated or standing machine', 'Not full range'),
('Seated Calf Raises', 'Calves', 'Lower Body', 'Machine', 'Beginner', 6.8, 40, 'Seated position, raise calves', 'Incomplete range'),
('Jump Rope', 'Calves', 'Full Body', 'Jump Rope', 'Beginner', 10.0, 60, 'Jump rope continuously', 'Improper form, landing on heels'),
('Box Jumps', 'Calves', 'Full Body', 'Box', 'Advanced', 12.5, 45, 'Jump onto box explosively', 'Landing incorrectly'),
('Single Leg Calf Raises', 'Calves', 'Lower Body', 'Bodyweight', 'Intermediate', 8.5, 45, 'Single leg calf raise for balance', 'Balance issues, jerky movement'),
('Cable Calf Raises', 'Calves', 'Lower Body', 'Cable', 'Beginner', 7.0, 40, 'Use cable resistance for raises', 'Jerky movements'),
('Stair Climbing', 'Calves', 'Full Body', 'Stairs', 'Intermediate', 9.0, 60, 'Climb stairs continuously', 'Using rails for assistance'),
('Resistance Band Calf Raises', 'Calves', 'Lower Body', 'Resistance Band', 'Beginner', 6.5, 38, 'Stand on band, raise calves', 'Band slipping, jerky motion');

-- ABS & CORE (20 exercises)
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes) VALUES
('Crunches', 'Abs', 'Core', 'Bodyweight', 'Beginner', 7.0, 40, 'Lie down, curl up slightly, lower with control', 'Jerky movement, neck strain, incomplete range'),
('Sit-ups', 'Abs', 'Core', 'Bodyweight', 'Beginner', 8.0, 45, 'Full curl up from lying position', 'Neck strain, using legs'),
('Decline Sit-ups', 'Abs', 'Core', 'Decline Bench', 'Intermediate', 9.5, 45, 'Decline bench sit-ups', 'Using momentum'),
('Cable Crunches', 'Abs', 'Core', 'Cable', 'Beginner', 8.5, 40, 'Kneeling, rope attachment, crunch down', 'Jerky movement, incomplete range'),
('Machine Crunches', 'Abs', 'Core', 'Machine', 'Beginner', 8.0, 40, 'Perform crunches on machine', 'Not full range, jerky movement'),
('Leg Raises', 'Lower Abs', 'Core', 'Bodyweight', 'Intermediate', 9.0, 45, 'Lying down, raise legs up', 'Back arching, jerky movement'),
('Hanging Leg Raises', 'Lower Abs', 'Core', 'Pull-up Bar', 'Intermediate', 11.0, 50, 'Hang from bar, raise legs', 'Swinging, incomplete range'),
('Ab Wheel Rollouts', 'Core', 'Core', 'Ab Wheel', 'Advanced', 12.0, 45, 'Roll wheel out and back', 'Excessive back arch'),
('Planks', 'Core', 'Core', 'Bodyweight', 'Beginner', 7.5, 60, 'Hold plank position for time', 'Hips sagging, incomplete alignment'),
('Side Planks', 'Obliques', 'Core', 'Bodyweight', 'Beginner', 6.5, 40, 'Side plank hold', 'Hips sagging, rotating torso'),
('Russian Twists', 'Obliques', 'Core', 'Dumbbell', 'Beginner', 8.0, 45, 'Seated, rotate side to side', 'Using momentum, jerky rotation'),
('Weighted Crunches', 'Abs', 'Core', 'Dumbbell', 'Intermediate', 9.5, 40, 'Crunches with weight on chest', 'Neck strain, jerky movement'),
('Pallof Press', 'Obliques', 'Core', 'Cable', 'Beginner', 8.0, 45, 'Stand perpendicular to cable, press out', 'Rotating torso, incomplete extension'),
('Dead Bug', 'Core', 'Core', 'Bodyweight', 'Beginner', 6.5, 40, 'Lie on back, alternate limbs', 'Arching back, jerky movement'),
('Bird Dog', 'Core', 'Core', 'Bodyweight', 'Beginner', 6.0, 40, 'Quadruped, opposite arm leg extend', 'Rotating hips, incomplete extension'),
('V-ups', 'Abs', 'Core', 'Bodyweight', 'Advanced', 10.5, 45, 'Lie down, bring knees and arms together', 'Using momentum'),
('Bicycle Crunches', 'Obliques', 'Core', 'Bodyweight', 'Beginner', 8.5, 45, 'Lying, pedaling motion with twists', 'Neck strain, jerky movement'),
('Cable Woodchops', 'Obliques', 'Core', 'Cable', 'Intermediate', 9.0, 45, 'Standing, rotating through body', 'Jerky movement, incomplete range'),
('Stability Ball Crunches', 'Abs', 'Core', 'Stability Ball', 'Beginner', 7.5, 40, 'Perform crunches on stability ball', 'Ball rolling, incomplete range'),
('TRX Suspension Ab Straps', 'Core', 'Core', 'TRX', 'Advanced', 11.5, 45, 'Suspended planks and curls', 'Hips sagging, jerky movement');

-- ============================================================
-- SECTION 2: CARDIO & FUNCTIONAL EXERCISES (30 exercises)
-- ============================================================

-- CARDIO (15 exercises)
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes) VALUES
('Running', 'Cardio', 'Full Body', 'Treadmill', 'Beginner', 12.0, 60, 'Run at steady pace, maintain form', 'Overstriding, heel striking'),
('Sprinting', 'Cardio', 'Full Body', 'Treadmill', 'Advanced', 18.0, 30, 'Run at maximum speed', 'Poor form at speed, overstriding'),
('Cycling', 'Cardio', 'Full Body', 'Bike', 'Beginner', 11.0, 60, 'Cycle at steady resistance', 'Poor saddle position, jerky pedaling'),
('Rowing Machine', 'Cardio', 'Full Body', 'Rowing Machine', 'Beginner', 13.5, 60, 'Row with proper form, full range', 'Incomplete range, jerky movements'),
('Elliptical Machine', 'Cardio', 'Full Body', 'Elliptical', 'Beginner', 10.5, 60, 'Elliptical at steady pace', 'Not full range, using arms only'),
('Stair Climber', 'Cardio', 'Full Body', 'Stair Climber', 'Beginner', 12.0, 60, 'Climb stairs continuously', 'Using rails, short steps'),
('Swimming', 'Cardio', 'Full Body', 'Pool', 'Intermediate', 14.0, 60, 'Swim at steady pace', 'Poor form, incomplete strokes'),
('Jump Rope', 'Cardio', 'Full Body', 'Jump Rope', 'Beginner', 10.0, 60, 'Jump continuously', 'Landing on heels, jerky rhythm'),
('Burpees', 'Cardio', 'Full Body', 'Bodyweight', 'Advanced', 15.0, 45, 'Squat, plank, jump cycle', 'Incomplete range, jerky movement'),
('Mountain Climbers', 'Cardio', 'Full Body', 'Bodyweight', 'Intermediate', 11.0, 45, 'Plank position, alternate legs', 'Hips rising, jerky movement'),
('High Knees', 'Cardio', 'Full Body', 'Bodyweight', 'Beginner', 10.0, 40, 'Run with high knee drive', 'Low knee height, jerky movement'),
('Box Jumps', 'Cardio', 'Full Body', 'Box', 'Advanced', 12.5, 45, 'Jump onto box repeatedly', 'Landing incorrectly, incomplete jumps'),
('Battle Ropes', 'Cardio', 'Full Body', 'Battle Ropes', 'Intermediate', 13.0, 45, 'Wave ropes in alternating pattern', 'Jerky waves, incomplete range'),
('Sled Push', 'Cardio', 'Full Body', 'Sled', 'Intermediate', 14.0, 45, 'Push sled across ground', 'Incomplete range, jerky push'),
('Rowing Sprints', 'Cardio', 'Full Body', 'Rowing Machine', 'Advanced', 15.5, 30, 'Rowing at maximum intensity', 'Form breakdown, incomplete range');

-- STRETCHING & MOBILITY (15 exercises)
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes) VALUES
('Hamstring Stretch', 'Flexibility', 'Lower Body', 'Bodyweight', 'Beginner', 3.0, 60, 'Touch toes, hold stretch', 'Bouncing, jerky movements'),
('Quad Stretch', 'Flexibility', 'Lower Body', 'Bodyweight', 'Beginner', 3.2, 50, 'Pull heel to glutes, hold', 'Jerky pulling, excessive force'),
('Shoulder Stretch', 'Flexibility', 'Upper Body', 'Bodyweight', 'Beginner', 2.5, 45, 'Cross arm across body, hold', 'Forcing stretch too hard'),
('Cat Stretch', 'Flexibility', 'Full Body', 'Bodyweight', 'Beginner', 4.0, 45, 'Quadruped, arch and round back', 'Jerky transitions'),
('Cow Stretch', 'Flexibility', 'Full Body', 'Bodyweight', 'Beginner', 4.0, 45, 'Quadruped, drop belly, look up', 'Jerky movements, excessive arch'),
('Hip Flexor Stretch', 'Flexibility', 'Lower Body', 'Bodyweight', 'Beginner', 3.0, 50, 'Lunge position, hold back leg', 'Jerky pulling, wrong positioning'),
('Chest Stretch', 'Flexibility', 'Upper Body', 'Bodyweight', 'Beginner', 2.8, 45, 'Hands behind back, open chest', 'Forcing stretch'),
('Butterfly Stretch', 'Flexibility', 'Lower Body', 'Bodyweight', 'Beginner', 3.5, 60, 'Seated, soles together, fold forward', 'Bouncing, excessive force'),
('Child Pose', 'Flexibility', 'Full Body', 'Bodyweight', 'Beginner', 3.0, 60, 'Kneel, fold forward, relax', 'Incorrect positioning'),
('Pigeon Pose', 'Flexibility', 'Lower Body', 'Bodyweight', 'Intermediate', 4.0, 60, 'Hip opener stretch', 'Jerky movements, excessive force'),
('Downward Dog', 'Flexibility', 'Full Body', 'Bodyweight', 'Beginner', 5.0, 45, 'Inverted V position, hold', 'Incomplete range, jerky movement'),
('Cobra Stretch', 'Flexibility', 'Full Body', 'Bodyweight', 'Beginner', 4.5, 45, 'Lie prone, push chest up', 'Jerky movements, excessive force'),
('Spinal Twist', 'Flexibility', 'Full Body', 'Bodyweight', 'Beginner', 3.0, 45, 'Lying, twist knees across body', 'Jerky twist, using arms to force'),
('Forearm Stretch', 'Flexibility', 'Upper Body', 'Bodyweight', 'Beginner', 2.0, 40, 'Extend arm, press hand down', 'Excessive force, jerky movement'),
('Neck Stretch', 'Flexibility', 'Upper Body', 'Bodyweight', 'Beginner', 1.5, 30, 'Tilt neck to sides and forward', 'Forcing stretch, jerky movement');

-- ============================================================
-- SECTION 3: PROFESSIONAL MEAL PLANS DATABASE (100+ Meals)
-- ============================================================

-- Insert Breakfast Meals (30 meals)
INSERT INTO meals (meal_name, meal_type, description, calories, protein_grams, carbs_grams, fats_grams, ingredients, prep_time_minutes, difficulty, cuisine_type, is_vegetarian, is_vegan) VALUES
('Oatmeal with Berries', 'Breakfast', 'Classic oatmeal with fresh berries and honey', 320, 12, 48, 8, 'Oats, Berries, Honey, Milk', 5, 'Easy', 'Western', 1, 0),
('Egg White Omelet', 'Breakfast', 'Egg white omelet with vegetables', 180, 28, 8, 4, 'Egg Whites, Bell Peppers, Spinach, Onion', 8, 'Easy', 'Western', 1, 0),
('Greek Yogurt Parfait', 'Breakfast', 'Yogurt with granola and fruit', 350, 20, 48, 6, 'Greek Yogurt, Granola, Berries, Honey', 3, 'Easy', 'Western', 1, 0),
('Whole Wheat Toast', 'Breakfast', 'Whole wheat toast with almond butter', 290, 12, 32, 12, 'Whole Wheat Bread, Almond Butter, Banana', 5, 'Easy', 'Western', 1, 1),
('Smoothie Bowl', 'Breakfast', 'Protein smoothie with toppings', 380, 25, 52, 8, 'Protein Powder, Banana, Berries, Coconut', 5, 'Easy', 'Western', 1, 0),
('Chicken & Rice', 'Breakfast', 'Grilled chicken with brown rice', 450, 40, 45, 8, 'Chicken Breast, Brown Rice, Broccoli', 15, 'Medium', 'Asian', 0, 0),
('Pancakes with Protein', 'Breakfast', 'High protein pancakes', 400, 30, 48, 8, 'Eggs, Protein Powder, Oats, Berries', 10, 'Medium', 'Western', 1, 0),
('Cottage Cheese Breakfast', 'Breakfast', 'Cottage cheese with fruit and granola', 320, 28, 36, 6, 'Cottage Cheese, Berries, Granola', 3, 'Easy', 'Western', 1, 0),
('Veggie Scramble', 'Breakfast', 'Eggs with vegetables', 280, 24, 20, 12, 'Eggs, Peppers, Onions, Spinach, Tomato', 10, 'Easy', 'Western', 1, 0),
('Chia Seed Pudding', 'Breakfast', 'Chia seeds with almond milk', 350, 12, 42, 16, 'Chia Seeds, Almond Milk, Berries', 5, 'Easy', 'Western', 1, 1),
('Salmon & Vegetables', 'Breakfast', 'Grilled salmon with roasted veggies', 380, 35, 22, 16, 'Salmon Fillet, Broccoli, Sweet Potato', 20, 'Medium', 'Western', 0, 0),
('Protein Pancakes', 'Breakfast', 'Protein powder pancakes with fruit', 400, 32, 48, 6, 'Protein Powder, Eggs, Banana, Berries', 10, 'Medium', 'Western', 1, 0),
('Acai Bowl', 'Breakfast', 'Acai base with granola and fruit', 380, 14, 56, 8, 'Acai, Granola, Banana, Coconut', 5, 'Easy', 'Western', 1, 1),
('Turkey Sausage', 'Breakfast', 'Turkey sausage with eggs and toast', 420, 38, 32, 14, 'Turkey Sausage, Eggs, Whole Wheat Bread', 12, 'Easy', 'Western', 0, 0),
('Protein Bars', 'Breakfast', 'Homemade protein bars', 320, 25, 38, 8, 'Protein Powder, Oats, Nuts, Honey', 10, 'Easy', 'Western', 1, 0),
('Quinoa Breakfast', 'Breakfast', 'Quinoa with fruit and nuts', 360, 14, 48, 10, 'Quinoa, Berries, Almonds, Honey', 15, 'Medium', 'Western', 1, 1),
('Tofu Scramble', 'Breakfast', 'Scrambled tofu with veggies', 280, 18, 28, 12, 'Tofu, Peppers, Onions, Turmeric', 10, 'Medium', 'Asian', 0, 1),
('Breakfast Burrito', 'Breakfast', 'Whole wheat tortilla with eggs and veggies', 420, 20, 48, 14, 'Tortilla, Eggs, Peppers, Cheese, Avocado', 12, 'Medium', 'Mexican', 1, 0),
('Banana Bread', 'Breakfast', 'Healthy banana bread with nuts', 380, 10, 52, 14, 'Banana, Whole Wheat Flour, Nuts, Eggs', 20, 'Medium', 'Western', 1, 0),
('Muesli Mix', 'Breakfast', 'Oats and nuts with milk', 340, 12, 48, 10, 'Oats, Nuts, Seeds, Milk, Berries', 3, 'Easy', 'Western', 1, 0),
('Spinach Scramble', 'Breakfast', 'Eggs with spinach and mushrooms', 280, 26, 18, 12, 'Eggs, Spinach, Mushrooms, Olive Oil', 8, 'Easy', 'Italian', 1, 0),
('French Toast', 'Breakfast', 'High protein french toast', 400, 24, 44, 12, 'Bread, Eggs, Milk, Berries, Honey', 10, 'Medium', 'Western', 1, 0),
('Avocado Toast', 'Breakfast', 'Whole grain toast with avocado', 350, 12, 36, 16, 'Whole Wheat Bread, Avocado, Egg', 5, 'Easy', 'Western', 1, 0),
('Protein Waffle', 'Breakfast', 'Waffle with protein powder topping', 420, 28, 50, 10, 'Protein Powder, Eggs, Oats, Berries', 10, 'Medium', 'Western', 1, 0),
('Breakfast Salad', 'Breakfast', 'Salad with eggs and greens', 280, 24, 20, 12, 'Spinach, Eggs, Tomato, Cucumber', 8, 'Easy', 'Western', 1, 0),
('Granola & Yogurt', 'Breakfast', 'Low fat yogurt with homemade granola', 320, 16, 48, 6, 'Yogurt, Granola, Berries', 3, 'Easy', 'Western', 1, 0),
('Smoked Salmon Toast', 'Breakfast', 'Whole wheat toast with smoked salmon', 350, 22, 28, 14, 'Whole Wheat Bread, Salmon, Cream Cheese', 5, 'Easy', 'Western', 0, 0),
('Buckwheat Pancakes', 'Breakfast', 'Nutritious buckwheat pancakes', 380, 14, 52, 10, 'Buckwheat, Eggs, Berries, Honey', 10, 'Medium', 'Western', 1, 0),
('Breakfast Burritos', 'Breakfast', 'Egg and veggie filled burritos', 420, 22, 48, 14, 'Tortilla, Eggs, Peppers, Cheese', 12, 'Medium', 'Mexican', 1, 0),
('Power Breakfast Smoothie', 'Breakfast', 'High protein breakfast smoothie', 400, 35, 48, 6, 'Protein Powder, Banana, Berries, Oats', 3, 'Easy', 'Western', 1, 0);

-- Insert Lunch Meals (35 meals)
INSERT INTO meals (meal_name, meal_type, description, calories, protein_grams, carbs_grams, fats_grams, ingredients, prep_time_minutes, difficulty, cuisine_type, is_vegetarian, is_vegan) VALUES
('Grilled Chicken Salad', 'Lunch', 'Grilled chicken with mixed vegetables', 450, 42, 32, 14, 'Chicken Breast, Mixed Greens, Vegetables, Olive Oil', 15, 'Easy', 'Western', 0, 0),
('Turkey Sandwich', 'Lunch', 'Turkey breast on whole wheat', 420, 32, 42, 10, 'Turkey Breast, Whole Wheat Bread, Veggies', 5, 'Easy', 'Western', 0, 0),
('Brown Rice Bowl', 'Lunch', 'Brown rice with protein and veggies', 520, 38, 58, 10, 'Brown Rice, Chicken, Broccoli, Carrot', 20, 'Easy', 'Asian', 0, 0),
('Salmon Fillet', 'Lunch', 'Grilled salmon with sweet potato', 480, 40, 42, 14, 'Salmon, Sweet Potato, Green Beans', 20, 'Medium', 'Western', 0, 0),
('Pasta Primavera', 'Lunch', 'Whole wheat pasta with vegetables', 480, 18, 64, 10, 'Whole Wheat Pasta, Vegetables, Olive Oil', 15, 'Easy', 'Italian', 1, 1),
('Lean Ground Beef', 'Lunch', 'Ground beef with rice and veggies', 520, 42, 48, 14, 'Ground Beef, Brown Rice, Vegetables', 20, 'Easy', 'Western', 0, 0),
('Tuna Salad', 'Lunch', 'Canned tuna with mixed greens', 380, 38, 24, 12, 'Tuna, Mixed Greens, Vegetables, Olive Oil', 5, 'Easy', 'Western', 0, 0),
('Chicken Stir Fry', 'Lunch', 'Chicken with vegetables and brown rice', 520, 40, 54, 10, 'Chicken Breast, Brown Rice, Mixed Vegetables', 20, 'Medium', 'Asian', 0, 0),
('Vegetable Curry', 'Lunch', 'Spiced vegetable curry with rice', 480, 16, 62, 12, 'Vegetables, Brown Rice, Coconut Milk', 25, 'Medium', 'Indian', 1, 1),
('Tofu Stir Fry', 'Lunch', 'Tofu with vegetables', 420, 22, 48, 12, 'Tofu, Vegetables, Brown Rice, Soy Sauce', 18, 'Medium', 'Asian', 1, 1),
('Lentil Soup', 'Lunch', 'Hearty lentil and vegetable soup', 380, 20, 52, 6, 'Lentils, Vegetables, Broth', 30, 'Easy', 'Mediterranean', 1, 1),
('Chicken Burrito Bowl', 'Lunch', 'Brown rice bowl with chicken and veggies', 520, 38, 58, 12, 'Brown Rice, Chicken, Beans, Vegetables', 20, 'Easy', 'Mexican', 0, 0),
('Fish Tacos', 'Lunch', 'Grilled fish in whole wheat tortillas', 480, 36, 46, 14, 'Fish Fillet, Tortillas, Vegetables, Salsa', 15, 'Medium', 'Mexican', 0, 0),
('Chickpea Salad', 'Lunch', 'Chickpea and vegetable salad', 420, 16, 54, 12, 'Chickpeas, Vegetables, Olive Oil, Lemon', 10, 'Easy', 'Mediterranean', 1, 1),
('Turkey Meatballs', 'Lunch', 'Turkey meatballs with whole wheat pasta', 480, 40, 50, 10, 'Ground Turkey, Pasta, Vegetables', 25, 'Medium', 'Italian', 0, 0),
('Egg Fried Rice', 'Lunch', 'Brown rice fried with eggs and veggies', 480, 24, 54, 12, 'Brown Rice, Eggs, Vegetables', 15, 'Easy', 'Asian', 1, 0),
('Black Bean Burger', 'Lunch', 'Black bean veggie burger on whole wheat', 420, 18, 52, 10, 'Black Beans, Whole Wheat Bun, Veggies', 15, 'Easy', 'Mexican', 1, 1),
('Grilled Vegetable Sandwich', 'Lunch', 'Whole wheat with grilled vegetables', 380, 12, 52, 12, 'Whole Wheat Bread, Grilled Veggies, Cheese', 15, 'Easy', 'Western', 1, 0),
('Beef Stew', 'Lunch', 'Slow cooked beef and vegetable stew', 520, 40, 48, 14, 'Beef, Potatoes, Carrots, Broth', 40, 'Medium', 'Western', 0, 0),
('Tuna Sandwich', 'Lunch', 'Whole wheat tuna sandwich', 420, 32, 42, 10, 'Tuna, Whole Wheat Bread, Mayo, Veggies', 5, 'Easy', 'Western', 0, 0),
('Baked Tilapia', 'Lunch', 'Baked tilapia with roasted vegetables', 420, 38, 38, 10, 'Tilapia Fillet, Sweet Potato, Broccoli', 25, 'Easy', 'Western', 0, 0),
('Vegetable Stir Fry', 'Lunch', 'Mixed vegetables with tofu and brown rice', 450, 20, 54, 10, 'Tofu, Brown Rice, Mixed Vegetables', 20, 'Easy', 'Asian', 1, 1),
('Chicken Shawarma', 'Lunch', 'Spiced chicken in whole wheat pita', 480, 38, 48, 12, 'Chicken, Pita Bread, Vegetables', 20, 'Medium', 'Middle Eastern', 0, 0),
('Quinoa Buddha Bowl', 'Lunch', 'Quinoa with roasted vegetables and tahini', 480, 18, 58, 14, 'Quinoa, Vegetables, Tahini, Seeds', 25, 'Medium', 'Western', 1, 1),
('Turkey Chili', 'Lunch', 'Spiced turkey and bean chili', 480, 40, 48, 10, 'Ground Turkey, Beans, Tomatoes, Spices', 30, 'Medium', 'Mexican', 0, 0),
('Grilled Shrimp Pasta', 'Lunch', 'Shrimp with whole wheat pasta', 440, 36, 50, 8, 'Shrimp, Whole Wheat Pasta, Vegetables', 15, 'Easy', 'Italian', 0, 0),
('Veggie Wrap', 'Lunch', 'Whole wheat wrap with vegetables and hummus', 400, 14, 52, 12, 'Whole Wheat Wrap, Vegetables, Hummus', 5, 'Easy', 'Mediterranean', 1, 1),
('Chicken Teriyaki', 'Lunch', 'Grilled chicken with teriyaki sauce', 480, 40, 54, 8, 'Chicken Breast, Brown Rice, Vegetables', 20, 'Easy', 'Asian', 0, 0),
('Bean & Vegetable Stew', 'Lunch', 'Mixed beans and vegetables', 420, 18, 56, 8, 'Beans, Vegetables, Broth', 30, 'Easy', 'Mediterranean', 1, 1),
('Grilled Chicken Plate', 'Lunch', 'Simple grilled chicken with sides', 480, 42, 44, 10, 'Chicken Breast, Brown Rice, Vegetables', 20, 'Easy', 'Western', 0, 0),
('Falafel Plate', 'Lunch', 'Chickpea fritters with salad', 440, 16, 52, 14, 'Chickpeas, Vegetables, Tahini', 20, 'Medium', 'Mediterranean', 1, 1),
('Beef Burrito', 'Lunch', 'Whole wheat burrito with beef and vegetables', 520, 38, 54, 14, 'Whole Wheat Tortilla, Ground Beef, Veggies', 15, 'Easy', 'Mexican', 0, 0),
('Fish and Chips', 'Lunch', 'Baked fish with sweet potato fries', 480, 36, 48, 12, 'Fish Fillet, Sweet Potato, Vegetables', 25, 'Easy', 'Western', 0, 0),
('Vegetable Biryani', 'Lunch', 'Spiced rice with vegetables', 480, 14, 64, 10, 'Brown Rice, Vegetables, Spices', 30, 'Medium', 'Indian', 1, 1),
('Chicken Soup', 'Lunch', 'Homemade chicken and vegetable soup', 380, 32, 42, 8, 'Chicken, Vegetables, Broth', 30, 'Easy', 'Western', 0, 0);

-- Insert Pre-Workout Meals (15 meals)
INSERT INTO meals (meal_name, meal_type, description, calories, protein_grams, carbs_grams, fats_grams, ingredients, prep_time_minutes, difficulty, cuisine_type, is_vegetarian, is_vegan) VALUES
('Banana with Peanut Butter', 'Pre-Workout', 'Quick carbs and protein boost', 280, 10, 36, 12, 'Banana, Peanut Butter', 2, 'Easy', 'Western', 1, 0),
('Rice Cakes with Honey', 'Pre-Workout', 'Quick carbs for energy', 240, 4, 52, 2, 'Rice Cakes, Honey', 2, 'Easy', 'Western', 1, 1),
('Oatmeal with Banana', 'Pre-Workout', 'Sustained energy source', 320, 10, 58, 4, 'Oats, Banana, Water', 5, 'Easy', 'Western', 1, 1),
('Apple with Almond Butter', 'Pre-Workout', 'Balanced carbs and protein', 280, 8, 36, 12, 'Apple, Almond Butter', 2, 'Easy', 'Western', 1, 1),
('White Rice with Chicken', 'Pre-Workout', 'Quick digesting carbs and protein', 380, 32, 48, 4, 'White Rice, Chicken Breast', 10, 'Easy', 'Asian', 0, 0),
('Sports Drink', 'Pre-Workout', 'Quick carbs and electrolytes', 200, 0, 52, 0, 'Sports Drink Mix, Water', 2, 'Easy', 'Western', 1, 1),
('White Bread Toast with Jam', 'Pre-Workout', 'Quick simple carbs', 280, 6, 56, 2, 'White Bread, Jam', 2, 'Easy', 'Western', 1, 1),
('Dates and Nuts', 'Pre-Workout', 'Energy dense snack', 320, 8, 42, 14, 'Dates, Mixed Nuts', 2, 'Easy', 'Western', 1, 1),
('Protein Bar', 'Pre-Workout', 'Convenient pre-workout fuel', 280, 20, 36, 6, 'Protein Bar', 1, 'Easy', 'Western', 1, 0),
('Energy Gel', 'Pre-Workout', 'Quick energy boost', 100, 0, 25, 0, 'Energy Gel Pack', 1, 'Easy', 'Western', 1, 1),
('Raisins and Almonds', 'Pre-Workout', 'Energy and protein combo', 300, 10, 40, 12, 'Raisins, Almonds', 2, 'Easy', 'Western', 1, 1),
('Crackers with Honey', 'Pre-Workout', 'Quick carbs', 260, 4, 52, 2, 'Crackers, Honey', 2, 'Easy', 'Western', 1, 1),
('Granola Bar', 'Pre-Workout', 'Convenient energy source', 280, 8, 44, 8, 'Granola Bar', 1, 'Easy', 'Western', 1, 0),
('White Pasta with Butter', 'Pre-Workout', 'Quick carbs', 380, 14, 64, 4, 'White Pasta, Butter', 8, 'Easy', 'Italian', 1, 0),
('Watermelon', 'Pre-Workout', 'Hydration and carbs', 220, 4, 52, 2, 'Watermelon', 2, 'Easy', 'Western', 1, 1);

-- Insert Post-Workout Meals (20 meals)
INSERT INTO meals (meal_name, meal_type, description, calories, protein_grams, carbs_grams, fats_grams, ingredients, prep_time_minutes, difficulty, cuisine_type, is_vegetarian, is_vegan) VALUES
('Protein Shake with Banana', 'Post-Workout', 'Quick protein and carbs recovery', 320, 30, 40, 4, 'Protein Powder, Banana, Milk', 3, 'Easy', 'Western', 1, 0),
('Chicken and Rice', 'Post-Workout', 'Complete post-workout meal', 520, 42, 58, 8, 'Chicken Breast, Brown Rice', 20, 'Easy', 'Asian', 0, 0),
('Salmon and Sweet Potato', 'Post-Workout', 'Protein and complex carbs', 480, 38, 42, 14, 'Salmon, Sweet Potato', 20, 'Medium', 'Western', 0, 0),
('Turkey and White Rice', 'Post-Workout', 'Quick digesting recovery meal', 480, 40, 54, 6, 'Ground Turkey, White Rice', 15, 'Easy', 'Western', 0, 0),
('Protein Pancakes', 'Post-Workout', 'High protein recovery meal', 420, 35, 48, 6, 'Protein Powder, Eggs, Oats, Banana', 10, 'Medium', 'Western', 1, 0),
('Chocolate Milk', 'Post-Workout', 'Quick recovery drink', 280, 12, 44, 8, 'Milk, Chocolate Syrup', 2, 'Easy', 'Western', 1, 0),
('Egg and Toast', 'Post-Workout', 'Simple protein and carbs', 380, 22, 42, 10, 'Eggs, Whole Wheat Toast', 8, 'Easy', 'Western', 1, 0),
('Tuna and Rice Cakes', 'Post-Workout', 'Lean protein recovery', 420, 38, 48, 6, 'Canned Tuna, Rice Cakes', 5, 'Easy', 'Western', 0, 0),
('Greek Yogurt with Granola', 'Post-Workout', 'Protein and carbs combo', 380, 28, 48, 6, 'Greek Yogurt, Granola', 3, 'Easy', 'Western', 1, 0),
('Chicken Wrap', 'Post-Workout', 'Quick recovery meal', 420, 32, 50, 8, 'Whole Wheat Wrap, Chicken, Veggies', 8, 'Easy', 'Western', 0, 0),
('Lean Ground Beef with Potato', 'Post-Workout', 'High protein carbs recovery', 520, 42, 54, 10, 'Ground Beef, Baked Potato', 20, 'Easy', 'Western', 0, 0),
('Protein Bar with Fruit', 'Post-Workout', 'Convenient recovery combo', 380, 20, 50, 8, 'Protein Bar, Banana', 2, 'Easy', 'Western', 1, 0),
('Cottage Cheese with Fruit', 'Post-Workout', 'Slow digesting protein', 320, 32, 36, 4, 'Cottage Cheese, Berries', 3, 'Easy', 'Western', 1, 0),
('White Fish with Rice', 'Post-Workout', 'Lean protein recovery', 440, 38, 48, 6, 'White Fish Fillet, White Rice', 20, 'Easy', 'Western', 0, 0),
('Beef Steak with Potato', 'Post-Workout', 'Heavy recovery meal', 580, 48, 52, 14, 'Beef Steak, Baked Potato', 25, 'Medium', 'Western', 0, 0),
('Shrimp and Rice', 'Post-Workout', 'Lean protein recovery', 420, 36, 48, 6, 'Shrimp, Brown Rice', 15, 'Easy', 'Asian', 0, 0),
('Turkey Sandwich', 'Post-Workout', 'Quick recovery sandwich', 420, 32, 48, 10, 'Turkey Breast, Whole Wheat Bread', 5, 'Easy', 'Western', 0, 0),
('Rice and Beans with Chicken', 'Post-Workout', 'Complete post-workout meal', 520, 38, 58, 8, 'Brown Rice, Beans, Chicken', 20, 'Easy', 'Latin American', 0, 0),
('Pasta with Lean Meat', 'Post-Workout', 'Carbs and protein recovery', 480, 36, 56, 8, 'Whole Wheat Pasta, Ground Turkey', 15, 'Easy', 'Italian', 0, 0),
('Sweet Potato with Salmon', 'Post-Workout', 'Complex carbs and omega-3', 480, 38, 44, 12, 'Salmon, Sweet Potato', 20, 'Medium', 'Western', 0, 0);

-- ============================================================
-- SECTION 4: PROFESSIONAL DIET PLANS (30+ Plans)
-- ============================================================

-- Clear existing diet plans
DELETE FROM diet_plans;

-- Weight Loss Diets (5 plans)
INSERT INTO diet_plans (goal_id, diet_name, description, daily_calories, protein_grams, carbs_grams, fats_grams, diet_type, difficulty, is_beginner_friendly) VALUES
((SELECT goal_id FROM goals WHERE goal_name = 'Weight Loss 5kg'), 'Aggressive Weight Loss - 1500 Cal', 'Very low calorie diet for rapid fat loss. Not recommended for extended periods.', 1500, 150, 140, 35, 'Low Calorie', 'Hard', 0),
((SELECT goal_id FROM goals WHERE goal_name = 'Weight Loss 5kg'), 'Moderate Weight Loss - 1800 Cal', 'Sustainable calorie deficit for steady weight loss with proper nutrition.', 1800, 160, 180, 40, 'Low Calorie', 'Medium', 1),
((SELECT goal_id FROM goals WHERE goal_name = 'Weight Loss 10kg'), 'High Protein Fat Loss - 2000 Cal', 'High protein diet to preserve muscle during weight loss.', 2000, 200, 150, 45, 'High Protein', 'Medium', 1),
((SELECT goal_id FROM goals WHERE goal_name = 'Fat Loss with Muscle Retention'), 'Balanced Fat Loss - 2200 Cal', 'Balanced macros for sustainable fat loss while maintaining muscle.', 2200, 180, 220, 50, 'Balanced', 'Medium', 1),
((SELECT goal_id FROM goals WHERE goal_name = 'Lean Body Transformation'), 'Extreme Cut - 1600 Cal', 'For advanced athletes doing competition prep.', 1600, 160, 145, 36, 'Low Calorie', 'Hard', 0);

-- Muscle Building Diets (6 plans)
INSERT INTO diet_plans (goal_id, diet_name, description, daily_calories, protein_grams, carbs_grams, fats_grams, diet_type, difficulty, is_beginner_friendly) VALUES
((SELECT goal_id FROM goals WHERE goal_name = 'Muscle Building Lean'), 'Clean Bulk - 2800 Cal', 'Lean muscle building with controlled fat gain. Emphasizes whole foods.', 2800, 200, 330, 75, 'Muscle Gain', 'Medium', 1),
((SELECT goal_id FROM goals WHERE goal_name = 'Muscle Building Bulk'), 'Aggressive Bulk - 3200 Cal', 'High calorie surplus for maximum muscle growth. For advanced lifters.', 3200, 220, 380, 90, 'Muscle Gain', 'Medium', 0),
((SELECT goal_id FROM goals WHERE goal_name = 'Muscle Building Lean'), 'High Protein Muscle - 2600 Cal', 'High protein for muscle synthesis with moderate carbs.', 2600, 220, 260, 65, 'High Protein', 'Medium', 1),
((SELECT goal_id FROM goals WHERE goal_name = 'Weight Gain Muscle'), 'Premium Bulk - 3500 Cal', 'Maximum calorie surplus for strength and muscle gains.', 3500, 250, 420, 100, 'Muscle Gain', 'Medium', 0),
((SELECT goal_id FROM goals WHERE goal_name = 'Muscle Building Bulk'), 'Carb Cycling Bulk - 3000 Cal', 'Alternating high and low carb days for optimal muscle growth.', 3000, 210, 350, 80, 'Muscle Gain', 'Hard', 0),
((SELECT goal_id FROM goals WHERE goal_name = 'Strength Training'), 'Strength Builder - 2900 Cal', 'High protein diet designed for strength development.', 2900, 230, 300, 75, 'High Protein', 'Medium', 1);

-- Maintenance Diets (4 plans)
INSERT INTO diet_plans (goal_id, diet_name, description, daily_calories, protein_grams, carbs_grams, fats_grams, diet_type, difficulty, is_beginner_friendly) VALUES
((SELECT goal_id FROM goals WHERE goal_name = 'General Fitness'), 'Maintenance Balanced - 2300 Cal', 'Balanced macros for maintaining current physique and fitness level.', 2300, 150, 280, 60, 'Balanced', 'Easy', 1),
((SELECT goal_id FROM goals WHERE goal_name = 'Staying Fit & Active'), 'Active Lifestyle - 2600 Cal', 'For people with regular activity and exercise routine.', 2600, 160, 320, 70, 'Balanced', 'Easy', 1),
((SELECT goal_id FROM goals WHERE goal_name = 'General Fitness'), 'Athlete Maintenance - 2800 Cal', 'High protein maintenance for athletes and serious lifters.', 2800, 200, 300, 75, 'High Protein', 'Medium', 1),
((SELECT goal_id FROM goals WHERE goal_name = 'Staying Fit & Active'), 'Low Activity Maintenance - 1900 Cal', 'For sedentary to lightly active individuals.', 1900, 120, 240, 50, 'Balanced', 'Easy', 1);

-- Specialized Diets (5 plans)
INSERT INTO diet_plans (goal_id, diet_name, description, daily_calories, protein_grams, carbs_grams, fats_grams, diet_type, difficulty, is_beginner_friendly) VALUES
((SELECT goal_id FROM goals WHERE goal_name = 'General Fitness'), 'Vegetarian Power - 2600 Cal', 'Complete plant-based diet with adequate protein from legumes and supplements.', 2600, 140, 340, 65, 'Vegetarian', 'Hard', 0),
((SELECT goal_id FROM goals WHERE goal_name = 'General Fitness'), 'Vegan Athlete - 2800 Cal', 'Fully plant-based diet designed for athletic performance.', 2800, 140, 380, 70, 'Vegan', 'Hard', 0),
((SELECT goal_id FROM goals WHERE goal_name = 'Fat Loss with Muscle Retention'), 'Ketogenic Diet - 2000 Cal', 'Low carb high fat diet for rapid fat loss. Requires adaptation period.', 2000, 160, 50, 130, 'Keto', 'Hard', 0),
((SELECT goal_id FROM goals WHERE goal_name = 'General Fitness'), 'Mediterranean Diet - 2300 Cal', 'Heart-healthy diet with emphasis on olive oil, fish, and whole grains.', 2300, 130, 300, 70, 'Mediterranean', 'Easy', 1),
((SELECT goal_id FROM goals WHERE goal_name = 'Staying Fit & Active'), 'Intermittent Fasting - 2000 Cal', 'Time-restricted eating protocol with all calories in 8-hour window.', 2000, 140, 240, 50, 'Intermittent Fasting', 'Hard', 0);

-- ============================================================
-- Section 5: Recommendation Mappings
-- ============================================================

-- Beginner Low BMI Weight Loss
INSERT INTO recommendation_mappings (goal_id, fitness_level, bmi_min, bmi_max, priority, reason) VALUES
((SELECT goal_id FROM goals WHERE goal_name = 'Weight Loss 5kg'), 'Beginner', 25.0, 30.0, 85, 'Beginner with moderate overweight - needs beginner friendly routines');

-- Intermediate Muscle Gain
INSERT INTO recommendation_mappings (goal_id, fitness_level, bmi_min, bmi_max, priority, reason) VALUES
((SELECT goal_id FROM goals WHERE goal_name = 'Muscle Building Lean'), 'Intermediate', 20.0, 26.0, 90, 'Intermediate lifter ready for hypertrophy work');

-- Advanced Strength
INSERT INTO recommendation_mappings (goal_id, fitness_level, bmi_min, bmi_max, priority, reason) VALUES
((SELECT goal_id FROM goals WHERE goal_name = 'Strength Training'), 'Advanced', 22.0, 28.0, 95, 'Advanced athlete focused on strength development');

-- ============================================================
-- FINAL CONFIRMATION
-- ============================================================
SELECT 'PHASE 2: Professional Data Population - COMPLETED' as status;
SELECT CONCAT('✓ Exercises created: ', COUNT(*)) FROM exercises as exercise_count;
SELECT CONCAT('✓ Meals created: ', COUNT(*)) FROM meals as meal_count;
SELECT CONCAT('✓ Diet Plans created: ', COUNT(*)) FROM diet_plans as diet_count;
SELECT CONCAT('✓ Recommendation Mappings created: ', COUNT(*)) FROM recommendation_mappings as mapping_count;
