-- ============================================================
-- CLUTCH FITNESS - PHASE 3 PROFESSIONAL ENHANCEMENT
-- Personalized Recommendations, Professional Data Population,
-- Enhanced Schema, Advanced SQL Procedures
-- Run AFTER existing schema scripts
-- ============================================================

SET FOREIGN_KEY_CHECKS = 0;
SET SQL_MODE = '';

-- ============================================================
-- SECTION 1: SCHEMA EXTENSIONS – users table
-- ============================================================

ALTER TABLE users
  ADD COLUMN IF NOT EXISTS physical_condition   ENUM('Excellent','Good','Fair','Poor','Recovering') DEFAULT 'Good' AFTER fitness_level,
  ADD COLUMN IF NOT EXISTS medical_limitations  TEXT                                                              AFTER physical_condition,
  ADD COLUMN IF NOT EXISTS workout_preference   ENUM('Full Gym','Home Gym','Outdoor','Bodyweight','Mixed') DEFAULT 'Mixed' AFTER medical_limitations,
  ADD COLUMN IF NOT EXISTS workout_frequency    TINYINT UNSIGNED DEFAULT 3                                        AFTER workout_preference,
  ADD COLUMN IF NOT EXISTS available_time_mins  TINYINT UNSIGNED DEFAULT 45                                       AFTER workout_frequency,
  ADD COLUMN IF NOT EXISTS target_transformation VARCHAR(100) DEFAULT NULL                                        AFTER available_time_mins,
  ADD COLUMN IF NOT EXISTS timeline_weeks       TINYINT UNSIGNED DEFAULT 12                                       AFTER target_transformation,
  ADD COLUMN IF NOT EXISTS onboarding_completed BOOLEAN DEFAULT FALSE                                             AFTER timeline_weeks,
  ADD COLUMN IF NOT EXISTS profile_score        TINYINT UNSIGNED DEFAULT 0                                        AFTER onboarding_completed,
  ADD COLUMN IF NOT EXISTS current_streak       SMALLINT UNSIGNED DEFAULT 0                                       AFTER profile_score,
  ADD COLUMN IF NOT EXISTS longest_streak       SMALLINT UNSIGNED DEFAULT 0                                       AFTER current_streak;

-- ============================================================
-- SECTION 2: NEW TABLE – user_preferences
-- ============================================================

CREATE TABLE IF NOT EXISTS user_preferences (
  pref_id               INT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id               INT NOT NULL,
  diet_type             ENUM('Omnivore','Vegetarian','Vegan','Pescatarian','Keto','Paleo') DEFAULT 'Omnivore',
  food_allergies        TEXT,
  preferred_session_time ENUM('Morning','Afternoon','Evening','Any') DEFAULT 'Any',
  intensity_pref        ENUM('Low','Moderate','High','Very High') DEFAULT 'Moderate',
  rest_days_pref        TINYINT UNSIGNED DEFAULT 2,
  hydration_goal_liters DECIMAL(3,1) DEFAULT 2.5,
  created_at            TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at            TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (pref_id),
  UNIQUE KEY uq_user_pref (user_id),
  CONSTRAINT fk_up_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- SECTION 3: NEW TABLE – workout_programs (structured multi-week plans)
-- ============================================================

CREATE TABLE IF NOT EXISTS workout_programs (
  program_id      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  program_name    VARCHAR(120) NOT NULL,
  program_type    VARCHAR(60) NOT NULL,          -- PPL, Upper-Lower, Bro Split, etc.
  goal_id         INT DEFAULT NULL,
  difficulty      ENUM('Beginner','Intermediate','Advanced') NOT NULL,
  duration_weeks  TINYINT UNSIGNED DEFAULT 8,
  days_per_week   TINYINT UNSIGNED DEFAULT 4,
  description     TEXT,
  is_active       BOOLEAN DEFAULT TRUE,
  created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (program_id),
  KEY idx_prog_goal (goal_id),
  KEY idx_prog_diff (difficulty),
  CONSTRAINT fk_prog_goal FOREIGN KEY (goal_id) REFERENCES goals(goal_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- SECTION 4: NEW TABLE – recommendation_rules (admin-controlled mapping)
-- ============================================================

CREATE TABLE IF NOT EXISTS recommendation_rules (
  rule_id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  rule_name         VARCHAR(100) NOT NULL,
  condition_field   VARCHAR(50) NOT NULL,   -- bmi, fitness_level, goal_category, etc.
  condition_op      ENUM('=','<','>','<=','>=','IN') NOT NULL,
  condition_value   VARCHAR(200) NOT NULL,
  workout_tags      VARCHAR(200),           -- comma-separated workout types
  diet_tags         VARCHAR(200),           -- comma-separated diet types
  priority          TINYINT UNSIGNED DEFAULT 5,
  is_active         BOOLEAN DEFAULT TRUE,
  created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (rule_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- SECTION 5: PROFESSIONAL EXERCISES (120+)
-- ============================================================

-- Chest
INSERT IGNORE INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes, exercise_video_url, thumbnail_url) VALUES
('Barbell Bench Press',         'Chest','Upper Body','Barbell','Intermediate',12.0,60, 'Lie flat on bench. Grip bar shoulder-width. Lower to chest, drive up. Keep feet flat, back neutral.', 'Bouncing bar off chest, flaring elbows, not locking out fully', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/chest/bench_press.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/chest/bench_press.jpg'),
('Incline Dumbbell Press',      'Chest','Upper Body','Dumbbell','Intermediate',11.0,60, 'Set bench to 30-45°. Press dumbbells up from chest level. Control descent.', 'Too steep an angle, losing shoulder position', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/chest/incline_db_press.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/chest/incline_db_press.jpg'),
('Decline Barbell Press',       'Chest','Upper Body','Barbell','Intermediate',11.5,60, 'Set bench to -15°. Press bar from lower chest. Spot recommended.', 'Neck pressure, losing wrist alignment', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/chest/decline_press.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/chest/decline_press.jpg'),
('Standard Push-Up',            'Chest','Upper Body','Bodyweight','Beginner',7.0,45, 'Plank position. Lower chest to floor, push back up. Maintain straight body line.', 'Sagging hips, incomplete range of motion', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/chest/push_up.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/chest/push_up.jpg'),
('Cable Chest Fly',             'Chest','Upper Body','Cable Machine','Intermediate',9.0,60, 'Stand center of cable station. Keep slight elbow bend, arc inward to midline.', 'Excessive elbow bend, using too heavy weight', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/chest/cable_fly.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/chest/cable_fly.jpg'),
('Chest Dip',                   'Chest','Upper Body','Bodyweight','Intermediate',10.0,50, 'Lean forward slightly on dip bars. Lower until stretch, press back up.', 'Not leaning forward enough for chest emphasis', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/chest/chest_dip.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/chest/chest_dip.jpg'),
('Dumbbell Chest Fly',          'Chest','Upper Body','Dumbbell','Beginner',8.5,60, 'Lie on bench. Arms out wide with slight bend, arc dumbbells to center.', 'Overextending at the bottom, too much weight', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/chest/db_fly.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/chest/db_fly.jpg'),
('Wide-Grip Push-Up',           'Chest','Upper Body','Bodyweight','Beginner',7.5,45, 'Hands wider than shoulder-width. Lower chest to floor. Keep core tight.', 'Flaring elbows too much, not engaging chest', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/chest/wide_pushup.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/chest/wide_pushup.jpg'),
('Pec Deck Machine',            'Chest','Upper Body','Machine','Beginner',8.0,60, 'Sit on machine. Press pads together squeezing chest. Control return.', 'Overloading and losing posture', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/chest/pec_deck.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/chest/pec_deck.jpg'),
('Close-Grip Bench Press',      'Chest','Upper Body','Barbell','Intermediate',11.0,60, 'Hands 6-8 inches apart on bar. Lower bar to lower chest, press up.', 'Too narrow grip causing wrist pain', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/chest/close_grip_bench.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/chest/close_grip_bench.jpg');

-- Back
INSERT IGNORE INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes, exercise_video_url, thumbnail_url) VALUES
('Conventional Deadlift',       'Back','Full Body','Barbell','Advanced',18.0,90, 'Feet hip-width, bar over mid-foot. Hinge at hips, grip bar, drive through floor to lockout.', 'Rounding lower back, jerking the bar', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/back/deadlift.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/back/deadlift.jpg'),
('Barbell Bent-Over Row',       'Back','Upper Body','Barbell','Intermediate',13.0,60, 'Hip hinge, bar hanging. Pull bar to lower chest, elbows back. Lower controlled.', 'Rounding back, using momentum', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/back/bb_row.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/back/bb_row.jpg'),
('Pull-Up',                     'Back','Upper Body','Bodyweight','Intermediate',10.0,60, 'Hang from bar overhand. Pull chest to bar, lower fully. Engage lats.', 'Using only biceps, partial reps', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/back/pull_up.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/back/pull_up.jpg'),
('Lat Pulldown',                'Back','Upper Body','Cable Machine','Beginner',9.0,60, 'Grip bar wide. Pull to upper chest, squeeze lats. Controlled return.', 'Pulling behind neck, leaning back excessively', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/back/lat_pulldown.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/back/lat_pulldown.jpg'),
('Seated Cable Row',            'Back','Upper Body','Cable Machine','Beginner',9.5,60, 'Sit at row station. Pull handle to abdomen, squeeze shoulder blades.', 'Rounding shoulders forward, using momentum', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/back/cable_row.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/back/cable_row.jpg'),
('T-Bar Row',                   'Back','Upper Body','Barbell','Intermediate',12.0,60, 'Straddle barbell. Grip handles, row to chest. Keep back straight.', 'Rounding spine, bar too heavy', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/back/t_bar_row.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/back/t_bar_row.jpg'),
('Single-Arm Dumbbell Row',     'Back','Upper Body','Dumbbell','Beginner',10.0,55, 'Support on bench. Row dumbbell to hip, elbow tracks back. Switch sides.', 'Rotating torso, short range of motion', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/back/db_row.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/back/db_row.jpg'),
('Face Pull',                   'Back','Upper Body','Cable Machine','Beginner',7.0,50, 'Cable at head height. Pull rope to face, external rotate elbows high.', 'Too much weight, not externally rotating', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/back/face_pull.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/back/face_pull.jpg'),
('Chin-Up',                     'Back','Upper Body','Bodyweight','Intermediate',9.5,60, 'Underhand grip, pull chin over bar. Squeeze biceps and lats at top.', 'Swinging, not engaging lats', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/back/chin_up.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/back/chin_up.jpg'),
('Back Hyperextension',         'Back','Lower Body','Machine','Beginner',6.5,50, 'Lie face down on hyperextension bench. Lift torso to parallel, lower slowly.', 'Hyperextending at top, using momentum', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/back/hyperextension.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/back/hyperextension.jpg');

-- Shoulders
INSERT IGNORE INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes, exercise_video_url, thumbnail_url) VALUES
('Barbell Overhead Press',      'Shoulders','Upper Body','Barbell','Intermediate',12.0,60, 'Bar at shoulder height. Press overhead to full lockout. Lower controlled.', 'Arching lower back, pushing head forward', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/shoulders/ohp.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/shoulders/ohp.jpg'),
('Arnold Press',                'Shoulders','Upper Body','Dumbbell','Intermediate',10.5,60, 'Start palms facing you. Rotate and press up, palms facing out at top.', 'Going too heavy, losing control during rotation', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/shoulders/arnold_press.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/shoulders/arnold_press.jpg'),
('Dumbbell Lateral Raise',      'Shoulders','Upper Body','Dumbbell','Beginner',7.0,50, 'Slight elbow bend. Raise arms to shoulder height, lower slowly.', 'Using momentum, raising above shoulders', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/shoulders/lateral_raise.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/shoulders/lateral_raise.jpg'),
('Front Plate Raise',           'Shoulders','Upper Body','Plate','Beginner',6.5,50, 'Hold plate with both hands. Raise to eye level, lower controlled.', 'Using momentum, locking elbows completely', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/shoulders/front_raise.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/shoulders/front_raise.jpg'),
('Rear Delt Fly',               'Shoulders','Upper Body','Dumbbell','Beginner',7.0,55, 'Hinge forward. Arms out to sides with slight bend, squeeze rear delts.', 'Lifting too heavy, shrugging shoulders', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/shoulders/rear_delt_fly.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/shoulders/rear_delt_fly.jpg'),
('Cable Lateral Raise',         'Shoulders','Upper Body','Cable Machine','Beginner',7.5,50, 'Cable at low position. Raise arm across body to shoulder height.', 'Leaning too far to one side', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/shoulders/cable_lateral.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/shoulders/cable_lateral.jpg'),
('Barbell Upright Row',         'Shoulders','Upper Body','Barbell','Intermediate',9.0,60, 'Overhand grip close. Pull bar to chin, elbows flare high.', 'Too wide or too narrow grip causing impingement', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/shoulders/upright_row.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/shoulders/upright_row.jpg'),
('Seated DB Shoulder Press',    'Shoulders','Upper Body','Dumbbell','Beginner',10.0,60, 'Sit on bench. Press dumbbells from ear height to overhead. Controlled.', 'Flaring elbows too far forward', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/shoulders/seated_db_press.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/shoulders/seated_db_press.jpg');

-- Biceps
INSERT IGNORE INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes, exercise_video_url, thumbnail_url) VALUES
('Barbell Bicep Curl',          'Biceps','Upper Body','Barbell','Beginner',8.0,50, 'Stand with bar. Curl to shoulder level, squeeze at top. Lower fully.', 'Swinging body, not full extension at bottom', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/biceps/barbell_curl.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/biceps/barbell_curl.jpg'),
('Alternating Dumbbell Curl',   'Biceps','Upper Body','Dumbbell','Beginner',7.5,55, 'Alternate curling each arm. Supinate wrist as you curl up.', 'Moving elbow forward, losing control', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/biceps/db_curl.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/biceps/db_curl.jpg'),
('Hammer Curl',                 'Biceps','Upper Body','Dumbbell','Beginner',7.5,50, 'Neutral grip. Curl keeping thumbs pointing up throughout movement.', 'Swinging elbows away from torso', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/biceps/hammer_curl.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/biceps/hammer_curl.jpg'),
('Concentration Curl',          'Biceps','Upper Body','Dumbbell','Beginner',7.0,55, 'Sit, brace arm on inner thigh. Curl weight to shoulder, squeeze hard.', 'Moving the upper arm off the leg', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/biceps/concentration_curl.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/biceps/concentration_curl.jpg'),
('Preacher Curl',               'Biceps','Upper Body','Machine','Intermediate',8.0,60, 'Brace upper arm on pad. Full curl range. Controlled negative.', 'Short range of motion at bottom', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/biceps/preacher_curl.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/biceps/preacher_curl.jpg'),
('Cable Rope Hammer Curl',      'Biceps','Upper Body','Cable Machine','Beginner',7.5,50, 'Low cable with rope. Curl upward, neutral grip, split rope at top.', 'Pulling with shoulders instead of biceps', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/biceps/rope_curl.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/biceps/rope_curl.jpg');

-- Triceps
INSERT IGNORE INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes, exercise_video_url, thumbnail_url) VALUES
('Tricep Cable Pushdown',       'Triceps','Upper Body','Cable Machine','Beginner',8.0,50, 'High cable with bar. Elbows at sides, push down to full extension.', 'Flaring elbows, bending forward', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/triceps/pushdown.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/triceps/pushdown.jpg'),
('Overhead Tricep Extension',   'Triceps','Upper Body','Dumbbell','Beginner',8.5,55, 'Hold DB overhead with both hands. Lower behind head, extend fully.', 'Elbows flaring out to sides', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/triceps/overhead_ext.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/triceps/overhead_ext.jpg'),
('Skull Crusher',               'Triceps','Upper Body','Barbell','Intermediate',10.0,60, 'Lie on bench. Bar above forehead, lower to forehead, extend back up.', 'Moving elbows, bar path incorrect', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/triceps/skull_crusher.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/triceps/skull_crusher.jpg'),
('Tricep Dip',                  'Triceps','Upper Body','Bodyweight','Intermediate',9.0,60, 'On parallel bars, upright torso. Dip down, extend back up. Bodyweight.', 'Leaning too far forward, partial range', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/triceps/tricep_dip.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/triceps/tricep_dip.jpg'),
('Diamond Push-Up',             'Triceps','Upper Body','Bodyweight','Intermediate',8.0,50, 'Hands form diamond shape. Push-up targeting inner chest and triceps.', 'Allowing hips to sag', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/triceps/diamond_pushup.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/triceps/diamond_pushup.jpg'),
('Rope Tricep Pushdown',        'Triceps','Upper Body','Cable Machine','Beginner',8.0,50, 'High cable with rope. Split rope at bottom, fully extend. Squeeze.', 'Not splitting rope at bottom', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/triceps/rope_pushdown.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/triceps/rope_pushdown.jpg');

-- Legs
INSERT IGNORE INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes, exercise_video_url, thumbnail_url) VALUES
('Barbell Back Squat',          'Legs','Lower Body','Barbell','Intermediate',16.0,75, 'Bar on traps. Feet shoulder-width. Descend until parallel, drive through heels.', 'Caving knees, rising on toes, not reaching depth', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/legs/back_squat.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/legs/back_squat.jpg'),
('Leg Press',                   'Legs','Lower Body','Machine','Beginner',14.0,60, 'Feet shoulder-width on platform. Lower platform, extend back up. Full range.', 'Locking knees, too narrow foot placement', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/legs/leg_press.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/legs/leg_press.jpg'),
('Romanian Deadlift',           'Legs','Lower Body','Barbell','Intermediate',14.0,65, 'Slight knee bend. Hinge at hips, lower bar along legs, feel hamstring stretch.', 'Rounding lower back, bending knees too much', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/legs/rdl.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/legs/rdl.jpg'),
('Leg Extension',               'Legs','Lower Body','Machine','Beginner',9.0,50, 'Sit on machine. Extend legs to parallel, squeeze quads. Controlled return.', 'Locking out too forcefully, using momentum', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/legs/leg_extension.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/legs/leg_extension.jpg'),
('Hamstring Curl',              'Legs','Lower Body','Machine','Beginner',9.0,50, 'Lie face down on machine. Curl heels toward glutes. Squeeze at top.', 'Hips lifting off pad, partial range', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/legs/ham_curl.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/legs/ham_curl.jpg'),
('Walking Lunge',               'Legs','Lower Body','Bodyweight','Beginner',11.0,60, 'Step forward into lunge. Back knee near floor. Push forward into next step.', 'Knee going over toes, short stride', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/legs/lunge.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/legs/lunge.jpg'),
('Bulgarian Split Squat',       'Legs','Lower Body','Dumbbell','Intermediate',13.0,65, 'Rear foot elevated. Lower front knee to 90°. Drive through front heel up.', 'Leaning too far forward, knee caving', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/legs/split_squat.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/legs/split_squat.jpg'),
('Standing Calf Raise',         'Legs','Lower Body','Machine','Beginner',6.0,45, 'Full stretch at bottom, full contraction at top. Hold for 1 second.', 'Bouncing at bottom, not full ROM', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/legs/calf_raise.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/legs/calf_raise.jpg'),
('Goblet Squat',                'Legs','Lower Body','Dumbbell','Beginner',11.5,60, 'Hold dumbbell at chest. Squat deep, elbows track inside knees.', 'Not reaching full depth, heels rising', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/legs/goblet_squat.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/legs/goblet_squat.jpg'),
('Hack Squat',                  'Legs','Lower Body','Machine','Intermediate',14.0,65, 'Back against pad, feet low on platform. Full squat depth. Push up.', 'Locking knees at top, shallow depth', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/legs/hack_squat.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/legs/hack_squat.jpg');

-- Abs & Core
INSERT IGNORE INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes, exercise_video_url, thumbnail_url) VALUES
('Plank Hold',                  'Core','Core','Bodyweight','Beginner',5.0,60, 'Forearms on floor, body rigid line from head to heels. Breathe steadily.', 'Hips too high or sagging, holding breath', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/core/plank.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/core/plank.jpg'),
('Crunches',                    'Core','Core','Bodyweight','Beginner',5.0,45, 'Lie on back, knees bent. Curl shoulders toward knees. Lower controlled.', 'Pulling neck, full sit-up momentum', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/core/crunch.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/core/crunch.jpg'),
('Hanging Leg Raise',           'Core','Core','Bodyweight','Advanced',8.0,60, 'Hang from pull-up bar. Raise legs to parallel or higher. Lower controlled.', 'Swinging, using hip flexors not core', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/core/leg_raise.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/core/leg_raise.jpg'),
('Russian Twist',               'Core','Core','Bodyweight','Beginner',6.0,50, 'Sit at 45°. Rotate torso side to side, feet raised optional.', 'Rounding back, moving arms not torso', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/core/russian_twist.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/core/russian_twist.jpg'),
('Dead Bug',                    'Core','Core','Bodyweight','Beginner',4.5,55, 'Lie on back, arms up, knees 90°. Extend opposite arm/leg, return. Alternate.', 'Lower back coming off floor, holding breath', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/core/dead_bug.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/core/dead_bug.jpg'),
('Mountain Climber',            'Core','Core','Bodyweight','Beginner',9.0,45, 'Plank position. Drive knees alternately to chest in running motion.', 'Hips rising, losing plank alignment', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/core/mountain_climber.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/core/mountain_climber.jpg'),
('Cable Crunch',                'Core','Core','Cable Machine','Intermediate',7.0,55, 'Kneel at high cable. Pull rope down, crunch elbows to knees. Squeeze abs.', 'Using hip flexors, not rounding spine fully', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/core/cable_crunch.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/core/cable_crunch.jpg'),
('Ab Wheel Rollout',            'Core','Core','Ab Wheel','Intermediate',8.5,60, 'Kneel, roll wheel forward fully, use abs to pull back. Keep spine neutral.', 'Hyperextending lower back, not engaging core', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/core/ab_wheel.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/core/ab_wheel.jpg'),
('Side Plank',                  'Core','Core','Bodyweight','Beginner',5.0,60, 'Lie on side, prop on forearm. Lift hips to form straight line. Hold.', 'Hips sagging, shoulder not stacked', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/core/side_plank.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/core/side_plank.jpg');

-- Cardio
INSERT IGNORE INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes, exercise_video_url, thumbnail_url) VALUES
('Treadmill Running',           'Cardio','Full Body','Treadmill','Beginner',15.0,600, 'Steady pace jogging. Maintain upright posture, arms bent 90°.', 'Overstriding, looking down at feet', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/cardio/treadmill.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/cardio/treadmill.jpg'),
('Stationary Cycling',          'Cardio','Lower Body','Bike','Beginner',12.0,600, 'Maintain 80-100 RPM. Keep core engaged, slight knee bend at bottom.', 'Saddle too low, slouching posture', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/cardio/cycling.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/cardio/cycling.jpg'),
('Jump Rope',                   'Cardio','Full Body','Jump Rope','Beginner',14.0,180, 'Stay on balls of feet. Small jumps, wrists do most of the work.', 'Jumping too high, slapping feet', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/cardio/jump_rope.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/cardio/jump_rope.jpg'),
('Rowing Machine',              'Cardio','Full Body','Rowing Machine','Beginner',14.0,600, 'Legs-hips-arms sequence on drive. Arms-hips-legs on recovery.', 'Leading with back, short strokes', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/cardio/rowing.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/cardio/rowing.jpg'),
('Elliptical Trainer',          'Cardio','Full Body','Elliptical','Beginner',11.0,600, 'Stride naturally, push/pull handles. Maintain upright posture.', 'Leaning on handles, low resistance', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/cardio/elliptical.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/cardio/elliptical.jpg'),
('Stair Climber',               'Cardio','Lower Body','Machine','Intermediate',16.0,600, 'Full step with each stride. Slight forward lean. Don\'t lock knees.', 'Leaning on side rails, skipping steps', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/cardio/stair_climber.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/cardio/stair_climber.jpg'),
('Brisk Walk',                  'Cardio','Full Body','None','Beginner',8.0,600, 'Arms pumping, fast pace 5-6 km/h. Engage core, heel-to-toe strike.', 'Shuffling feet, hunched posture', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/cardio/brisk_walk.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/cardio/brisk_walk.jpg');

-- HIIT
INSERT IGNORE INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes, exercise_video_url, thumbnail_url) VALUES
('Burpee',                      'Cardio','Full Body','Bodyweight','Intermediate',14.0,30, 'Squat, kick back to plank, push-up, jump feet in, jump up with arms overhead.', 'Incomplete push-up, not fully jumping at top', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/hiit/burpee.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/hiit/burpee.jpg'),
('Box Jump',                    'Legs','Lower Body','Box','Intermediate',13.0,30, 'Hinge at hips, swing arms, jump onto box. Land softly with knees bent.', 'Landing with locked knees, not swinging arms', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/hiit/box_jump.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/hiit/box_jump.jpg'),
('Jump Squat',                  'Legs','Lower Body','Bodyweight','Intermediate',12.0,30, 'Squat to parallel, explode up into jump. Land soft, immediately squat.', 'Landing stiff, not reaching squat depth', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/hiit/jump_squat.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/hiit/jump_squat.jpg'),
('High Knees',                  'Cardio','Full Body','Bodyweight','Beginner',11.0,30, 'Run in place driving knees to hip height. Arms pump opposite to knees.', 'Leaning back, knees not reaching height', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/hiit/high_knees.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/hiit/high_knees.jpg'),
('Battle Ropes',                'Cardio','Upper Body','Battle Ropes','Intermediate',16.0,30, 'Alternating waves or double slam. Stance athletic, core tight.', 'Only using arms, not engaging core and legs', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/hiit/battle_ropes.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/hiit/battle_ropes.jpg'),
('Plyo Push-Up',                'Chest','Upper Body','Bodyweight','Advanced',12.0,30, 'Push-up with enough force to clap mid-air. Land soft. Repeat.', 'Not enough explosive power, landing stiff', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/hiit/plyo_pushup.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/hiit/plyo_pushup.jpg'),
('Jumping Jacks',               'Cardio','Full Body','Bodyweight','Beginner',9.0,30, 'Jump feet out while raising arms overhead. Return. Keep rhythm.', 'Arms not reaching full overhead position', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/hiit/jumping_jacks.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/hiit/jumping_jacks.jpg'),
('Sprint Interval',             'Cardio','Full Body','Treadmill','Advanced',20.0,30, 'All-out sprint for 20-30 seconds. 90% max effort. Rest 40-60 seconds.', 'Not going hard enough, poor running form', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/hiit/sprint.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/hiit/sprint.jpg');

-- Functional & Athletic
INSERT IGNORE INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes, exercise_video_url, thumbnail_url) VALUES
('Kettlebell Swing',            'Legs','Full Body','Kettlebell','Intermediate',13.0,30, 'Hinge at hips, swing KB between legs, drive hips forward to chest height.', 'Squatting instead of hinging, arm lift', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/functional/kb_swing.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/functional/kb_swing.jpg'),
('Turkish Get-Up',              'Core','Full Body','Kettlebell','Advanced',11.0,90, 'From lying to standing with KB overhead. Reverse to lying. Multi-step.', 'Losing elbow lock overhead, rushing steps', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/functional/tgu.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/functional/tgu.jpg'),
('Farmer Carry',                'Core','Full Body','Dumbbell','Beginner',10.0,60, 'Hold heavy weights at sides. Walk with upright posture, shoulders packed.', 'Leaning to one side, shuffling feet', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/functional/farmer_carry.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/functional/farmer_carry.jpg'),
('Medicine Ball Slam',          'Core','Full Body','Medicine Ball','Intermediate',13.0,30, 'Raise ball overhead, slam down with force. Hinge to pick up. Repeat.', 'Not fully extending overhead, weak slam', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/functional/med_slam.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/functional/med_slam.jpg'),
('Band Pull-Apart',             'Shoulders','Upper Body','Resistance Band','Beginner',5.0,40, 'Hold band chest-height. Pull apart to full extension. Squeeze rear delts.', 'Bending elbows, shrugging shoulders', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/functional/band_pullpart.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/functional/band_pullpart.jpg'),
('Bear Crawl',                  'Core','Full Body','Bodyweight','Intermediate',12.0,30, 'Crawl on all fours, knees hover 2 inches off floor. Move opposite hand/foot.', 'Hips too high, touching knees to floor', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/functional/bear_crawl.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/functional/bear_crawl.jpg');

-- Mobility & Stretching
INSERT IGNORE INTO exercises (exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, duration_seconds, instructions, common_mistakes, exercise_video_url, thumbnail_url) VALUES
('Downward Dog',                'Core','Full Body','Bodyweight','Beginner',3.0,60, 'Inverted V-shape. Press heels toward floor. Pedal feet for calf stretch.', 'Rounding spine, not externally rotating arms', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/mobility/downdog.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/mobility/downdog.jpg'),
('Hip Flexor Stretch',          'Legs','Lower Body','Bodyweight','Beginner',2.0,60, 'Lunge position, lower knee. Push hips forward, reach arms overhead.', 'Arching lower back instead of tucking pelvis', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/mobility/hip_stretch.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/mobility/hip_stretch.jpg'),
('Pigeon Pose',                 'Legs','Lower Body','Bodyweight','Beginner',2.0,90, 'Front shin parallel, rear leg extended. Sink hips. Hold 60-90 seconds.', 'Hips not level, forcing depth before ready', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/mobility/pigeon.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/mobility/pigeon.jpg'),
('Thoracic Rotation',           'Back','Upper Body','Bodyweight','Beginner',2.5,45, 'On all fours. Place hand behind head. Rotate elbow up toward ceiling.', 'Rotating from lower back instead of thoracic', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/mobility/thoracic.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/mobility/thoracic.jpg'),
('Cat-Cow Stretch',             'Back','Full Body','Bodyweight','Beginner',2.0,45, 'On all fours. Alternate arching (cow) and rounding (cat) spine with breath.', 'Moving too fast, not syncing with breath', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/mobility/cat_cow.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/mobility/cat_cow.jpg'),
('World Greatest Stretch',      'Core','Full Body','Bodyweight','Beginner',3.0,60, 'Lunge, hand inside foot, rotate arm to ceiling. Hold, switch sides.', 'Rushing through it, collapsing chest', 'https://res.cloudinary.com/clutch-fitness/video/upload/exercises/mobility/world_stretch.mp4', 'https://res.cloudinary.com/clutch-fitness/image/upload/exercises/mobility/world_stretch.jpg');

-- ============================================================
-- SECTION 6: PROFESSIONAL WORKOUT PROGRAMS (20+)
-- Map to existing goals or use NULL for general
-- ============================================================

-- Goals mapping reference: 1=Weight Loss, 2=Muscle Gain, 3=Endurance, 4=Strength, 5=Flexibility, 6=General

-- Clear existing sample workouts to replace with professional ones (safe via is_active flag)
UPDATE workouts SET is_active = FALSE WHERE workout_id <= 10 AND is_custom = FALSE;

INSERT IGNORE INTO workouts (workout_name, goal_id, description, duration_minutes, difficulty, estimated_calories, is_custom, is_active) VALUES

-- BEGINNER PROGRAMS
('Beginner Full Body A',        6, 'Foundational 3-day full body split. Compound movements with machine assistance.', 45, 'Beginner', 280, FALSE, TRUE),
('Beginner Full Body B',        6, 'Alternate workout to Full Body A. Different exercise selection for adaptation.', 45, 'Beginner', 275, FALSE, TRUE),
('Home Beginner Bodyweight',    6, 'Zero equipment home workout. Bodyweight exercises for all muscle groups.', 35, 'Beginner', 220, FALSE, TRUE),

-- WEIGHT LOSS PROGRAMS
('Fat Burning HIIT Circuit',    1, 'High intensity interval training. 30s work / 30s rest. Full body fat torcher.', 30, 'Intermediate', 420, FALSE, TRUE),
('Cardio & Core Blast',         1, 'Steady-state cardio combined with core exercises for maximum fat burn.', 45, 'Beginner', 350, FALSE, TRUE),
('HIIT Metabolic Conditioning', 1, 'Advanced interval training. Pushes metabolic rate for 24h post-workout burn.', 40, 'Advanced', 500, FALSE, TRUE),
('Fat Loss Full Body Circuit',  1, 'Circuit training with minimal rest. Combines strength and cardio.', 50, 'Intermediate', 460, FALSE, TRUE),

-- MUSCLE GAIN PROGRAMS
('PPL Push Day',                2, 'Push Pull Legs – Push: Chest, Shoulders, Triceps. Volume-focused hypertrophy.', 60, 'Intermediate', 360, FALSE, TRUE),
('PPL Pull Day',                2, 'Push Pull Legs – Pull: Back, Biceps, Rear Delts. Volume hypertrophy.', 60, 'Intermediate', 340, FALSE, TRUE),
('PPL Leg Day',                 2, 'Push Pull Legs – Legs: Quads, Hamstrings, Calves, Glutes. Heavy compound.', 65, 'Intermediate', 400, FALSE, TRUE),
('Upper Body Hypertrophy',      2, 'Upper-Lower Split – Upper. Chest, Back, Shoulders, Arms. 4x10 structure.', 60, 'Intermediate', 340, FALSE, TRUE),
('Lower Body Hypertrophy',      2, 'Upper-Lower Split – Lower. Squats, RDL, Leg Press, Isolation work.', 60, 'Intermediate', 380, FALSE, TRUE),
('Bro Split Chest & Tri',       2, 'Classic Bro Split. Chest and Triceps. High volume. Pump-focused session.', 55, 'Intermediate', 320, FALSE, TRUE),
('Bro Split Back & Bi',         2, 'Classic Bro Split. Back and Biceps. Width and thickness with curl burnout.', 55, 'Intermediate', 330, FALSE, TRUE),
('Bro Split Shoulders & Legs',  2, 'Classic Bro Split. Shoulders and Legs. OHP + Squat heavy day.', 65, 'Intermediate', 420, FALSE, TRUE),

-- STRENGTH PROGRAMS
('Strength Upper Body',         4, 'Powerbuilding upper. Bench, OHP, Rows at 85%+ intensity. 4-6 reps.', 70, 'Advanced', 350, FALSE, TRUE),
('Strength Lower Body',         4, 'Powerbuilding lower. Squat, Deadlift, accessory work. Heavy and intense.', 75, 'Advanced', 450, FALSE, TRUE),

-- ENDURANCE PROGRAMS
('Endurance Cardio Session',    3, 'Zone 2 cardio + functional endurance work. 45-60 min continuous.', 55, 'Intermediate', 480, FALSE, TRUE),
('Athletic Conditioning',       3, 'Sport-specific conditioning. Agility, speed, power in circuit format.', 50, 'Advanced', 520, FALSE, TRUE),

-- FLEXIBILITY & MOBILITY
('Full Body Mobility Flow',     5, 'Dynamic and static mobility. Improve range of motion and joint health.', 35, 'Beginner', 120, FALSE, TRUE),
('Yoga Power Flow',             5, 'Yoga-inspired strength and flexibility. Sun salutations + power poses.', 45, 'Beginner', 150, FALSE, TRUE);

-- ============================================================
-- SECTION 7: WORKOUT-EXERCISE MAPPINGS
-- Link the new professional workouts to exercises
-- ============================================================

-- Get workout IDs dynamically using subqueries

-- Beginner Full Body A (compound basics)
INSERT IGNORE INTO workout_exercises (workout_id, exercise_id, sequence_order, sets, reps, rest_time_seconds, notes) VALUES
((SELECT workout_id FROM workouts WHERE workout_name='Beginner Full Body A'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Goblet Squat'), 1, 3, 12, 90, 'Focus on form'),
((SELECT workout_id FROM workouts WHERE workout_name='Beginner Full Body A'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Standard Push-Up'), 2, 3, 10, 60, 'Keep body rigid'),
((SELECT workout_id FROM workouts WHERE workout_name='Beginner Full Body A'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Lat Pulldown'), 3, 3, 12, 75, 'Full range'),
((SELECT workout_id FROM workouts WHERE workout_name='Beginner Full Body A'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Dumbbell Lateral Raise'), 4, 2, 15, 60, 'Light weight'),
((SELECT workout_id FROM workouts WHERE workout_name='Beginner Full Body A'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Plank Hold'), 5, 3, 1, 60, 'Hold 30-45 seconds');

-- Fat Burning HIIT Circuit
INSERT IGNORE INTO workout_exercises (workout_id, exercise_id, sequence_order, sets, reps, rest_time_seconds, notes) VALUES
((SELECT workout_id FROM workouts WHERE workout_name='Fat Burning HIIT Circuit'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Burpee'), 1, 4, 10, 30, '30s work / 30s rest'),
((SELECT workout_id FROM workouts WHERE workout_name='Fat Burning HIIT Circuit'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Mountain Climber'), 2, 4, 20, 30, 'Per leg'),
((SELECT workout_id FROM workouts WHERE workout_name='Fat Burning HIIT Circuit'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Jump Squat'), 3, 4, 12, 30, 'Explosive landing'),
((SELECT workout_id FROM workouts WHERE workout_name='Fat Burning HIIT Circuit'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='High Knees'), 4, 4, 30, 30, 'Per leg, fast pace'),
((SELECT workout_id FROM workouts WHERE workout_name='Fat Burning HIIT Circuit'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Jumping Jacks'), 5, 3, 25, 20, 'Active rest');

-- PPL Push Day
INSERT IGNORE INTO workout_exercises (workout_id, exercise_id, sequence_order, sets, reps, rest_time_seconds, notes) VALUES
((SELECT workout_id FROM workouts WHERE workout_name='PPL Push Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Barbell Bench Press'), 1, 4, 8, 120, 'Primary compound'),
((SELECT workout_id FROM workouts WHERE workout_name='PPL Push Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Incline Dumbbell Press'), 2, 3, 10, 90, 'Upper chest'),
((SELECT workout_id FROM workouts WHERE workout_name='PPL Push Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Barbell Overhead Press'), 3, 3, 10, 90, 'Shoulder compound'),
((SELECT workout_id FROM workouts WHERE workout_name='PPL Push Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Dumbbell Lateral Raise'), 4, 3, 15, 60, 'Medial delt'),
((SELECT workout_id FROM workouts WHERE workout_name='PPL Push Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Tricep Cable Pushdown'), 5, 3, 15, 60, 'Isolation'),
((SELECT workout_id FROM workouts WHERE workout_name='PPL Push Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Cable Chest Fly'), 6, 3, 12, 60, 'Chest finisher');

-- PPL Pull Day
INSERT IGNORE INTO workout_exercises (workout_id, exercise_id, sequence_order, sets, reps, rest_time_seconds, notes) VALUES
((SELECT workout_id FROM workouts WHERE workout_name='PPL Pull Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Conventional Deadlift'), 1, 3, 6, 150, 'Primary compound'),
((SELECT workout_id FROM workouts WHERE workout_name='PPL Pull Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Barbell Bent-Over Row'), 2, 4, 8, 120, 'Back thickness'),
((SELECT workout_id FROM workouts WHERE workout_name='PPL Pull Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Pull-Up'), 3, 3, 8, 90, 'Back width'),
((SELECT workout_id FROM workouts WHERE workout_name='PPL Pull Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Seated Cable Row'), 4, 3, 12, 75, 'Mid back'),
((SELECT workout_id FROM workouts WHERE workout_name='PPL Pull Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Face Pull'), 5, 3, 15, 60, 'Rear delt health'),
((SELECT workout_id FROM workouts WHERE workout_name='PPL Pull Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Barbell Bicep Curl'), 6, 3, 12, 60, 'Bicep finish');

-- PPL Leg Day
INSERT IGNORE INTO workout_exercises (workout_id, exercise_id, sequence_order, sets, reps, rest_time_seconds, notes) VALUES
((SELECT workout_id FROM workouts WHERE workout_name='PPL Leg Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Barbell Back Squat'), 1, 4, 8, 150, 'Main compound'),
((SELECT workout_id FROM workouts WHERE workout_name='PPL Leg Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Romanian Deadlift'), 2, 3, 10, 120, 'Hamstring focus'),
((SELECT workout_id FROM workouts WHERE workout_name='PPL Leg Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Leg Press'), 3, 3, 12, 90, 'Volume work'),
((SELECT workout_id FROM workouts WHERE workout_name='PPL Leg Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Bulgarian Split Squat'), 4, 3, 10, 90, 'Each leg'),
((SELECT workout_id FROM workouts WHERE workout_name='PPL Leg Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Hamstring Curl'), 5, 3, 12, 60, 'Isolation'),
((SELECT workout_id FROM workouts WHERE workout_name='PPL Leg Day'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Standing Calf Raise'), 6, 4, 20, 45, 'High rep calf');

-- Strength Upper Body
INSERT IGNORE INTO workout_exercises (workout_id, exercise_id, sequence_order, sets, reps, rest_time_seconds, notes) VALUES
((SELECT workout_id FROM workouts WHERE workout_name='Strength Upper Body'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Barbell Bench Press'), 1, 5, 5, 180, '85% 1RM'),
((SELECT workout_id FROM workouts WHERE workout_name='Strength Upper Body'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Barbell Overhead Press'), 2, 5, 5, 180, '85% 1RM'),
((SELECT workout_id FROM workouts WHERE workout_name='Strength Upper Body'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Barbell Bent-Over Row'), 3, 5, 5, 180, 'Heavy'),
((SELECT workout_id FROM workouts WHERE workout_name='Strength Upper Body'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Tricep Dip'), 4, 3, 8, 120, 'Add weight'),
((SELECT workout_id FROM workouts WHERE workout_name='Strength Upper Body'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Chin-Up'), 5, 3, 8, 120, 'Weighted if possible');

-- Full Body Mobility Flow
INSERT IGNORE INTO workout_exercises (workout_id, exercise_id, sequence_order, sets, reps, rest_time_seconds, notes) VALUES
((SELECT workout_id FROM workouts WHERE workout_name='Full Body Mobility Flow'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Cat-Cow Stretch'), 1, 2, 10, 30, 'Breathe slowly'),
((SELECT workout_id FROM workouts WHERE workout_name='Full Body Mobility Flow'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='World Greatest Stretch'), 2, 2, 5, 30, 'Each side'),
((SELECT workout_id FROM workouts WHERE workout_name='Full Body Mobility Flow'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Downward Dog'), 3, 2, 1, 60, 'Hold 45 seconds'),
((SELECT workout_id FROM workouts WHERE workout_name='Full Body Mobility Flow'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Hip Flexor Stretch'), 4, 2, 1, 60, 'Each side, 45s'),
((SELECT workout_id FROM workouts WHERE workout_name='Full Body Mobility Flow'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Pigeon Pose'), 5, 2, 1, 60, 'Each side, 60s'),
((SELECT workout_id FROM workouts WHERE workout_name='Full Body Mobility Flow'),
 (SELECT exercise_id FROM exercises WHERE exercise_name='Thoracic Rotation'), 6, 2, 8, 30, 'Each side');

-- ============================================================
-- SECTION 8: PROFESSIONAL DIET PLANS (15+)
-- ============================================================

UPDATE diet_plans SET is_active = FALSE WHERE diet_id <= 5 AND is_custom = FALSE;

INSERT IGNORE INTO diet_plans (goal_id, diet_name, description, daily_calories, protein_grams, carbs_grams, fats_grams, meal_count, is_custom, is_active, meal_plan) VALUES

-- WEIGHT LOSS DIETS
(1, 'Aggressive Fat Loss',
 'High protein, calorie deficit diet for rapid fat loss. Suitable for BMI > 28.',
 1400, 160, 100, 45, 5, FALSE, TRUE,
 '{"meals":[{"name":"Breakfast","time":"7:00 AM","foods":["4 egg whites scrambled","1 cup oats","250ml black coffee"],"calories":380},{"name":"Mid-Morning","time":"10:00 AM","foods":["Greek yogurt 200g","1 apple"],"calories":210},{"name":"Lunch","time":"1:00 PM","foods":["150g grilled chicken breast","2 cups broccoli","Brown rice 80g"],"calories":420},{"name":"Afternoon","time":"4:00 PM","foods":["Protein shake","1 tsp peanut butter"],"calories":175},{"name":"Dinner","time":"7:00 PM","foods":["150g baked fish","Large salad","Olive oil dressing"],"calories":315}]}'),

(1, 'Moderate Weight Loss',
 'Sustainable calorie deficit. Preserves muscle while losing 0.5kg/week.',
 1700, 150, 150, 55, 4, FALSE, TRUE,
 '{"meals":[{"name":"Breakfast","time":"7:30 AM","foods":["Protein smoothie","Banana","Oats 50g"],"calories":450},{"name":"Lunch","time":"12:30 PM","foods":["200g chicken","Sweet potato 150g","Vegetables"],"calories":520},{"name":"Snack","time":"4:00 PM","foods":["Cottage cheese 150g","Mixed berries"],"calories":210},{"name":"Dinner","time":"7:30 PM","foods":["150g salmon","Quinoa 80g","Steamed greens"],"calories":420}]}'),

(1, 'Low Carb Fat Loss',
 'Reduced carbohydrate approach. Prioritizes fat and protein for satiety.',
 1600, 155, 80, 80, 4, FALSE, TRUE,
 '{"meals":[{"name":"Breakfast","time":"8:00 AM","foods":["3 eggs","2 bacon strips","Avocado half","Coffee"],"calories":440},{"name":"Lunch","time":"1:00 PM","foods":["200g beef","Large salad","Feta cheese","Olive oil"],"calories":500},{"name":"Snack","time":"4:30 PM","foods":["Almonds 30g","String cheese"],"calories":230},{"name":"Dinner","time":"7:30 PM","foods":["150g salmon","Asparagus","Butter"],"calories":360}]}'),

-- MUSCLE GAIN DIETS
(2, 'High Protein Muscle Builder',
 'Calorie surplus with high protein to maximize hypertrophy. For intermediate lifters.',
 3000, 220, 280, 90, 5, FALSE, TRUE,
 '{"meals":[{"name":"Breakfast","time":"7:00 AM","foods":["5 eggs scrambled","Oats 100g","Banana","Milk 300ml"],"calories":700},{"name":"Pre-Workout","time":"11:00 AM","foods":["Protein shake","Rice cakes 3","Peanut butter 2 tbsp"],"calories":450},{"name":"Lunch","time":"1:30 PM","foods":["250g chicken breast","Brown rice 150g","Broccoli","Olive oil"],"calories":680},{"name":"Post-Workout","time":"5:00 PM","foods":["Protein shake","Banana","Dextrose"],"calories":380},{"name":"Dinner","time":"7:30 PM","foods":["200g beef mince","Sweet potato 200g","Mixed vegetables"],"calories":640}]}'),

(2, 'Lean Bulk Diet',
 'Controlled surplus for lean muscle gain. Minimizes fat gain during bulk.',
 2600, 200, 240, 75, 5, FALSE, TRUE,
 '{"meals":[{"name":"Breakfast","time":"7:00 AM","foods":["4 eggs","Oats 80g","Mixed berries"],"calories":580},{"name":"Snack","time":"10:00 AM","foods":["Greek yogurt","Granola 30g","Honey"],"calories":290},{"name":"Lunch","time":"1:00 PM","foods":["200g chicken","Quinoa 100g","Salad","Avocado"],"calories":620},{"name":"Pre-Workout","time":"4:30 PM","foods":["Protein bar","Banana"],"calories":300},{"name":"Dinner","time":"7:30 PM","foods":["180g salmon","Rice 120g","Vegetables","Olive oil"],"calories":580}]}'),

(2, 'Vegan Muscle Gain',
 'Plant-based muscle building. Complete amino acids from varied sources.',
 2800, 175, 310, 80, 5, FALSE, TRUE,
 '{"meals":[{"name":"Breakfast","time":"7:00 AM","foods":["Tofu scramble 200g","Oats 100g","Soy milk","Berries"],"calories":620},{"name":"Snack","time":"10:00 AM","foods":["Edamame 150g","Rice cakes 2"],"calories":260},{"name":"Lunch","time":"1:00 PM","foods":["Tempeh 180g","Brown rice 150g","Roasted vegetables","Tahini"],"calories":680},{"name":"Snack","time":"4:00 PM","foods":["Vegan protein shake","Banana","Peanut butter"],"calories":380},{"name":"Dinner","time":"7:30 PM","foods":["Lentils 200g","Sweet potato","Spinach","Coconut oil"],"calories":560}]}'),

-- MAINTENANCE DIETS
(6, 'Balanced Maintenance Diet',
 'Equal macros for maintaining current weight and supporting active lifestyle.',
 2200, 165, 220, 65, 4, FALSE, TRUE,
 '{"meals":[{"name":"Breakfast","time":"7:30 AM","foods":["3 eggs","Whole grain toast 2 slices","Orange juice","Coffee"],"calories":520},{"name":"Lunch","time":"12:30 PM","foods":["Chicken wrap","Mixed salad","Greek yogurt"],"calories":580},{"name":"Snack","time":"3:30 PM","foods":["Protein shake","Apple","Almonds 20g"],"calories":300},{"name":"Dinner","time":"7:00 PM","foods":["180g fish","Brown rice 120g","Steamed vegetables","Olive oil"],"calories":550}]}'),

(6, 'Clean Eating Plan',
 'Whole foods only. No processed foods, refined sugars, or artificial additives.',
 2100, 155, 200, 70, 4, FALSE, TRUE,
 '{"meals":[{"name":"Breakfast","time":"7:00 AM","foods":["Overnight oats","Chia seeds","Almond butter","Berries"],"calories":490},{"name":"Lunch","time":"12:00 PM","foods":["Turkey lettuce wraps","Avocado","Tomatoes","Cucumber"],"calories":480},{"name":"Snack","time":"4:00 PM","foods":["Hard boiled eggs x2","Carrot sticks","Hummus 50g"],"calories":280},{"name":"Dinner","time":"7:00 PM","foods":["Grilled salmon","Quinoa","Roasted vegetables","Lemon dressing"],"calories">560}]}'),

-- ENDURANCE DIETS
(3, 'High Carb Endurance Diet',
 'Carbohydrate-focused nutrition for endurance athletes and cardio enthusiasts.',
 2800, 140, 380, 60, 5, FALSE, TRUE,
 '{"meals":[{"name":"Pre-Run Breakfast","time":"6:30 AM","foods":["Oats 120g","Banana","Honey","Sports drink"],"calories":620},{"name":"Mid-Morning","time":"10:00 AM","foods":["Energy bar","Orange","Yogurt"],"calories":380},{"name":"Lunch","time":"1:00 PM","foods":["Pasta 200g cooked","Chicken 150g","Marinara sauce","Parmesan"],"calories":720},{"name":"Recovery","time":"4:00 PM","foods":["Chocolate milk","Banana","Bagel"],"calories">450},{"name":"Dinner","time":"7:30 PM","foods":["Rice 150g","Fish 160g","Sweet potato","Salad"],"calories">550}]}'),

(3, 'Marathon Runner Diet',
 'High calorie, high carb plan for marathon and long distance training phases.',
 3200, 150, 440, 70, 5, FALSE, TRUE,
 '{"meals":[{"name":"Breakfast","time":"6:00 AM","foods":["Whole grain pancakes x3","Maple syrup","Eggs x2","OJ 200ml"],"calories":780},{"name":"Morning Snack","time":"9:30 AM","foods":["Trail mix 60g","Sports gel","Water"],"calories":380},{"name":"Lunch","time":"12:30 PM","foods":["Rice 200g","Chicken 180g","Vegetables","Bread roll"],"calories">820},{"name":"Pre-Long Run","time":"4:00 PM","foods":["Banana x2","Energy bar","Sports drink"],"calories">400},{"name":"Dinner","time":"8:00 PM","foods":["Pasta 250g","Meat sauce","Garlic bread","Salad"],"calories">680}]}'),

-- STRENGTH DIETS
(4, 'Powerlifter Strength Diet',
 'Calorie-dense diet for maximum strength. Supports heavy compound lifts.',
 3500, 210, 380, 110, 5, FALSE, TRUE,
 '{"meals":[{"name":"Breakfast","time":"7:00 AM","foods":["6 eggs","Oats 150g","Whole milk 400ml","Banana"],"calories">900},{"name":"Pre-Workout","time":"11:00 AM","foods":["Protein shake","Bagel","Peanut butter 3 tbsp"],"calories">560},{"name":"Lunch","time":"2:00 PM","foods":["300g beef steak","Mashed potato 200g","Broccoli","Butter"],"calories">800},{"name":"Post-Workout","time":"5:30 PM","foods":["Protein shake","Dextrose 50g","Banana"],"calories">380},{"name":"Dinner","time":"8:00 PM","foods":["250g chicken","Rice 200g","Mixed vegetables","Olive oil"],"calories">700}]}'),

-- VEGETARIAN DIETS
(6, 'Vegetarian Balanced Diet',
 'Complete nutrition without meat. Includes eggs and dairy for protein completeness.',
 2100, 140, 230, 65, 4, FALSE, TRUE,
 '{"meals":[{"name":"Breakfast","time":"7:30 AM","foods":["Egg omelette x3","Whole grain toast","Avocado","Green tea"],"calories">520},{"name":"Lunch","time":"12:30 PM","foods":["Paneer 150g","Brown rice 120g","Dal 150g","Salad"],"calories">580},{"name":"Snack","time":"4:00 PM","foods":["Greek yogurt 200g","Mixed nuts 30g","Honey"],"calories">290},{"name":"Dinner","time":"7:30 PM","foods":["Chickpea curry 200g","Quinoa 100g","Roasted vegetables"],"calories">520}]}'),

-- KETO DIET
(1, 'Ketogenic Fat Loss',
 'Very low carb, high fat protocol. Induces ketosis for fat adaptation.',
 1800, 140, 25, 140, 4, FALSE, TRUE,
 '{"meals":[{"name":"Breakfast","time":"8:00 AM","foods":["Bullet coffee","Eggs x3","Bacon x3 strips","Avocado"],"calories">580},{"name":"Lunch","time":"1:00 PM","foods":["200g ground beef","Cheese 40g","Lettuce wrap","Sour cream"],"calories">520},{"name":"Snack","time":"4:30 PM","foods":["Macadamia nuts 40g","String cheese","Olives 10"],"calories">280},{"name":"Dinner","time":"7:30 PM","foods":["Salmon 200g","Asparagus","Butter","Cream sauce"],"calories">480}]}');

-- ============================================================
-- SECTION 9: RECOMMENDATION RULES (Admin-controlled logic)
-- ============================================================

INSERT IGNORE INTO recommendation_rules (rule_name, condition_field, condition_op, condition_value, workout_tags, diet_tags, priority) VALUES
('Obese Weight Loss',          'bmi',          '>',  '30',              'Fat Burning HIIT Circuit,Cardio & Core Blast',       'Aggressive Fat Loss,Low Carb Fat Loss', 10),
('Overweight Mild Loss',       'bmi',          'IN', '25,30',           'Fat Loss Full Body Circuit,Cardio & Core Blast',     'Moderate Weight Loss,Low Carb Fat Loss', 9),
('Underweight Muscle Gain',    'bmi',          '<',  '18.5',            'PPL Push Day,Upper Body Hypertrophy',                 'High Protein Muscle Builder,Lean Bulk Diet', 9),
('Normal BMI General',         'bmi',          'IN', '18.5,25',         'Beginner Full Body A,Upper Body Hypertrophy',         'Balanced Maintenance Diet,Clean Eating Plan', 7),
('Beginner All Rounder',       'fitness_level','=',  'Beginner',        'Beginner Full Body A,Beginner Full Body B,Home Beginner Bodyweight', 'Balanced Maintenance Diet,Clean Eating Plan', 8),
('Intermediate Hypertrophy',   'fitness_level','=',  'Intermediate',    'PPL Push Day,PPL Pull Day,PPL Leg Day',               'High Protein Muscle Builder,Lean Bulk Diet', 8),
('Advanced Strength',          'fitness_level','=',  'Advanced',        'Strength Upper Body,Strength Lower Body',             'Powerlifter Strength Diet', 8),
('Weight Loss Goal',           'goal_category','=',  'Weight Loss',     'Fat Burning HIIT Circuit,HIIT Metabolic Conditioning','Aggressive Fat Loss,Moderate Weight Loss,Low Carb Fat Loss', 10),
('Muscle Gain Goal',           'goal_category','=',  'Muscle Gain',     'PPL Push Day,PPL Pull Day,PPL Leg Day,Bro Split Chest & Tri', 'High Protein Muscle Builder,Lean Bulk Diet', 10),
('Endurance Goal',             'goal_category','=',  'Endurance',       'Endurance Cardio Session,Athletic Conditioning',      'High Carb Endurance Diet,Marathon Runner Diet', 9),
('Strength Goal',              'goal_category','=',  'Strength',        'Strength Upper Body,Strength Lower Body',             'Powerlifter Strength Diet', 9),
('Flexibility Goal',           'goal_category','=',  'Flexibility',     'Full Body Mobility Flow,Yoga Power Flow',             'Clean Eating Plan,Balanced Maintenance Diet', 8),
('Short Time 30min',           'available_time','<=','35',              'Fat Burning HIIT Circuit,Home Beginner Bodyweight',   'Moderate Weight Loss,Balanced Maintenance Diet', 7),
('Medium Time 45-60min',       'available_time','IN','36,65',           'Beginner Full Body A,PPL Push Day',                  'High Protein Muscle Builder,Lean Bulk Diet', 6),
('Long Time 60+min',           'available_time','>','65',              'Strength Upper Body,PPL Pull Day',                    'Powerlifter Strength Diet,High Carb Endurance Diet', 6),
('Vegetarian Diet',            'diet_type',    '=',  'Vegetarian',      NULL,                                                  'Vegetarian Balanced Diet,Vegan Muscle Gain', 9),
('Vegan Diet',                 'diet_type',    '=',  'Vegan',           NULL,                                                  'Vegan Muscle Gain,Vegetarian Balanced Diet', 9),
('Keto Preference',            'diet_type',    '=',  'Keto',            NULL,                                                  'Ketogenic Fat Loss,Low Carb Fat Loss', 9),
('Recovering Physical',        'physical_cond','=',  'Recovering',      'Full Body Mobility Flow,Yoga Power Flow',             'Clean Eating Plan,Balanced Maintenance Diet', 10),
('Excellent Condition',        'physical_cond','=',  'Excellent',       'HIIT Metabolic Conditioning,Strength Upper Body',     'High Protein Muscle Builder,Powerlifter Strength Diet', 7);

-- ============================================================
-- SECTION 10: IMPROVED STORED PROCEDURES
-- ============================================================

DROP PROCEDURE IF EXISTS recommend_workouts_v2;
DELIMITER $$
CREATE PROCEDURE recommend_workouts_v2(
  IN p_user_id INT,
  IN p_limit   INT
)
BEGIN
  DECLARE v_fitness_level    VARCHAR(20) DEFAULT 'Beginner';
  DECLARE v_bmi              DECIMAL(5,2) DEFAULT 22.0;
  DECLARE v_goal_id          INT DEFAULT NULL;
  DECLARE v_goal_category    VARCHAR(50) DEFAULT NULL;
  DECLARE v_avail_time       INT DEFAULT 45;
  DECLARE v_phys_condition   VARCHAR(20) DEFAULT 'Good';
  DECLARE v_workout_pref     VARCHAR(30) DEFAULT 'Mixed';
  DECLARE v_workout_freq     INT DEFAULT 3;

  -- Fetch user profile
  SELECT
    u.fitness_level,
    COALESCE(u.bmi, u.weight / POWER(u.height/100, 2)),
    u.available_time_mins,
    u.physical_condition,
    u.workout_preference,
    u.workout_frequency
  INTO v_fitness_level, v_bmi, v_avail_time, v_phys_condition, v_workout_pref, v_workout_freq
  FROM users u
  WHERE u.user_id = p_user_id
  LIMIT 1;

  -- Fetch active goal
  SELECT ug.goal_id, g.category
  INTO v_goal_id, v_goal_category
  FROM user_goals ug
  JOIN goals g ON ug.goal_id = g.goal_id
  WHERE ug.user_id = p_user_id AND ug.status = 'Active'
  ORDER BY ug.created_at DESC
  LIMIT 1;

  -- Score and return workouts
  SELECT
    w.workout_id,
    w.workout_name,
    g.goal_name,
    g.category AS goal_category,
    w.difficulty,
    w.duration_minutes,
    w.estimated_calories,
    w.description,
    -- SCORING ENGINE
    LEAST(100,
      50 -- Base score

      -- Goal alignment (+35)
      + CASE
          WHEN v_goal_id IS NOT NULL AND w.goal_id = v_goal_id THEN 35
          WHEN v_goal_id IS NOT NULL AND w.goal_id IS NULL THEN 10
          ELSE 15
        END

      -- Difficulty alignment (+25)
      + CASE
          WHEN w.difficulty = v_fitness_level                              THEN 25
          WHEN v_fitness_level = 'Intermediate' AND w.difficulty = 'Beginner' THEN 15
          WHEN v_fitness_level = 'Advanced'     AND w.difficulty = 'Intermediate' THEN 18
          WHEN v_fitness_level = 'Beginner'     AND w.difficulty = 'Intermediate' THEN 5
          ELSE 8
        END

      -- Duration alignment (+15)
      + CASE
          WHEN v_avail_time IS NOT NULL AND ABS(w.duration_minutes - v_avail_time) <= 10 THEN 15
          WHEN v_avail_time IS NOT NULL AND ABS(w.duration_minutes - v_avail_time) <= 20 THEN 8
          WHEN w.duration_minutes <= COALESCE(v_avail_time, 60)           THEN 5
          ELSE 0
        END

      -- BMI calorie alignment (+10)
      + CASE
          WHEN v_bmi > 28 AND w.estimated_calories > 350 THEN 10
          WHEN v_bmi < 20 AND w.estimated_calories < 350 THEN 8
          WHEN v_bmi BETWEEN 20 AND 28                   THEN 5
          ELSE 0
        END

      -- Physical condition (+10)
      + CASE
          WHEN v_phys_condition = 'Recovering' AND w.difficulty = 'Beginner' THEN 10
          WHEN v_phys_condition IN ('Excellent','Good')                       THEN 5
          ELSE 0
        END

      -- Recency (not done in 7 days = fresh recommendation) (+5)
      + CASE
          WHEN w.workout_id NOT IN (
            SELECT workout_id FROM workout_history
            WHERE user_id = p_user_id
            AND completed_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
          ) THEN 5
          ELSE 0
        END
    ) AS recommendation_score

  FROM workouts w
  LEFT JOIN goals g ON w.goal_id = g.goal_id
  WHERE w.is_active = TRUE
  ORDER BY recommendation_score DESC, w.created_at DESC
  LIMIT p_limit;
END$$
DELIMITER ;

-- ============================================================
DROP PROCEDURE IF EXISTS generate_diet_plan_v2;
DELIMITER $$
CREATE PROCEDURE generate_diet_plan_v2(
  IN p_user_id INT
)
BEGIN
  DECLARE v_weight       DECIMAL(5,2) DEFAULT 70;
  DECLARE v_height       DECIMAL(5,2) DEFAULT 170;
  DECLARE v_bmi          DECIMAL(5,2) DEFAULT 22;
  DECLARE v_goal_id      INT DEFAULT NULL;
  DECLARE v_goal_cat     VARCHAR(50) DEFAULT 'General Fitness';
  DECLARE v_diet_type    VARCHAR(20) DEFAULT 'Omnivore';
  DECLARE v_activity     INT DEFAULT 3;
  DECLARE v_target_cals  INT DEFAULT 2000;

  -- Fetch user data
  SELECT
    u.weight, u.height,
    COALESCE(u.bmi, u.weight / POWER(u.height/100, 2)),
    u.workout_frequency
  INTO v_weight, v_height, v_bmi, v_activity
  FROM users u WHERE u.user_id = p_user_id LIMIT 1;

  -- Fetch diet preference
  SELECT up.diet_type INTO v_diet_type
  FROM user_preferences up WHERE up.user_id = p_user_id LIMIT 1;

  -- Fetch active goal
  SELECT ug.goal_id, g.category INTO v_goal_id, v_goal_cat
  FROM user_goals ug JOIN goals g ON ug.goal_id = g.goal_id
  WHERE ug.user_id = p_user_id AND ug.status = 'Active'
  ORDER BY ug.created_at DESC LIMIT 1;

  -- Calculate target calories using Harris-Benedict + activity
  -- BMR (Mifflin-St Jeor simplified)
  SET v_target_cals = ROUND(
    CASE
      WHEN v_goal_cat = 'Weight Loss' THEN (v_weight * 22 * (1 + v_activity * 0.05)) - 400
      WHEN v_goal_cat IN ('Muscle Gain','Strength') THEN (v_weight * 22 * (1 + v_activity * 0.05)) + 350
      WHEN v_goal_cat = 'Endurance' THEN (v_weight * 22 * (1 + v_activity * 0.07)) + 200
      ELSE (v_weight * 22 * (1 + v_activity * 0.05))
    END
  );

  -- Clamp to safe range
  SET v_target_cals = GREATEST(1200, LEAST(4000, v_target_cals));

  -- Find best matching diet plan
  SELECT
    dp.diet_id,
    dp.diet_name,
    dp.description,
    dp.daily_calories,
    dp.protein_grams,
    dp.carbs_grams,
    dp.fats_grams,
    dp.meal_count,
    dp.meal_plan,
    g.goal_name,
    ABS(dp.daily_calories - v_target_cals) AS calorie_diff,
    ROUND((1 - ABS(dp.daily_calories - v_target_cals) / NULLIF(v_target_cals, 0)) * 100, 1) AS match_percentage,
    v_target_cals AS recommended_calories

  FROM diet_plans dp
  LEFT JOIN goals g ON dp.goal_id = g.goal_id
  WHERE dp.is_active = TRUE

  -- Vegetarian/Vegan filter
  AND (
    v_diet_type = 'Omnivore'
    OR (v_diet_type = 'Vegetarian' AND dp.diet_name LIKE '%Vegetarian%')
    OR (v_diet_type = 'Vegan' AND dp.diet_name LIKE '%Vegan%')
    OR (v_diet_type = 'Keto' AND dp.diet_name LIKE '%Keto%')
    OR (v_diet_type NOT IN ('Vegetarian','Vegan','Keto'))
  )

  -- Goal alignment
  AND (
    dp.goal_id = v_goal_id
    OR dp.goal_id IS NULL
    OR v_goal_id IS NULL
  )

  ORDER BY ABS(dp.daily_calories - v_target_cals) ASC, calorie_diff ASC
  LIMIT 3;
END$$
DELIMITER ;

-- ============================================================
DROP PROCEDURE IF EXISTS calculate_profile_score;
DELIMITER $$
CREATE PROCEDURE calculate_profile_score(
  IN p_user_id INT
)
BEGIN
  DECLARE v_score INT DEFAULT 0;
  DECLARE v_has_height     TINYINT DEFAULT 0;
  DECLARE v_has_weight     TINYINT DEFAULT 0;
  DECLARE v_has_age        TINYINT DEFAULT 0;
  DECLARE v_has_gender     TINYINT DEFAULT 0;
  DECLARE v_has_level      TINYINT DEFAULT 0;
  DECLARE v_has_goal       TINYINT DEFAULT 0;
  DECLARE v_has_condition  TINYINT DEFAULT 0;
  DECLARE v_has_pref       TINYINT DEFAULT 0;
  DECLARE v_has_onboarding TINYINT DEFAULT 0;
  DECLARE v_has_progress   TINYINT DEFAULT 0;

  SELECT
    CASE WHEN height IS NOT NULL AND height > 0 THEN 1 ELSE 0 END,
    CASE WHEN weight IS NOT NULL AND weight > 0 THEN 1 ELSE 0 END,
    CASE WHEN age IS NOT NULL AND age > 0 THEN 1 ELSE 0 END,
    CASE WHEN gender IS NOT NULL THEN 1 ELSE 0 END,
    CASE WHEN fitness_level IS NOT NULL THEN 1 ELSE 0 END,
    CASE WHEN physical_condition IS NOT NULL THEN 1 ELSE 0 END,
    CASE WHEN onboarding_completed = TRUE THEN 1 ELSE 0 END
  INTO v_has_height, v_has_weight, v_has_age, v_has_gender, v_has_level, v_has_condition, v_has_onboarding
  FROM users WHERE user_id = p_user_id;

  SELECT CASE WHEN COUNT(*) > 0 THEN 1 ELSE 0 END INTO v_has_goal
  FROM user_goals WHERE user_id = p_user_id AND status = 'Active';

  SELECT CASE WHEN COUNT(*) > 0 THEN 1 ELSE 0 END INTO v_has_pref
  FROM user_preferences WHERE user_id = p_user_id;

  SELECT CASE WHEN COUNT(*) > 0 THEN 1 ELSE 0 END INTO v_has_progress
  FROM progress WHERE user_id = p_user_id;

  SET v_score = (
    v_has_height * 10 +
    v_has_weight * 10 +
    v_has_age    * 10 +
    v_has_gender * 5  +
    v_has_level  * 15 +
    v_has_goal   * 20 +
    v_has_condition * 10 +
    v_has_pref   * 10 +
    v_has_onboarding * 5 +
    v_has_progress * 5
  );

  UPDATE users SET profile_score = v_score WHERE user_id = p_user_id;
  SELECT v_score AS profile_score;
END$$
DELIMITER ;

-- ============================================================
DROP PROCEDURE IF EXISTS update_streak;
DELIMITER $$
CREATE PROCEDURE update_streak(
  IN p_user_id INT
)
BEGIN
  DECLARE v_current_streak INT DEFAULT 0;
  DECLARE v_longest_streak INT DEFAULT 0;
  DECLARE v_last_workout_date DATE DEFAULT NULL;
  DECLARE v_today DATE DEFAULT CURDATE();

  -- Get current streak info
  SELECT current_streak, longest_streak INTO v_current_streak, v_longest_streak
  FROM users WHERE user_id = p_user_id;

  -- Get last completed workout date
  SELECT DATE(MAX(completed_at)) INTO v_last_workout_date
  FROM workout_history
  WHERE user_id = p_user_id AND status = 'Completed';

  -- Update streak logic
  IF v_last_workout_date = v_today THEN
    -- Already worked out today, no change needed for streak increment
    SET v_current_streak = v_current_streak; -- keep as is, incremented on previous log
  ELSEIF v_last_workout_date = DATE_SUB(v_today, INTERVAL 1 DAY) THEN
    -- Consecutive day
    SET v_current_streak = v_current_streak + 1;
  ELSEIF v_last_workout_date < DATE_SUB(v_today, INTERVAL 1 DAY) OR v_last_workout_date IS NULL THEN
    -- Streak broken
    SET v_current_streak = 1;
  END IF;

  -- Update longest streak
  IF v_current_streak > v_longest_streak THEN
    SET v_longest_streak = v_current_streak;
  END IF;

  UPDATE users SET current_streak = v_current_streak, longest_streak = v_longest_streak
  WHERE user_id = p_user_id;

  SELECT v_current_streak AS current_streak, v_longest_streak AS longest_streak;
END$$
DELIMITER ;

-- ============================================================
-- SECTION 11: IMPROVED ANALYTICAL VIEWS
-- ============================================================

CREATE OR REPLACE VIEW v_personalized_user_summary AS
SELECT
  u.user_id,
  u.name,
  u.email,
  u.age,
  u.gender,
  u.height,
  u.weight,
  ROUND(u.weight / POWER(u.height/100, 2), 1) AS calculated_bmi,
  CASE
    WHEN u.weight / POWER(u.height/100, 2) < 18.5 THEN 'Underweight'
    WHEN u.weight / POWER(u.height/100, 2) < 25    THEN 'Normal Weight'
    WHEN u.weight / POWER(u.height/100, 2) < 30    THEN 'Overweight'
    ELSE 'Obese'
  END AS bmi_category,
  u.fitness_level,
  u.physical_condition,
  u.workout_preference,
  u.workout_frequency,
  u.available_time_mins,
  u.target_transformation,
  u.timeline_weeks,
  u.profile_score,
  u.current_streak,
  u.longest_streak,
  u.onboarding_completed,
  g.goal_name AS active_goal,
  g.category AS goal_category,
  up.diet_type,
  up.intensity_pref,
  COUNT(DISTINCT wh.history_id) AS total_workouts_logged,
  SUM(CASE WHEN wh.status = 'Completed' THEN 1 ELSE 0 END) AS completed_workouts,
  ROUND(SUM(CASE WHEN wh.status='Completed' THEN 1 ELSE 0 END)/NULLIF(COUNT(DISTINCT wh.history_id),0)*100,1) AS completion_pct,
  MAX(DATE(wh.completed_at)) AS last_workout_date,
  COUNT(DISTINCT p.date_logged) AS progress_days_logged,
  (SELECT weight FROM progress WHERE user_id = u.user_id ORDER BY date_logged DESC LIMIT 1) AS latest_weight,
  (SELECT weight FROM progress WHERE user_id = u.user_id ORDER BY date_logged ASC  LIMIT 1) AS starting_weight
FROM users u
LEFT JOIN user_goals ug ON u.user_id = ug.user_id AND ug.status = 'Active'
LEFT JOIN goals g ON ug.goal_id = g.goal_id
LEFT JOIN user_preferences up ON u.user_id = up.user_id
LEFT JOIN workout_history wh ON u.user_id = wh.user_id
LEFT JOIN progress p ON u.user_id = p.user_id
WHERE u.is_active = TRUE
GROUP BY u.user_id, g.goal_name, g.category, up.diet_type, up.intensity_pref;

-- ============================================================

CREATE OR REPLACE VIEW v_workout_recommendation_pool AS
SELECT
  w.workout_id,
  w.workout_name,
  w.description,
  w.duration_minutes,
  w.difficulty,
  w.estimated_calories,
  g.goal_name,
  g.category AS goal_category,
  COUNT(DISTINCT we.exercise_id) AS exercise_count,
  ROUND(AVG(wh.rating), 1) AS avg_rating,
  COUNT(DISTINCT wh.history_id) AS times_completed,
  ROUND(SUM(CASE WHEN wh.status='Completed' THEN 1 ELSE 0 END)/NULLIF(COUNT(DISTINCT wh.history_id),0)*100,1) AS completion_rate
FROM workouts w
LEFT JOIN goals g ON w.goal_id = g.goal_id
LEFT JOIN workout_exercises we ON w.workout_id = we.workout_id
LEFT JOIN workout_history wh ON w.workout_id = wh.workout_id
WHERE w.is_active = TRUE
GROUP BY w.workout_id, g.goal_name, g.category;

-- ============================================================

CREATE OR REPLACE VIEW v_daily_analytics AS
SELECT
  u.user_id,
  u.name,
  p.date_logged,
  p.weight,
  p.calories_burned,
  p.water_intake_liters,
  p.workout_completed,
  p.body_fat_percentage,
  wh.workout_id,
  w.workout_name,
  wh.actual_duration_minutes,
  wh.actual_calories_burned,
  wh.rating,
  wh.status AS workout_status
FROM users u
LEFT JOIN progress p ON u.user_id = p.user_id
LEFT JOIN workout_history wh ON u.user_id = wh.user_id AND DATE(wh.completed_at) = p.date_logged
LEFT JOIN workouts w ON wh.workout_id = w.workout_id
WHERE u.is_active = TRUE;

-- ============================================================

CREATE OR REPLACE VIEW v_progress_analytics AS
SELECT
  p.user_id,
  u.name,
  MIN(p.weight) AS min_weight,
  MAX(p.weight) AS max_weight,
  ROUND(AVG(p.weight), 1) AS avg_weight,
  (SELECT weight FROM progress WHERE user_id = p.user_id ORDER BY date_logged ASC  LIMIT 1) AS start_weight,
  (SELECT weight FROM progress WHERE user_id = p.user_id ORDER BY date_logged DESC LIMIT 1) AS current_weight,
  ROUND(
    (SELECT weight FROM progress WHERE user_id = p.user_id ORDER BY date_logged ASC  LIMIT 1) -
    (SELECT weight FROM progress WHERE user_id = p.user_id ORDER BY date_logged DESC LIMIT 1),
    1
  ) AS weight_change,
  COUNT(DISTINCT p.date_logged) AS days_logged,
  ROUND(SUM(p.calories_burned), 0) AS total_calories_burned,
  ROUND(AVG(p.calories_burned), 0) AS avg_daily_calories,
  ROUND(AVG(p.water_intake_liters), 1) AS avg_water_intake,
  MIN(p.date_logged) AS tracking_start,
  MAX(p.date_logged) AS tracking_end
FROM progress p
JOIN users u ON p.user_id = u.user_id
GROUP BY p.user_id, u.name;

-- ============================================================
-- SECTION 12: NEW TRIGGERS
-- ============================================================

DROP TRIGGER IF EXISTS trg_streak_on_workout_complete;
DELIMITER $$
CREATE TRIGGER trg_streak_on_workout_complete
AFTER INSERT ON workout_history
FOR EACH ROW
BEGIN
  IF NEW.status = 'Completed' THEN
    CALL update_streak(NEW.user_id);
  END IF;
END$$
DELIMITER ;

-- ============================================================

DROP TRIGGER IF EXISTS trg_auto_profile_score;
DELIMITER $$
CREATE TRIGGER trg_auto_profile_score
AFTER UPDATE ON users
FOR EACH ROW
BEGIN
  CALL calculate_profile_score(NEW.user_id);
END$$
DELIMITER ;

-- ============================================================

DROP TRIGGER IF EXISTS trg_auto_pref_on_register;
DELIMITER $$
CREATE TRIGGER trg_auto_pref_on_register
AFTER INSERT ON users
FOR EACH ROW
BEGIN
  INSERT IGNORE INTO user_preferences (user_id) VALUES (NEW.user_id);
  CALL calculate_profile_score(NEW.user_id);
END$$
DELIMITER ;

-- ============================================================
-- SECTION 13: WORKOUT PROGRAMS TABLE DATA
-- ============================================================

INSERT IGNORE INTO workout_programs (program_name, program_type, goal_id, difficulty, duration_weeks, days_per_week, description) VALUES
('Beginner 3-Day Full Body',     'Full Body',      6, 'Beginner',     8, 3, 'Perfect starting point. Compound movements 3x per week.'),
('Push Pull Legs 6-Day',         'PPL',            2, 'Intermediate', 12, 6, 'Classic PPL for experienced lifters. High volume hypertrophy.'),
('Upper Lower 4-Day',            'Upper-Lower',    2, 'Intermediate', 10, 4, 'Efficient muscle building 4 days per week.'),
('Bro Split 5-Day',              'Bro Split',      2, 'Intermediate', 12, 5, 'Traditional bodybuilding split. One muscle per day.'),
('12-Week Fat Loss Program',     'HIIT+Cardio',    1, 'Intermediate', 12, 5, 'Progressive HIIT and cardio for maximum fat loss.'),
('Strength Foundation 16-Week',  'Strength',       4, 'Advanced',     16, 4, 'Linear progression strength program. Big 4 lifts.'),
('Endurance Base Building',      'Endurance',      3, 'Intermediate', 10, 5, 'Zone 2 cardio base + functional endurance work.'),
('Home Bodyweight 8-Week',       'Bodyweight',     6, 'Beginner',      8, 4, 'No equipment needed. Progressive bodyweight training.'),
('Athletic Performance 10-Week', 'Athletic',       3, 'Advanced',     10, 5, 'Speed, agility, power for sport performance.'),
('Mobility & Recovery 6-Week',   'Mobility',       5, 'Beginner',      6, 5, 'Daily mobility and flexibility for injury prevention.');

SET FOREIGN_KEY_CHECKS = 1;

-- Done. Run: SELECT * FROM v_personalized_user_summary LIMIT 5; to verify.
