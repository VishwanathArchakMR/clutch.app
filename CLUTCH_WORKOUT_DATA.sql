-- ============================================================
-- CLUTCH FITNESS – Professional Workout & Exercise Dataset
-- Run AFTER CLUTCH_QUICK_MIGRATION.sql
-- Idempotent: uses INSERT IGNORE / ON DUPLICATE KEY UPDATE
-- ============================================================

SET NAMES utf8mb4;
SET foreign_key_checks = 0;

-- ============================================================
-- GOALS (ensure all 6 core goals exist)
-- ============================================================
INSERT IGNORE INTO goals (goal_name, description, category) VALUES
  ('Weight Loss',  'Burn fat and reduce body weight through calorie deficit and cardio', 'weight_loss'),
  ('Muscle Gain',  'Build lean muscle mass through progressive overload and hypertrophy', 'muscle_gain'),
  ('Strength',     'Increase maximum strength through compound lifts and powerlifting', 'strength'),
  ('Endurance',    'Improve cardiovascular endurance and stamina for long-duration activity', 'endurance'),
  ('Flexibility',  'Enhance mobility, flexibility and joint health through stretching', 'flexibility'),
  ('Stay Fit',     'Maintain general fitness and healthy lifestyle with balanced training', 'general_fitness');

-- Capture goal IDs safely
SET @wl = (SELECT goal_id FROM goals WHERE category='weight_loss'  LIMIT 1);
SET @mg = (SELECT goal_id FROM goals WHERE category='muscle_gain'  LIMIT 1);
SET @st = (SELECT goal_id FROM goals WHERE category='strength'     LIMIT 1);
SET @en = (SELECT goal_id FROM goals WHERE category='endurance'    LIMIT 1);
SET @fl = (SELECT goal_id FROM goals WHERE category='flexibility'  LIMIT 1);
SET @sf = (SELECT goal_id FROM goals WHERE category='general_fitness' LIMIT 1);

SET @wl = COALESCE(@wl, 1);
SET @mg = COALESCE(@mg, 2);
SET @st = COALESCE(@st, 3);
SET @en = COALESCE(@en, 4);
SET @fl = COALESCE(@fl, 5);
SET @sf = COALESCE(@sf, 6);

-- ============================================================
-- EXERCISES (150+ professional exercises)
-- ============================================================

-- ─── CHEST ───────────────────────────────────────────────────
INSERT IGNORE INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes, is_active) VALUES
('Barbell Bench Press',      'Chest', 'Upper Body', 'Barbell',     'Intermediate', 18, 90,  'Lie flat on bench, grip barbell slightly wider than shoulder-width. Lower bar to mid-chest with control. Press explosively to lockout. Keep feet flat, back slightly arched, shoulder blades retracted.', 'Bouncing bar off chest; flaring elbows too wide; not retracting scapula', TRUE),
('Dumbbell Bench Press',     'Chest', 'Upper Body', 'Dumbbells',   'Beginner',     15, 90,  'Hold dumbbells at chest level, palms facing feet. Press up and slightly inward to full extension. Lower with 2-3 second eccentric. Great for fuller range of motion than barbell.', 'Allowing wrists to bend back; losing contact with bench; rushing the eccentric', TRUE),
('Incline Bench Press',      'Chest', 'Upper Body', 'Barbell',     'Intermediate', 16, 90,  'Set bench to 30-45 degrees. Grip bar slightly wider than shoulder-width. Lower to upper chest. Targets upper pec and front delt. Press to full lockout.', 'Too steep incline shifts load to shoulders; incomplete ROM; no scapular retraction', TRUE),
('Decline Bench Press',      'Chest', 'Upper Body', 'Barbell',     'Intermediate', 17, 90,  'Set bench to -15 to -30 degrees. Feet secured. Lower bar to lower chest. Targets lower pec heavily. Press to lockout.', 'Over-arching lower back; gripping too narrow; bar path too high on chest', TRUE),
('Push-up',                  'Chest', 'Upper Body', 'Bodyweight',  'Beginner',     8,  60,  'Start in high plank. Hands slightly wider than shoulder-width. Lower chest to floor maintaining rigid plank position. Push back up fully. Elbows at 45-degree angle.', 'Sagging hips; flared elbows; partial reps; neck jutting forward', TRUE),
('Wide Push-up',             'Chest', 'Upper Body', 'Bodyweight',  'Beginner',     8,  60,  'Place hands wider than shoulder-width. Lower chest toward floor. Wide grip increases chest stretch and pec activation. Maintain rigid core throughout.', 'Allowing lower back to sag; cutting depth short; inconsistent tempo', TRUE),
('Diamond Push-up',          'Chest', 'Upper Body', 'Bodyweight',  'Intermediate', 9,  60,  'Form diamond shape with index fingers and thumbs. Lower chest to hands. Primarily targets triceps and inner chest. Keep elbows close to body.', 'Flaring elbows; not going to full depth; raising hips', TRUE),
('Dumbbell Fly',             'Chest', 'Upper Body', 'Dumbbells',   'Intermediate', 12, 80,  'Lie flat with dumbbells above chest, slight bend in elbows. Lower arms in wide arc until slight stretch in chest. Contract chest to return. Maintain fixed elbow bend.', 'Straightening arms fully (turns into press); going too heavy; no stretch at bottom', TRUE),
('Cable Crossover',          'Chest', 'Upper Body', 'Cable Machine','Intermediate', 11, 75,  'Stand between cables set high. Step forward. Bring handles down and together in sweeping arc. Squeeze chest at center. Return with control.', 'Using momentum; not squeezing at peak contraction; elbows locked', TRUE),
('Chest Dip',                'Chest', 'Upper Body', 'Parallel Bars','Intermediate', 14, 70,  'On parallel bars, lean torso forward 30-45 degrees. Lower until stretch felt in chest. Press back up. Forward lean shifts load from triceps to chest.', 'Staying too upright (trains triceps more); going too deep with weak shoulders', TRUE),
('Pec Deck Machine',         'Chest', 'Upper Body', 'Machine',     'Beginner',     10, 70,  'Sit in machine with elbows on pads at 90 degrees. Bring arms together, squeezing chest. Hold 1 second at peak. Return to start with full stretch.', 'Setting seat too low; swinging for momentum; not fully extending at start', TRUE),
('Incline Dumbbell Fly',     'Chest', 'Upper Body', 'Dumbbells',   'Intermediate', 11, 80,  'Set bench to 30 degrees. Hold dumbbells above chest with slight elbow bend. Lower in wide arc targeting upper pec. Squeeze at top.', 'Straightening arms; moving too fast; restricted ROM', TRUE),
('Landmine Press',           'Chest', 'Upper Body', 'Barbell',     'Intermediate', 13, 80,  'Place barbell in landmine attachment. Hold end at shoulder. Press diagonally upward and forward. Great for pressing strength with shoulder-friendly angle.', 'Over-rotating torso; using too much momentum; not maintaining upright posture', TRUE),
('Plyometric Push-up',       'Chest', 'Upper Body', 'Bodyweight',  'Advanced',     12, 60,  'Perform push-up explosively so hands leave floor. Land softly bending elbows. Builds explosive pressing power. Progress from standard push-up first.', 'Landing with locked elbows; insufficient push-off height; core collapse', TRUE),

-- ─── BACK ────────────────────────────────────────────────────
('Pull-up',                  'Back',  'Upper Body', 'Pull-up Bar', 'Intermediate', 14, 80,  'Hang with overhand grip wider than shoulders. Pull chest to bar by driving elbows down and back. Lower to full extension. Full ROM is critical.', 'Using momentum; partial reps; not reaching full hang; chin-up vs pull-up grip confusion', TRUE),
('Chin-up',                  'Back',  'Upper Body', 'Pull-up Bar', 'Intermediate', 14, 80,  'Hang with underhand (supinated) grip shoulder-width. Pull chin above bar leading with chest. Supinated grip adds more bicep involvement than pull-up.', 'Kipping; not reaching full extension at bottom; excessive body swing', TRUE),
('Barbell Row',              'Back',  'Upper Body', 'Barbell',     'Intermediate', 16, 85,  'Hinge at hips until torso near parallel. Grip bar overhand. Pull bar to lower ribs leading with elbows. Squeeze shoulder blades. Lower with control.', 'Excessive torso rise using legs; bar path to stomach vs ribs; rounding lower back', TRUE),
('Dumbbell Row',             'Back',  'Upper Body', 'Dumbbells',   'Beginner',     13, 75,  'Brace on bench with one knee and hand. Pull dumbbell to hip level leading with elbow. Rotate shoulder slightly at top. Unilateral exercise corrects imbalances.', 'Rotating torso too much; pulling to shoulder vs hip; no pause at top', TRUE),
('T-Bar Row',                'Back',  'Upper Body', 'Barbell',     'Advanced',     17, 90,  'Straddle barbell secured in corner or landmine. Pull weight to lower chest. Neutral grip option available. Heavy compound movement for back thickness.', 'Rounding lower back under heavy load; not retracting shoulder blades; jerking motion', TRUE),
('Seated Cable Row',         'Back',  'Upper Body', 'Cable Machine','Beginner',     12, 75,  'Sit at low cable, feet on pads. Pull handle to lower ribs, elbows close to sides. Squeeze rhomboids. Control eccentric for full stretch.', 'Rounding forward at start; using back extension momentum; not fully extending forward', TRUE),
('Lat Pulldown',             'Back',  'Upper Body', 'Cable Machine','Beginner',     13, 75,  'Grip bar slightly wider than shoulders. Pull to upper chest by driving elbows down. Slight lean back acceptable. Squeeze lats at bottom.', 'Pulling too far down (to neck); excessive body swing; too narrow grip', TRUE),
('Face Pull',                'Back',  'Upper Body', 'Cable Machine','Beginner',     8,  60,  'Set cable at face height. Pull rope to forehead, externally rotating shoulders. Critical for shoulder health and rear delt development. Light weight, high reps.', 'Using too much weight; not externally rotating at end; pulling too low', TRUE),
('Deadlift',                 'Back',  'Full Body',  'Barbell',     'Advanced',     25, 120, 'Stand with bar over mid-foot. Hip-hinge to grip. Brace core maximally. Leg press floor away while keeping bar close to body. Lock out hips at top.', 'Rounding lower back; bar drifting forward; jerking to initiate; hyperextending at lockout', TRUE),
('Romanian Deadlift',        'Back',  'Lower Body', 'Barbell',     'Intermediate', 18, 90,  'Hold bar at hip height. Hinge at hips keeping bar close to legs. Lower until hamstring stretch felt. Drive hips forward to return. Maintain neutral spine.', 'Bending knees too much (becomes squat); rounding lower back; bar drifting away from body', TRUE),
('Hyperextension',           'Back',  'Lower Body', 'Hyperextension Bench','Beginner', 8, 60, 'Secure legs in hyperextension bench. Hinge forward until 90 degrees. Extend back up to horizontal (not beyond). Hold weight for progression.', 'Hyperextending past neutral; flexing spine under load; too fast execution', TRUE),
('Inverted Row',             'Back',  'Upper Body', 'Barbell',     'Beginner',     10, 65,  'Set bar in rack at waist height. Lie below it, grip overhand. Keep body rigid. Pull chest to bar. Easier than pull-ups, great for beginners.', 'Not maintaining straight body line; partial reps; feet too far under bar (too easy)', TRUE),
('Pendlay Row',              'Back',  'Upper Body', 'Barbell',     'Advanced',     17, 85,  'Bar starts on floor each rep. Explosive pull to lower ribcage. Full reset between reps. Builds explosive back strength. Stricter form than barbell row.', 'Not resetting on floor; excessive torso rise; slow explosive execution', TRUE),
('Cable Pullover',           'Back',  'Upper Body', 'Cable Machine','Intermediate', 11, 70,  'Kneel facing high cable. Arms extended, pull bar down in arc to hips. Targets lat and teres major. Excellent lat isolation movement.', 'Bending elbows; not maintaining tension at top; standing up in movement', TRUE),

-- ─── SHOULDERS ───────────────────────────────────────────────
('Barbell Overhead Press',   'Shoulders','Upper Body','Barbell',   'Advanced',     16, 90,  'Stand or sit. Press bar from front rack position overhead to full lockout. Bar travels slightly back as it passes face. Press to lockout, shrug lightly at top.', 'Forward lean; incomplete lockout; bar path too far forward; lower back arch', TRUE),
('Dumbbell Shoulder Press',  'Shoulders','Upper Body','Dumbbells',  'Beginner',     14, 80,  'Hold dumbbells at shoulder height, palms forward. Press to lockout. Can be seated (more stable) or standing (more core). Slightly better ROM than barbell.', 'Allowing elbows to flare excessively; partial ROM; not stabilizing shoulder blades', TRUE),
('Arnold Press',             'Shoulders','Upper Body','Dumbbells',  'Intermediate', 13, 85,  'Start with dumbbells at shoulder height, palms facing you. As you press up, rotate palms outward. At top, palms face forward. Reverse on way down.', 'Rushing rotation; losing shoulder stability mid-movement; too heavy a weight', TRUE),
('Lateral Raise',            'Shoulders','Upper Body','Dumbbells',  'Beginner',     8,  60,  'Hold dumbbells at sides. Raise arms out to sides to shoulder height. Lead with elbows. Slight bend in elbow. Control the descent. Isolates medial delt.', 'Using momentum; raising above shoulder height; fully bent elbows removing tension', TRUE),
('Front Raise',              'Shoulders','Upper Body','Dumbbells',  'Beginner',     7,  60,  'Hold dumbbells in front of thighs. Raise one or both to shoulder height with straight arms. Targets anterior deltoid. Avoid if anterior delt already overdeveloped.', 'Swinging; going too high; using body momentum; training anterior too much', TRUE),
('Rear Delt Fly',            'Shoulders','Upper Body','Dumbbells',  'Beginner',     7,  60,  'Hinge forward at hips or lie prone on incline bench. Raise arms out to sides. Targets posterior delt and upper back. Critical for shoulder balance.', 'Using too much weight; rounding forward; not leading with elbows wide', TRUE),
('Cable Lateral Raise',      'Shoulders','Upper Body','Cable Machine','Intermediate',7,  60,  'Stand beside low cable. Pull handle across body and up to shoulder height. Constant cable tension is superior to dumbbells at bottom range.', 'Leaning into movement; pulling cable too high; not maintaining set position', TRUE),
('Upright Row',              'Shoulders','Upper Body','Barbell',    'Intermediate', 10, 65,  'Grip bar close (hands 8-12 in apart). Pull to chin level, leading with elbows high. Trains medial delt and traps. Wide grip reduces shoulder impingement risk.', 'Too narrow grip causing shoulder impingement; pulling too high; elbows below hands', TRUE),
('Pike Push-up',             'Shoulders','Upper Body','Bodyweight', 'Intermediate', 9,  60,  'Form inverted V with hips raised. Bend elbows lowering head between hands. Press back up. Targets shoulders with bodyweight. Progresson toward handstand push-up.', 'Not maintaining V shape; insufficient hip elevation; head position issues', TRUE),
('Handstand Push-up',        'Shoulders','Upper Body','Bodyweight', 'Expert',       15, 90,  'Kick up against wall in handstand. Lower head toward floor. Press back to start. Elite shoulder movement. Must be proficient at handstand first.', 'Attempting without handstand proficiency; excessive kipping; flaring elbows wide', TRUE),
('Machine Shoulder Press',   'Shoulders','Upper Body','Machine',    'Beginner',     13, 75,  'Adjust seat so handles are at shoulder height. Press to full extension. Guided path reduces stabilizer demand. Good for beginners or high-volume work.', 'Setting seat too low; incomplete ROM; gripping too wide', TRUE),

-- ─── BICEPS ──────────────────────────────────────────────────
('Barbell Curl',             'Biceps', 'Upper Body', 'Barbell',    'Beginner',     8,  60,  'Hold bar with supinated grip, shoulder-width. Curl to shoulder height keeping elbows stationary. Lower with full control. Maximize range of motion.', 'Swinging body; moving elbows forward; partial ROM; using wrist flexors', TRUE),
('Dumbbell Curl',            'Biceps', 'Upper Body', 'Dumbbells',  'Beginner',     7,  60,  'Supinate grip at top (rotate wrist outward) to maximize bicep contraction. Alternate or bilateral. Keep elbows pinned to sides throughout.', 'Not supinating at top; forward elbow movement; excessive body swing', TRUE),
('Hammer Curl',              'Biceps', 'Upper Body', 'Dumbbells',  'Beginner',     7,  60,  'Neutral grip (thumbs up) throughout movement. Targets brachialis and brachioradialis more than bicep. Builds arm thickness. Stronger than supinated curl.', 'Swinging; elbows drifting forward; not using full ROM', TRUE),
('Concentration Curl',       'Biceps', 'Upper Body', 'Dumbbells',  'Beginner',     6,  55,  'Sit, brace elbow on inner thigh. Curl to shoulder. Maximum isolation exercise. Eliminates body swing entirely. Focus on mind-muscle connection.', 'Moving torso to assist; not reaching full extension; using too heavy weight', TRUE),
('Cable Curl',               'Biceps', 'Upper Body', 'Cable Machine','Intermediate', 7, 60,  'Attach bar or rope to low pulley. Curl with constant cable tension. Superior to dumbbells in that tension is maintained throughout entire ROM.', 'Stepping back too far reducing tension; body sway; jerking motion', TRUE),
('Preacher Curl',            'Biceps', 'Upper Body', 'EZ Bar',     'Intermediate', 8,  65,  'Rest upper arms on preacher pad. Curl bar or dumbbell. Fully isolates biceps removing any possibility of body momentum.', 'Not going to full extension (injuries risk); slamming weights at bottom; too wide grip', TRUE),
('Incline Dumbbell Curl',    'Biceps', 'Upper Body', 'Dumbbells',  'Intermediate', 7,  65,  'Set bench to 60 degrees. Hang arms. Curl from stretched position. Lengthened bicep position increases stretch-mediated hypertrophy stimulus.', 'Allowing shoulders to roll forward; cutting ROM short; excessive weight', TRUE),
('Reverse Curl',             'Biceps', 'Upper Body', 'Barbell',    'Intermediate', 7,  60,  'Overhand (pronated) grip. Curl to shoulder height. Targets brachioradialis forearm muscle and builds arm thickness. Use lighter weight than regular curl.', 'Wrist drop; relying on wrist extensors; leaning back to complete reps', TRUE),

-- ─── TRICEPS ─────────────────────────────────────────────────
('Tricep Dip',               'Triceps','Upper Body', 'Parallel Bars','Intermediate', 12, 70,  'Parallel bars, torso upright for tricep focus. Lower until upper arms parallel to floor. Press up to lockout. Add weight using dipping belt for progression.', 'Leaning forward (chest dip); not going to depth; flaring elbows; locking out too fast', TRUE),
('Skull Crusher',            'Triceps','Upper Body', 'EZ Bar',     'Intermediate', 11, 75,  'Lie on bench, bar above face. Lower bar toward forehead keeping upper arms vertical. Press back to start. Long head tricep isolation.', 'Allowing elbows to flare; moving upper arms; going to neck instead of forehead', TRUE),
('Tricep Pushdown',          'Triceps','Upper Body', 'Cable Machine','Beginner',    9,  60,  'Stand at high cable, grip bar or rope. Press down to lockout keeping elbows pinned to sides. Most common tricep isolation exercise.', 'Using momentum; moving elbows; not locking out; leaning forward too much', TRUE),
('Overhead Tricep Extension','Triceps','Upper Body', 'Dumbbell',   'Intermediate', 10, 70,  'Hold dumbbell overhead with both hands. Lower behind head keeping elbows close. Emphasizes long head of tricep which is largest portion.', 'Elbows flaring wide; going too heavy; lower back hyperextension', TRUE),
('Tricep Kickback',          'Triceps','Upper Body', 'Dumbbells',  'Beginner',     7,  55,  'Hinge forward, upper arm parallel to floor. Extend forearm back to lockout. Only movement at elbow. Keep upper arm stationary throughout.', 'Moving upper arm; not reaching full extension; excessive weight', TRUE),
('Rope Pushdown',            'Triceps','Upper Body', 'Cable Machine','Beginner',    9,  60,  'Rope attachment at high cable. At bottom, flare rope ends apart for maximum tricep contraction. Hits all three tricep heads effectively.', 'Not flaring at bottom; going too wide too early; using body weight', TRUE),
('Close-Grip Bench Press',   'Triceps','Upper Body', 'Barbell',    'Intermediate', 14, 80,  'Grip bar shoulder-width or slightly narrower. Lower to lower chest. Press up. More tricep activation than standard bench. Still works chest and shoulders.', 'Grip too narrow causing wrist pain; not touching chest; elbow flare', TRUE),
('Diamond Push-up',          'Triceps','Upper Body', 'Bodyweight', 'Intermediate', 9,  60,  'Hands form diamond shape below sternum. Lower chest to hands. Maximize tricep engagement with bodyweight. Can be elevated for easier version.', 'Flaring elbows; not going to depth; hips rising or sagging', TRUE),

-- ─── CORE / ABS ──────────────────────────────────────────────
('Plank',                    'Core',   'Core',      'Bodyweight',  'Beginner',     6,  60,  'Forearms on floor, body in straight line. Brace all core muscles. Hold. Progresses to longer holds and harder variations. Foundation movement.', 'Hips too high or low; holding breath; neck not neutral; weight on hands instead of forearms', TRUE),
('Side Plank',               'Core',   'Core',      'Bodyweight',  'Beginner',     5,  45,  'Forearm on floor, body in lateral line. Stack feet or stagger. Hold. Targets obliques and lateral stabilizers. Do both sides equally.', 'Hip dropping; forward hip rotation; incorrect arm position', TRUE),
('Crunches',                 'Core',   'Core',      'Bodyweight',  'Beginner',     5,  50,  'Lie on back, knees bent. Hands behind head. Lift shoulder blades off floor using abs (not neck). Focus on range of motion not speed.', 'Pulling on neck; using hip flexors; insufficient ROM; full sit-ups instead', TRUE),
('Bicycle Crunch',           'Core',   'Core',      'Bodyweight',  'Beginner',     6,  55,  'Alternating elbow to opposite knee in cycling motion. Slow and controlled beats fast. Targets obliques and rectus abdominis together.', 'Rushing; pulling neck forward; partial rotation; not alternating fully', TRUE),
('Russian Twist',            'Core',   'Core',      'Bodyweight',  'Beginner',     5,  50,  'Sit at 45-degree angle, feet off floor. Rotate torso side to side. Add weight plate for progression. Oblique emphasis.', 'Feet too far from body; rotating with arms only; too wide rotation', TRUE),
('Leg Raise',                'Core',   'Core',      'Bodyweight',  'Intermediate', 7,  60,  'Lie flat, hands under hips. Raise legs to 90 degrees. Lower with control (do not touch floor). Targets lower abs and hip flexors. Add ankle weight for progression.', 'Allowing lower back to arch; swinging legs; not controlling lowering phase', TRUE),
('Mountain Climber',         'Core',   'Full Body',  'Bodyweight', 'Intermediate', 9,  55,  'Start in push-up position. Alternate driving knees to chest rapidly. Cardio and core combined. Speed = more cardio; slow = more core activation.', 'Hips rising up; not bringing knee fully forward; spine misalignment', TRUE),
('Ab Wheel Rollout',         'Core',   'Core',      'Ab Wheel',   'Advanced',     10, 70,  'Kneel, hold ab wheel. Roll forward until nearly parallel to floor. Pull back using abs. Advanced core exercise - very challenging.', 'Not bracing core; going too far without strength; rounding lower back', TRUE),
('Dead Bug',                 'Core',   'Core',      'Bodyweight',  'Beginner',     5,  55,  'Lie on back, arms up, legs at 90 degrees. Lower opposite arm/leg toward floor. Return and switch. Teaches anti-extension core stability.', 'Lower back arching off floor; rushing; holding breath; moving matching vs opposite limbs', TRUE),
('Pallof Press',             'Core',   'Core',      'Cable Machine','Intermediate', 6,  60,  'Stand perpendicular to cable. Hold handle at chest. Press out and return. Anti-rotation core exercise. Challenging yet joint-friendly.', 'Rotating hips; leaning toward cable; arms not fully extending', TRUE),
('Hanging Leg Raise',        'Core',   'Core',      'Pull-up Bar', 'Advanced',     10, 75,  'Hang from bar. Raise legs to horizontal or above. Control descent. Superior abs exercise - no hip flexor substitution possible.', 'Swinging body; not controlling descent; incomplete range of motion', TRUE),
('Cable Crunch',             'Core',   'Core',      'Cable Machine','Beginner',    7,  60,  'Kneel at high cable, rope at neck. Crunch down pulling elbows toward knees. Loaded abs for hypertrophy. Progressive overload possible unlike bodyweight.', 'Pulling with arms; hips too forward or back; not rounding spine', TRUE),

-- ─── QUADRICEPS / LEGS ───────────────────────────────────────
('Back Squat',               'Quadriceps','Lower Body','Barbell',  'Advanced',     22, 100, 'Bar on traps, feet shoulder-width. Break at hips and knees simultaneously. Descend until hip crease below knee (full squat) or parallel. Drive through heels.', 'Knees caving in; rounding lower back (butt wink); leaning too far forward; partial depth', TRUE),
('Front Squat',              'Quadriceps','Lower Body','Barbell',  'Advanced',     20, 100, 'Bar in front rack on front delts. More upright torso required. Higher quad demand than back squat. More technical wrist/shoulder flexibility required.', 'Wrist/elbow position difficulties; not maintaining upright torso; forward lean', TRUE),
('Goblet Squat',             'Quadriceps','Lower Body','Dumbbell', 'Beginner',     14, 80,  'Hold dumbbell or kettlebell at chest. Squat to full depth with feet shoulder-width. Naturally promotes upright torso. Perfect beginner squat teacher.', 'Allowing knees to cave; not reaching depth; weight too light to be effective', TRUE),
('Leg Press',                'Quadriceps','Lower Body','Machine',  'Beginner',     18, 90,  'Feet on platform shoulder-width. Lower until 90 degrees. Press to lockout (not locking knees). Foot position high = more glute; low = more quad.', 'Knee lockout; too narrow range of motion; feet too low; lower back leaving pad', TRUE),
('Walking Lunge',            'Quadriceps','Lower Body','Bodyweight','Beginner',    12, 70,  'Step forward, lower rear knee near floor. Drive front foot to step again. Alternating legs. Can hold dumbbells for added load. Tests balance.', 'Knee going past toes; torso leaning forward; not stepping far enough', TRUE),
('Bulgarian Split Squat',    'Quadriceps','Lower Body','Dumbbells', 'Intermediate', 15, 85,  'Rear foot elevated on bench. Front foot forward. Squat single-leg. Most challenging unilateral leg exercise. Reveals and fixes imbalances.', 'Rear foot too close causing forward lean; front knee tracking issues; balance struggles', TRUE),
('Step-Up',                  'Quadriceps','Lower Body','Bodyweight','Beginner',    11, 70,  'Step onto box/bench leading with one leg. Drive hips forward at top. Step down. Unilateral strength and balance. Height determines difficulty.', 'Using rear leg to push off; not driving hip at top; stepping too close to box', TRUE),
('Leg Extension',            'Quadriceps','Lower Body','Machine',  'Beginner',     9,  60,  'Sit in machine, pad across ankles. Extend legs to lockout. Isolates quadriceps. Use as finisher after compound movements.', 'Using momentum at start; not controlling eccentric; excessive weight', TRUE),
('Hack Squat',               'Quadriceps','Lower Body','Machine',  'Intermediate', 17, 90,  'Machine squat with back supported. Deep knee bend with controlled motion. High quad activation. Great alternative when lower back fatigued.', 'Knee cave; insufficient depth; pushing from toes rather than full foot', TRUE),

-- ─── HAMSTRINGS / GLUTES ─────────────────────────────────────
('Stiff-Leg Deadlift',       'Hamstrings','Lower Body','Barbell',  'Intermediate', 16, 85,  'Hold bar, keep legs nearly straight. Hinge at hips lowering bar down shins. Higher hamstring emphasis than Romanian. Minimal knee bend.', 'Rounding lower back; bending knees too much; bar drifting from legs', TRUE),
('Glute Bridge',             'Glutes', 'Lower Body', 'Bodyweight', 'Beginner',     6,  50,  'Lie on back, knees bent. Drive hips to ceiling squeezing glutes hard at top. Hold 1-2 seconds. Great glute activation, lower back friendly.', 'Not squeezing glutes at top; arching lower back; feet too far/close from hips', TRUE),
('Hip Thrust',               'Glutes', 'Lower Body', 'Barbell',   'Intermediate', 14, 80,  'Upper back on bench, bar across hips. Drive hips to full extension squeezing glutes. Most effective glute exercise for hypertrophy.', 'Hyperextending lower back; not reaching full extension; weight too light', TRUE),
('Nordic Hamstring Curl',    'Hamstrings','Lower Body','Partner',  'Advanced',     14, 80,  'Partner holds ankles. Lower torso toward floor eccentrically. Pull back up. Elite hamstring exercise - eccentric loading prevents injury.', 'Dropping too quickly; not controlling eccentric; hips not in line', TRUE),
('Lying Leg Curl',           'Hamstrings','Lower Body','Machine',  'Beginner',     10, 65,  'Lie prone on leg curl machine. Curl heels toward glutes. Isolates hamstrings in shortened position. Great pairing with leg extension.', 'Hips rising; not reaching full ROM; using too much weight', TRUE),
('Cable Kickback',           'Glutes', 'Lower Body', 'Cable Machine','Beginner',   7,  55,  'Attach cuff to ankle at low cable. Kick back squeezing glute. Isolates glute max. Light weight, high reps for glute activation.', 'Swinging body; not squeezing glute; excessive weight; full body rotation', TRUE),
('Sumo Squat',               'Glutes', 'Lower Body', 'Dumbbell',  'Beginner',     13, 75,  'Wide stance, toes pointed 45 degrees. Hold dumbbell at chest. Squat deep. Wide stance increases inner thigh and glute activation vs standard squat.', 'Knees caving inward; not sufficient depth; toes not pointed enough', TRUE),
('Good Morning',             'Hamstrings','Lower Body','Barbell',  'Advanced',     14, 80,  'Bar on traps, standing. Hip hinge forward keeping back straight. Feel stretch in hamstrings. Hip flexor and hamstring strength. Very technical.', 'Excessive knee bend; rounding lower back; going too heavy; bar too high on neck', TRUE),

-- ─── CALVES ──────────────────────────────────────────────────
('Standing Calf Raise',      'Calves', 'Lower Body', 'Machine',   'Beginner',     7,  50,  'On calf raise machine or step. Rise to full plantarflexion, pause, lower to full dorsiflexion stretch. Full ROM is essential for calf development.', 'Partial ROM; not getting full stretch; bouncing; going too fast', TRUE),
('Seated Calf Raise',        'Calves', 'Lower Body', 'Machine',   'Beginner',     7,  50,  'Seated with pads across knees. Raise heels. Targets soleus (deeper calf muscle). Different angle than standing version. Both needed for complete development.', 'Insufficient range of motion; not holding stretch; too fast tempo', TRUE),
('Single-Leg Calf Raise',    'Calves', 'Lower Body', 'Bodyweight','Intermediate', 6,  50,  'Hold dumbbell, perform calf raise on one leg. Forces balance. Corrects imbalances between legs. Stand on edge of step for full ROM.', 'Rushing; insufficient ROM; not balancing properly; relying on support too much', TRUE),

-- ─── CARDIO / HIIT ───────────────────────────────────────────
('Burpee',                   'Full Body','Full Body', 'Bodyweight','Intermediate', 14, 30,  'Squat, jump feet back to push-up position, optional push-up, jump feet forward, jump and clap overhead. Classic HIIT movement.', 'Not going to full push-up position; landing heavily on joints; inadequate hip height at jump', TRUE),
('Box Jump',                 'Legs',   'Full Body',  'Plyo Box',  'Intermediate', 12, 30,  'Stand before box. Swing arms, bend knees, explode onto box landing softly with bent knees. Step down (never jump down). Pure explosive power.', 'Landing with straight legs; jumping down instead of stepping; incorrect box height', TRUE),
('Jump Squat',               'Legs',   'Full Body',  'Bodyweight','Intermediate', 11, 30,  'Squat to parallel, explode upward, land softly. Builds explosive leg power. Can add light weight for progression.', 'Landing stiff; insufficient depth before jump; forward knee on landing', TRUE),
('High Knees',               'Cardio', 'Full Body',  'Bodyweight','Beginner',     10, 30,  'Run in place driving knees high rapidly. Arms pump in opposition. Great cardio warmup or HIIT interval. Keep upright posture.', 'Leaning backward; arms not moving; insufficient knee height; looking down', TRUE),
('Jumping Jack',             'Cardio', 'Full Body',  'Bodyweight','Beginner',     7,  30,  'Jump feet out as arms raise overhead. Jump back together. Classic cardiovascular movement. Good warm-up or active recovery between intense sets.', 'Landing stiff; arms not fully raising; insufficient range of motion', TRUE),
('Battle Rope Wave',         'Cardio', 'Full Body',  'Battle Rope','Intermediate', 16, 30,  'Grip rope ends, alternating or simultaneous waves. Intense upper body cardio. 30-second intervals with rest. Targets shoulders, core, and cardio.', 'Stopping between waves; hunching over; arms too high reducing frequency', TRUE),
('Sprint Intervals',         'Cardio', 'Full Body',  'Treadmill/Track','Advanced', 20, 20,  '20-30 second all-out sprint with 40-second rest. Repeat 8-10 times. Most effective cardio for fat loss. HR goes to maximum.', 'Not truly sprinting (should feel maximal effort); insufficient recovery time; poor running form', TRUE),
('Jump Rope',                'Cardio', 'Full Body',  'Jump Rope', 'Beginner',     10, 60,  'Hold handles, swing rope overhead. Jump with both feet or alternating. Excellent low-impact cardio. Can progress to double-unders.', 'Jumping too high; rope hitting feet; bad timing; bending elbows excessively', TRUE),
('Rowing Machine',           'Cardio', 'Full Body',  'Rowing Machine','Intermediate',16, 60, 'Drive with legs first, then lean back, then pull handle to sternum. Reverse sequence. Full body cardio. Proper sequence is critical.', 'Arm-dominant rowing; rounding back; not reaching full leg extension; hunching', TRUE),
('Sled Push',                'Legs',   'Full Body',  'Sled',      'Advanced',     18, 30,  'Load sled, push across floor. Drive from low position with powerful steps. Cardio and strength combined. No eccentric = low soreness.', 'Staying upright; insufficient weight; slow shuffling vs explosive pushing', TRUE),

-- ─── FULL BODY / FUNCTIONAL ──────────────────────────────────
('Kettlebell Swing',         'Full Body','Full Body', 'Kettlebell','Intermediate', 15, 45,  'Hip hinge motion, swing KB between legs and project forward to shoulder height using hip drive. NOT a squat. Posterior chain power exercise.', 'Squatting the swing; arm-dominant swing; rounding lower back; KB too light', TRUE),
('Thruster',                 'Full Body','Full Body', 'Barbell',   'Advanced',     22, 60,  'Front squat directly into overhead press in one fluid movement. The ultimate full body exercise. Used in CrossFit as benchmark movement.', 'Pausing between squat and press; losing rack position; insufficient depth', TRUE),
('Turkish Get-Up',           'Full Body','Full Body', 'Kettlebell','Advanced',     14, 120, 'From lying to standing holding KB overhead. Highly complex movement pattern. Develops mobility, stability, strength in all planes simultaneously.', 'Rushing through steps; inadequate shoulder stability; looking away from KB', TRUE),
('Farmers Walk',             'Full Body','Full Body', 'Dumbbells', 'Beginner',     12, 45,  'Hold heavy dumbbells/KB at sides. Walk with upright posture for distance or time. Simple but brutal. Builds grip, traps, core, and conditioning.', 'Leaning to one side; looking down; shoulders rolling forward; soft grip', TRUE),
('Man Maker',                'Full Body','Full Body', 'Dumbbells', 'Advanced',     20, 60,  'Dumbbell push-up, row each arm, stand up pressing dumbbells overhead. Complete full body movement in one rep.', 'Losing plank position; rushing rows; not full height at press', TRUE),
('Bear Crawl',               'Full Body','Full Body', 'Bodyweight','Intermediate', 10, 45,  'On hands and toes, knees hovering. Move opposite hand/knee. Total body strength and coordination. Keep hips level throughout.', 'Hips too high; moving same side limbs together; rushing movement', TRUE),
('Devil Press',              'Full Body','Full Body', 'Dumbbells', 'Advanced',     22, 60,  'Burpee with dumbbells held throughout. At top of burpee, swing dumbbells overhead. Snatch-like finish. Extremely conditioning-demanding.', 'Dropping dumbbells for burpee; not reaching overhead lockout; slow transition', TRUE),
('Clean and Press',          'Full Body','Full Body', 'Barbell',   'Expert',       25, 90,  'Pull barbell from floor explosively to rack position, then press overhead. Olympic lift derivative. Power and strength in one movement.', 'Missing extension in pull; catching in poor rack position; separate movements instead of fluid', TRUE),

-- ─── MOBILITY / FLEXIBILITY ──────────────────────────────────
('Hip Flexor Stretch',       'Flexibility','Full Body','Bodyweight','Beginner',    2,  45,  'Kneel in lunge position. Drive hips forward feeling stretch in hip flexor. Hold 30-60 seconds. Critical for those who sit often.', 'Not posteriorly tilting pelvis; leaning torso forward instead of driving hips forward', TRUE),
('Pigeon Pose',              'Flexibility','Lower Body','Bodyweight','Beginner',   2,  60,  'From plank, bring one knee toward same-side wrist at 45 degree angle. Lower hip to floor. Deep hip external rotator stretch. Hold 60-90 seconds.', 'Hip not square; body weight uneven; inadequate hip flexibility forcing compensation', TRUE),
("World's Greatest Stretch",'Flexibility','Full Body', 'Bodyweight','Intermediate', 3, 90,  'Start in lunge, reach inside foot with same arm, rotate to T. Then move into pigeon-like position. Best comprehensive warm-up movement.', 'Rushing; not reaching full rotation; skipping any segment of the complex', TRUE),
('Cat-Cow',                  'Flexibility','Core',      'Bodyweight','Beginner',   2,  45,  'On all-fours, alternate between arching and rounding spine with breath. Warms up spine, improves mobility. Perfect morning movement.', 'Moving too fast; not breathing in sync; not reaching full range in both directions', TRUE),
("Child's Pose",             'Flexibility','Full Body', 'Bodyweight','Beginner',   1,  45,  'Kneel, fold forward arms extended. Rest forehead on floor. Lats, thoracic, and hip stretch. Excellent rest/recovery position between sets.', 'Arms not reaching far enough forward; hips not sitting toward heels; not relaxing fully', TRUE),
('Downward Dog',             'Flexibility','Full Body', 'Bodyweight','Beginner',   3,  45,  'Inverted V position. Pedal heels to stretch calves. Walk feet out to lengthen further. Shoulders, hamstrings, calves all stretched simultaneously.', 'Rounded upper back; insufficient hip height; bending knees too much initially', TRUE),
('Thoracic Spine Rotation',  'Flexibility','Upper Body','Bodyweight','Beginner',   2,  45,  'Seated or in hook-lying. Rotate upper back while lower stays fixed. Critical for sport performance and posture correction.', 'Rotating from lumbar spine; moving shoulders without thoracic rotation; insufficient range', TRUE),
('Foam Roll Thoracic',       'Flexibility','Upper Body','Foam Roller','Beginner',  2,  60,  'Place foam roller under thoracic spine. Support head, arms crossed. Extend over roller at each segment. Improves thoracic extension mobility.', 'Rolling too fast; going over lower back; not pausing at tight spots', TRUE),
('90/90 Hip Stretch',        'Flexibility','Lower Body','Bodyweight','Intermediate',2,  60,  'Sit with both legs at 90-degree angles (front and back). Alternate leaning forward and upright. Comprehensive hip mobility drill.', 'Compensating with pelvis tilt; rushing; not spending time on tight side', TRUE),
('Lunge with Rotation',      'Flexibility','Full Body', 'Bodyweight','Beginner',   3,  50,  'Step into lunge, rotate torso toward lead leg. Hold rear hip down. Combines hip flexor stretch with thoracic rotation.', 'Rear hip rising; rotation from lumbar not thoracic; forward knee cave', TRUE);

-- ============================================================
-- WORKOUT PROGRAMS (20+ professional programs)
-- ============================================================

-- ─── PUSH / PULL / LEGS PROGRAMS ─────────────────────────────
INSERT IGNORE INTO workouts (workout_name, description, goal_id, duration_minutes, difficulty, estimated_calories, category, target_goal, fitness_level, workout_schedule, progression_structure, recommended_frequency, is_active) VALUES
('PPL Push Day – Chest & Shoulders & Triceps',
 'Volume-based push session targeting chest, shoulders, and triceps. Balanced pressing movements for complete upper body push development.',
 @mg, 70, 'Intermediate', 480, 'Push/Pull/Legs', 'Muscle Gain', 'Intermediate',
 'Day 1: Push | Day 2: Pull | Day 3: Legs | Day 4: Rest | Day 5: Push | Day 6: Pull | Day 7: Legs',
 'Week 1-4: 3x10-12 | Week 5-8: 4x8-10 | Week 9-12: 5x5-8. Add 2.5-5kg when all reps achieved for 2 consecutive sessions.',
 '6x/week', TRUE),

('PPL Pull Day – Back & Biceps',
 'High-volume back and bicep session emphasizing vertical and horizontal pulling patterns. Builds V-taper and arm thickness.',
 @mg, 65, 'Intermediate', 440, 'Push/Pull/Legs', 'Muscle Gain', 'Intermediate',
 'Day 1: Push | Day 2: Pull | Day 3: Legs | Day 4: Rest | Day 5: Push | Day 6: Pull | Day 7: Legs',
 'Week 1-4: 3x10-12 | Week 5-8: 4x8-10 | Week 9-12: 5x5-8. Track weights and progressive overload weekly.',
 '6x/week', TRUE),

('PPL Legs Day – Quads & Hamstrings & Glutes',
 'Comprehensive lower body session covering quads, hamstrings, glutes, and calves. Both compound and isolation movements.',
 @mg, 75, 'Intermediate', 520, 'Push/Pull/Legs', 'Muscle Gain', 'Intermediate',
 'Day 1: Push | Day 2: Pull | Day 3: Legs | Day 4: Rest | Day 5: Push | Day 6: Pull | Day 7: Legs',
 'Week 1-4: 3x10-12 | Week 5-8: 4x8-10 | Week 9-12: 4x6-8 heavy. Squat and deadlift as primary lifts.',
 '6x/week', TRUE),

-- ─── UPPER / LOWER PROGRAMS ──────────────────────────────────
('Upper Body Power Session',
 'Strength-focused upper body. Low reps, high weight on primary compound lifts. Builds pressing and pulling strength.',
 @st, 65, 'Advanced', 460, 'Upper/Lower', 'Strength', 'Intermediate',
 'Mon: Upper Power | Tue: Lower Power | Thu: Upper Hypertrophy | Fri: Lower Hypertrophy',
 'Week 1-3: 4x5 heavy | Week 4: Deload 3x5 at 60% | Week 5-7: 4x4 heavier | Week 8: Test 1RM',
 '4x/week', TRUE),

('Lower Body Power Session',
 'Strength-focused lower body. Squats and deadlifts as primary movements. Powerlifting-style programming.',
 @st, 70, 'Advanced', 510, 'Upper/Lower', 'Strength', 'Intermediate',
 'Mon: Upper Power | Tue: Lower Power | Thu: Upper Hypertrophy | Fri: Lower Hypertrophy',
 'Week 1-3: 4x5 | Week 4: Deload | Week 5-7: 4x4 | Week 8: Test 1RM. Linear progression model.',
 '4x/week', TRUE),

('Upper Body Hypertrophy Session',
 'Volume-focused upper body. Moderate weights, higher reps for maximum muscle growth stimulus.',
 @mg, 75, 'Intermediate', 490, 'Upper/Lower', 'Muscle Gain', 'Intermediate',
 'Mon: Upper Power | Tue: Lower Power | Thu: Upper Hypertrophy | Fri: Lower Hypertrophy',
 'Week 1-4: 3x10-12 | Week 5-8: 4x8-10 | Week 9-12: 4x10-15. Focus on pump and mind-muscle connection.',
 '4x/week', TRUE),

('Lower Body Hypertrophy Session',
 'Volume-focused lower body. Legs trained twice per week with different emphasis each session.',
 @mg, 80, 'Intermediate', 530, 'Upper/Lower', 'Muscle Gain', 'Intermediate',
 'Mon: Upper Power | Tue: Lower Power | Thu: Upper Hypertrophy | Fri: Lower Hypertrophy',
 'Week 1-4: 3x10-12 | Week 5-8: 4x8-10. Quad-dominant day vs posterior chain day alternation.',
 '4x/week', TRUE),

-- ─── FULL BODY PROGRAMS ──────────────────────────────────────
('Full Body Workout A',
 'Day A of full body split. Squat, press, and pull pattern. Trains entire body in each session for maximum frequency.',
 @sf, 55, 'Intermediate', 420, 'Full Body', 'General Fitness', 'Beginner',
 'Mon: Full Body A | Wed: Full Body B | Fri: Full Body C | Rest: Tue/Thu/Sat/Sun',
 'Week 1-4: 3x8-10 | Week 5-8: 3x10-12 | Week 9-12: 4x8-10. Increase weight when all reps achieved.',
 '3x/week', TRUE),

('Full Body Workout B',
 'Day B emphasizing hinge, vertical pull, and core. Complementary movement patterns to Workout A.',
 @sf, 55, 'Intermediate', 410, 'Full Body', 'General Fitness', 'Beginner',
 'Mon: Full Body A | Wed: Full Body B | Fri: Full Body C | Rest: Tue/Thu/Sat/Sun',
 'Progressive overload each week. Alternate between 3x8 and 3x12 reps across training weeks.',
 '3x/week', TRUE),

('Full Body Workout C',
 'Day C focuses on metabolic and unilateral movements. Raises heart rate while building strength.',
 @sf, 55, 'Intermediate', 430, 'Full Body', 'General Fitness', 'Beginner',
 'Mon: Full Body A | Wed: Full Body B | Fri: Full Body C | Rest: Tue/Thu/Sat/Sun',
 'Add cardio finisher (10 minutes HIIT) to workout C after strength work for extra calorie burn.',
 '3x/week', TRUE),

-- ─── HIIT PROGRAMS ───────────────────────────────────────────
('HIIT Cardio Blast – 30 Min',
 'High-intensity interval training alternating 40 seconds work with 20 seconds rest. Burns fat in half the time of steady-state cardio.',
 @wl, 30, 'Intermediate', 380, 'HIIT', 'Weight Loss', 'Intermediate',
 'Tues/Thurs/Sat – 30 min HIIT. Rest Sun/Mon. Can combine with strength training on Mon/Wed/Fri.',
 'Week 1: 6 rounds | Week 2: 8 rounds | Week 3: 10 rounds | Week 4: Deload (steady cardio) | Week 5+: 12 rounds',
 '3x/week', TRUE),

('Tabata Protocol – 20/10',
 '8 rounds per exercise: 20 seconds max effort, 10 seconds rest. Scientifically proven fat-burning protocol.',
 @wl, 25, 'Advanced', 340, 'HIIT', 'Weight Loss', 'Intermediate',
 'Mon/Wed/Fri – Tabata. Keep 48 hours between sessions for recovery. Add steady cardio on off days if desired.',
 'Use same exercises for 4 weeks. Week 1-2: 4 exercises × 8 rounds | Week 3-4: 6 exercises × 8 rounds.',
 '3x/week', TRUE),

('Metabolic Conditioning Circuit',
 'Combined strength and cardio circuit. Minimal rest between exercises for metabolic effect. Burns calories for 24 hours post-workout.',
 @wl, 45, 'Intermediate', 450, 'HIIT', 'Weight Loss', 'Intermediate',
 'Mon/Wed/Fri circuit training. 3-4 rounds of 6-8 exercises. 15-30 seconds rest between exercises, 2 min between rounds.',
 'Week 1-2: 3 rounds | Week 3-4: 4 rounds | Week 5-6: 4 rounds with less rest. Reduce rest time by 5 sec weekly.',
 '3x/week', TRUE),

-- ─── STRENGTH PROGRAMS ───────────────────────────────────────
('Starting Strength – Workout A',
 'Squats, Bench Press, Deadlift. Linear progression strength program. Add weight every session. Beginner-friendly powerlifting foundation.',
 @st, 60, 'Beginner', 420, 'Strength', 'Strength', 'Beginner',
 'Mon: Workout A | Wed: Workout B | Fri: Workout A | Next Week: B/A/B alternating',
 'Add 2.5kg to upper body lifts and 5kg to squat/deadlift every single session. Stop only when you cannot complete all reps.',
 '3x/week', TRUE),

('Starting Strength – Workout B',
 'Squats, Overhead Press, Power Clean (or Barbell Row). Alternating sessions with Workout A for complete strength foundation.',
 @st, 60, 'Beginner', 410, 'Strength', 'Strength', 'Beginner',
 'Mon: Workout A | Wed: Workout B | Fri: Workout A | Next Week: B/A/B alternating',
 'Same progressive overload as Workout A. When progression stalls (3+ sessions at same weight), reset and add volume.',
 '3x/week', TRUE),

('Advanced Strength Program',
 'Periodized strength programming. Heavy compound movements with planned progression phases for intermediate-advanced lifters.',
 @st, 80, 'Advanced', 550, 'Strength', 'Strength', 'Advanced',
 'Mon: Squat/Push | Tue: Hinge/Pull | Thu: Squat variation/Press | Fri: Deadlift/Row',
 'Phase 1 (4 wk): Hypertrophy 4x8-12 | Phase 2 (4 wk): Strength 5x5 | Phase 3 (3 wk): Peaking 3x3 | Week 12: Test PRs',
 '4x/week', TRUE),

-- ─── ENDURANCE PROGRAMS ──────────────────────────────────────
('Cardiovascular Endurance Builder',
 'Progressive cardio program building aerobic base. Combines steady state and threshold training.',
 @en, 50, 'Beginner', 380, 'Endurance', 'Endurance', 'Beginner',
 'Mon/Wed/Fri: Cardio sessions with varying intensity. Tue/Thu: Active recovery or rest. Long session on Saturday.',
 'Week 1-4: 20-30 min Z2 cardio | Week 5-8: 30-40 min with 5 min threshold intervals | Week 9-12: 45-60 min with tempo runs',
 '4-5x/week', TRUE),

-- ─── MOBILITY PROGRAMS ───────────────────────────────────────
('Full Body Mobility & Flexibility',
 'Complete flexibility and mobility session. Targets all major muscle groups and joints. Essential for injury prevention and recovery.',
 @fl, 45, 'Beginner', 120, 'Mobility', 'Flexibility', 'Beginner',
 'Can be done any day. Best on rest days or after intense sessions. Morning sessions ideal for starting the day.',
 'Hold each stretch 30-60 seconds. 2 rounds initially, progress to 3 rounds. Focus on tightest areas longer.',
 '3-4x/week', TRUE),

('Active Recovery Session',
 'Low-intensity movement session for recovery days. Light stretching, foam rolling, and bodyweight movement.',
 @fl, 30, 'Beginner', 80, 'Mobility', 'Flexibility', 'Beginner',
 'Schedule on rest days between intense training sessions. Best done 24-48 hours after hard training.',
 'This is NOT an intense workout. Keep heart rate below 60% max. Focus is recovery and mobility.',
 '2x/week', TRUE),

-- ─── BEGINNER PROGRAMS ───────────────────────────────────────
('Beginner Total Body Transform',
 '12-week beginner program. Builds foundational strength using compound movements. Complete transformation from zero fitness base.',
 @mg, 45, 'Beginner', 320, 'Beginner', 'Muscle Gain', 'Beginner',
 'Mon/Wed/Fri: Strength training. Tue/Thu: 20-30 min walk or light cardio. Weekend: Rest or active recovery.',
 'Week 1-4: Learn movements 3x8 | Week 5-8: Build volume 3x10-12 | Week 9-12: Increase weight 4x8-10.',
 '3x/week', TRUE),

-- ─── HOME WORKOUTS ────────────────────────────────────────────
('Home Bodyweight Strength',
 'Complete strength workout requiring zero equipment. Can be done in bedroom-sized space. Progressions ensure continued challenge.',
 @sf, 40, 'Beginner', 280, 'Home Workout', 'General Fitness', 'Beginner',
 'Mon/Wed/Fri: Strength. Tue/Thu: Cardio (jump rope, run, cycling). Weekend: Rest.',
 'Progress by adding reps, then sets, then difficulty. Push-up → incline → standard → decline → weighted → plyometric.',
 '3x/week', TRUE),

('Home HIIT No Equipment',
 'High-intensity home workout. All bodyweight, no gym needed. Burns maximum calories in minimal time.',
 @wl, 30, 'Intermediate', 350, 'Home Workout', 'Weight Loss', 'Intermediate',
 'Mon/Wed/Fri: HIIT. Tue/Thu: Light mobility or rest. Saturday: Longer moderate session.',
 'Week 1: 3 rounds | Week 2: 4 rounds | Week 3: 5 rounds | Week 4: 5 rounds with shorter rest',
 '3x/week', TRUE),

-- ─── ATHLETIC CONDITIONING ───────────────────────────────────
('Athletic Performance Training',
 'Power, speed, and strength combined. Plyometrics, Olympic lift derivatives, and compound strength. For athletes or those seeking athletic performance.',
 @en, 75, 'Advanced', 580, 'Athletic', 'Endurance', 'Advanced',
 'Mon: Power/Strength | Tue: Speed/Agility | Wed: Rest/Recovery | Thu: Strength | Fri: Conditioning | Weekend: Sport/Rest',
 'Periodized into strength, power, and speed blocks. 4-week mesocycles. Deload every 4th week.',
 '4-5x/week', TRUE),

('Functional Fitness Circuit',
 'Real-world movement patterns: push, pull, hinge, squat, carry, rotate. Builds fitness that transfers to daily life and sport.',
 @sf, 50, 'Intermediate', 420, 'Functional', 'General Fitness', 'Intermediate',
 'Mon/Wed/Fri: Full functional circuit. Tue/Thu: Active recovery or sports practice.',
 'Rotate 3 different circuits weekly. Increase intensity by reducing rest time rather than increasing weight.',
 '3x/week', TRUE),

-- ─── WEIGHT LOSS SPECIFIC ────────────────────────────────────
('Fat Burning Circuit',
 'Superset-based program maximizing caloric expenditure. Combines resistance training with cardio intervals for fat loss.',
 @wl, 50, 'Intermediate', 500, 'Weight Loss', 'Weight Loss', 'Intermediate',
 'Mon/Wed/Fri: Circuit training. Tue/Thu: 30-40 min steady cardio. Maintain caloric deficit of 500 kcal/day.',
 'Week 1-4: 3 circuits | Week 5-8: 4 circuits | Week 9-12: 4 circuits with shorter rest. Combine with nutrition plan.',
 '3x/week', TRUE),

-- ─── MUSCLE BUILDING SPECIFIC ────────────────────────────────
('Mass Building Program',
 'High-volume hypertrophy program for maximum muscle growth. Progressive overload with planned deload weeks.',
 @mg, 80, 'Intermediate', 510, 'Muscle Building', 'Muscle Gain', 'Intermediate',
 'Mon: Chest/Triceps | Tue: Back/Biceps | Wed: Rest | Thu: Shoulders | Fri: Legs | Sat: Full Body | Sun: Rest',
 'Week 1-3: 3x12-15 | Week 4: Deload 2x10 | Week 5-7: 4x10-12 | Week 8: Deload | Week 9-11: 4x8-10 | Week 12: Test maxes',
 '5x/week', TRUE);

-- ============================================================
-- WORKOUT-EXERCISE MAPPINGS
-- Using subqueries by exercise name for portability
-- ============================================================

-- Macro for mapping helper
DROP PROCEDURE IF EXISTS _MapExercise;
DELIMITER //
CREATE PROCEDURE _MapExercise(
  IN p_workout_name VARCHAR(200),
  IN p_exercise_name VARCHAR(200),
  IN p_seq INT, IN p_sets INT, IN p_reps INT, IN p_rest INT, IN p_notes VARCHAR(300)
)
BEGIN
  DECLARE v_wid INT;
  DECLARE v_eid INT;
  SELECT workout_id INTO v_wid FROM workouts WHERE workout_name = p_workout_name LIMIT 1;
  SELECT exercise_id INTO v_eid FROM exercises WHERE exercise_name = p_exercise_name LIMIT 1;
  IF v_wid IS NOT NULL AND v_eid IS NOT NULL THEN
    INSERT IGNORE INTO workout_exercises (workout_id, exercise_id, sequence_order, sets, reps, rest_time_seconds, notes)
    VALUES (v_wid, v_eid, p_seq, p_sets, p_reps, p_rest, p_notes);
  END IF;
END //
DELIMITER ;

-- ─── PPL PUSH DAY MAPPINGS ────────────────────────────────────
CALL _MapExercise('PPL Push Day – Chest & Shoulders & Triceps','Barbell Bench Press',1,4,8,'180','Primary chest compound – main strength movement');
CALL _MapExercise('PPL Push Day – Chest & Shoulders & Triceps','Incline Bench Press',2,3,10,'120','Upper chest emphasis – 30 deg angle');
CALL _MapExercise('PPL Push Day – Chest & Shoulders & Triceps','Dumbbell Shoulder Press',3,3,10,'120','Shoulder hypertrophy – seated for stability');
CALL _MapExercise('PPL Push Day – Chest & Shoulders & Triceps','Cable Crossover',4,3,12,'90','Chest isolation and stretch');
CALL _MapExercise('PPL Push Day – Chest & Shoulders & Triceps','Lateral Raise',5,4,15,'60','Medial delt isolation – 4 sets, lighter weight');
CALL _MapExercise('PPL Push Day – Chest & Shoulders & Triceps','Tricep Pushdown',6,3,12,'60','Tricep isolation finisher');
CALL _MapExercise('PPL Push Day – Chest & Shoulders & Triceps','Skull Crusher',7,3,12,'60','Long head tricep – EZ bar');

-- ─── PPL PULL DAY MAPPINGS ───────────────────────────────────
CALL _MapExercise('PPL Pull Day – Back & Biceps','Pull-up',1,4,8,'180','Vertical pull – add weight when 3x10 achieved');
CALL _MapExercise('PPL Pull Day – Back & Biceps','Barbell Row',2,4,8,'180','Horizontal pull compound – lower ribcage target');
CALL _MapExercise('PPL Pull Day – Back & Biceps','Lat Pulldown',3,3,10,'120','Lat isolation – overhand medium grip');
CALL _MapExercise('PPL Pull Day – Back & Biceps','Seated Cable Row',4,3,10,'90','Mid-back and rhomboid emphasis');
CALL _MapExercise('PPL Pull Day – Back & Biceps','Face Pull',5,4,15,'60','Rear delt and rotator cuff health');
CALL _MapExercise('PPL Pull Day – Back & Biceps','Barbell Curl',6,3,10,'60','Bicep compound curl');
CALL _MapExercise('PPL Pull Day – Back & Biceps','Hammer Curl',7,3,12,'60','Brachialis and arm thickness');

-- ─── PPL LEGS DAY MAPPINGS ───────────────────────────────────
CALL _MapExercise('PPL Legs Day – Quads & Hamstrings & Glutes','Back Squat',1,4,8,'240','Primary quad compound – minimum parallel depth');
CALL _MapExercise('PPL Legs Day – Quads & Hamstrings & Glutes','Romanian Deadlift',2,3,10,'180','Hamstring and glute hinge');
CALL _MapExercise('PPL Legs Day – Quads & Hamstrings & Glutes','Bulgarian Split Squat',3,3,10,'120','Unilateral quad and glute – 10 each leg');
CALL _MapExercise('PPL Legs Day – Quads & Hamstrings & Glutes','Leg Press',4,3,12,'120','Quad volume finisher');
CALL _MapExercise('PPL Legs Day – Quads & Hamstrings & Glutes','Hip Thrust',5,3,12,'90','Glute isolation – barbell');
CALL _MapExercise('PPL Legs Day – Quads & Hamstrings & Glutes','Lying Leg Curl',6,3,12,'60','Hamstring isolation');
CALL _MapExercise('PPL Legs Day – Quads & Hamstrings & Glutes','Standing Calf Raise',7,4,15,'60','Calf development – full ROM essential');

-- ─── FULL BODY A MAPPINGS ────────────────────────────────────
CALL _MapExercise('Full Body Workout A','Back Squat',1,3,8,'180','Anchor movement of the session');
CALL _MapExercise('Full Body Workout A','Barbell Bench Press',2,3,8,'180','Primary push pattern');
CALL _MapExercise('Full Body Workout A','Barbell Row',3,3,8,'180','Primary pull pattern');
CALL _MapExercise('Full Body Workout A','Dumbbell Shoulder Press',4,3,10,'120','Shoulder accessory');
CALL _MapExercise('Full Body Workout A','Plank',5,3,45,'60','Core stability – hold 45 seconds');
CALL _MapExercise('Full Body Workout A','Barbell Curl',6,2,12,'60','Bicep finisher');

-- ─── FULL BODY B MAPPINGS ────────────────────────────────────
CALL _MapExercise('Full Body Workout B','Romanian Deadlift',1,3,8,'180','Posterior chain hinge');
CALL _MapExercise('Full Body Workout B','Dumbbell Bench Press',2,3,10,'120','Chest variation');
CALL _MapExercise('Full Body Workout B','Pull-up',3,3,8,'180','Vertical pull');
CALL _MapExercise('Full Body Workout B','Goblet Squat',4,3,12,'90','Quad accessory');
CALL _MapExercise('Full Body Workout B','Dead Bug',5,3,10,'60','Core stability pattern');
CALL _MapExercise('Full Body Workout B','Tricep Pushdown',6,2,12,'60','Tricep finisher');

-- ─── FULL BODY C MAPPINGS ────────────────────────────────────
CALL _MapExercise('Full Body Workout C','Bulgarian Split Squat',1,3,10,'120','Unilateral leg work – 10 each');
CALL _MapExercise('Full Body Workout C','Push-up',2,3,15,'90','Bodyweight pressing volume');
CALL _MapExercise('Full Body Workout C','Dumbbell Row',3,3,12,'90','Unilateral pulling');
CALL _MapExercise('Full Body Workout C','Kettlebell Swing',4,4,15,'60','Power and conditioning');
CALL _MapExercise('Full Body Workout C','Mountain Climber',5,3,20,'60','Core and cardio – 20 each side');
CALL _MapExercise('Full Body Workout C','Lateral Raise',6,3,15,'60','Shoulder finisher');

-- ─── HIIT CARDIO BLAST MAPPINGS ──────────────────────────────
CALL _MapExercise('HIIT Cardio Blast – 30 Min','Burpee',1,8,10,'20','40s on / 20s off – max effort');
CALL _MapExercise('HIIT Cardio Blast – 30 Min','Jump Squat',2,8,15,'20','Explosive lower body');
CALL _MapExercise('HIIT Cardio Blast – 30 Min','Mountain Climber',3,8,20,'20','Core and cardio combined');
CALL _MapExercise('HIIT Cardio Blast – 30 Min','High Knees',4,8,30,'20','Sprint in place intervals');
CALL _MapExercise('HIIT Cardio Blast – 30 Min','Jumping Jack',5,4,30,'20','Active recovery interval');
CALL _MapExercise('HIIT Cardio Blast – 30 Min','Push-up',6,4,10,'20','Upper body integrated');

-- ─── BEGINNER TOTAL BODY MAPPINGS ────────────────────────────
CALL _MapExercise('Beginner Total Body Transform','Goblet Squat',1,3,10,'120','Learn squat movement pattern');
CALL _MapExercise('Beginner Total Body Transform','Push-up',2,3,10,'90','Foundational push pattern – modify on knees if needed');
CALL _MapExercise('Beginner Total Body Transform','Dumbbell Row',3,3,10,'90','Foundational pull pattern');
CALL _MapExercise('Beginner Total Body Transform','Glute Bridge',4,3,15,'60','Posterior chain activation');
CALL _MapExercise('Beginner Total Body Transform','Dead Bug',5,3,8,'60','Core stability fundamentals');
CALL _MapExercise('Beginner Total Body Transform','Standing Calf Raise',6,3,15,'45','Calf development');
CALL _MapExercise('Beginner Total Body Transform','Plank',7,3,30,'45','30 second holds, build to 60s');

-- ─── HOME BODYWEIGHT STRENGTH MAPPINGS ───────────────────────
CALL _MapExercise('Home Bodyweight Strength','Push-up',1,4,12,'90','Primary push – progress to harder variation');
CALL _MapExercise('Home Bodyweight Strength','Inverted Row',2,4,10,'90','Use table or low bar for rows');
CALL _MapExercise('Home Bodyweight Strength','Goblet Squat',3,4,12,'90','Use backpack for resistance');
CALL _MapExercise('Home Bodyweight Strength','Hip Thrust',4,3,15,'75','Glute strength – bodyweight');
CALL _MapExercise('Home Bodyweight Strength','Mountain Climber',5,3,20,'60','Core and cardio combined');
CALL _MapExercise('Home Bodyweight Strength','Walking Lunge',6,3,10,'75','10 each leg');
CALL _MapExercise('Home Bodyweight Strength','Plank',7,3,45,'60','Hold 45 seconds each set');

-- ─── HOME HIIT MAPPINGS ──────────────────────────────────────
CALL _MapExercise('Home HIIT No Equipment','Burpee',1,4,10,'20','Max effort every set');
CALL _MapExercise('Home HIIT No Equipment','High Knees',2,4,30,'20','Pump arms in opposition');
CALL _MapExercise('Home HIIT No Equipment','Jump Squat',3,4,10,'20','Explosive depth');
CALL _MapExercise('Home HIIT No Equipment','Mountain Climber',4,4,20,'20','20 each side');
CALL _MapExercise('Home HIIT No Equipment','Push-up',5,3,12,'30','Chest and tricep burn');
CALL _MapExercise('Home HIIT No Equipment','Jumping Jack',6,3,30,'20','Active recovery');

-- ─── FAT BURNING CIRCUIT MAPPINGS ────────────────────────────
CALL _MapExercise('Fat Burning Circuit','Kettlebell Swing',1,4,15,'45','Full hip power – explosive');
CALL _MapExercise('Fat Burning Circuit','Burpee',2,4,10,'45','Maximum caloric burn');
CALL _MapExercise('Fat Burning Circuit','Goblet Squat',3,4,12,'45','Lower body resistance');
CALL _MapExercise('Fat Burning Circuit','Push-up',4,4,12,'45','Upper body integrated');
CALL _MapExercise('Fat Burning Circuit','Mountain Climber',5,4,20,'30','Core and cardio');
CALL _MapExercise('Fat Burning Circuit','Jump Squat',6,4,10,'30','Plyometric power');
CALL _MapExercise('Fat Burning Circuit','High Knees',7,3,30,'30','Final cardio blast');

-- ─── MASS BUILDING MAPPINGS ──────────────────────────────────
CALL _MapExercise('Mass Building Program','Back Squat',1,4,10,'180','Heavy lower body anchor');
CALL _MapExercise('Mass Building Program','Barbell Bench Press',2,4,10,'180','Chest mass builder');
CALL _MapExercise('Mass Building Program','Deadlift',3,3,8,'240','Full posterior chain');
CALL _MapExercise('Mass Building Program','Barbell Row',4,4,10,'150','Back thickness');
CALL _MapExercise('Mass Building Program','Barbell Overhead Press',5,3,10,'120','Shoulder press compound');
CALL _MapExercise('Mass Building Program','Pull-up',6,3,10,'120','Lat width');
CALL _MapExercise('Mass Building Program','Dumbbell Curl',7,3,12,'60','Arm finisher');
CALL _MapExercise('Mass Building Program','Skull Crusher',8,3,12,'60','Tricep volume');

-- ─── STRENGTH STARTING A MAPPINGS ────────────────────────────
CALL _MapExercise('Starting Strength – Workout A','Back Squat',1,3,5,'300','Heaviest lift of day – 5 min rest if needed');
CALL _MapExercise('Starting Strength – Workout A','Barbell Bench Press',2,3,5,'240','Strict form – add 2.5kg each session');
CALL _MapExercise('Starting Strength – Workout A','Deadlift',3,1,5,'300','One heavy set of 5 – most taxing');

-- ─── STRENGTH STARTING B MAPPINGS ────────────────────────────
CALL _MapExercise('Starting Strength – Workout B','Back Squat',1,3,5,'300','Same as workout A – squat every session');
CALL _MapExercise('Starting Strength – Workout B','Barbell Overhead Press',2,3,5,'240','Alternates with bench press');
CALL _MapExercise('Starting Strength – Workout B','Barbell Row',3,3,5,'240','Power clean alternative');

-- ─── MOBILITY SESSION MAPPINGS ───────────────────────────────
CALL _MapExercise('Full Body Mobility & Flexibility','Cat-Cow',1,1,10,'30','Warm up spine – 10 reps each direction');
CALL _MapExercise('Full Body Mobility & Flexibility',"World's Greatest Stretch",2,2,5,'30','5 each side');
CALL _MapExercise('Full Body Mobility & Flexibility','Downward Dog',3,2,8,'30','Hold 5 breaths each rep');
CALL _MapExercise('Full Body Mobility & Flexibility','Hip Flexor Stretch',4,2,1,'60','Hold 60 seconds each side');
CALL _MapExercise('Full Body Mobility & Flexibility','Pigeon Pose',5,2,1,'90','Hold 90 seconds each side');
CALL _MapExercise('Full Body Mobility & Flexibility','90/90 Hip Stretch',6,2,5,'45','5 transitions each side');
CALL _MapExercise('Full Body Mobility & Flexibility','Thoracic Spine Rotation',7,2,10,'30','10 each direction');
CALL _MapExercise('Full Body Mobility & Flexibility','Foam Roll Thoracic',8,1,1,'120','2 minutes of rolling');

-- ─── ACTIVE RECOVERY MAPPINGS ────────────────────────────────
CALL _MapExercise('Active Recovery Session','Cat-Cow',1,1,10,'20','Gentle spine warm-up');
CALL _MapExercise('Active Recovery Session','Child\'s Pose',2,1,1,'60','Hold 60 seconds');
CALL _MapExercise('Active Recovery Session','Hip Flexor Stretch',3,1,1,'60','60 sec each side');
CALL _MapExercise('Active Recovery Session','Downward Dog',4,1,5,'30','5 breaths each');
CALL _MapExercise('Active Recovery Session','Lunge with Rotation',5,1,8,'30','8 each side');
CALL _MapExercise('Active Recovery Session','Foam Roll Thoracic',6,1,1,'90','90 seconds');

-- ─── ATHLETIC CONDITIONING MAPPINGS ──────────────────────────
CALL _MapExercise('Athletic Performance Training','Clean and Press',1,4,5,'240','Olympic movement – technical; learn first');
CALL _MapExercise('Athletic Performance Training','Box Jump',2,4,5,'120','Max height, land soft');
CALL _MapExercise('Athletic Performance Training','Back Squat',3,4,5,'180','Heavy strength component');
CALL _MapExercise('Athletic Performance Training','Barbell Row',4,4,6,'150','Posterior chain pull');
CALL _MapExercise('Athletic Performance Training','Sprint Intervals',5,8,1,'40','8 × 20 second sprints');
CALL _MapExercise('Athletic Performance Training','Farmers Walk',6,4,1,'90','Distance-based carries');
CALL _MapExercise('Athletic Performance Training','Plank',7,3,60,'45','60 second holds');

-- ─── FUNCTIONAL FITNESS CIRCUIT MAPPINGS ─────────────────────
CALL _MapExercise('Functional Fitness Circuit','Kettlebell Swing',1,4,15,'60','Hip hinge power');
CALL _MapExercise('Functional Fitness Circuit','Turkish Get-Up',2,3,3,'90','3 each side – slow and controlled');
CALL _MapExercise('Functional Fitness Circuit','Goblet Squat',3,3,12,'75','Squat pattern');
CALL _MapExercise('Functional Fitness Circuit','Farmers Walk',4,3,1,'75','Distance carries');
CALL _MapExercise('Functional Fitness Circuit','Push-up',5,3,15,'60','Push pattern');
CALL _MapExercise('Functional Fitness Circuit','Inverted Row',6,3,12,'60','Pull pattern');

-- ─── UPPER POWER MAPPINGS ────────────────────────────────────
CALL _MapExercise('Upper Body Power Session','Barbell Bench Press',1,5,5,'240','Strength focus – heavy weight');
CALL _MapExercise('Upper Body Power Session','Barbell Row',2,5,5,'240','Row matches bench press volume');
CALL _MapExercise('Upper Body Power Session','Barbell Overhead Press',3,4,5,'180','Strict press – no leg drive');
CALL _MapExercise('Upper Body Power Session','Pull-up',4,4,5,'180','Weighted pull-ups when possible');
CALL _MapExercise('Upper Body Power Session','Close-Grip Bench Press',5,3,8,'120','Tricep accessory');

-- ─── LOWER POWER MAPPINGS ────────────────────────────────────
CALL _MapExercise('Lower Body Power Session','Back Squat',1,5,5,'300','Competition-style squat – max depth');
CALL _MapExercise('Lower Body Power Session','Deadlift',2,5,3,'240','Pure strength deadlift – belt optional');
CALL _MapExercise('Lower Body Power Session','Front Squat',3,3,5,'180','Technique and quad strength');
CALL _MapExercise('Lower Body Power Session','Romanian Deadlift',4,3,8,'120','Hamstring accessory');
CALL _MapExercise('Lower Body Power Session','Standing Calf Raise',5,3,12,'60','Calf strength');

-- ─── UPPER HYPERTROPHY MAPPINGS ──────────────────────────────
CALL _MapExercise('Upper Body Hypertrophy Session','Incline Bench Press',1,4,10,'120','Upper chest emphasis');
CALL _MapExercise('Upper Body Hypertrophy Session','Dumbbell Row',2,4,12,'90','Full stretch row');
CALL _MapExercise('Upper Body Hypertrophy Session','Arnold Press',3,3,12,'90','Shoulder volume');
CALL _MapExercise('Upper Body Hypertrophy Session','Cable Crossover',4,3,15,'60','Chest isolation');
CALL _MapExercise('Upper Body Hypertrophy Session','Face Pull',5,4,15,'60','Rear delt and shoulder health');
CALL _MapExercise('Upper Body Hypertrophy Session','Dumbbell Curl',6,3,15,'60','Bicep volume');
CALL _MapExercise('Upper Body Hypertrophy Session','Tricep Pushdown',7,3,15,'60','Tricep volume');

-- ─── LOWER HYPERTROPHY MAPPINGS ──────────────────────────────
CALL _MapExercise('Lower Body Hypertrophy Session','Leg Press',1,4,12,'120','Quad volume without lower back stress');
CALL _MapExercise('Lower Body Hypertrophy Session','Romanian Deadlift',2,4,12,'120','Hamstring and glute stretch');
CALL _MapExercise('Lower Body Hypertrophy Session','Walking Lunge',3,3,12,'90','12 each leg – dumbbells');
CALL _MapExercise('Lower Body Hypertrophy Session','Hip Thrust',4,4,15,'90','Glute isolation');
CALL _MapExercise('Lower Body Hypertrophy Session','Leg Extension',5,3,15,'60','Quad isolation finisher');
CALL _MapExercise('Lower Body Hypertrophy Session','Lying Leg Curl',6,3,15,'60','Hamstring isolation');
CALL _MapExercise('Lower Body Hypertrophy Session','Seated Calf Raise',7,4,15,'60','Calf volume');

-- Clean up helper procedure
DROP PROCEDURE IF EXISTS _MapExercise;

SET foreign_key_checks = 1;

SELECT 'CLUTCH_WORKOUT_DATA.sql executed successfully' AS status;
SELECT COUNT(*) AS total_exercises FROM exercises WHERE is_active = TRUE;
SELECT COUNT(*) AS total_workouts FROM workouts WHERE is_active = TRUE;
SELECT COUNT(*) AS total_mappings FROM workout_exercises;
