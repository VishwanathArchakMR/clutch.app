-- ============================================================
-- CLUTCH FITNESS – Complete Diet Database Setup
-- Run in MySQL Workbench: File → Open SQL Script → Execute All
-- Or in CLI:  mysql -u root -p clutch_fitness < CLUTCH_DIET_DATABASE.sql
-- ============================================================

-- ============================================================
-- SECTION 1 – NEW TABLES
-- ============================================================

CREATE TABLE IF NOT EXISTS `meal_recommendations` (
  `meal_id`       INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `diet_id`       INT          NOT NULL,
  `meal_type`     VARCHAR(30)  NOT NULL COMMENT 'breakfast|mid_morning|lunch|pre_workout|post_workout|dinner|snack',
  `meal_name`     VARCHAR(100) NOT NULL,
  `meal_time`     VARCHAR(20)  DEFAULT NULL,
  `description`   TEXT         DEFAULT NULL,
  `calories`      INT          DEFAULT 0,
  `protein_grams` DECIMAL(5,1) DEFAULT 0,
  `carbs_grams`   DECIMAL(5,1) DEFAULT 0,
  `fats_grams`    DECIMAL(5,1) DEFAULT 0,
  `ingredients`   TEXT         DEFAULT NULL COMMENT 'Comma-separated list',
  `is_optional`   TINYINT(1)   DEFAULT 0,
  `sequence_order` INT         DEFAULT 1,
  `created_at`    DATETIME     DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_mr_diet (`diet_id`),
  INDEX idx_mr_type (`meal_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `diet_food_items` (
  `food_id`             INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `diet_id`             INT          NOT NULL,
  `category`            VARCHAR(20)  NOT NULL COMMENT 'protein|carbs|fats|vegetables|fruits|supplements',
  `food_name`           VARCHAR(100) NOT NULL,
  `serving_size`        VARCHAR(50)  DEFAULT NULL,
  `calories_per_serving` INT         DEFAULT NULL,
  `notes`               TEXT         DEFAULT NULL,
  INDEX idx_fi_diet (`diet_id`),
  INDEX idx_fi_cat  (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `user_diet_recommendations` (
  `user_diet_id` INT         NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `user_id`      INT         NOT NULL,
  `diet_id`      INT         NOT NULL,
  `assigned_at`  DATETIME    DEFAULT CURRENT_TIMESTAMP,
  `status`       VARCHAR(20) DEFAULT 'active',
  `match_score`  INT         DEFAULT 0,
  `reason`       TEXT        DEFAULT NULL,
  `expires_at`   DATETIME    DEFAULT NULL,
  UNIQUE KEY `uq_user_diet` (`user_id`, `diet_id`),
  INDEX idx_udr_user (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `macro_targets` (
  `target_id`        INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `user_id`          INT          NOT NULL UNIQUE,
  `daily_calories`   INT          DEFAULT 2000,
  `protein_grams`    DECIMAL(5,1) DEFAULT 150.0,
  `carbs_grams`      DECIMAL(5,1) DEFAULT 200.0,
  `fats_grams`       DECIMAL(5,1) DEFAULT 67.0,
  `hydration_liters` DECIMAL(4,1) DEFAULT 2.5,
  `calculated_bmr`   DECIMAL(8,2) DEFAULT NULL,
  `calculated_tdee`  DECIMAL(8,2) DEFAULT NULL,
  `calculated_at`    DATETIME     DEFAULT CURRENT_TIMESTAMP,
  `updated_at`       DATETIME     DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_mt_user (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Ensure new columns exist on diet_plans (compatible with MySQL 5.7+)
DROP PROCEDURE IF EXISTS _clutch_add_col;
DELIMITER $$
CREATE PROCEDURE _clutch_add_col(IN tbl VARCHAR(64), IN col VARCHAR(64), IN def TEXT)
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = tbl AND COLUMN_NAME = col
  ) THEN
    SET @sql = CONCAT('ALTER TABLE `', tbl, '` ADD COLUMN `', col, '` ', def);
    PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;
  END IF;
END$$
DELIMITER ;

CALL _clutch_add_col('diet_plans', 'hydration_liters',     'DECIMAL(4,1) DEFAULT NULL');
CALL _clutch_add_col('diet_plans', 'meal_timing',          'TEXT DEFAULT NULL');
CALL _clutch_add_col('diet_plans', 'nutrition_notes',      'TEXT DEFAULT NULL');
CALL _clutch_add_col('diet_plans', 'recommended_schedule', 'TEXT DEFAULT NULL');
CALL _clutch_add_col('diet_plans', 'plan_type',            'VARCHAR(50) DEFAULT NULL');
CALL _clutch_add_col('diet_plans', 'meal_plan',            'LONGTEXT DEFAULT NULL');
CALL _clutch_add_col('diet_plans', 'diet_type_support',    'VARCHAR(100) DEFAULT NULL');
CALL _clutch_add_col('diet_plans', 'is_active',            'TINYINT(1) DEFAULT 1');
CALL _clutch_add_col('diet_plans', 'goal_id',              'INT DEFAULT NULL');

DROP PROCEDURE IF EXISTS _clutch_add_col;

-- ============================================================
-- SECTION 2 – RESOLVE GOAL IDs DYNAMICALLY
-- ============================================================

SET @wl = (SELECT goal_id FROM goals WHERE category LIKE '%weight_loss%' OR goal_name LIKE '%Weight Loss%' LIMIT 1);
SET @mg = (SELECT goal_id FROM goals WHERE category LIKE '%muscle_gain%' OR goal_name LIKE '%Muscle%'      LIMIT 1);
SET @st = (SELECT goal_id FROM goals WHERE category LIKE '%strength%'    OR goal_name LIKE '%Strength%'   LIMIT 1);
SET @en = (SELECT goal_id FROM goals WHERE category LIKE '%endurance%'   OR goal_name LIKE '%Endurance%'  LIMIT 1);
SET @fl = (SELECT goal_id FROM goals WHERE category LIKE '%flexibility%' OR goal_name LIKE '%Flex%'       LIMIT 1);
SET @sf = (SELECT goal_id FROM goals WHERE category LIKE '%stay_fit%'    OR goal_name LIKE '%Stay Fit%'   LIMIT 1);

-- Fallback: if any is NULL, try generic match
SET @wl = COALESCE(@wl, (SELECT goal_id FROM goals LIMIT 1));
SET @mg = COALESCE(@mg, (SELECT goal_id FROM goals LIMIT 1));
SET @st = COALESCE(@st, (SELECT goal_id FROM goals LIMIT 1));
SET @en = COALESCE(@en, (SELECT goal_id FROM goals LIMIT 1));
SET @fl = COALESCE(@fl, (SELECT goal_id FROM goals LIMIT 1));
SET @sf = COALESCE(@sf, (SELECT goal_id FROM goals LIMIT 1));

-- ============================================================
-- SECTION 3 – DIET PLANS
-- ============================================================

INSERT IGNORE INTO `diet_plans`
  (diet_name, description, daily_calories, protein_grams, carbs_grams, fats_grams,
   meal_count, goal_id, is_active, hydration_liters, meal_timing, nutrition_notes,
   recommended_schedule, plan_type, diet_type_support, meal_plan)
VALUES

-- ── MUSCLE GAIN ──────────────────────────────────────────────────
('High Protein Muscle Gain',
 'Calorie surplus with very high protein to maximise muscle growth and recovery.',
 2800, 220, 310, 75, 5, @mg, 1, 3.5,
 '7:00 AM · 10:00 AM · 1:00 PM · 4:00 PM · 7:00 PM',
 'Eat in a 300-calorie surplus. Target 1g protein per lb bodyweight. Post-workout meal critical within 45 min. Track weekly weight.',
 'Pre-workout: carbs + protein 90 min before session. Post-workout: fast protein shake immediately after.',
 'High Protein', 'omnivore,pescatarian',
 '{"breakfast":{"time":"7:00 AM","name":"Power Breakfast","meal":"Oats with milk + 4 boiled eggs + banana","calories":620,"protein":38,"carbs":72,"fats":18},"mid_morning":{"time":"10:00 AM","name":"Mid-Morning Boost","meal":"Greek yogurt + almonds + apple","calories":320,"protein":18,"carbs":35,"fats":12},"lunch":{"time":"1:00 PM","name":"Muscle Lunch","meal":"Rice + dal + chicken breast 200g + sautéed vegetables","calories":780,"protein":52,"carbs":95,"fats":14},"pre_workout":{"time":"4:00 PM","name":"Pre-Workout Fuel","meal":"Banana + peanut butter + protein shake","calories":410,"protein":35,"carbs":52,"fats":8},"dinner":{"time":"7:00 PM","name":"Recovery Dinner","meal":"Roti + paneer curry + cucumber salad","calories":670,"protein":32,"carbs":78,"fats":23}}'),

('Moderate Surplus (Lean Bulk)',
 'Conservative 200-calorie surplus for steady muscle gain with minimal fat accumulation.',
 2500, 190, 290, 70, 5, @mg, 1, 3.0,
 '7:00 AM · 10:00 AM · 1:00 PM · 4:00 PM · 7:00 PM',
 'Conservative surplus for quality gains. Adjust every 2 weeks based on scale weight. Prioritise protein at each meal.',
 'Carb-back-loading optional on heavy training days. Casein protein before bed for overnight muscle synthesis.',
 'Lean Bulk', 'omnivore,vegetarian',
 '{"breakfast":{"time":"7:00 AM","name":"Morning Fuel","meal":"Oatmeal + 2 eggs + banana + milk","calories":560,"protein":32,"carbs":68,"fats":15},"mid_morning":{"time":"10:00 AM","name":"Protein Snack","meal":"Paneer cubes + fruits + walnuts","calories":310,"protein":22,"carbs":28,"fats":10},"lunch":{"time":"1:00 PM","name":"Lean Lunch","meal":"Brown rice + lentils + grilled chicken + veggies","calories":680,"protein":48,"carbs":82,"fats":12},"pre_workout":{"time":"4:00 PM","name":"Pre-Workout","meal":"Banana + peanut butter toast","calories":350,"protein":12,"carbs":52,"fats":9},"dinner":{"time":"7:00 PM","name":"Recovery Dinner","meal":"Tofu stir-fry + quinoa + green salad","calories":600,"protein":36,"carbs":60,"fats":24}}'),

('Vegetarian Bulk',
 'Plant-based muscle gain with complete amino acid profile from dairy and legume combinations.',
 2600, 180, 310, 72, 5, @mg, 1, 3.0,
 '7:00 AM · 10:00 AM · 1:00 PM · 4:00 PM · 7:00 PM',
 'Combine legumes + grains for complete protein at every meal. B12 and iron supplementation recommended. Soy products are your best protein ally.',
 'Soy and dairy products timed around workouts for fast-absorbing protein.',
 'Vegetarian', 'vegetarian',
 '{"breakfast":{"time":"7:00 AM","name":"Veggie Power Start","meal":"Paneer bhurji + whole wheat roti + milk","calories":580,"protein":35,"carbs":65,"fats":18},"mid_morning":{"time":"10:00 AM","name":"Protein Shake","meal":"Soy protein shake + banana + almonds","calories":340,"protein":28,"carbs":38,"fats":8},"lunch":{"time":"1:00 PM","name":"Dal Bowl","meal":"Dal makhani + jeera rice + curd + sabzi","calories":740,"protein":38,"carbs":95,"fats":18},"pre_workout":{"time":"4:00 PM","name":"Pre-Workout Snack","meal":"Greek yogurt + granola + honey","calories":380,"protein":20,"carbs":52,"fats":10},"dinner":{"time":"7:00 PM","name":"Night Fuel","meal":"Chana masala + roti + salad + curd","calories":560,"protein":30,"carbs":72,"fats":14}}'),

('Vegan Muscle Builder',
 '100% plant-based calorie surplus for vegan athletes building serious muscle mass.',
 2700, 175, 335, 78, 6, @mg, 1, 3.5,
 '6:30 AM · 9:30 AM · 12:30 PM · 4:00 PM · 6:30 PM · 9:00 PM',
 'Diverse plant protein sources are essential. Supplement with B12, D3, omega-3, zinc, and creatine. Combine rice + beans or roti + dal for complete protein.',
 'Spread protein across 6 meals. Legumes at every main meal. Post-workout: pea or soy protein shake.',
 'Vegan', 'vegan',
 '{"breakfast":{"time":"6:30 AM","name":"Vegan Power Breakfast","meal":"Overnight oats + soy milk + chia seeds + berries + peanut butter","calories":580,"protein":28,"carbs":72,"fats":18},"mid_morning":{"time":"9:30 AM","name":"Protein Shake","meal":"Pea protein shake + banana + flaxseeds","calories":380,"protein":32,"carbs":45,"fats":8},"lunch":{"time":"12:30 PM","name":"Legume Bowl","meal":"Rajma rice + tofu bhurji + salad","calories":720,"protein":38,"carbs":95,"fats":14},"pre_workout":{"time":"4:00 PM","name":"Pre-Workout Fuel","meal":"Dates + soy milk + almonds","calories":320,"protein":12,"carbs":52,"fats":8},"dinner":{"time":"6:30 PM","name":"Recovery Dinner","meal":"Soya chunks curry + brown rice + vegetables","calories":640,"protein":42,"carbs":78,"fats":16},"late_snack":{"time":"9:00 PM","name":"Night Protein","meal":"Tofu scramble or soy protein smoothie","calories":280,"protein":24,"carbs":18,"fats":12}}'),

-- ── WEIGHT LOSS ───────────────────────────────────────────────────
('Fat Loss Low Calorie',
 '500-calorie daily deficit with very high protein to preserve muscle mass while cutting body fat.',
 1600, 150, 130, 55, 4, @wl, 1, 3.5,
 '8:00 AM · 12:00 PM · 4:00 PM · 7:00 PM',
 '500-calorie deficit for 0.5kg/week fat loss. High protein prevents muscle loss. Avoid processed sugar, fried foods, and liquid calories.',
 'Intermittent fasting 16:8 optional (12pm–8pm eating window). Morning: black coffee or green tea only.',
 'Caloric Deficit', 'omnivore,pescatarian,vegetarian',
 '{"breakfast":{"time":"8:00 AM","name":"Light Protein Breakfast","meal":"2 boiled eggs + oats (small) + green tea","calories":320,"protein":28,"carbs":30,"fats":8},"lunch":{"time":"12:00 PM","name":"High Protein Lunch","meal":"Grilled chicken 150g + large salad + 1 roti","calories":450,"protein":42,"carbs":38,"fats":12},"snack":{"time":"4:00 PM","name":"Protein Snack","meal":"Sprouts + cucumber + lemon + handful almonds","calories":220,"protein":12,"carbs":24,"fats":6},"dinner":{"time":"7:00 PM","name":"Light Dinner","meal":"Grilled fish or tofu + steamed veggies + salad","calories":350,"protein":35,"carbs":20,"fats":14}}'),

('Lean Transformation',
 'Body recomposition – lose fat while building lean muscle simultaneously with carb cycling.',
 1900, 175, 175, 63, 5, @wl, 1, 3.0,
 '7:00 AM · 10:00 AM · 1:00 PM · 4:00 PM · 7:00 PM',
 'Moderate deficit (200-300 cal). Very high protein for recomposition. Higher carbs on training days, lower on rest days.',
 'Training days: eat at ~2000 kcal. Rest days: eat at ~1700 kcal. Protein stays constant every day.',
 'Recomposition', 'omnivore,vegetarian,pescatarian',
 '{"breakfast":{"time":"7:00 AM","name":"Lean Start","meal":"Egg white omelette + oats + mixed fruits","calories":420,"protein":38,"carbs":42,"fats":8},"mid_morning":{"time":"10:00 AM","name":"Protein Snack","meal":"Greek yogurt (low fat) + berries","calories":200,"protein":18,"carbs":22,"fats":3},"lunch":{"time":"1:00 PM","name":"Power Lunch","meal":"Grilled chicken + quinoa + steamed vegetables","calories":520,"protein":48,"carbs":52,"fats":12},"pre_workout":{"time":"4:00 PM","name":"Pre-Workout","meal":"Apple + protein shake + almonds","calories":360,"protein":32,"carbs":38,"fats":8},"dinner":{"time":"7:00 PM","name":"Light Dinner","meal":"Grilled fish + salad + 1 small roti","calories":400,"protein":38,"carbs":28,"fats":12}}'),

-- ── STRENGTH ──────────────────────────────────────────────────────
('Strength Training Nutrition',
 'Performance-focused fuelling for powerlifting, compound strength, and progressive overload.',
 2700, 200, 300, 90, 5, @st, 1, 3.5,
 '7:00 AM · 10:00 AM · 1:00 PM · 4:00 PM · 8:00 PM',
 'Eat at or slightly above maintenance. Heavy compound lifts need substantial fuel. Creatine monohydrate 5g/day recommended. Do not train fasted.',
 'Large pre-workout meal 90 min before lifting. Post-workout: carbs + protein within 30 min for glycogen replenishment.',
 'Performance', 'omnivore,vegetarian',
 '{"breakfast":{"time":"7:00 AM","name":"Strength Breakfast","meal":"4 whole eggs + oats + milk + banana","calories":680,"protein":42,"carbs":75,"fats":22},"mid_morning":{"time":"10:00 AM","name":"Snack","meal":"Peanut butter whole wheat sandwich + milk","calories":420,"protein":22,"carbs":48,"fats":16},"lunch":{"time":"1:00 PM","name":"Power Lunch","meal":"Rice + rajma or chicken curry + vegetables + curd","calories":780,"protein":50,"carbs":90,"fats":18},"pre_workout":{"time":"4:00 PM","name":"Pre-Lift Fuel","meal":"Rice cakes + peanut butter + protein shake","calories":450,"protein":35,"carbs":55,"fats":10},"dinner":{"time":"8:00 PM","name":"Recovery Dinner","meal":"Roti + grilled meat or paneer + dal + salad","calories":720,"protein":45,"carbs":82,"fats":22}}'),

-- ── ENDURANCE ─────────────────────────────────────────────────────
('Athlete Endurance Diet',
 'High-carbohydrate, glycogen-focused diet for endurance athletes and stamina training.',
 2900, 145, 400, 72, 5, @en, 1, 4.0,
 '6:00 AM · 9:00 AM · 12:00 PM · 4:00 PM · 7:00 PM',
 'Carbohydrates are the primary fuel for endurance performance. Glycogen stores must be full before long sessions. Electrolytes are essential.',
 'Pre-training: high-carb meal 2-3 hrs before. During long sessions (>60 min): carbs every 45 min. Post: 3:1 carb-to-protein ratio within 30 min.',
 'High Carb', 'omnivore,vegetarian,pescatarian',
 '{"breakfast":{"time":"6:00 AM","name":"Pre-Training Fuel","meal":"Banana + oats porridge + peanut butter + orange juice","calories":680,"protein":22,"carbs":105,"fats":16},"mid_morning":{"time":"9:00 AM","name":"Post-Training","meal":"Protein shake + banana + rice cakes","calories":420,"protein":32,"carbs":62,"fats":6},"lunch":{"time":"12:00 PM","name":"Carb Refuel","meal":"Large rice bowl + lentil soup + chicken + vegetables","calories":820,"protein":42,"carbs":120,"fats":14},"snack":{"time":"4:00 PM","name":"Energy Snack","meal":"Dates + almonds + coconut water","calories":320,"protein":6,"carbs":62,"fats":8},"dinner":{"time":"7:00 PM","name":"Recovery Dinner","meal":"Pasta + grilled chicken + tomato sauce + salad","calories":660,"protein":40,"carbs":82,"fats":18}}'),

-- ── FLEXIBILITY ───────────────────────────────────────────────────
('Mobility & Recovery Diet',
 'Anti-inflammatory nutrition plan for joint health, active flexibility, and faster recovery.',
 2000, 150, 220, 67, 4, @fl, 1, 2.5,
 '8:00 AM · 12:00 PM · 4:00 PM · 7:00 PM',
 'Focus on anti-inflammatory foods. Omega-3 fatty acids are key for joint lubrication. Collagen-rich foods improve mobility. Turmeric + black pepper supplement recommended. Avoid alcohol and ultra-processed food.',
 'Light meals 1-2 hrs before yoga or flexibility sessions. Avoid heavy meals within 2 hrs of training.',
 'Anti-Inflammatory', 'omnivore,vegetarian,pescatarian',
 '{"breakfast":{"time":"8:00 AM","name":"Morning Glow Smoothie","meal":"Berries + spinach + banana + protein powder + chia seeds + almond milk","calories":480,"protein":32,"carbs":60,"fats":12},"lunch":{"time":"12:00 PM","name":"Healing Lunch","meal":"Baked salmon + quinoa + roasted vegetables + olive oil dressing","calories":580,"protein":42,"carbs":55,"fats":22},"snack":{"time":"4:00 PM","name":"Joint-Health Snack","meal":"Turmeric golden milk + walnuts + dates","calories":340,"protein":12,"carbs":40,"fats":16},"dinner":{"time":"7:00 PM","name":"Recovery Dinner","meal":"Chicken or tofu soup + sweet potato + steamed greens","calories":480,"protein":38,"carbs":48,"fats":14}}'),

-- ── STAY FIT ──────────────────────────────────────────────────────
('Balanced Maintenance',
 'Macro-balanced maintenance diet to sustain current fitness and healthy body composition.',
 2200, 165, 220, 73, 4, @sf, 1, 2.5,
 '8:00 AM · 1:00 PM · 4:00 PM · 7:00 PM',
 'Eat at maintenance calories. Focus on whole foods. Balance all macros equally. No need for strict daily tracking – intuitive eating approach works well here.',
 'Regular meal timing. 3 main meals + 1 snack. Eat mindfully without over-restricting. One treat meal per week is perfectly fine.',
 'Balanced', 'omnivore,vegetarian,pescatarian,vegan',
 '{"breakfast":{"time":"8:00 AM","name":"Balanced Breakfast","meal":"Poha or upma + 2 eggs + fruit + tea or coffee","calories":520,"protein":28,"carbs":62,"fats":16},"lunch":{"time":"1:00 PM","name":"Complete Lunch","meal":"Dal + roti + sabzi + curd + salad","calories":680,"protein":38,"carbs":80,"fats":18},"snack":{"time":"4:00 PM","name":"Light Snack","meal":"Mixed nuts + seasonal fruits or yogurt + granola","calories":300,"protein":12,"carbs":35,"fats":14},"dinner":{"time":"7:00 PM","name":"Light Dinner","meal":"Khichdi or light soup + roti + vegetables","calories":540,"protein":28,"carbs":58,"fats":20}}'),

('Clean Eating Plan',
 'Whole-food, clean-eating approach with zero processed food, refined sugar, or alcohol.',
 2100, 157, 210, 70, 4, @sf, 1, 2.5,
 '8:00 AM · 12:00 PM · 4:00 PM · 7:00 PM',
 'Only whole foods. Read every label. Cook at home. No ultra-processed foods, refined carbs, or sugary drinks. Shop the outer aisles of the grocery store.',
 'Meal prep on Sunday for the full week. Keep healthy snacks accessible to prevent junk food temptation.',
 'Clean', 'omnivore,vegetarian',
 '{"breakfast":{"time":"8:00 AM","name":"Clean Start","meal":"Overnight oats + berries + honey + chia seeds + milk","calories":480,"protein":22,"carbs":65,"fats":14},"lunch":{"time":"12:00 PM","name":"Clean Lunch","meal":"Grilled chicken or paneer + brown rice + steamed veggies","calories":620,"protein":45,"carbs":68,"fats":14},"snack":{"time":"4:00 PM","name":"Whole Food Snack","meal":"Apple + natural peanut butter + handful raw nuts","calories":320,"protein":10,"carbs":38,"fats":16},"dinner":{"time":"7:00 PM","name":"Clean Dinner","meal":"Baked fish or tofu + sweet potato + large salad","calories":480,"protein":40,"carbs":42,"fats":16}}');

-- ============================================================
-- SECTION 4 – MEAL RECOMMENDATIONS (detailed rows per plan)
-- ============================================================

-- Helper: get diet_id for each plan by name
SET @d_hpmg = (SELECT diet_id FROM diet_plans WHERE diet_name = 'High Protein Muscle Gain'    LIMIT 1);
SET @d_ms   = (SELECT diet_id FROM diet_plans WHERE diet_name LIKE 'Moderate Surplus%'         LIMIT 1);
SET @d_vb   = (SELECT diet_id FROM diet_plans WHERE diet_name = 'Vegetarian Bulk'             LIMIT 1);
SET @d_vmb  = (SELECT diet_id FROM diet_plans WHERE diet_name = 'Vegan Muscle Builder'        LIMIT 1);
SET @d_fllc = (SELECT diet_id FROM diet_plans WHERE diet_name = 'Fat Loss Low Calorie'        LIMIT 1);
SET @d_lt   = (SELECT diet_id FROM diet_plans WHERE diet_name = 'Lean Transformation'         LIMIT 1);
SET @d_stn  = (SELECT diet_id FROM diet_plans WHERE diet_name = 'Strength Training Nutrition' LIMIT 1);
SET @d_aed  = (SELECT diet_id FROM diet_plans WHERE diet_name = 'Athlete Endurance Diet'      LIMIT 1);
SET @d_mrd  = (SELECT diet_id FROM diet_plans WHERE diet_name = 'Mobility & Recovery Diet'    LIMIT 1);
SET @d_bm   = (SELECT diet_id FROM diet_plans WHERE diet_name = 'Balanced Maintenance'        LIMIT 1);
SET @d_cep  = (SELECT diet_id FROM diet_plans WHERE diet_name = 'Clean Eating Plan'           LIMIT 1);

INSERT IGNORE INTO `meal_recommendations`
  (diet_id, meal_type, meal_name, meal_time, description, calories, protein_grams, carbs_grams, fats_grams, recipe_notes, sort_order)
VALUES
-- High Protein Muscle Gain
(@d_hpmg,'breakfast',   'Power Breakfast',   '7:00 AM', 'High-protein start to fuel morning anabolism',                    620,38,72,18, 'Oats 80g, Whole milk 300ml, 4 boiled eggs, 1 banana',           1),
(@d_hpmg,'mid_morning', 'Mid-Morning Boost', '10:00 AM','Steady protein and slow carbs to bridge to lunch',                320,18,35,12, 'Greek yogurt 200g, 15 almonds, 1 apple',                        2),
(@d_hpmg,'lunch',       'Muscle Lunch',      '1:00 PM', 'Largest meal – carbs + protein for afternoon training fuel',      780,52,95,14, 'Rice 200g cooked, Dal 150g, Chicken breast 200g, Mixed veggies', 3),
(@d_hpmg,'pre_workout', 'Pre-Workout Fuel',  '4:00 PM', 'Fast carbs + protein 60-90 min before training session',          410,35,52, 8, 'Banana, Peanut butter 30g, Whey protein 30g',                   4),
(@d_hpmg,'dinner',      'Recovery Dinner',   '7:00 PM', 'Slower-digesting protein and complex carbs for overnight repair', 670,32,78,23, '3 whole wheat roti, Paneer curry 200g, Cucumber salad',          5),

-- Fat Loss Low Calorie
(@d_fllc,'breakfast', 'Light Protein Breakfast','8:00 AM','High protein, low calorie to start the day in a deficit',      320,28,30, 8, '2 boiled eggs, Oats 40g (small), Green tea',                    1),
(@d_fllc,'lunch',     'High Protein Lunch',     '12:00 PM','Lean protein + fibre to stay satiated through afternoon',     450,42,38,12, 'Grilled chicken 150g, Large salad, 1 whole wheat roti',          2),
(@d_fllc,'snack',     'Protein Snack',           '4:00 PM', 'High volume, low calorie to beat afternoon hunger',          220,12,24, 6, 'Boiled sprouts 100g, Sliced cucumber, Lemon juice, 10 almonds',  3),
(@d_fllc,'dinner',    'Light Dinner',            '7:00 PM', 'Lean protein and non-starchy vegetables to end the day',     350,35,20,14, 'Grilled fish 150g or Tofu 200g, Steamed broccoli, Salad',        4),

-- Athlete Endurance Diet
(@d_aed,'breakfast',   'Pre-Training Fuel',  '6:00 AM', 'Maximum carbohydrate loading before long endurance session',      680,22,105,16,'Oats 100g, Banana 2, Peanut butter 30g, Orange juice 250ml',    1),
(@d_aed,'mid_morning', 'Post-Training',      '9:00 AM', 'Immediate glycogen replenishment and protein for muscle repair',  420,32,62, 6, 'Whey protein 30g, Banana, 4 rice cakes',                        2),
(@d_aed,'lunch',       'Carb Refuel Lunch',  '12:00 PM','Large carbohydrate-rich meal to top up glycogen for next session',820,42,120,14,'Rice 250g cooked, Lentil soup 200ml, Chicken 150g, Mixed veggies',3),
(@d_aed,'snack',       'Energy Snack',       '4:00 PM', 'Quick-digesting carbs + electrolytes for energy maintenance',     320, 6,62, 8, '8 dates, 15 almonds, Coconut water 350ml',                      4),
(@d_aed,'dinner',      'Recovery Dinner',    '7:00 PM', 'Balanced recovery meal to repair and prepare for next session',   660,40,82,18,'Pasta 120g dry, Grilled chicken 150g, Tomato sauce, Green salad', 5),

-- Balanced Maintenance
(@d_bm,'breakfast','Balanced Breakfast','8:00 AM', 'Wholesome start with all macros represented',                         520,28,62,16,'Poha or upma 150g, 2 scrambled eggs, 1 orange, Tea or coffee',   1),
(@d_bm,'lunch',    'Complete Lunch',    '1:00 PM', 'Traditional balanced Indian meal covering all nutritional bases',      680,38,80,18,'2 roti, Dal 150g, 1 sabzi (mixed veg), Curd 100g, Salad',         2),
(@d_bm,'snack',    'Light Snack',       '4:00 PM', 'Nutrient-dense snack to prevent evening hunger',                      300,12,35,14,'Mixed nuts 30g + 1 seasonal fruit OR Greek yogurt + granola 40g', 3),
(@d_bm,'dinner',   'Light Dinner',      '7:00 PM', 'Digestible, lighter dinner to aid sleep quality',                     540,28,58,20,'Khichdi 200g OR Soup + 2 roti + sabzi',                          4),

-- Strength Training Nutrition
(@d_stn,'breakfast',   'Strength Breakfast', '7:00 AM','High-calorie, high-protein breakfast for heavy training days',     680,42,75,22,'4 whole eggs, Oats 80g, Full-fat milk 300ml, Banana',             1),
(@d_stn,'mid_morning', 'Snack',             '10:00 AM','Sustained energy bridge between breakfast and lunch',              420,22,48,16,'Peanut butter sandwich (2 slices whole wheat), Glass of milk',     2),
(@d_stn,'lunch',       'Power Lunch',       '1:00 PM','Large anabolic meal for afternoon strength session',                780,50,90,18,'Rice 200g, Rajma curry 200g or Chicken 200g, Vegetables, Curd',   3),
(@d_stn,'pre_workout', 'Pre-Lift Fuel',     '4:00 PM','Fast energy for maximum lifting performance',                       450,35,55,10,'4 rice cakes, Peanut butter 30g, Whey protein shake',             4),
(@d_stn,'dinner',      'Recovery Dinner',   '8:00 PM','Large post-workout recovery meal for overnight muscle repair',      720,45,82,22,'3 roti, Paneer or chicken curry 200g, Dal, Salad',                 5);

-- ============================================================
-- SECTION 5 – DIET FOOD ITEMS
-- ============================================================

INSERT IGNORE INTO `diet_food_items` (diet_id, category, food_name, serving_size, calories, notes) VALUES

-- High Protein Muscle Gain – Proteins
(@d_hpmg,'protein','Chicken Breast',      '150g',  248, 'Best lean protein – 46g protein per 150g'),
(@d_hpmg,'protein','Whole Eggs',          '1 egg',  77, '6g protein + healthy fats'),
(@d_hpmg,'protein','Paneer',              '100g',  265, 'Excellent vegetarian protein – 18g per 100g'),
(@d_hpmg,'protein','Greek Yogurt',        '200g',  120, 'High protein dairy – 17g per 200g'),
(@d_hpmg,'protein','Dal (Lentils)',        '150g cooked',165,'Complete protein when paired with rice'),
(@d_hpmg,'protein','Whey Protein',        '30g scoop',120,'25g fast-absorbing protein post-workout'),
(@d_hpmg,'protein','Tuna / Salmon',       '150g',  220,'Rich in omega-3 and protein'),
(@d_hpmg,'protein','Tofu',               '200g',  160,'Complete plant protein – 20g per 200g'),
(@d_hpmg,'protein','Soy Chunks',         '100g dry',345,'Cheapest high-protein food – 52g per 100g'),
(@d_hpmg,'protein','Milk (Full Fat)',     '300ml',  186,'Casein + whey combo – great before bed'),
-- High Protein Muscle Gain – Carbs
(@d_hpmg,'carbs','White Rice',            '200g cooked',260,'Primary post-workout carb'),
(@d_hpmg,'carbs','Oats',                 '80g dry', 300,'Slow carb for breakfast – keeps you full'),
(@d_hpmg,'carbs','Banana',               '1 medium', 90,'Fast carbs pre-workout'),
(@d_hpmg,'carbs','Sweet Potato',         '150g',    130,'Complex carbs rich in vitamins'),
(@d_hpmg,'carbs','Whole Wheat Roti',     '1 roti',  100,'~15g carbs per roti'),
(@d_hpmg,'carbs','Millets (Jowar/Bajra)','100g dry',340,'High-fibre complex carbs'),
(@d_hpmg,'carbs','Fruits',              'varies',80,'Eat 2-3 servings of seasonal fruits daily'),
-- High Protein Muscle Gain – Fats
(@d_hpmg,'fats','Almonds',              '30g (20 nuts)',174,'Healthy fats + vitamin E'),
(@d_hpmg,'fats','Peanut Butter',        '2 tbsp (30g)',188,'Good fats + some protein'),
(@d_hpmg,'fats','Ghee',                '1 tsp (5g)',   45,'Small amounts for Indian cooking'),
(@d_hpmg,'fats','Olive Oil',           '1 tbsp',      119,'Monounsaturated fats for cooking'),
(@d_hpmg,'fats','Walnuts',             '30g',         196,'Best omega-3 nut source'),

-- Fat Loss – Proteins
(@d_fllc,'protein','Chicken Breast (grilled)','150g', 165,'Lowest calorie, highest protein meat'),
(@d_fllc,'protein','Egg Whites',             '4 whites', 68,'Zero fat, 14g protein'),
(@d_fllc,'protein','Fish (any)',             '150g',  150,'Low calorie, filling protein'),
(@d_fllc,'protein','Greek Yogurt (0% fat)',  '200g',   99,'High protein, very low calorie'),
(@d_fllc,'protein','Boiled Sprouts',         '150g',  131,'High protein + fibre for satiety'),
-- Fat Loss – Carbs
(@d_fllc,'carbs','Oats (small portion)',      '40g dry', 150,'Slow carbs for sustained energy'),
(@d_fllc,'carbs','Salad Vegetables',         'unlimited', 30,'Broccoli, cucumber, lettuce – eat freely'),
(@d_fllc,'carbs','Low-sugar Fruits',         '1 serving',60,'Apple, berries, papaya, guava'),
-- Fat Loss – Fats
(@d_fllc,'fats','Almonds',                  '10 nuts',  87,'Small portion for healthy fats'),
(@d_fllc,'fats','Olive Oil',               '1 tsp',     40,'Minimum oil for cooking'),

-- Endurance – Carbs (primary focus)
(@d_aed,'carbs','White Rice',             '250g cooked',325,'Primary glycogen source'),
(@d_aed,'carbs','Banana',                '2 medium',   180,'Fast carbs pre and during training'),
(@d_aed,'carbs','Dates',                 '8 dates',    186,'Quick natural energy'),
(@d_aed,'carbs','Pasta (whole wheat)',   '120g dry',   410,'Sustained energy for long sessions'),
(@d_aed,'carbs','Rice Cakes',            '4 cakes',    140,'Easy-to-digest carbs during training'),
(@d_aed,'carbs','Coconut Water',         '350ml',       70,'Natural electrolytes during training'),
(@d_aed,'carbs','Orange Juice',         '250ml',       110,'Fast carbs + vitamin C'),
(@d_aed,'protein','Chicken Breast',     '150g',        165,'Lean protein for recovery'),
(@d_aed,'protein','Whey Protein',       '30g',         120,'Fast post-workout protein'),
(@d_aed,'fats','Almonds',              '15 nuts',       87,'Healthy fats + magnesium'),
(@d_aed,'supplements','Electrolyte Drink','during exercise',30,'Sodium, potassium, magnesium – replenish during long sessions'),

-- Balanced Maintenance
(@d_bm,'protein','Eggs',               '2 eggs',       154,'Versatile, complete protein'),
(@d_bm,'protein','Dal',               '150g cooked',   165,'Everyday Indian protein staple'),
(@d_bm,'protein','Chicken',           '100g cooked',   165,'3-4 times per week'),
(@d_bm,'protein','Paneer',           '100g',           265,'Good vegetarian protein'),
(@d_bm,'protein','Curd / Yogurt',    '150g',            94,'Probiotics + protein'),
(@d_bm,'carbs','Roti (whole wheat)', '2 rotis',         200,'~30g complex carbs'),
(@d_bm,'carbs','Rice',              '150g cooked',      195,'Easy-to-digest energy'),
(@d_bm,'carbs','Fruits',           '2 servings/day',   120,'Seasonal fruits for vitamins'),
(@d_bm,'fats','Nuts',              '30g mixed',         185,'Almonds + cashews + walnuts'),
(@d_bm,'fats','Ghee',             '1-2 tsp/day',         45,'Traditional healthy fat in moderation');

-- ============================================================
-- SECTION 6 – STORED PROCEDURES
-- ============================================================

DROP PROCEDURE IF EXISTS `generate_personalized_diet`;

DELIMITER //
CREATE PROCEDURE `generate_personalized_diet`(IN p_user_id INT)
BEGIN
  -- Variable declarations
  DECLARE v_weight        DECIMAL(5,2)  DEFAULT 70;
  DECLARE v_height        DECIMAL(5,2)  DEFAULT 170;
  DECLARE v_age           INT           DEFAULT 25;
  DECLARE v_gender        VARCHAR(10)   DEFAULT 'Male';
  DECLARE v_goal_id       INT           DEFAULT NULL;
  DECLARE v_goal_cat      VARCHAR(100)  DEFAULT NULL;
  DECLARE v_diet_type     VARCHAR(50)   DEFAULT 'omnivore';
  DECLARE v_wk_freq       INT           DEFAULT 3;
  DECLARE v_bmi           DECIMAL(5,2)  DEFAULT 22.0;
  DECLARE v_bmr           DECIMAL(8,2)  DEFAULT 1700;
  DECLARE v_tdee          DECIMAL(8,2)  DEFAULT 2200;
  DECLARE v_target_cal    INT           DEFAULT 2200;
  DECLARE v_protein_g     DECIMAL(5,1)  DEFAULT 150;
  DECLARE v_carbs_g       DECIMAL(5,1)  DEFAULT 200;
  DECLARE v_fats_g        DECIMAL(5,1)  DEFAULT 67;
  DECLARE v_hydration     DECIMAL(4,1)  DEFAULT 2.5;
  DECLARE v_best_diet_id  INT           DEFAULT NULL;
  DECLARE v_match_reason  TEXT          DEFAULT 'Matched to your fitness goal';

  -- 1. Fetch user profile
  SELECT
    COALESCE(weight, 70), COALESCE(height, 170),
    COALESCE(age, 25),    COALESCE(gender, 'Male'),
    COALESCE(workout_frequency, 3)
  INTO v_weight, v_height, v_age, v_gender, v_wk_freq
  FROM users WHERE user_id = p_user_id;

  -- 2. Get active goal
  SELECT ug.goal_id, COALESCE(g.category, g.goal_name)
  INTO v_goal_id, v_goal_cat
  FROM user_goals ug
  LEFT JOIN goals g ON g.goal_id = ug.goal_id
  WHERE ug.user_id = p_user_id AND ug.status = 'Active'
  ORDER BY ug.created_at DESC LIMIT 1;

  -- 3. Get diet type preference
  SELECT COALESCE(diet_type, 'omnivore')
  INTO v_diet_type
  FROM user_preferences WHERE user_id = p_user_id;

  -- 4. Calculate BMI
  IF v_height > 0 THEN
    SET v_bmi = v_weight / POWER(v_height / 100.0, 2);
  END IF;

  -- 5. Calculate BMR using Mifflin-St Jeor equation
  IF LOWER(v_gender) = 'male' THEN
    SET v_bmr = (10 * v_weight) + (6.25 * v_height) - (5 * v_age) + 5;
  ELSE
    SET v_bmr = (10 * v_weight) + (6.25 * v_height) - (5 * v_age) - 161;
  END IF;

  -- 6. Calculate TDEE (Total Daily Energy Expenditure)
  SET v_tdee = v_bmr * CASE
    WHEN v_wk_freq >= 6 THEN 1.725   -- Very active
    WHEN v_wk_freq >= 4 THEN 1.55    -- Moderately active
    WHEN v_wk_freq >= 2 THEN 1.375   -- Lightly active
    ELSE                     1.2     -- Sedentary
  END;

  -- 7. Set target calories based on goal
  SET v_target_cal = CASE
    WHEN LOWER(COALESCE(v_goal_cat,'')) LIKE '%weight_loss%'  THEN ROUND(v_tdee - 500)
    WHEN LOWER(COALESCE(v_goal_cat,'')) LIKE '%muscle%'       THEN ROUND(v_tdee + 300)
    WHEN LOWER(COALESCE(v_goal_cat,'')) LIKE '%strength%'     THEN ROUND(v_tdee + 200)
    WHEN LOWER(COALESCE(v_goal_cat,'')) LIKE '%endurance%'    THEN ROUND(v_tdee + 100)
    ELSE                                                            ROUND(v_tdee)
  END;

  -- Floor/cap at realistic values
  SET v_target_cal = GREATEST(1400, LEAST(4000, v_target_cal));

  -- 8. Calculate macros based on goal
  SET v_protein_g = CASE
    WHEN LOWER(COALESCE(v_goal_cat,'')) LIKE '%muscle%'      THEN ROUND(v_weight * 2.2, 1)
    WHEN LOWER(COALESCE(v_goal_cat,'')) LIKE '%weight_loss%' THEN ROUND(v_weight * 2.0, 1)
    WHEN LOWER(COALESCE(v_goal_cat,'')) LIKE '%strength%'    THEN ROUND(v_weight * 1.8, 1)
    ELSE                                                          ROUND(v_weight * 1.5, 1)
  END;

  SET v_fats_g   = ROUND(v_target_cal * 0.25 / 9, 1);
  SET v_carbs_g  = ROUND((v_target_cal - (v_protein_g * 4) - (v_fats_g * 9)) / 4, 1);
  IF v_carbs_g < 50 THEN SET v_carbs_g = 50; END IF;

  -- 9. Hydration (0.033L per kg + 0.15L per workout day per week)
  SET v_hydration = ROUND(v_weight * 0.033 + (v_wk_freq * 0.15), 1);
  SET v_hydration = GREATEST(2.0, LEAST(5.0, v_hydration));

  -- 10. Save to macro_targets
  INSERT INTO macro_targets
    (user_id, daily_calories, protein_grams, carbs_grams, fats_grams, hydration_liters, calculated_bmr, calculated_tdee)
  VALUES
    (p_user_id, v_target_cal, v_protein_g, v_carbs_g, v_fats_g, v_hydration, ROUND(v_bmr,2), ROUND(v_tdee,2))
  ON DUPLICATE KEY UPDATE
    daily_calories   = v_target_cal,
    protein_grams    = v_protein_g,
    carbs_grams      = v_carbs_g,
    fats_grams       = v_fats_g,
    hydration_liters = v_hydration,
    calculated_bmr   = ROUND(v_bmr,2),
    calculated_tdee  = ROUND(v_tdee,2),
    updated_at       = NOW();

  -- 11. Find best matching diet plan
  SELECT d.diet_id INTO v_best_diet_id
  FROM diet_plans d
  WHERE d.is_active = 1
    AND (
      d.goal_id = v_goal_id
      OR d.goal_id IS NULL
    )
    AND (
      v_diet_type IS NULL
      OR d.diet_type_support IS NULL
      OR FIND_IN_SET(LOWER(v_diet_type), LOWER(d.diet_type_support)) > 0
      OR d.diet_type_support LIKE CONCAT('%', v_diet_type, '%')
    )
  ORDER BY
    (d.goal_id = v_goal_id) DESC,
    ABS(d.daily_calories - v_target_cal) ASC
  LIMIT 1;

  -- Fallback: any plan with matching goal
  IF v_best_diet_id IS NULL THEN
    SELECT diet_id INTO v_best_diet_id
    FROM diet_plans WHERE goal_id = v_goal_id AND is_active = 1
    ORDER BY diet_id ASC LIMIT 1;
  END IF;

  -- Last resort: first active plan
  IF v_best_diet_id IS NULL THEN
    SELECT diet_id INTO v_best_diet_id
    FROM diet_plans WHERE is_active = 1 ORDER BY diet_id ASC LIMIT 1;
  END IF;

  -- 12. Build reason string
  SET v_match_reason = CONCAT(
    'Matched to your ', COALESCE(v_goal_cat, 'fitness'), ' goal. ',
    'BMI: ', ROUND(v_bmi,1), ' · ',
    'Target: ', v_target_cal, ' kcal/day · ',
    'Protein: ', ROUND(v_protein_g,0), 'g · ',
    'Carbs: ', ROUND(v_carbs_g,0), 'g · ',
    'Fats: ', ROUND(v_fats_g,0), 'g'
  );

  -- 13. Assign diet to user
  IF v_best_diet_id IS NOT NULL THEN
    INSERT INTO user_diet_recommendations
      (user_id, diet_id, status, match_score, reason, expires_at)
    VALUES
      (p_user_id, v_best_diet_id, 'active', 90, v_match_reason, DATE_ADD(NOW(), INTERVAL 30 DAY))
    ON DUPLICATE KEY UPDATE
      diet_id    = v_best_diet_id,
      status     = 'active',
      match_score = 90,
      reason     = v_match_reason,
      assigned_at = NOW(),
      expires_at  = DATE_ADD(NOW(), INTERVAL 30 DAY);
  END IF;

  -- 14. Return the computed targets
  SELECT
    v_target_cal    AS daily_calories,
    v_protein_g     AS protein_grams,
    v_carbs_g       AS carbs_grams,
    v_fats_g        AS fats_grams,
    v_hydration     AS hydration_liters,
    ROUND(v_bmi,1)  AS bmi,
    ROUND(v_bmr,0)  AS bmr,
    ROUND(v_tdee,0) AS tdee,
    v_best_diet_id  AS assigned_diet_id,
    v_match_reason  AS reason;
END //

-- ────────────────────────────────────────────────────────────
-- get_user_diet_plan – returns full plan + meals for a user
-- ────────────────────────────────────────────────────────────
DROP PROCEDURE IF EXISTS `get_user_diet_plan` //
CREATE PROCEDURE `get_user_diet_plan`(IN p_user_id INT)
BEGIN
  -- Return personalized macro targets
  SELECT
    mt.daily_calories, mt.protein_grams, mt.carbs_grams,
    mt.fats_grams, mt.hydration_liters, mt.calculated_bmr, mt.calculated_tdee
  FROM macro_targets mt
  WHERE mt.user_id = p_user_id;

  -- Return assigned diet plan with full details
  SELECT
    d.diet_id, d.diet_name, d.description, d.plan_type,
    d.daily_calories AS plan_calories,
    d.protein_grams  AS plan_protein,
    d.carbs_grams    AS plan_carbs,
    d.fats_grams     AS plan_fats,
    d.meal_count, d.hydration_liters AS plan_hydration,
    d.meal_timing, d.nutrition_notes, d.recommended_schedule,
    d.meal_plan,
    g.goal_name,
    udr.match_score, udr.reason, udr.assigned_at
  FROM user_diet_recommendations udr
  JOIN diet_plans d ON d.diet_id = udr.diet_id
  LEFT JOIN goals g ON g.goal_id = d.goal_id
  WHERE udr.user_id = p_user_id AND udr.status = 'active'
  ORDER BY udr.assigned_at DESC LIMIT 1;

  -- Return structured meals
  SELECT
    mr.meal_type, mr.meal_name, mr.meal_time,
    mr.description, mr.calories, mr.protein_grams,
    mr.carbs_grams, mr.fats_grams, mr.ingredients, mr.sequence_order
  FROM user_diet_recommendations udr
  JOIN meal_recommendations mr ON mr.diet_id = udr.diet_id
  WHERE udr.user_id = p_user_id AND udr.status = 'active'
  ORDER BY mr.sequence_order ASC;

  -- Return food items
  SELECT
    fi.category, fi.food_name, fi.serving_size,
    fi.calories_per_serving, fi.notes
  FROM user_diet_recommendations udr
  JOIN diet_food_items fi ON fi.diet_id = udr.diet_id
  WHERE udr.user_id = p_user_id AND udr.status = 'active'
  ORDER BY fi.category, fi.food_id;
END //

DELIMITER ;

-- ============================================================
-- SECTION 7 – TRIGGER: Auto-generate diet on goal assignment
-- ============================================================

DROP TRIGGER IF EXISTS `after_user_goal_insert`;

DELIMITER //
CREATE TRIGGER `after_user_goal_insert`
AFTER INSERT ON `user_goals`
FOR EACH ROW
BEGIN
  IF NEW.status = 'Active' THEN
    CALL generate_personalized_diet(NEW.user_id);
  END IF;
END //

DROP TRIGGER IF EXISTS `after_user_goal_update` //
CREATE TRIGGER `after_user_goal_update`
AFTER UPDATE ON `user_goals`
FOR EACH ROW
BEGIN
  IF NEW.status = 'Active' AND OLD.status != 'Active' THEN
    CALL generate_personalized_diet(NEW.user_id);
  END IF;
END //

DELIMITER ;

-- ============================================================
-- SECTION 8 – VERIFICATION QUERIES (run to confirm setup)
-- ============================================================

SELECT 'Diet Plans:'    AS check_item, COUNT(*) AS count FROM diet_plans            WHERE is_active = 1;
SELECT 'Meal Recs:'     AS check_item, COUNT(*) AS count FROM meal_recommendations;
SELECT 'Food Items:'    AS check_item, COUNT(*) AS count FROM diet_food_items;
SELECT 'Macro Targets:' AS check_item, COUNT(*) AS count FROM macro_targets;
SELECT 'User Diet Recs:'AS check_item, COUNT(*) AS count FROM user_diet_recommendations;
