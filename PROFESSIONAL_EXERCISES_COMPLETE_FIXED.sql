-- ================================================================================
-- CLUTCH - PROFESSIONAL EXERCISE LIBRARY (190+ exercises) - CORRECTED
-- Matches actual database schema
-- ================================================================================

USE clutch_fitness;

-- ================================================================================
-- CHEST EXERCISES (15 exercises)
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
('Smith Machine Bench Press', 'Chest', 'Pectorals', 'Smith Machine', 'Beginner', 10.8, 'Set bar at shoulder height, press upward in controlled motion', 'Bar path too forward, incomplete range, inconsistent pace', TRUE);

-- ================================================================================
-- BACK EXERCISES (20 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes, is_active) VALUES
('Deadlift', 'Back', 'Lats, Erector Spinae', 'Barbell', 'Advanced', 18.5, 'Stand with feet hip-width, grip bar, lower hips, drive through heels to stand', 'Rounding lower back, letting hips rise first, knees too far forward', TRUE),
('Conventional Deadlift', 'Back', 'Full Posterior Chain', 'Barbell', 'Advanced', 19.2, 'Shoulder-width stance, grip outside legs, explosive upward drive', 'Incomplete hip extension, rounded back, unequal pressure distribution', TRUE),
('Sumo Deadlift', 'Back', 'Glutes, Quads, Back', 'Barbell', 'Advanced', 17.8, 'Wide stance with toes out, shorter range of motion, drive through feet', 'Knees caving inward, forward torso lean, incomplete lockout', TRUE),
('Romanian Deadlift', 'Back', 'Hamstrings, Erector Spinae', 'Barbell', 'Intermediate', 14.2, 'Slight knee bend, hinge at hips, feel hamstring stretch', 'Excessive spinal rounding, knees too bent, jerky movements', TRUE),
('Barbell Rows', 'Back', 'Lats, Upper Back', 'Barbell', 'Advanced', 16.5, 'Bent over position, drive elbows back, squeeze shoulder blades together', 'Incomplete hip extension, excessive momentum, elbows away from body', TRUE),
('Pendulum Row', 'Back', 'Lats, Back', 'Machine', 'Advanced', 15.8, 'Sit on machine, grip handles, pull weight toward chest', 'Not sufficient range of motion, jerky pulling, incomplete extension', TRUE),
('Dumbbell Rows', 'Back', 'Lats, Rhomboids', 'Dumbbell', 'Intermediate', 13.5, 'Support with one knee, row dumbbell to hip, squeeze back', 'Unequal strength sides, torso rotation, incomplete lockout', TRUE),
('Single-arm Dumbbell Row', 'Back', 'Lats, Core', 'Dumbbell', 'Intermediate', 12.8, 'Stagger stance, row dumbbell explosively, maintain upright torso', 'Excessive rotation, unequal weight distribution, momentum pulling', TRUE),
('Cable Rows', 'Back', 'Lats, Back', 'Cable Machine', 'Intermediate', 12.2, 'Sit upright, grab handle, pull toward chest in controlled motion', 'Leaning back too far, incomplete range, jerky movements', TRUE),
('Seated Row Machine', 'Back', 'Lats, Rhomboids', 'Machine', 'Beginner', 11.5, 'Adjust seat height, grip handles, pull toward chest', 'Incomplete range of motion, excessive weight, rounded back', TRUE),
('Pull-ups', 'Back', 'Lats, Upper Back', 'Pull-up Bar', 'Advanced', 14.8, 'Hang from bar, pull body up until chin over bar, controlled lowering', 'Kipping motion, incomplete range, swinging body', TRUE),
('Assisted Pull-ups', 'Back', 'Lats, Upper Back', 'Machine', 'Intermediate', 12.5, 'Use machine assistance, full range of motion, focus on form', 'Too much assistance, incomplete range, rushing reps', TRUE),
('Lat Pulldown', 'Back', 'Lats', 'Cable Machine', 'Beginner', 9.8, 'Sit upright, grip wide, pull bar down to chest', 'Incomplete range, jerky movements, using momentum', TRUE),
('Wide Grip Lat Pulldown', 'Back', 'Lats, Width', 'Cable Machine', 'Beginner', 10.2, 'Wider grip than shoulder width, pull down emphasizing width', 'Grip too wide limiting range, jerky movements', TRUE),
('Narrow Grip Lat Pulldown', 'Back', 'Lats, Depth', 'Cable Machine', 'Beginner', 9.5, 'Close grip position, pull down emphasizing depth', 'Elbows flaring, incomplete range, excessive weight', TRUE),
('Chin-ups', 'Back', 'Lats, Biceps', 'Pull-up Bar', 'Advanced', 13.2, 'Underhand grip, pull body up, controlled descent', 'Swinging body, incomplete range, neck strain', TRUE),
('Face Pulls', 'Back', 'Rear Deltoids, Upper Back', 'Cable Machine', 'Beginner', 6.5, 'High cable, rope attachment, pull toward face separating rope ends', 'Using momentum, too much weight, insufficient range', TRUE),
('Barbell Shrugs', 'Back', 'Upper Trapezius', 'Barbell', 'Beginner', 7.2, 'Hold barbell at hips, shrug shoulders up toward ears', 'Rolling shoulders, incomplete range, jerky movements', TRUE),
('Dumbbell Shrugs', 'Back', 'Upper Trapezius', 'Dumbbell', 'Beginner', 6.8, 'Hold dumbbells at sides, shrug upward with control', 'Unequal height, rolling shoulders forward, momentum', TRUE),
('Hyperextensions', 'Back', 'Erector Spinae, Glutes', 'Machine', 'Intermediate', 8.5, 'Pad at hip level, lower torso, extend back up', 'Excessive range beyond horizontal, jerky movements, momentum', TRUE);

-- ================================================================================
-- SHOULDER EXERCISES (15 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes, is_active) VALUES
('Military Press', 'Shoulders', 'Deltoids, Triceps', 'Barbell', 'Advanced', 13.2, 'Stand upright, press bar from shoulders overhead, full lockout', 'Excessive arch, elbows too wide, unequal pressing', TRUE),
('Dumbbell Shoulder Press', 'Shoulders', 'Deltoids', 'Dumbbell', 'Intermediate', 12.5, 'Press dumbbells from shoulder height, maintain control', 'Unequal arm strength, swinging weights, incomplete lockout', TRUE),
('Smith Machine Shoulder Press', 'Shoulders', 'Deltoids', 'Smith Machine', 'Intermediate', 11.8, 'Adjust safety bars, press in controlled motion', 'Bar path too far forward, incomplete range, jerky movements', TRUE),
('Machine Shoulder Press', 'Shoulders', 'Deltoids', 'Machine', 'Beginner', 10.5, 'Adjust seat, grip handles, press forward with control', 'Excessive weight, incomplete range, jerky movements', TRUE),
('Lateral Raises', 'Shoulders', 'Lateral Deltoids', 'Dumbbell', 'Beginner', 6.2, 'Slight knee bend, raise dumbbells to shoulder height, slight forward angle', 'Jerky movements, excessive swinging, arms too low', TRUE),
('Cable Lateral Raises', 'Shoulders', 'Lateral Deltoids', 'Cable Machine', 'Beginner', 6.5, 'Stand upright, raise cable handles to shoulder height', 'Using momentum, incomplete range, arm crossing body', TRUE),
('Machine Lateral Raise', 'Shoulders', 'Lateral Deltoids', 'Machine', 'Beginner', 5.8, 'Adjust machine, press arms out to sides', 'Incomplete range, excessive weight, jerky movements', TRUE),
('Front Raises', 'Shoulders', 'Anterior Deltoids', 'Dumbbell', 'Beginner', 5.5, 'Hold dumbbells at hips, raise to shoulder height', 'Swinging weights, excessive momentum, elbows bent', TRUE),
('Upright Rows', 'Shoulders', 'Deltoids, Traps', 'Barbell', 'Intermediate', 9.8, 'Pull bar up along body to chin height, elbows high', 'Excessive wrist bend, elbows too narrow, incomplete range', TRUE),
('Dumbbell Upright Rows', 'Shoulders', 'Deltoids', 'Dumbbell', 'Intermediate', 9.2, 'Pull dumbbells up keeping close to body', 'Unequal pulling, excessive wrist bend, jerky movements', TRUE),
('Reverse Pec Deck', 'Shoulders', 'Rear Deltoids', 'Machine', 'Beginner', 6.8, 'Sit upright, pull handles back with straight arms', 'Jerky movements, insufficient range, excessive weight', TRUE),
('Reverse Flyes', 'Shoulders', 'Rear Deltoids', 'Dumbbell', 'Beginner', 6.2, 'Hinge at hips, raise dumbbells out to sides', 'Excessive momentum, incomplete range, swinging weights', TRUE),
('Cable Reverse Flyes', 'Shoulders', 'Rear Deltoids', 'Cable Machine', 'Beginner', 5.8, 'Pull cables across body in controlled arc', 'Using momentum, incomplete range, jerky movements', TRUE),
('Shoulder Shrugs', 'Shoulders', 'Trapezius', 'Dumbbell', 'Beginner', 5.2, 'Hold dumbbells, shrug shoulders upward', 'Rolling shoulders, insufficient range, momentum', TRUE),
('Plate Raises', 'Shoulders', 'Deltoids', 'Plate', 'Intermediate', 7.2, 'Hold weight plate, raise in front of chest', 'Momentum, incomplete range, jerky movements', TRUE);

-- ================================================================================
-- ARM EXERCISES - BICEPS (12 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes, is_active) VALUES
('Barbell Curls', 'Biceps', 'Biceps', 'Barbell', 'Intermediate', 8.2, 'Grip shoulder-width, curl upward with control, squeeze biceps', 'Swinging bar, elbows moving, incomplete range', TRUE),
('Dumbbell Curls', 'Biceps', 'Biceps', 'Dumbbell', 'Intermediate', 7.8, 'Curl dumbbells upward, maintain stable position', 'Unequal arm strength, swinging weights, momentum', TRUE),
('Incline Dumbbell Curls', 'Biceps', 'Biceps', 'Dumbbell', 'Intermediate', 8.5, 'Incline bench setting, greater range of motion, controlled curl', 'Not using full incline, swinging weights, jerky movements', TRUE),
('Machine Curl', 'Biceps', 'Biceps', 'Machine', 'Beginner', 7.2, 'Adjust machine seat, curl in smooth controlled motion', 'Excessive weight, incomplete range, jerky movements', TRUE),
('Cable Curls', 'Biceps', 'Biceps', 'Cable Machine', 'Beginner', 7.5, 'Grab handle, curl upward with constant tension', 'Jerky movements, using momentum, incomplete range', TRUE),
('EZ Bar Curls', 'Biceps', 'Biceps', 'EZ Bar', 'Intermediate', 8.0, 'Curl EZ bar upward reducing wrist strain', 'Excessive wrist bend, swinging bar, incomplete lockout', TRUE),
('Preacher Curls', 'Biceps', 'Biceps', 'Barbell', 'Intermediate', 9.2, 'Arms supported on preacher bench, curl barbell upward', 'Incomplete range, jerky movements, excessive weight', TRUE),
('Dumbbell Preacher Curls', 'Biceps', 'Biceps', 'Dumbbell', 'Intermediate', 8.8, 'Support arms, curl dumbbells with control', 'Unequal arm strength, incomplete range, momentum', TRUE),
('Cable Preacher Curls', 'Biceps', 'Biceps', 'Cable Machine', 'Beginner', 8.0, 'Use cable on preacher bench for constant tension', 'Jerky movements, incomplete range, using momentum', TRUE),
('Concentration Curls', 'Biceps', 'Biceps', 'Dumbbell', 'Beginner', 6.8, 'Seated, curl dumbbell isolating biceps', 'Unequal height, jerky movements, incomplete range', TRUE),
('Hammer Curls', 'Biceps', 'Brachialis', 'Dumbbell', 'Intermediate', 7.5, 'Neutral grip, curl dumbbells in hammer position', 'Swinging weights, unequal strength, incomplete range', TRUE),
('Resistance Band Curls', 'Biceps', 'Biceps', 'Resistance Band', 'Beginner', 6.2, 'Stand on band, curl upward against resistance', 'Jerky movements, incomplete range, unequal tension', TRUE);

-- ================================================================================
-- ARM EXERCISES - TRICEPS (12 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes, is_active) VALUES
('Close Grip Bench Press', 'Triceps', 'Triceps, Chest', 'Barbell', 'Advanced', 11.5, 'Narrow grip on bench, press upward with tricep emphasis', 'Grip too narrow limiting range, elbows flaring, jerky movements', TRUE),
('Tricep Dips', 'Triceps', 'Triceps, Chest', 'Dip Station', 'Advanced', 12.8, 'Lower body until elbows at 90 degrees, press upward', 'Incomplete range, excessive forward lean, jerky movements', TRUE),
('Assisted Tricep Dips', 'Triceps', 'Triceps', 'Machine', 'Intermediate', 10.2, 'Use machine assistance, full range of motion', 'Too much assistance, incomplete range, jerky movements', TRUE),
('Rope Tricep Pushdowns', 'Triceps', 'Triceps', 'Cable Machine', 'Beginner', 7.8, 'Push rope down at chest level, separate rope at bottom', 'Excessive weight, incomplete range, using momentum', TRUE),
('V Bar Tricep Pushdowns', 'Triceps', 'Triceps', 'Cable Machine', 'Beginner', 7.5, 'Push V-bar down in controlled motion', 'Jerky movements, incomplete range, excessive weight', TRUE),
('Tricep Pushdowns', 'Triceps', 'Triceps', 'Cable Machine', 'Beginner', 7.2, 'Straight bar pushdown with controlled motion', 'Using momentum, incomplete range, excessive weight', TRUE),
('Overhead Tricep Extension', 'Triceps', 'Triceps', 'Dumbbell', 'Intermediate', 8.5, 'Hold dumbbell overhead, lower behind head', 'Elbows flaring, incomplete range, jerky movements', TRUE),
('EZ Bar Tricep Extension', 'Triceps', 'Triceps', 'EZ Bar', 'Intermediate', 8.8, 'Seated, extend EZ bar overhead', 'Elbows too wide, incomplete range, jerky movements', TRUE),
('Dips', 'Triceps', 'Triceps, Chest', 'Bodyweight', 'Advanced', 11.2, 'Lower body until elbows at 90 degrees, press up', 'Incomplete range, excessive lean, jerky movements', TRUE),
('Skull Crushers', 'Triceps', 'Triceps', 'Barbell', 'Intermediate', 9.2, 'Lying down, lower bar behind head, press upward', 'Excessive weight, jerky movements, incomplete range', TRUE),
('Dumbbell Skull Crushers', 'Triceps', 'Triceps', 'Dumbbell', 'Intermediate', 8.8, 'Lying position, lower dumbbells behind head', 'Unequal arm strength, jerky movements, incomplete range', TRUE),
('Tricep Kickbacks', 'Triceps', 'Triceps', 'Dumbbell', 'Beginner', 6.5, 'Bent over, extend dumbbell backward', 'Momentum, incomplete range, excessive weight', TRUE);

-- ================================================================================
-- FOREARM EXERCISES (8 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes, is_active) VALUES
('Barbell Wrist Curls', 'Forearms', 'Wrist Flexors', 'Barbell', 'Beginner', 4.2, 'Forearms on bench, curl wrists upward', 'Excessive weight, incomplete range, jerky movements', TRUE),
('Dumbbell Wrist Curls', 'Forearms', 'Wrist Flexors', 'Dumbbell', 'Beginner', 4.0, 'Forearms supported, curl dumbbells upward', 'Unequal height, jerky movements, incomplete range', TRUE),
('Reverse Wrist Curls', 'Forearms', 'Wrist Extensors', 'Barbell', 'Beginner', 4.3, 'Overhand grip, curl wrists upward', 'Excessive weight, jerky movements, incomplete range', TRUE),
('Cable Wrist Curls', 'Forearms', 'Wrist Flexors', 'Cable Machine', 'Beginner', 3.8, 'Stand upright, curl wrists against cable resistance', 'Jerky movements, incomplete range, using momentum', TRUE),
('Wrist Rollers', 'Forearms', 'Forearms', 'Wrist Roller', 'Intermediate', 6.5, 'Roll wrists forward and backward against resistance', 'Jerky movements, excessive weight, incomplete range', TRUE),
('Farmer Carries', 'Forearms', 'Grip Strength', 'Dumbbell', 'Beginner', 5.2, 'Carry heavy dumbbells for distance', 'Leaning body, unequal weight distribution, dropping early', TRUE),
('Dead Hangs', 'Forearms', 'Grip Strength', 'Pull-up Bar', 'Beginner', 3.5, 'Hang from bar maintaining grip', 'Swinging body, incomplete grip engagement, jerky movements', TRUE),
('Reverse Curls', 'Forearms', 'Forearms, Biceps', 'Barbell', 'Beginner', 7.0, 'Overhand grip, curl barbell upward', 'Swinging bar, elbows moving, incomplete range', TRUE);

-- ================================================================================
-- QUADRICEPS EXERCISES (15 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes, is_active) VALUES
('Barbell Back Squat', 'Quadriceps', 'Quads, Glutes, Hamstrings', 'Barbell', 'Advanced', 14.8, 'Bar across shoulders, squat down keeping chest up', 'Knees caving, excessive forward lean, incomplete depth', TRUE),
('Barbell Front Squat', 'Quadriceps', 'Quads, Core', 'Barbell', 'Advanced', 13.5, 'Bar in front, squat upright, emphasize quad engagement', 'Elbows dropping, excessive forward lean, incomplete depth', TRUE),
('Goblet Squat', 'Quadriceps', 'Quads, Core', 'Dumbbell', 'Intermediate', 11.2, 'Hold dumbbell at chest, squat downward', 'Incomplete depth, jerky movements, excessive forward lean', TRUE),
('Leg Press', 'Quadriceps', 'Quads, Glutes', 'Machine', 'Intermediate', 12.5, 'Push weight forward with legs', 'Incomplete range, jerky movements, knees caving', TRUE),
('Hack Squat', 'Quadriceps', 'Quads', 'Machine', 'Intermediate', 11.8, 'Lean back against pad, squat forward', 'Incomplete range, excessive weight, jerky movements', TRUE),
('Smith Machine Squat', 'Quadriceps', 'Quads', 'Smith Machine', 'Intermediate', 11.5, 'Squat in fixed bar path', 'Incomplete range, excessive forward position, jerky movements', TRUE),
('V-Squat Machine', 'Quadriceps', 'Quads', 'Machine', 'Intermediate', 10.8, 'V-shaped machine, squat downward', 'Incomplete range, jerky movements, excessive weight', TRUE),
('Leg Extension', 'Quadriceps', 'Quads', 'Machine', 'Beginner', 9.2, 'Extend legs at knee joint', 'Incomplete range, jerky movements, excessive weight', TRUE),
('Pistol Squats', 'Quadriceps', 'Full Leg', 'Bodyweight', 'Advanced', 12.0, 'Single leg squat to full depth', 'Incomplete depth, jerky movements, balance issues', TRUE),
('Sissy Squats', 'Quadriceps', 'Quads', 'Bodyweight', 'Advanced', 10.5, 'Lean back in squat position emphasizing quads', 'Excessive forward lean, incomplete range, jerky movements', TRUE),
('Bulgarian Split Squats', 'Quadriceps', 'Quads, Glutes', 'Bodyweight', 'Intermediate', 9.8, 'Rear foot elevated, squat forward', 'Unequal weight distribution, incomplete depth, jerky movements', TRUE),
('Step-ups', 'Quadriceps', 'Quads, Glutes', 'Dumbbell', 'Intermediate', 8.5, 'Step up onto platform holding dumbbells', 'Insufficient height, incomplete range, jerky movements', TRUE),
('Lunges', 'Quadriceps', 'Quads, Glutes', 'Bodyweight', 'Intermediate', 7.8, 'Step forward and descend', 'Incomplete depth, jerky movements, unequal weight distribution', TRUE),
('Walking Lunges', 'Quadriceps', 'Quads, Glutes', 'Dumbbell', 'Intermediate', 8.2, 'Lunge forward while moving', 'Incomplete depth, jerky movements, unequal strides', TRUE),
('Reverse Lunges', 'Quadriceps', 'Quads, Glutes', 'Dumbbell', 'Intermediate', 8.0, 'Lunge backward with control', 'Incomplete depth, jerky movements, unequal lunges', TRUE);

-- ================================================================================
-- HAMSTRING & GLUTE EXERCISES (18 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes, is_active) VALUES
('Romanian Deadlift', 'Hamstrings', 'Hamstrings, Glutes, Back', 'Barbell', 'Intermediate', 13.5, 'Slight knee bend, hinge at hips, feel hamstring stretch', 'Excessive spinal rounding, knees too bent, jerky movements', TRUE),
('Leg Curls', 'Hamstrings', 'Hamstrings', 'Machine', 'Beginner', 8.5, 'Lying position, curl legs upward', 'Incomplete range, jerky movements, excessive weight', TRUE),
('Seated Leg Curls', 'Hamstrings', 'Hamstrings', 'Machine', 'Beginner', 8.2, 'Seated position, curl weight toward body', 'Incomplete range, jerky movements, insufficient tension', TRUE),
('Standing Leg Curls', 'Hamstrings', 'Hamstrings', 'Machine', 'Beginner', 7.8, 'Single leg standing curl', 'Jerky movements, incomplete range, balance issues', TRUE),
('Nordic Curls', 'Hamstrings', 'Hamstrings', 'Bodyweight', 'Advanced', 11.5, 'Eccentric hamstring emphasis, fall forward and catch', 'Excessive speed, incomplete range, insufficient control', TRUE),
('Glute Bridges', 'Glutes', 'Glutes', 'Bodyweight', 'Beginner', 6.8, 'Lie back, push hips upward', 'Incomplete range, jerky movements, insufficient squeeze', TRUE),
('Single Leg Glute Bridges', 'Glutes', 'Glutes', 'Bodyweight', 'Intermediate', 7.2, 'One leg glute bridge', 'Unequal weight distribution, incomplete range, jerky movements', TRUE),
('Hip Thrusts', 'Glutes', 'Glutes, Hamstrings', 'Barbell', 'Intermediate', 10.2, 'Shoulders on bench, drive hips upward', 'Incomplete range, jerky movements, bar rolling', TRUE),
('Dumbbell Hip Thrusts', 'Glutes', 'Glutes', 'Dumbbell', 'Intermediate', 9.5, 'Free weight hip thrust', 'Unequal weight, incomplete range, jerky movements', TRUE),
('Smith Machine Hip Thrusts', 'Glutes', 'Glutes', 'Smith Machine', 'Intermediate', 9.8, 'Guided hip thrust motion', 'Incomplete range, jerky movements, excessive weight', TRUE),
('Leg Press', 'Glutes', 'Glutes, Quads', 'Machine', 'Intermediate', 12.5, 'Full body emphasis', 'Incomplete range, jerky movements, knees caving', TRUE),
('Hack Squat', 'Glutes', 'Glutes, Quads', 'Machine', 'Intermediate', 11.8, 'Quad and glute focus', 'Incomplete range, jerky movements, excessive weight', TRUE),
('Cable Kickbacks', 'Glutes', 'Glutes', 'Cable Machine', 'Beginner', 7.2, 'Controlled glute kickback', 'Jerky movements, incomplete range, excessive weight', TRUE),
('Machine Kickbacks', 'Glutes', 'Glutes', 'Machine', 'Beginner', 6.8, 'Machine-guided kickback', 'Incomplete range, jerky movements, insufficient tension', TRUE),
('Donkey Kicks', 'Glutes', 'Glutes', 'Bodyweight', 'Beginner', 5.2, 'Quadruped position, kick backward', 'Jerky movements, incomplete range, insufficient control', TRUE),
('Fire Hydrants', 'Glutes', 'Glutes, Abductors', 'Bodyweight', 'Beginner', 4.8, 'Side glute activation', 'Jerky movements, incomplete range, body rotation', TRUE),
('Stair Climbing', 'Glutes', 'Glutes, Quads', 'Stairmaster', 'Intermediate', 11.2, 'Climb stairs for time', 'Leaning on handrails, incomplete range, jerky movements', TRUE),
('Leg Abduction Machine', 'Glutes', 'Outer Glutes', 'Machine', 'Beginner', 6.5, 'Outer glute emphasis', 'Incomplete range, jerky movements, excessive weight', TRUE);

-- ================================================================================
-- CALF EXERCISES (8 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes, is_active) VALUES
('Barbell Calf Raises', 'Calves', 'Calves', 'Barbell', 'Beginner', 5.5, 'Standing position, raise on toes', 'Jerky movements, incomplete range, excessive weight', TRUE),
('Dumbbell Calf Raises', 'Calves', 'Calves', 'Dumbbell', 'Beginner', 5.2, 'Hold dumbbells, raise on toes', 'Unequal height, jerky movements, incomplete range', TRUE),
('Smith Machine Calf Raises', 'Calves', 'Calves', 'Smith Machine', 'Beginner', 5.0, 'Guided calf raise motion', 'Incomplete range, jerky movements, excessive weight', TRUE),
('Machine Calf Raises', 'Calves', 'Calves', 'Machine', 'Beginner', 5.3, 'Seated calf raise machine', 'Incomplete range, jerky movements, insufficient tension', TRUE),
('Seated Calf Raises', 'Calves', 'Soleus', 'Machine', 'Beginner', 4.8, 'Seated position for inner calf', 'Incomplete range, jerky movements, excessive weight', TRUE),
('Leg Press Calf Raises', 'Calves', 'Calves', 'Machine', 'Beginner', 5.1, 'Calf emphasis on leg press', 'Incomplete range, jerky movements, insufficient tension', TRUE),
('Jump Rope', 'Calves', 'Calves, Cardio', 'Jump Rope', 'Intermediate', 8.5, 'Continuous jumping rope motion', 'Jerky landings, excessive bounce, form breakdown', TRUE),
('Donkey Calf Raises', 'Calves', 'Calves', 'Dumbbell', 'Intermediate', 6.2, 'Bent over calf raise', 'Incomplete range, jerky movements, insufficient weight', TRUE);

-- ================================================================================
-- ABS & CORE EXERCISES (15 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes, is_active) VALUES
('Crunches', 'Abs', 'Rectus Abdominis', 'Bodyweight', 'Beginner', 3.2, 'Lie down, crunch upper body toward legs', 'Jerky movements, incomplete range, neck strain', TRUE),
('Machine Crunches', 'Abs', 'Rectus Abdominis', 'Machine', 'Beginner', 3.5, 'Machine-guided abdominal crunch', 'Incomplete range, jerky movements, excessive weight', TRUE),
('Cable Crunches', 'Abs', 'Rectus Abdominis', 'Cable Machine', 'Beginner', 3.8, 'Rope attachment crunch motion', 'Jerky movements, incomplete range, excessive weight', TRUE),
('Hanging Leg Raises', 'Abs', 'Lower Abs, Hip Flexors', 'Pull-up Bar', 'Advanced', 6.5, 'Hang from bar, raise legs upward', 'Swinging body, incomplete range, jerky movements', TRUE),
('Lying Leg Raises', 'Abs', 'Lower Abs', 'Bench', 'Intermediate', 5.2, 'Lying position, raise legs against gravity', 'Jerky movements, incomplete range, back arching', TRUE),
('Ab Wheel Rollouts', 'Abs', 'Core', 'Ab Wheel', 'Advanced', 7.8, 'Roll forward and back with control', 'Excessive momentum, incomplete range, back arching', TRUE),
('Decline Sit-ups', 'Abs', 'Rectus Abdominis', 'Bench', 'Intermediate', 4.8, 'Decline bench position, full abdominal curl', 'Jerky movements, neck strain, incomplete range', TRUE),
('Sit-ups', 'Abs', 'Rectus Abdominis', 'Bodyweight', 'Beginner', 4.2, 'Lying position, curl upward', 'Jerky movements, neck strain, incomplete range', TRUE),
('Bicycle Crunches', 'Abs', 'Rectus Abdominis, Obliques', 'Bodyweight', 'Intermediate', 4.5, 'Alternating knee crunch motion', 'Jerky movements, incomplete range, neck strain', TRUE),
('Russian Twists', 'Abs', 'Obliques', 'Bodyweight', 'Intermediate', 4.0, 'Seated rotation with controlled motion', 'Jerky movements, insufficient range, momentum', TRUE),
('Woodchoppers', 'Abs', 'Obliques, Core', 'Cable Machine', 'Intermediate', 5.2, 'Diagonal chopping motion with cable', 'Jerky movements, incomplete range, using momentum', TRUE),
('Planks', 'Abs', 'Core', 'Bodyweight', 'Intermediate', 3.8, 'Hold plank position', 'Sagging hips, irregular breathing, insufficient duration', TRUE),
('Side Planks', 'Abs', 'Obliques', 'Bodyweight', 'Intermediate', 4.0, 'Side plank hold position', 'Hips sagging, body rotation, insufficient duration', TRUE),
('Mountain Climbers', 'Abs', 'Core, Cardio', 'Bodyweight', 'Intermediate', 6.5, 'Alternating knee drive in plank', 'Jerky movements, incomplete range, rapid fatigue', TRUE),
('Dead Bugs', 'Abs', 'Core', 'Bodyweight', 'Beginner', 2.8, 'Lying position, alternate limb extension', 'Jerky movements, incomplete range, back arching', TRUE);

-- ================================================================================
-- CARDIO EXERCISES (12 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes, is_active) VALUES
('Treadmill Running', 'Cardio', 'Full Body, Lower', 'Treadmill', 'Intermediate', 15.2, 'Steady paced running on treadmill', 'Holding handrails, poor posture, excessive speed variation', TRUE),
('Jump Rope', 'Cardio', 'Full Body, Calves', 'Jump Rope', 'Intermediate', 12.5, 'Continuous jumping rope motion', 'Jerky landings, excessive bounce, form breakdown', TRUE),
('Stationary Bike', 'Cardio', 'Lower Body', 'Stationary Bike', 'Beginner', 10.8, 'Pedaling at steady pace', 'Insufficient resistance, jerky cadence, poor posture', TRUE),
('Rowing Machine', 'Cardio', 'Full Body', 'Rowing Machine', 'Intermediate', 13.2, 'Full body rowing motion', 'Excessive arm pull, incomplete leg drive, jerky strokes', TRUE),
('Elliptical Machine', 'Cardio', 'Lower Body', 'Elliptical', 'Beginner', 9.5, 'Smooth stepping motion', 'Holding handrails, poor posture, insufficient resistance', TRUE),
('Stairmaster', 'Cardio', 'Lower Body, Glutes', 'Stairmaster', 'Advanced', 14.8, 'Continuous stair climbing', 'Leaning on handrails, incomplete range, jerky movements', TRUE),
('Swimming', 'Cardio', 'Full Body', 'Pool', 'Intermediate', 14.2, 'Various swimming strokes', 'Poor technique, insufficient distance, form breakdown', TRUE),
('Burpees', 'Cardio', 'Full Body', 'Bodyweight', 'Advanced', 11.5, 'Explosive jumping combination exercise', 'Jerky movements, incomplete range, poor form', TRUE),
('High Knees', 'Cardio', 'Cardio, Quads', 'Bodyweight', 'Intermediate', 10.2, 'Running in place with high knee drive', 'Jerky movements, insufficient height, form breakdown', TRUE),
('Box Jumps', 'Cardio', 'Full Body, Legs', 'Box', 'Advanced', 11.8, 'Explosive jumping onto platform', 'Incomplete extension, jerky landings, insufficient height', TRUE),
('Battle Ropes', 'Cardio', 'Full Body, Shoulders', 'Battle Ropes', 'Advanced', 10.5, 'Continuous wave motion with ropes', 'Jerky movements, insufficient intensity, form breakdown', TRUE),
('Sprints', 'Cardio', 'Full Body, Legs', 'Bodyweight', 'Advanced', 16.8, 'Maximum speed running', 'Poor pacing, jerky acceleration, form breakdown', TRUE);

-- ================================================================================
-- STRETCHING & MOBILITY EXERCISES (12 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes, is_active) VALUES
('Hamstring Stretch', 'Mobility', 'Hamstrings', 'Bodyweight', 'Beginner', 1.2, 'Forward fold toe touch stretch', 'Jerky movements, bouncing, insufficient hold time', TRUE),
('Quad Stretch', 'Mobility', 'Quadriceps', 'Bodyweight', 'Beginner', 1.0, 'Standing quad stretch', 'Leaning forward, jerky pull, insufficient stretch', TRUE),
('Hip Flexor Stretch', 'Mobility', 'Hip Flexors', 'Bodyweight', 'Beginner', 1.1, 'Lunge position hip flexor stretch', 'Insufficient lunge depth, jerky stretching, poor form', TRUE),
('Cat-Cow Stretch', 'Mobility', 'Spine', 'Bodyweight', 'Beginner', 2.0, 'Alternating spinal flexion and extension', 'Jerky movements, incomplete range, insufficient holds', TRUE),
('Pigeon Pose', 'Mobility', 'Hips', 'Bodyweight', 'Intermediate', 2.5, 'Hip opening yoga pose', 'Insufficient depth, jerky movements, poor alignment', TRUE),
('Butterfly Stretch', 'Mobility', 'Hip Flexors', 'Bodyweight', 'Beginner', 1.3, 'Seated hip flexor stretch', 'Jerky pull, incomplete range, insufficient hold', TRUE),
('Shoulder Dislocates', 'Mobility', 'Shoulders', 'Resistance Band', 'Beginner', 1.5, 'Band shoulder mobility movement', 'Jerky movements, excessive tension, poor form', TRUE),
('Thoracic Rotations', 'Mobility', 'Spine', 'Bodyweight', 'Beginner', 1.4, 'Seated spinal rotation', 'Jerky movements, incomplete range, insufficient control', TRUE),
('Inchworms', 'Mobility', 'Full Body', 'Bodyweight', 'Intermediate', 3.2, 'Dynamic full body stretch', 'Jerky movements, incomplete range, poor form', TRUE),
('Arm Circles', 'Mobility', 'Shoulders', 'Bodyweight', 'Beginner', 1.8, 'Circular shoulder motion', 'Jerky movements, incomplete circles, insufficient control', TRUE),
('Wrist Circles', 'Mobility', 'Wrists', 'Bodyweight', 'Beginner', 0.8, 'Circular wrist motion', 'Jerky movements, excessive speed, incomplete range', TRUE),
('Glute Stretches', 'Mobility', 'Glutes', 'Bodyweight', 'Beginner', 1.2, 'Seated glute stretch', 'Jerky pull, incomplete range, insufficient hold', TRUE);

-- ================================================================================
-- FUNCTIONAL & COMPOUND EXERCISES (15 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes, is_active) VALUES
('Kettlebell Swings', 'Functional', 'Full Body, Posterior Chain', 'Kettlebell', 'Intermediate', 9.8, 'Hip hinge explosive kettlebell swing', 'Excessive arm pull, incomplete hip extension, jerky movements', TRUE),
('Kettlebell Turkish Get-ups', 'Functional', 'Full Body', 'Kettlebell', 'Advanced', 7.5, 'Complex multi-plane kettlebell movement', 'Jerky movements, incomplete range, insufficient control', TRUE),
('Medicine Ball Slams', 'Functional', 'Full Body, Shoulders', 'Medicine Ball', 'Intermediate', 8.2, 'Explosive medicine ball slam motion', 'Jerky movements, incomplete extension, form breakdown', TRUE),
('Medicine Ball Chest Passes', 'Functional', 'Chest, Core', 'Medicine Ball', 'Intermediate', 6.5, 'Explosive throwing motion', 'Jerky movements, incomplete extension, insufficient force', TRUE),
('Tire Flips', 'Functional', 'Full Body', 'Tire', 'Advanced', 12.5, 'Explosive tire flipping movement', 'Incomplete extension, jerky movements, form breakdown', TRUE),
('Sled Pushes', 'Functional', 'Full Body, Legs', 'Sled', 'Advanced', 11.2, 'Explosive sled pushing motion', 'Incomplete extension, jerky movements, insufficient intensity', TRUE),
('Sled Pulls', 'Functional', 'Legs, Back', 'Sled', 'Advanced', 10.5, 'Explosive sled pulling motion', 'Jerky movements, incomplete range, form breakdown', TRUE),
('Farmer Carries', 'Functional', 'Core, Grip', 'Dumbbell', 'Beginner', 5.8, 'Heavy weight carrying for distance', 'Leaning body, unequal weight, insufficient distance', TRUE),
('Sandbag Carries', 'Functional', 'Core, Full Body', 'Sandbag', 'Intermediate', 6.8, 'Unbalanced load carrying', 'Excessive lean, unequal weight, insufficient distance', TRUE),
('Rope Climbs', 'Functional', 'Full Body, Arms', 'Rope', 'Advanced', 11.8, 'Climbing rope hand over hand', 'Jerky movements, insufficient height, form breakdown', TRUE),
('Crawling Exercises', 'Functional', 'Full Body', 'Bodyweight', 'Intermediate', 6.2, 'Full body crawling patterns', 'Jerky movements, incomplete range, poor coordination', TRUE),
('Box Jumps', 'Functional', 'Full Body, Legs', 'Box', 'Advanced', 11.8, 'Explosive jumping onto platform', 'Incomplete extension, jerky landings, insufficient height', TRUE),
('Jump Squats', 'Functional', 'Full Body, Legs', 'Bodyweight', 'Advanced', 10.2, 'Explosive jumping squat motion', 'Incomplete depth, jerky movements, form breakdown', TRUE),
('Cleans', 'Functional', 'Full Body', 'Barbell', 'Advanced', 13.5, 'Olympic lift explosive movement', 'Jerky pull, incomplete extension, form breakdown', TRUE),
('Snatches', 'Functional', 'Full Body', 'Barbell', 'Advanced', 14.2, 'Advanced Olympic lift movement', 'Jerky movements, incomplete extension, form breakdown', TRUE);

-- ================================================================================
-- PLYOMETRIC EXERCISES (10 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes, is_active) VALUES
('Plyometric Push-ups', 'Plyometric', 'Chest, Triceps', 'Bodyweight', 'Advanced', 8.5, 'Explosive clapping push-up motion', 'Jerky movements, incomplete range, insufficient force', TRUE),
('Clapping Push-ups', 'Plyometric', 'Chest', 'Bodyweight', 'Advanced', 9.2, 'Explosive push-up with hand clap', 'Jerky movements, incomplete extension, form breakdown', TRUE),
('Jump Squats', 'Plyometric', 'Full Body, Legs', 'Bodyweight', 'Advanced', 10.2, 'Explosive jumping squat', 'Incomplete depth, jerky movements, form breakdown', TRUE),
('Box Jumps', 'Plyometric', 'Legs', 'Box', 'Advanced', 11.8, 'Explosive jump onto platform', 'Incomplete extension, jerky landings, insufficient height', TRUE),
('Broad Jumps', 'Plyometric', 'Legs', 'Bodyweight', 'Advanced', 10.5, 'Maximum distance jump', 'Insufficient takeoff power, jerky landing, form breakdown', TRUE),
('Tuck Jumps', 'Plyometric', 'Legs', 'Bodyweight', 'Advanced', 9.8, 'Jump with knee tuck motion', 'Incomplete tuck, jerky movements, form breakdown', TRUE),
('Bounding', 'Plyometric', 'Legs', 'Bodyweight', 'Advanced', 11.2, 'Exaggerated running stride', 'Jerky movements, form breakdown, insufficient power', TRUE),
('Medicine Ball Throws', 'Plyometric', 'Full Body', 'Medicine Ball', 'Advanced', 8.8, 'Explosive throwing motion', 'Jerky movements, incomplete extension, insufficient force', TRUE),
('Plyo Push-ups with Medicine Ball', 'Plyometric', 'Chest', 'Medicine Ball', 'Advanced', 10.2, 'Explosive push-up with medicine ball', 'Jerky movements, incomplete range, form breakdown', TRUE),
('Speed Skaters', 'Plyometric', 'Legs', 'Bodyweight', 'Advanced', 9.5, 'Lateral plyometric skating motion', 'Jerky movements, insufficient range, form breakdown', TRUE);

-- ================================================================================
-- YOGA & FLEXIBILITY EXERCISES (8 exercises)
-- ================================================================================
INSERT INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes, is_active) VALUES
('Downward Dog', 'Yoga', 'Full Body', 'Bodyweight', 'Beginner', 2.5, 'Inverted V yoga pose stretch', 'Insufficient hand position, jerky movements, poor alignment', TRUE),
('Child Pose', 'Yoga', 'Back, Shoulders', 'Bodyweight', 'Beginner', 1.8, 'Restorative resting yoga pose', 'Insufficient depth, jerky movements, poor alignment', TRUE),
('Warrior Pose', 'Yoga', 'Legs, Core', 'Bodyweight', 'Intermediate', 3.2, 'Balance yoga warrior stance', 'Poor alignment, jerky movements, insufficient depth', TRUE),
('Mountain Pose', 'Yoga', 'Full Body', 'Bodyweight', 'Beginner', 1.5, 'Foundation standing yoga pose', 'Poor alignment, jerky movements, insufficient focus', TRUE),
('Corpse Pose', 'Yoga', 'Relaxation', 'Bodyweight', 'Beginner', 0.5, 'Relaxation lying yoga position', 'Muscle tension, jerky breathing, insufficient relaxation', TRUE),
('Cobra Pose', 'Yoga', 'Chest, Spine', 'Bodyweight', 'Beginner', 2.2, 'Backbend chest opening yoga pose', 'Excessive range, jerky movements, poor form', TRUE),
('Lotus Pose', 'Yoga', 'Hips', 'Bodyweight', 'Intermediate', 2.8, 'Seated hip opener yoga position', 'Poor alignment, jerky stretching, insufficient depth', TRUE),
('Tree Pose', 'Yoga', 'Balance, Legs', 'Bodyweight', 'Intermediate', 2.0, 'Single leg balance yoga pose', 'Poor alignment, jerky movements, balance issues', TRUE);

-- ================================================================================
-- VERIFICATION
-- ================================================================================
SELECT COUNT(*) as total_exercises FROM exercises;
SELECT muscle_group, COUNT(*) as count FROM exercises GROUP BY muscle_group ORDER BY count DESC;

COMMIT;
