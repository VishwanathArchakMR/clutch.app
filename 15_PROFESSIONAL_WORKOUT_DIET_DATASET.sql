USE clutch_fitness;

-- Ensure canonical goals exist
INSERT INTO goals (goal_name, description, category)
SELECT * FROM (
  SELECT 'Muscle Building', 'Lean mass hypertrophy progression', 'Muscle Gain' UNION ALL
  SELECT 'Fat Loss', 'Sustainable calorie-deficit fat loss', 'Weight Loss' UNION ALL
  SELECT 'Lean Transformation', 'Body recomposition protocol', 'General Fitness' UNION ALL
  SELECT 'Strength Performance', 'Progressive strength specialization', 'Strength' UNION ALL
  SELECT 'Endurance Conditioning', 'Aerobic capacity and stamina', 'Endurance' UNION ALL
  SELECT 'Athletic Conditioning', 'Functional sport conditioning', 'General Fitness' UNION ALL
  SELECT 'Recovery & Mobility', 'Movement quality and injury prevention', 'Flexibility'
) t(goal_name, description, category)
WHERE NOT EXISTS (SELECT 1 FROM goals g WHERE g.goal_name = t.goal_name);

-- Exercise master set (professional categories)
INSERT INTO exercises (exercise_name,muscle_group,body_part,equipment,difficulty,calories_burned_per_set,duration_seconds,exercise_video_url,thumbnail_url,instructions,common_mistakes,is_active)
SELECT * FROM (
  SELECT 'Barbell Bench Press','Chest, Triceps','Upper Body','Barbell','Intermediate',13.5,55,'https://res.cloudinary.com/demo/video/upload/v1710000001/bench_press.mp4','https://res.cloudinary.com/demo/image/upload/v1710000001/bench_press.jpg','Retract scapula, controlled eccentric, drive through feet.','Bouncing bar, flared elbows, shallow range.',TRUE UNION ALL
  SELECT 'Incline Dumbbell Press','Chest, Shoulders','Upper Body','Dumbbell','Intermediate',11.2,50,'https://res.cloudinary.com/demo/video/upload/v1710000002/incline_press.mp4','https://res.cloudinary.com/demo/image/upload/v1710000002/incline_press.jpg','Keep wrists stacked and press in slight arc.','Overarching lower back.',TRUE UNION ALL
  SELECT 'Bent-Over Barbell Row','Back, Biceps','Upper Body','Barbell','Intermediate',12.0,55,'https://res.cloudinary.com/demo/video/upload/v1710000003/barbell_row.mp4','https://res.cloudinary.com/demo/image/upload/v1710000003/barbell_row.jpg','Hinge and row to lower ribs with neutral spine.','Jerking torso and shrugging shoulders.',TRUE UNION ALL
  SELECT 'Lat Pulldown','Back, Biceps','Upper Body','Machine','Beginner',8.8,45,'https://res.cloudinary.com/demo/video/upload/v1710000004/lat_pulldown.mp4','https://res.cloudinary.com/demo/image/upload/v1710000004/lat_pulldown.jpg','Pull elbows to sides and depress scapula.','Leaning excessively backward.',TRUE UNION ALL
  SELECT 'Seated Cable Row','Back, Rear Delts','Upper Body','Cable','Beginner',8.4,45,'https://res.cloudinary.com/demo/video/upload/v1710000005/cable_row.mp4','https://res.cloudinary.com/demo/image/upload/v1710000005/cable_row.jpg','Brace core, row with elbows close.','Rounded back and momentum pulling.',TRUE UNION ALL
  SELECT 'Barbell Back Squat','Quads, Glutes','Lower Body','Barbell','Intermediate',15.2,65,'https://res.cloudinary.com/demo/video/upload/v1710000006/back_squat.mp4','https://res.cloudinary.com/demo/image/upload/v1710000006/back_squat.jpg','Sit between hips, knees track toes.','Knee cave, heel lift, depth inconsistency.',TRUE UNION ALL
  SELECT 'Romanian Deadlift','Hamstrings, Glutes','Lower Body','Barbell','Intermediate',14.7,60,'https://res.cloudinary.com/demo/video/upload/v1710000007/rdl.mp4','https://res.cloudinary.com/demo/image/upload/v1710000007/rdl.jpg','Hinge pattern, bar close to shins.','Spinal flexion and overreaching.',TRUE UNION ALL
  SELECT 'Walking Lunge','Legs, Glutes','Lower Body','Dumbbell','Beginner',9.6,50,'https://res.cloudinary.com/demo/video/upload/v1710000008/walking_lunge.mp4','https://res.cloudinary.com/demo/image/upload/v1710000008/walking_lunge.jpg','Step long enough for 90-degree knee angles.','Short stride and trunk collapse.',TRUE UNION ALL
  SELECT 'Overhead Press','Shoulders, Triceps','Upper Body','Barbell','Intermediate',10.6,45,'https://res.cloudinary.com/demo/video/upload/v1710000009/ohp.mp4','https://res.cloudinary.com/demo/image/upload/v1710000009/ohp.jpg','Brace core and press vertical bar path.','Lumbar overextension.',TRUE UNION ALL
  SELECT 'Lateral Raise','Shoulders','Upper Body','Dumbbell','Beginner',6.3,35,'https://res.cloudinary.com/demo/video/upload/v1710000010/lateral_raise.mp4','https://res.cloudinary.com/demo/image/upload/v1710000010/lateral_raise.jpg','Raise to shoulder height with slight elbow bend.','Swinging and shrug dominance.',TRUE UNION ALL
  SELECT 'EZ Bar Curl','Biceps','Upper Body','Barbell','Beginner',6.5,35,'https://res.cloudinary.com/demo/video/upload/v1710000011/ez_curl.mp4','https://res.cloudinary.com/demo/image/upload/v1710000011/ez_curl.jpg','Keep elbows fixed and supinate through curl.','Shoulder sway and partial ROM.',TRUE UNION ALL
  SELECT 'Cable Triceps Pressdown','Triceps','Upper Body','Cable','Beginner',6.0,35,'https://res.cloudinary.com/demo/video/upload/v1710000012/triceps_pressdown.mp4','https://res.cloudinary.com/demo/image/upload/v1710000012/triceps_pressdown.jpg','Lock elbows at sides and extend fully.','Elbow drift and torso rocking.',TRUE UNION ALL
  SELECT 'Plank Hold','Core, Abs','Core','Bodyweight','Beginner',4.0,60,'https://res.cloudinary.com/demo/video/upload/v1710000013/plank.mp4','https://res.cloudinary.com/demo/image/upload/v1710000013/plank.jpg','Neutral spine and active glutes.','Sagging hips and neck extension.',TRUE UNION ALL
  SELECT 'Mountain Climbers','HIIT, Core','Full Body','Bodyweight','Intermediate',12.5,45,'https://res.cloudinary.com/demo/video/upload/v1710000014/mountain_climbers.mp4','https://res.cloudinary.com/demo/image/upload/v1710000014/mountain_climbers.jpg','Fast knee drive with stable shoulders.','Bouncing hips and poor hand placement.',TRUE UNION ALL
  SELECT 'Air Bike Intervals','Cardio, HIIT','Full Body','Machine','Advanced',28.0,240,'https://res.cloudinary.com/demo/video/upload/v1710000015/air_bike.mp4','https://res.cloudinary.com/demo/image/upload/v1710000015/air_bike.jpg','Alternate hard and easy intervals.','All-out every round causing breakdown.',TRUE UNION ALL
  SELECT 'Treadmill Incline Walk','Cardio','Lower Body','Machine','Beginner',18.0,900,'https://res.cloudinary.com/demo/video/upload/v1710000016/incline_walk.mp4','https://res.cloudinary.com/demo/image/upload/v1710000016/incline_walk.jpg','Keep cadence steady and breathing controlled.','Holding rails continuously.',TRUE UNION ALL
  SELECT 'Burpee','Functional Training','Full Body','Bodyweight','Advanced',14.0,40,'https://res.cloudinary.com/demo/video/upload/v1710000017/burpee.mp4','https://res.cloudinary.com/demo/image/upload/v1710000017/burpee.jpg','Maintain rhythm and controlled landings.','Rushed spinal flexion and heel slam.',TRUE UNION ALL
  SELECT 'Worlds Greatest Stretch','Mobility, Stretching','Full Body','Bodyweight','Beginner',3.0,90,'https://res.cloudinary.com/demo/video/upload/v1710000018/wgs.mp4','https://res.cloudinary.com/demo/image/upload/v1710000018/wgs.jpg','Move slowly through lunge-rotation sequence.','Skipping end-range holds.',TRUE UNION ALL
  SELECT 'Hip Airplane','Mobility, Glutes','Lower Body','Bodyweight','Intermediate',4.5,60,'https://res.cloudinary.com/demo/video/upload/v1710000019/hip_airplane.mp4','https://res.cloudinary.com/demo/image/upload/v1710000019/hip_airplane.jpg','Control pelvis on single-leg hinge.','Losing balance and rushing reps.',TRUE UNION ALL
  SELECT 'Sun Salutation Flow','Yoga, Recovery','Full Body','Bodyweight','Beginner',5.0,300,'https://res.cloudinary.com/demo/video/upload/v1710000020/sun_salutation.mp4','https://res.cloudinary.com/demo/image/upload/v1710000020/sun_salutation.jpg','Coordinate breath with movement.','Forcing range and shallow breathing.',TRUE
) t(
  exercise_name,
  muscle_group,
  body_part,
  equipment,
  difficulty,
  calories_burned_per_set,
  duration_seconds,
  exercise_video_url,
  thumbnail_url,
  instructions,
  common_mistakes,
  is_active
)
WHERE NOT EXISTS (SELECT 1 FROM exercises e WHERE e.exercise_name = t.exercise_name);

-- Professional workout plans (major systems)
INSERT INTO workouts (workout_name, goal_id, description, duration_minutes, difficulty, estimated_calories, category, target_goal, fitness_level, workout_schedule, progression_structure, recommended_frequency, workout_video_url, thumbnail_url, is_custom, is_active)
SELECT t.workout_name, g.goal_id, t.description, t.duration, t.difficulty, t.calories, t.category, t.target_goal, t.fitness_level, t.schedule, t.progression, t.frequency, t.video_url, t.thumbnail_url, FALSE, TRUE
FROM (
  SELECT 'Push Pull Legs - Foundation', 'Muscle Building' AS goal_name, 'PPL split for strength-hypertrophy base', 65 AS duration, 'Intermediate' AS difficulty, 520 AS calories, 'Push Pull Legs' AS category, 'Muscle Gain' AS target_goal, 'Intermediate' AS fitness_level, 'Mon Push / Wed Pull / Fri Legs' AS schedule, 'Add 2.5-5% load every 1-2 weeks with RIR tracking' AS progression, '3x/week' AS frequency, 'https://res.cloudinary.com/demo/video/upload/v1710000101/ppl_foundation.mp4' AS video_url, 'https://res.cloudinary.com/demo/image/upload/v1710000101/ppl_foundation.jpg' AS thumbnail_url UNION ALL
  SELECT 'Upper Lower Strength Split', 'Strength Performance', '4-day upper/lower strength emphasis', 70, 'Intermediate', 560, 'Upper Lower Split', 'Strength', 'Intermediate', 'Mon Upper / Tue Lower / Thu Upper / Fri Lower', 'Linear progression with top-set + back-off structure', '4x/week', 'https://res.cloudinary.com/demo/video/upload/v1710000102/upper_lower.mp4', 'https://res.cloudinary.com/demo/image/upload/v1710000102/upper_lower.jpg' UNION ALL
  SELECT 'Bro Split Hypertrophy', 'Muscle Building', 'Body-part specialization hypertrophy microcycle', 75, 'Advanced', 590, 'Bro Split', 'Hypertrophy', 'Advanced', 'Mon Chest / Tue Back / Wed Legs / Thu Shoulders / Fri Arms', 'Weekly set-volume progression then deload week 5', '5x/week', 'https://res.cloudinary.com/demo/video/upload/v1710000103/bro_split.mp4', 'https://res.cloudinary.com/demo/image/upload/v1710000103/bro_split.jpg' UNION ALL
  SELECT 'Full Body Performance', 'Athletic Conditioning', 'Full body athletic power + conditioning', 60, 'Intermediate', 540, 'Full Body Training', 'Athletic Conditioning', 'Intermediate', 'Mon/Wed/Fri', 'Velocity and density progression by rounds', '3x/week', 'https://res.cloudinary.com/demo/video/upload/v1710000104/full_body_perf.mp4', 'https://res.cloudinary.com/demo/image/upload/v1710000104/full_body_perf.jpg' UNION ALL
  SELECT 'Beginner Gym Transformation', 'Lean Transformation', 'Beginner onboarding strength and movement quality', 50, 'Beginner', 390, 'Beginner Gym Plans', 'Beginner Transformation', 'Beginner', 'Tue/Thu/Sat', 'Progress by movement mastery then load increments', '3x/week', 'https://res.cloudinary.com/demo/video/upload/v1710000105/beginner_gym.mp4', 'https://res.cloudinary.com/demo/image/upload/v1710000105/beginner_gym.jpg' UNION ALL
  SELECT 'Fat Loss HIIT Engine', 'Fat Loss', 'Interval-driven fat-loss conditioning block', 40, 'Advanced', 620, 'HIIT Programs', 'Fat Loss', 'Advanced', 'Mon/Wed/Fri + optional Sat LISS', 'Round progression (6 to 10) with HR recovery targets', '3-4x/week', 'https://res.cloudinary.com/demo/video/upload/v1710000106/fat_loss_hiit.mp4', 'https://res.cloudinary.com/demo/image/upload/v1710000106/fat_loss_hiit.jpg' UNION ALL
  SELECT 'Home Bodyweight Builder', 'Lean Transformation', 'No-equipment home progression for strength/endurance', 45, 'Beginner', 360, 'Bodyweight Training Plans', 'Staying Fit', 'Beginner', 'Mon/Tue/Thu/Sat', 'Rep ladder + tempo progression', '4x/week', 'https://res.cloudinary.com/demo/video/upload/v1710000107/home_bodyweight.mp4', 'https://res.cloudinary.com/demo/image/upload/v1710000107/home_bodyweight.jpg' UNION ALL
  SELECT 'Mobility Recovery Reset', 'Recovery & Mobility', 'Mobility, stretching and recovery sessions', 35, 'Beginner', 180, 'Mobility and Recovery Programs', 'Recovery Training', 'Beginner', 'Daily short session or post-training', 'Increase hold duration + ROM quality', '5-7x/week', 'https://res.cloudinary.com/demo/video/upload/v1710000108/mobility_reset.mp4', 'https://res.cloudinary.com/demo/image/upload/v1710000108/mobility_reset.jpg' UNION ALL
  SELECT 'Cardio Endurance Builder', 'Endurance Conditioning', 'Steady + threshold cardio progression', 55, 'Intermediate', 500, 'Cardio Programs', 'Endurance Training', 'Intermediate', 'Mon Threshold / Wed Tempo / Sat Long', 'Time-in-zone progression each week', '3x/week', 'https://res.cloudinary.com/demo/video/upload/v1710000109/cardio_endurance.mp4', 'https://res.cloudinary.com/demo/image/upload/v1710000109/cardio_endurance.jpg' UNION ALL
  SELECT 'Functional Fitness Circuit', 'Athletic Conditioning', 'Compound functional circuits for sport capacity', 50, 'Intermediate', 480, 'Functional Fitness Programs', 'Functional Fitness', 'Intermediate', 'Tue/Thu/Sun', 'Density progression and work-rest optimization', '3x/week', 'https://res.cloudinary.com/demo/video/upload/v1710000110/functional_circuit.mp4', 'https://res.cloudinary.com/demo/image/upload/v1710000110/functional_circuit.jpg'
) t(
  workout_name,
  goal_name,
  description,
  duration,
  difficulty,
  calories,
  category,
  target_goal,
  fitness_level,
  schedule,
  progression,
  frequency,
  video_url,
  thumbnail_url
)
JOIN goals g ON g.goal_name = t.goal_name
WHERE NOT EXISTS (SELECT 1 FROM workouts w WHERE w.workout_name = t.workout_name);

-- Workout-exercise mappings with sets/reps/rest
INSERT INTO workout_exercises (workout_id, exercise_id, sequence_order, sets, reps, rest_time_seconds, notes)
SELECT w.workout_id, e.exercise_id, m.seq, m.sets, m.reps, m.rest_sec, m.notes
FROM (
  SELECT 'Push Pull Legs - Foundation' AS workout_name, 'Barbell Bench Press' AS exercise_name, 1 AS seq, 4 AS sets, 6 AS reps, 120 AS rest_sec, 'Heavy compound' AS notes UNION ALL
  SELECT 'Push Pull Legs - Foundation', 'Overhead Press', 2, 3, 8, 90, 'Controlled tempo' UNION ALL
  SELECT 'Push Pull Legs - Foundation', 'Romanian Deadlift', 3, 4, 8, 120, 'Posterior chain' UNION ALL
  SELECT 'Upper Lower Strength Split', 'Barbell Back Squat', 1, 5, 5, 150, 'Top-set focus' UNION ALL
  SELECT 'Upper Lower Strength Split', 'Bent-Over Barbell Row', 2, 4, 6, 120, 'Explosive concentric' UNION ALL
  SELECT 'Bro Split Hypertrophy', 'Incline Dumbbell Press', 1, 4, 10, 75, 'Hypertrophy chest' UNION ALL
  SELECT 'Bro Split Hypertrophy', 'Lateral Raise', 2, 4, 15, 45, 'Shoulder cap volume' UNION ALL
  SELECT 'Bro Split Hypertrophy', 'EZ Bar Curl', 3, 4, 12, 60, 'Controlled eccentric' UNION ALL
  SELECT 'Full Body Performance', 'Barbell Back Squat', 1, 3, 6, 120, 'Power emphasis' UNION ALL
  SELECT 'Full Body Performance', 'Lat Pulldown', 2, 3, 10, 75, 'Upper pull balance' UNION ALL
  SELECT 'Full Body Performance', 'Air Bike Intervals', 3, 6, 1, 40, '45s work / 75s easy' UNION ALL
  SELECT 'Beginner Gym Transformation', 'Lat Pulldown', 1, 3, 10, 75, 'Technique first' UNION ALL
  SELECT 'Beginner Gym Transformation', 'Walking Lunge', 2, 3, 10, 60, 'Each leg' UNION ALL
  SELECT 'Beginner Gym Transformation', 'Plank Hold', 3, 3, 1, 45, 'Core endurance' UNION ALL
  SELECT 'Fat Loss HIIT Engine', 'Mountain Climbers', 1, 6, 1, 30, '40s on / 20s off' UNION ALL
  SELECT 'Fat Loss HIIT Engine', 'Burpee', 2, 5, 10, 45, 'Explosive output' UNION ALL
  SELECT 'Fat Loss HIIT Engine', 'Air Bike Intervals', 3, 8, 1, 30, 'High HR target' UNION ALL
  SELECT 'Home Bodyweight Builder', 'Walking Lunge', 1, 4, 12, 60, 'Bodyweight only' UNION ALL
  SELECT 'Home Bodyweight Builder', 'Plank Hold', 2, 4, 1, 45, 'Stability emphasis' UNION ALL
  SELECT 'Home Bodyweight Builder', 'Mountain Climbers', 3, 4, 1, 30, 'Cardio finish' UNION ALL
  SELECT 'Mobility Recovery Reset', 'Worlds Greatest Stretch', 1, 3, 1, 20, 'Hold quality ROM' UNION ALL
  SELECT 'Mobility Recovery Reset', 'Hip Airplane', 2, 3, 8, 30, 'Hip control' UNION ALL
  SELECT 'Mobility Recovery Reset', 'Sun Salutation Flow', 3, 2, 1, 30, 'Breath synchronized' UNION ALL
  SELECT 'Cardio Endurance Builder', 'Treadmill Incline Walk', 1, 1, 1, 0, 'Steady zone 2' UNION ALL
  SELECT 'Functional Fitness Circuit', 'Burpee', 1, 4, 12, 45, 'Circuit station A' UNION ALL
  SELECT 'Functional Fitness Circuit', 'Walking Lunge', 2, 4, 10, 45, 'Circuit station B' UNION ALL
  SELECT 'Functional Fitness Circuit', 'Seated Cable Row', 3, 4, 12, 45, 'Circuit station C'
) m
JOIN workouts w ON w.workout_name = m.workout_name
JOIN exercises e ON e.exercise_name = m.exercise_name
WHERE NOT EXISTS (SELECT 1 FROM workout_exercises we WHERE we.workout_id = w.workout_id AND we.exercise_id = e.exercise_id);

-- Professional diet systems
INSERT INTO diet_plans (goal_id,diet_name,description,daily_calories,protein_grams,carbs_grams,fats_grams,meal_count,meal_plan,hydration_liters,meal_timing,nutrition_notes,recommended_schedule,plan_type,is_custom,is_active)
SELECT g.goal_id, t.diet_name, t.description, t.calories, t.protein, t.carbs, t.fats, 5, t.meal_plan, t.hydration, t.meal_timing, t.notes, t.schedule, t.plan_type, FALSE, TRUE
FROM (
  SELECT 'Weight Loss - High Protein Cut' AS diet_name, 'Fat-loss with muscle retention', 'Fat Loss' AS goal_name, 1950 AS calories, 180 AS protein, 165 AS carbs, 65 AS fats, 3.5 AS hydration,
         'Breakfast 8AM, Lunch 1PM, Pre-workout 5PM, Post-workout 7PM, Dinner 9PM' AS meal_timing,
         'Prioritize fiber, lean protein, and sodium-potassium balance' AS notes,
         'Training days +100 carbs around workout window' AS schedule,
         'High Protein Diet' AS plan_type,
         JSON_OBJECT('breakfast','Egg white omelet + oats','lunch','Chicken quinoa bowl','pre_workout','Greek yogurt + banana','post_workout','Whey + rice cakes','dinner','Salmon + vegetables','snacks','Almonds + berries','hydration','3.5L with electrolytes') AS meal_plan UNION ALL
  SELECT 'Muscle Gain - Lean Bulk', 'Controlled surplus for hypertrophy', 'Muscle Building', 2900, 195, 335, 82, 4.0,
         'Breakfast 7AM, Lunch 12PM, Pre-workout 4PM, Post-workout 7PM, Dinner 9PM',
         'Progressive caloric increase by 100 kcal if weekly weight gain <0.25kg',
         'Include 2 high-carb training meals daily',
         'Bodybuilding Meal Plan',
         JSON_OBJECT('breakfast','Eggs + sourdough + fruit','lunch','Beef rice bowl','pre_workout','Bagel + peanut butter','post_workout','Whey + cereal','dinner','Pasta + chicken','snacks','Cottage cheese','hydration','4.0L water') UNION ALL
  SELECT 'Maintenance - Balanced Performance', 'Macro-balanced maintenance model', 'Lean Transformation', 2400, 160, 255, 78, 3.2,
         'Breakfast 8AM, Lunch 1PM, Snack 5PM, Dinner 8PM',
         'Keep meal consistency and monitor appetite/recovery markers',
         'Even carb distribution for steady energy',
         'Balanced Diet',
         JSON_OBJECT('breakfast','Yogurt parfait + granola','lunch','Turkey wrap + salad','dinner','Rice + tofu stir fry','pre_workout','Banana','post_workout','Protein shake','snacks','Mixed nuts','hydration','3.2L') UNION ALL
  SELECT 'Vegan Performance Protocol', 'Plant-based athlete nutrition', 'Athletic Conditioning', 2550, 165, 305, 74, 3.6,
         'Breakfast 7:30AM, Lunch 12:30PM, Pre-workout 4:30PM, Dinner 8PM, Late snack 10PM',
         'Combine legumes + grains for complete amino profile',
         'Target leucine threshold each major meal',
         'Vegan Diet',
         JSON_OBJECT('breakfast','Tofu scramble + toast','lunch','Lentil bowl + rice','pre_workout','Dates + soy yogurt','post_workout','Plant protein shake','dinner','Tempeh pasta','snacks','Hummus + carrots','hydration','3.6L with sodium') UNION ALL
  SELECT 'Endurance Fuel Strategy', 'High-carb endurance support', 'Endurance Conditioning', 2750, 150, 360, 70, 3.8,
         'Breakfast 7AM, Lunch 12PM, Pre-training 4PM, Post-training 6:30PM, Dinner 9PM',
         'Carb periodization by session intensity and duration',
         'Increase sodium for long-duration sweat sessions',
         'Endurance Nutrition',
         JSON_OBJECT('breakfast','Oatmeal + honey + fruit','lunch','Chicken pasta bowl','pre_workout','Banana + sports drink','post_workout','Rice + lean protein','dinner','Potato + fish','snacks','Pretzels + yogurt','hydration','3.8L + electrolytes')
) t(
  diet_name,
  description,
  goal_name,
  calories,
  protein,
  carbs,
  fats,
  hydration,
  meal_timing,
  notes,
  schedule,
  plan_type,
  meal_plan
)
JOIN goals g ON g.goal_name = t.goal_name
WHERE NOT EXISTS (SELECT 1 FROM diet_plans d WHERE d.diet_name = t.diet_name);

-- Enhanced recommendation mappings if extended table exists
SET @has_map := (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = 'recommendation_mappings');
SET @sql := IF(@has_map > 0,
'INSERT INTO recommendation_mappings (goal,fitness_level,bmi_range_min,bmi_range_max,workout_id,diet_id,is_active)
 SELECT w.target_goal, COALESCE(w.fitness_level,''Intermediate''), 18.5, 32.0, w.workout_id, d.diet_id, TRUE
 FROM workouts w
 JOIN diet_plans d ON d.goal_id = w.goal_id
 WHERE w.is_active = TRUE
   AND d.is_active = TRUE
   AND w.target_goal IS NOT NULL
   AND NOT EXISTS (
      SELECT 1 FROM recommendation_mappings rm
      WHERE rm.goal = w.target_goal AND rm.workout_id = w.workout_id AND rm.diet_id = d.diet_id
   );',
'SELECT 1;');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
