-- ============================================================
-- CLUTCH - ADVANCED DBMS FEATURES
-- Stored Procedures, Triggers & Views
-- ============================================================

USE clutch_fitness;

-- ============================================================
-- STORED PROCEDURES
-- ============================================================

-- ============================================================
-- 1. PROCEDURE: Calculate BMI
-- ============================================================
DELIMITER $$

CREATE PROCEDURE calculate_bmi(IN p_user_id INT)
READS SQL DATA
BEGIN
  DECLARE v_height DECIMAL(5,2);
  DECLARE v_weight DECIMAL(5,2);

  SELECT height, weight INTO v_height, v_weight
  FROM users WHERE user_id = p_user_id;

  -- BMI is calculated as GENERATED ALWAYS AS, so just update weight to trigger recalculation
  IF v_height > 0 THEN
    SELECT ROUND(v_weight / POWER(v_height / 100, 2), 2) AS calculated_bmi;
  END IF;
END$$

DELIMITER ;

-- ============================================================
-- 2. PROCEDURE: Recommend Workouts (Core Logic)
-- ============================================================
DELIMITER $$

CREATE PROCEDURE recommend_workouts(
  IN p_user_id INT,
  IN p_limit INT DEFAULT 5
)
READS SQL DATA
BEGIN
  DECLARE v_user_goal_id INT;
  DECLARE v_user_fitness_level VARCHAR(20);
  DECLARE v_user_bmi DECIMAL(5,2);

  -- Get user info
  SELECT fitness_level, bmi INTO v_user_fitness_level, v_user_bmi
  FROM users WHERE user_id = p_user_id;

  -- Get user's primary goal
  SELECT goal_id INTO v_user_goal_id
  FROM user_goals
  WHERE user_id = p_user_id AND status = 'Active'
  LIMIT 1;

  -- Recommend workouts based on:
  -- 1. User's goal
  -- 2. User's fitness level
  -- 3. Workout frequency (not recently completed)
  -- 4. Compatibility score

  SELECT
    w.workout_id,
    w.workout_name,
    g.goal_name,
    w.difficulty,
    w.duration_minutes,
    w.estimated_calories,
    -- Calculate recommendation score
    (CASE
      WHEN w.goal_id = v_user_goal_id THEN 40
      ELSE 20
    END +
    CASE
      WHEN w.difficulty = v_user_fitness_level THEN 30
      WHEN (v_user_fitness_level = 'Advanced' AND w.difficulty = 'Intermediate') THEN 25
      WHEN (v_user_fitness_level = 'Intermediate' AND w.difficulty IN ('Beginner', 'Intermediate')) THEN 25
      ELSE 10
    END +
    CASE
      WHEN (SELECT COUNT(*) FROM workout_history
            WHERE user_id = p_user_id AND workout_id = w.workout_id
            AND completed_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)) = 0 THEN 20
      ELSE 5
    END +
    CASE
      WHEN v_user_bmi < 18.5 OR v_user_bmi > 30 THEN 10
      ELSE 5
    END) AS recommendation_score
  FROM workouts w
  JOIN goals g ON w.goal_id = g.goal_id
  WHERE w.is_active = TRUE
    AND (w.goal_id = v_user_goal_id OR w.goal_id IN (
      SELECT goal_id FROM goals WHERE category = (
        SELECT category FROM goals WHERE goal_id = v_user_goal_id
      )
    ))
  ORDER BY recommendation_score DESC, w.created_at DESC
  LIMIT p_limit;

END$$

DELIMITER ;

-- ============================================================
-- 3. PROCEDURE: Generate Personalized Diet Plan
-- ============================================================
DELIMITER $$

CREATE PROCEDURE generate_diet_plan(
  IN p_user_id INT
)
READS SQL DATA
BEGIN
  DECLARE v_user_goal_id INT;
  DECLARE v_user_weight DECIMAL(5,2);
  DECLARE v_user_bmi DECIMAL(5,2);
  DECLARE v_daily_calories INT;

  -- Get user info
  SELECT weight, bmi, goal_id INTO v_user_weight, v_user_bmi, v_user_goal_id
  FROM users u
  LEFT JOIN user_goals ug ON u.user_id = ug.user_id AND ug.status = 'Active'
  WHERE u.user_id = p_user_id;

  -- Calculate daily calories based on goal and BMI
  -- Using Harris-Benedict equation approximation
  SET v_daily_calories = CASE
    -- Weight loss: 300-500 calorie deficit
    WHEN v_user_bmi > 25 THEN FLOOR(v_user_weight * 24) - 400
    -- Muscle gain: 300-500 calorie surplus
    WHEN v_user_goal_id IN (2, 4) THEN FLOOR(v_user_weight * 30) + 300
    -- Maintenance
    ELSE FLOOR(v_user_weight * 27)
  END;

  -- Clamp between 1500-3500
  SET v_daily_calories = GREATEST(1500, LEAST(3500, v_daily_calories));

  -- Return recommended diet plan
  SELECT
    d.diet_id,
    d.diet_name,
    d.description,
    d.daily_calories,
    d.protein_grams,
    d.carbs_grams,
    d.fats_grams,
    (ABS(v_daily_calories - d.daily_calories) / v_daily_calories * 100) AS calorie_match_percentage
  FROM diet_plans d
  JOIN goals g ON d.goal_id = g.goal_id
  WHERE g.goal_id = v_user_goal_id
    AND d.is_active = TRUE
  ORDER BY ABS(v_daily_calories - d.daily_calories) ASC
  LIMIT 1;

END$$

DELIMITER ;

-- ============================================================
-- 4. PROCEDURE: Calculate Progress Summary
-- ============================================================
DELIMITER $$

CREATE PROCEDURE calculate_progress_summary(
  IN p_user_id INT,
  IN p_days INT DEFAULT 30
)
READS SQL DATA
BEGIN
  SELECT
    p.user_id,
    (SELECT name FROM users WHERE user_id = p_user_id) AS user_name,
    ROUND(AVG(p.weight), 2) AS avg_weight,
    (SELECT weight FROM progress WHERE user_id = p_user_id ORDER BY date_logged DESC LIMIT 1) AS current_weight,
    ROUND(MIN(p.weight), 2) AS min_weight,
    ROUND(MAX(p.weight), 2) AS max_weight,
    ROUND(SUM(p.calories_burned) / NULLIF(COUNT(*), 0), 0) AS avg_daily_calories,
    SUM(CASE WHEN p.workout_completed THEN 1 ELSE 0 END) AS workouts_completed,
    COUNT(*) AS total_days_logged,
    ROUND(SUM(p.water_intake_liters) / NULLIF(COUNT(*), 0), 2) AS avg_daily_water,
    ROUND(AVG(p.body_fat_percentage), 2) AS avg_body_fat,
    DATE(MIN(p.date_logged)) AS period_start,
    DATE(MAX(p.date_logged)) AS period_end
  FROM progress p
  WHERE p.user_id = p_user_id
    AND p.date_logged >= DATE_SUB(CURDATE(), INTERVAL p_days DAY)
  GROUP BY p.user_id;

END$$

DELIMITER ;

-- ============================================================
-- 5. PROCEDURE: Auto-Generate Recommendations
-- ============================================================
DELIMITER $$

CREATE PROCEDURE auto_generate_recommendations(IN p_user_id INT)
MODIFIES SQL DATA
BEGIN
  DECLARE v_recommendation_count INT DEFAULT 0;

  -- Delete old unviewed recommendations (older than 30 days)
  DELETE FROM recommendations
  WHERE user_id = p_user_id
    AND is_viewed = FALSE
    AND recommended_on < DATE_SUB(NOW(), INTERVAL 30 DAY);

  -- Count existing recommendations
  SELECT COUNT(*) INTO v_recommendation_count
  FROM recommendations
  WHERE user_id = p_user_id
    AND is_viewed = FALSE
    AND recommended_on >= DATE_SUB(NOW(), INTERVAL 7 DAY);

  -- Only generate if less than 3 active recommendations
  IF v_recommendation_count < 3 THEN
    -- Get top recommended workouts
    INSERT INTO recommendations (user_id, workout_id, recommendation_type, recommendation_score, reason)
    SELECT
      p_user_id,
      w.workout_id,
      'Workout',
      FLOOR(RAND() * 40 + 60) AS score,
      CONCAT('Recommended based on your ', g.goal_name, ' goal and fitness level')
    FROM (
      SELECT
        w.workout_id,
        g.goal_name,
        ROW_NUMBER() OVER (ORDER BY RAND()) AS rn
      FROM workouts w
      JOIN goals g ON w.goal_id = g.goal_id
      JOIN user_goals ug ON w.goal_id = ug.goal_id
      WHERE ug.user_id = p_user_id
        AND ug.status = 'Active'
        AND w.is_active = TRUE
        AND w.workout_id NOT IN (
          SELECT workout_id FROM recommendations
          WHERE user_id = p_user_id AND workout_id IS NOT NULL
        )
      LIMIT 2
    ) rec
    JOIN workouts w ON rec.workout_id = w.workout_id
    JOIN goals g ON w.goal_id = g.goal_id
    ON DUPLICATE KEY UPDATE is_viewed = FALSE;

    -- Get recommended diet plan
    INSERT INTO recommendations (user_id, diet_id, recommendation_type, recommendation_score, reason)
    SELECT
      p_user_id,
      d.diet_id,
      'Diet',
      FLOOR(RAND() * 40 + 60) AS score,
      CONCAT('Tailored diet plan for ', g.goal_name)
    FROM (
      SELECT DISTINCT d.diet_id, g.goal_name
      FROM diet_plans d
      JOIN goals g ON d.goal_id = g.goal_id
      JOIN user_goals ug ON d.goal_id = ug.goal_id
      WHERE ug.user_id = p_user_id
        AND ug.status = 'Active'
        AND d.is_active = TRUE
        AND d.diet_id NOT IN (
          SELECT diet_id FROM recommendations
          WHERE user_id = p_user_id AND diet_id IS NOT NULL
        )
      LIMIT 1
    ) rec
    JOIN diet_plans d ON rec.diet_id = d.diet_id
    JOIN goals g ON d.goal_id = g.goal_id
    ON DUPLICATE KEY UPDATE is_viewed = FALSE;
  END IF;

END$$

DELIMITER ;

-- ============================================================
-- 6. PROCEDURE: Get Workout Performance Analytics
-- ============================================================
DELIMITER $$

CREATE PROCEDURE get_workout_analytics(
  IN p_user_id INT,
  IN p_days INT DEFAULT 90
)
READS SQL DATA
BEGIN
  SELECT
    w.workout_id,
    w.workout_name,
    COUNT(*) AS total_times_completed,
    ROUND(AVG(wh.actual_duration_minutes), 1) AS avg_duration_minutes,
    MAX(wh.actual_duration_minutes) AS max_duration_minutes,
    MIN(wh.actual_duration_minutes) AS min_duration_minutes,
    ROUND(AVG(wh.actual_calories_burned), 0) AS avg_calories_burned,
    ROUND(AVG(CASE WHEN wh.rating IS NOT NULL THEN wh.rating ELSE 0 END), 2) AS avg_rating,
    SUM(CASE WHEN wh.status = 'Completed' THEN 1 ELSE 0 END) AS completed_count,
    SUM(CASE WHEN wh.status = 'Incomplete' THEN 1 ELSE 0 END) AS incomplete_count,
    ROUND(SUM(CASE WHEN wh.status = 'Completed' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS completion_rate,
    MAX(wh.completed_at) AS last_completed
  FROM workout_history wh
  JOIN workouts w ON wh.workout_id = w.workout_id
  WHERE wh.user_id = p_user_id
    AND wh.created_at >= DATE_SUB(NOW(), INTERVAL p_days DAY)
  GROUP BY w.workout_id, w.workout_name
  ORDER BY total_times_completed DESC, avg_rating DESC;

END$$

DELIMITER ;

-- ============================================================
-- 7. PROCEDURE: Get Top Exercises by Muscle Group
-- ============================================================
DELIMITER $$

CREATE PROCEDURE get_top_exercises_by_muscle(
  IN p_muscle_group VARCHAR(50)
)
READS SQL DATA
BEGIN
  SELECT
    e.exercise_id,
    e.exercise_name,
    e.muscle_group,
    e.body_part,
    e.difficulty,
    e.calories_burned_per_set,
    e.exercise_video_url,
    e.thumbnail_url,
    COUNT(DISTINCT we.workout_id) AS used_in_workouts,
    ROUND(AVG(CASE WHEN wh.rating IS NOT NULL THEN wh.rating ELSE 0 END), 2) AS avg_rating
  FROM exercises e
  LEFT JOIN workout_exercises we ON e.exercise_id = we.exercise_id
  LEFT JOIN workout_history wh ON we.workout_id = wh.workout_id
  WHERE e.muscle_group = p_muscle_group
    AND e.is_active = TRUE
  GROUP BY e.exercise_id
  ORDER BY avg_rating DESC, used_in_workouts DESC;

END$$

DELIMITER ;

-- ============================================================
-- TRIGGERS
-- ============================================================

-- ============================================================
-- 1. TRIGGER: Auto-update BMI after weight change
-- ============================================================
DELIMITER $$

CREATE TRIGGER trg_update_bmi_after_progress
AFTER INSERT ON progress
FOR EACH ROW
BEGIN
  -- BMI is auto-calculated, but we can log it separately if needed
  -- The GENERATED ALWAYS AS column will update automatically

  -- Optional: Update user's current weight in users table
  UPDATE users
  SET weight = NEW.weight,
      updated_at = NOW()
  WHERE user_id = NEW.user_id;
END$$

DELIMITER ;

-- ============================================================
-- 2. TRIGGER: Auto-generate recommendations after goal creation
-- ============================================================
DELIMITER $$

CREATE TRIGGER trg_auto_recommend_after_goal
AFTER INSERT ON user_goals
FOR EACH ROW
BEGIN
  -- Call the recommendation generation procedure
  CALL auto_generate_recommendations(NEW.user_id);
END$$

DELIMITER ;

-- ============================================================
-- 3. TRIGGER: Update workout status in history
-- ============================================================
DELIMITER $$

CREATE TRIGGER trg_update_workout_completion
AFTER UPDATE ON workout_history
FOR EACH ROW
BEGIN
  IF NEW.status = 'Completed' THEN
    UPDATE users
    SET updated_at = NOW()
    WHERE user_id = NEW.user_id;
  END IF;
END$$

DELIMITER ;

-- ============================================================
-- 4. TRIGGER: Auto-expire old recommendations
-- ============================================================
DELIMITER $$

CREATE TRIGGER trg_set_recommendation_expiry
BEFORE INSERT ON recommendations
FOR EACH ROW
BEGIN
  IF NEW.expires_at IS NULL THEN
    SET NEW.expires_at = DATE_ADD(NOW(), INTERVAL 30 DAY);
  END IF;
END$$

DELIMITER ;

-- ============================================================
-- 5. TRIGGER: Prevent duplicate active goals per user
-- ============================================================
DELIMITER $$

CREATE TRIGGER trg_prevent_duplicate_goals
BEFORE INSERT ON user_goals
FOR EACH ROW
BEGIN
  DECLARE v_count INT;

  SELECT COUNT(*) INTO v_count
  FROM user_goals
  WHERE user_id = NEW.user_id
    AND goal_id = NEW.goal_id
    AND status = 'Active';

  IF v_count > 0 THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'User already has this goal active';
  END IF;
END$$

DELIMITER ;

-- ============================================================
-- VIEWS
-- ============================================================

-- ============================================================
-- 1. VIEW: Active Users Summary
-- ============================================================
CREATE OR REPLACE VIEW v_active_users AS
SELECT
  u.user_id,
  u.name,
  u.email,
  u.age,
  u.fitness_level,
  u.weight,
  u.bmi,
  COUNT(DISTINCT ug.goal_id) AS active_goals_count,
  COUNT(DISTINCT wh.workout_id) AS workouts_completed,
  DATE(MAX(wh.completed_at)) AS last_workout_date,
  u.created_at
FROM users u
LEFT JOIN user_goals ug ON u.user_id = ug.user_id AND ug.status = 'Active'
LEFT JOIN workout_history wh ON u.user_id = wh.user_id AND wh.status = 'Completed'
WHERE u.is_active = TRUE
GROUP BY u.user_id;

-- ============================================================
-- 2. VIEW: Top Workouts by Rating
-- ============================================================
CREATE OR REPLACE VIEW v_top_workouts AS
SELECT
  w.workout_id,
  w.workout_name,
  g.goal_name,
  w.difficulty,
  w.duration_minutes,
  w.estimated_calories,
  COUNT(DISTINCT wh.user_id) AS total_users,
  SUM(CASE WHEN wh.status = 'Completed' THEN 1 ELSE 0 END) AS completed_count,
  ROUND(AVG(CASE WHEN wh.rating IS NOT NULL THEN wh.rating ELSE 0 END), 2) AS avg_rating,
  COUNT(DISTINCT we.exercise_id) AS exercise_count
FROM workouts w
JOIN goals g ON w.goal_id = g.goal_id
LEFT JOIN workout_history wh ON w.workout_id = wh.workout_id
LEFT JOIN workout_exercises we ON w.workout_id = we.workout_id
WHERE w.is_active = TRUE
GROUP BY w.workout_id
HAVING COUNT(DISTINCT wh.user_id) > 0;

-- ============================================================
-- 3. VIEW: Calorie Analytics Summary
-- ============================================================
CREATE OR REPLACE VIEW v_calorie_analytics AS
SELECT
  p.user_id,
  u.name,
  u.weight,
  DATE(p.date_logged) AS log_date,
  p.calories_burned,
  SUM(p.calories_burned) OVER (
    PARTITION BY p.user_id
    ORDER BY DATE(p.date_logged)
    ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
  ) AS weekly_calories,
  AVG(p.calories_burned) OVER (
    PARTITION BY p.user_id
    ORDER BY DATE(p.date_logged)
    ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
  ) AS monthly_avg_calories,
  RANK() OVER (
    PARTITION BY p.user_id
    ORDER BY p.calories_burned DESC
  ) AS calorie_burn_rank
FROM progress p
JOIN users u ON p.user_id = u.user_id
ORDER BY p.user_id, p.date_logged DESC;

-- ============================================================
-- 4. VIEW: User Progress Summary
-- ============================================================
CREATE OR REPLACE VIEW v_user_progress_summary AS
SELECT
  u.user_id,
  u.name,
  u.fitness_level,
  u.bmi,
  (SELECT weight FROM progress WHERE user_id = u.user_id ORDER BY date_logged DESC LIMIT 1) AS current_weight,
  (SELECT weight FROM progress WHERE user_id = u.user_id ORDER BY date_logged ASC LIMIT 1) AS starting_weight,
  ROUND((SELECT weight FROM progress WHERE user_id = u.user_id ORDER BY date_logged DESC LIMIT 1) -
        (SELECT weight FROM progress WHERE user_id = u.user_id ORDER BY date_logged ASC LIMIT 1), 2) AS weight_change,
  (SELECT COUNT(*) FROM workout_history WHERE user_id = u.user_id AND status = 'Completed') AS total_workouts,
  (SELECT COUNT(*) FROM workout_history WHERE user_id = u.user_id AND completed_at >= DATE_SUB(NOW(), INTERVAL 30 DAY) AND status = 'Completed') AS workouts_last_30_days,
  (SELECT COUNT(*) FROM progress WHERE user_id = u.user_id AND date_logged >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) AS progress_logs_last_30_days,
  (SELECT AVG(rating) FROM workout_history WHERE user_id = u.user_id AND rating IS NOT NULL) AS avg_workout_rating,
  u.updated_at AS last_updated
FROM users u
WHERE u.is_active = TRUE;

-- ============================================================
-- 5. VIEW: Recommended Workouts Pending
-- ============================================================
CREATE OR REPLACE VIEW v_pending_recommendations AS
SELECT
  r.recommendation_id,
  u.user_id,
  u.name AS user_name,
  r.recommendation_type,
  COALESCE(w.workout_name, d.diet_name) AS item_name,
  COALESCE(w.difficulty, 'N/A') AS difficulty,
  r.recommendation_score,
  r.reason,
  r.is_accepted,
  r.recommended_on,
  DATEDIFF(r.expires_at, NOW()) AS days_until_expiry
FROM recommendations r
JOIN users u ON r.user_id = u.user_id
LEFT JOIN workouts w ON r.workout_id = w.workout_id
LEFT JOIN diet_plans d ON r.diet_id = d.diet_id
WHERE r.is_viewed = FALSE
  AND r.expires_at > NOW()
ORDER BY r.recommendation_score DESC, r.recommended_on DESC;

-- ============================================================
-- 6. VIEW: Exercise Performance Tracking
-- ============================================================
CREATE OR REPLACE VIEW v_exercise_performance AS
SELECT
  e.exercise_id,
  e.exercise_name,
  e.muscle_group,
  e.difficulty,
  e.calories_burned_per_set,
  COUNT(DISTINCT we.workout_id) AS used_in_workouts,
  COUNT(DISTINCT wh.user_id) AS users_who_done_exercise,
  ROUND(AVG(wh.actual_duration_minutes), 1) AS avg_duration_minutes,
  ROUND(AVG(CASE WHEN wh.rating IS NOT NULL THEN wh.rating ELSE 0 END), 2) AS avg_user_rating,
  SUM(CASE WHEN wh.status = 'Completed' THEN 1 ELSE 0 END) AS total_completions
FROM exercises e
LEFT JOIN workout_exercises we ON e.exercise_id = we.exercise_id
LEFT JOIN workout_history wh ON we.workout_id = wh.workout_id
WHERE e.is_active = TRUE
GROUP BY e.exercise_id;

-- ============================================================
-- 7. VIEW: Fitness Goals Progress
-- ============================================================
CREATE OR REPLACE VIEW v_goals_progress AS
SELECT
  ug.user_goal_id,
  u.user_id,
  u.name AS user_name,
  g.goal_name,
  g.category,
  ug.target_weight,
  u.weight AS current_weight,
  ROUND(ug.target_weight - u.weight, 2) AS weight_to_lose_gain,
  ug.start_date,
  DATEDIFF(CURDATE(), ug.start_date) AS days_elapsed,
  ug.status,
  COUNT(DISTINCT wh.workout_id) AS workouts_completed,
  ROUND(AVG(p.weight), 2) AS avg_weight_period
FROM user_goals ug
JOIN users u ON ug.user_id = u.user_id
JOIN goals g ON ug.goal_id = g.goal_id
LEFT JOIN workout_history wh ON u.user_id = wh.user_id
  AND wh.completed_at >= ug.start_date
LEFT JOIN progress p ON u.user_id = p.user_id
  AND p.date_logged >= ug.start_date
WHERE ug.status IN ('Active', 'Completed')
GROUP BY ug.user_goal_id;

-- ============================================================
-- 8. VIEW: User Fitness Level Distribution
-- ============================================================
CREATE OR REPLACE VIEW v_fitness_distribution AS
SELECT
  u.fitness_level,
  COUNT(*) AS user_count,
  ROUND(COUNT(*) / (SELECT COUNT(*) FROM users WHERE is_active = TRUE) * 100, 2) AS percentage,
  ROUND(AVG(u.bmi), 2) AS avg_bmi,
  ROUND(AVG(u.weight), 2) AS avg_weight,
  AVG(YEAR(CURDATE()) - YEAR(u.created_at)) AS avg_days_as_member
FROM users u
WHERE u.is_active = TRUE
GROUP BY u.fitness_level
ORDER BY user_count DESC;

-- ============================================================
-- 9. VIEW: Workout Completion Rate by Goal
-- ============================================================
CREATE OR REPLACE VIEW v_completion_rate_by_goal AS
SELECT
  g.goal_id,
  g.goal_name,
  g.category,
  COUNT(DISTINCT ug.user_id) AS users_with_goal,
  COUNT(DISTINCT wh.workout_id) AS total_workouts_assigned,
  COUNT(DISTINCT CASE WHEN wh.status = 'Completed' THEN wh.history_id END) AS completed_workouts,
  ROUND(
    COUNT(DISTINCT CASE WHEN wh.status = 'Completed' THEN wh.history_id END) /
    NULLIF(COUNT(DISTINCT wh.history_id), 0) * 100,
    2
  ) AS completion_rate
FROM goals g
LEFT JOIN user_goals ug ON g.goal_id = ug.goal_id AND ug.status = 'Active'
LEFT JOIN workouts w ON g.goal_id = w.goal_id
LEFT JOIN workout_history wh ON w.workout_id = wh.workout_id
GROUP BY g.goal_id;

-- ============================================================
-- 10. VIEW: BMI Category Distribution
-- ============================================================
CREATE OR REPLACE VIEW v_bmi_distribution AS
SELECT
  CASE
    WHEN u.bmi < 18.5 THEN 'Underweight'
    WHEN u.bmi BETWEEN 18.5 AND 24.9 THEN 'Normal Weight'
    WHEN u.bmi BETWEEN 25 AND 29.9 THEN 'Overweight'
    WHEN u.bmi >= 30 THEN 'Obese'
  END AS bmi_category,
  COUNT(*) AS user_count,
  ROUND(COUNT(*) / (SELECT COUNT(*) FROM users WHERE is_active = TRUE) * 100, 2) AS percentage,
  ROUND(AVG(u.age), 1) AS avg_age,
  COUNT(DISTINCT ug.goal_id) AS total_active_goals
FROM users u
LEFT JOIN user_goals ug ON u.user_id = ug.user_id AND ug.status = 'Active'
WHERE u.is_active = TRUE
GROUP BY bmi_category
ORDER BY user_count DESC;

COMMIT;
