-- ============================================================
-- CLUTCH - ADVANCED ANALYTICS QUERIES
-- Complex SQL for Reporting & Analytics
-- ============================================================

USE clutch_fitness;

-- ============================================================
-- QUERY 1: User Progress Over Time (30-day, 90-day, 1-year)
-- ============================================================
SELECT
  p.user_id,
  u.name,
  u.fitness_level,
  -- 30-day metrics
  (SELECT COUNT(*) FROM progress WHERE user_id = p.user_id
   AND date_logged >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) AS days_logged_30d,
  (SELECT ROUND(AVG(weight), 2) FROM progress WHERE user_id = p.user_id
   AND date_logged >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) AS avg_weight_30d,
  (SELECT ROUND(SUM(calories_burned), 0) FROM progress WHERE user_id = p.user_id
   AND date_logged >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) AS total_calories_30d,
  -- 90-day metrics
  (SELECT ROUND(AVG(weight), 2) FROM progress WHERE user_id = p.user_id
   AND date_logged >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)) AS avg_weight_90d,
  (SELECT ROUND(SUM(calories_burned), 0) FROM progress WHERE user_id = p.user_id
   AND date_logged >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)) AS total_calories_90d,
  -- All-time metrics
  (SELECT ROUND(AVG(weight), 2) FROM progress WHERE user_id = p.user_id) AS avg_weight_lifetime,
  (SELECT ROUND(SUM(calories_burned), 0) FROM progress WHERE user_id = p.user_id) AS total_calories_lifetime,
  -- Weight trend
  (SELECT weight FROM progress WHERE user_id = p.user_id ORDER BY date_logged DESC LIMIT 1) -
  (SELECT weight FROM progress WHERE user_id = p.user_id ORDER BY date_logged ASC LIMIT 1) AS total_weight_change
FROM progress p
JOIN users u ON p.user_id = u.user_id
GROUP BY p.user_id
ORDER BY days_logged_30d DESC;

-- ============================================================
-- QUERY 2: Most Popular Workouts with Engagement Metrics
-- ============================================================
SELECT
  w.workout_id,
  w.workout_name,
  g.goal_name,
  g.category,
  w.difficulty,
  w.estimated_calories,
  -- Engagement metrics
  COUNT(DISTINCT wh.user_id) AS unique_users,
  COUNT(DISTINCT wh.history_id) AS total_attempts,
  SUM(CASE WHEN wh.status = 'Completed' THEN 1 ELSE 0 END) AS completed_count,
  SUM(CASE WHEN wh.status = 'Incomplete' THEN 1 ELSE 0 END) AS incomplete_count,
  SUM(CASE WHEN wh.status = 'Skipped' THEN 1 ELSE 0 END) AS skipped_count,
  ROUND(SUM(CASE WHEN wh.status = 'Completed' THEN 1 ELSE 0 END) /
    NULLIF(COUNT(DISTINCT wh.history_id), 0) * 100, 2) AS completion_rate,
  -- Performance metrics
  ROUND(AVG(wh.actual_duration_minutes), 1) AS avg_actual_duration,
  ROUND(AVG(wh.actual_calories_burned), 0) AS avg_actual_calories,
  ROUND(AVG(CASE WHEN wh.rating IS NOT NULL THEN wh.rating ELSE NULL END), 2) AS avg_rating,
  COUNT(DISTINCT we.exercise_id) AS exercise_count,
  -- Trending
  SUM(CASE WHEN wh.completed_at >= DATE_SUB(NOW(), INTERVAL 7 DAY) THEN 1 ELSE 0 END) AS completed_last_7d,
  SUM(CASE WHEN wh.completed_at >= DATE_SUB(NOW(), INTERVAL 30 DAY) THEN 1 ELSE 0 END) AS completed_last_30d
FROM workouts w
JOIN goals g ON w.goal_id = g.goal_id
LEFT JOIN workout_history wh ON w.workout_id = wh.workout_id
LEFT JOIN workout_exercises we ON w.workout_id = we.workout_id
WHERE w.is_active = TRUE
GROUP BY w.workout_id
HAVING COUNT(DISTINCT wh.user_id) > 0
ORDER BY completion_rate DESC, unique_users DESC;

-- ============================================================
-- QUERY 3: Exercise Performance & Usage Analysis
-- ============================================================
SELECT
  e.exercise_id,
  e.exercise_name,
  e.muscle_group,
  e.difficulty,
  -- Usage metrics
  COUNT(DISTINCT we.workout_id) AS in_how_many_workouts,
  COUNT(DISTINCT wh.user_id) AS users_who_completed,
  COUNT(DISTINCT wh.history_id) AS total_completions,
  -- Performance feedback
  ROUND(AVG(CASE WHEN wh.rating IS NOT NULL THEN wh.rating ELSE NULL END), 2) AS avg_difficulty_rating,
  -- Calorie burn analysis
  ROUND(AVG(wh.actual_duration_minutes), 1) AS avg_duration_performed,
  ROUND(e.calories_burned_per_set * 3, 2) AS estimated_calories_3sets,
  -- Trending
  SUM(CASE WHEN wh.completed_at >= DATE_SUB(NOW(), INTERVAL 7 DAY) THEN 1 ELSE 0 END) AS used_last_7_days,
  -- Difficulty distribution
  SUM(CASE WHEN wh.difficulty_felt = 'Easy' THEN 1 ELSE 0 END) AS felt_easy_count,
  SUM(CASE WHEN wh.difficulty_felt = 'Moderate' THEN 1 ELSE 0 END) AS felt_moderate_count,
  SUM(CASE WHEN wh.difficulty_felt = 'Hard' THEN 1 ELSE 0 END) AS felt_hard_count
FROM exercises e
LEFT JOIN workout_exercises we ON e.exercise_id = we.exercise_id
LEFT JOIN workout_history wh ON we.workout_id = wh.workout_id AND wh.status = 'Completed'
WHERE e.is_active = TRUE
GROUP BY e.exercise_id
ORDER BY total_completions DESC, users_who_completed DESC;

-- ============================================================
-- QUERY 4: User Segmentation by Progress & Engagement
-- ============================================================
SELECT
  u.user_id,
  u.name,
  u.fitness_level,
  u.bmi,
  -- Engagement tier
  CASE
    WHEN (SELECT COUNT(*) FROM workout_history WHERE user_id = u.user_id
          AND completed_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)) >= 3 THEN 'Very Active'
    WHEN (SELECT COUNT(*) FROM workout_history WHERE user_id = u.user_id
          AND completed_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)) >= 1 THEN 'Active'
    WHEN (SELECT COUNT(*) FROM workout_history WHERE user_id = u.user_id
          AND completed_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)) > 0 THEN 'Moderately Active'
    ELSE 'Inactive'
  END AS engagement_tier,
  -- Progress tracking
  ROUND((SELECT weight FROM progress WHERE user_id = u.user_id ORDER BY date_logged DESC LIMIT 1) -
        (SELECT weight FROM progress WHERE user_id = u.user_id ORDER BY date_logged ASC LIMIT 1), 2) AS total_weight_change,
  (SELECT COUNT(*) FROM workout_history WHERE user_id = u.user_id AND status = 'Completed') AS total_workouts,
  (SELECT COUNT(*) FROM progress WHERE user_id = u.user_id) AS progress_logs,
  -- Goal status
  (SELECT COUNT(*) FROM user_goals WHERE user_id = u.user_id AND status = 'Active') AS active_goals,
  (SELECT COUNT(*) FROM user_goals WHERE user_id = u.user_id AND status = 'Completed') AS completed_goals,
  -- Retention
  DATEDIFF(CURDATE(), DATE(u.created_at)) AS days_member,
  DATE(MAX(wh.completed_at)) AS last_workout
FROM users u
LEFT JOIN workout_history wh ON u.user_id = wh.user_id
WHERE u.is_active = TRUE
GROUP BY u.user_id
ORDER BY engagement_tier DESC, days_member DESC;

-- ============================================================
-- QUERY 5: Recommendation Performance & Acceptance Rate
-- ============================================================
SELECT
  r.recommendation_type,
  COALESCE(w.goal_id, d.goal_id) AS goal_id,
  COALESCE(g1.goal_name, g2.goal_name) AS goal_name,
  -- Recommendation stats
  COUNT(DISTINCT r.recommendation_id) AS total_recommendations,
  SUM(CASE WHEN r.is_viewed THEN 1 ELSE 0 END) AS viewed_count,
  SUM(CASE WHEN r.is_accepted THEN 1 ELSE 0 END) AS accepted_count,
  ROUND(SUM(CASE WHEN r.is_viewed THEN 1 ELSE 0 END) /
    NULLIF(COUNT(*), 0) * 100, 2) AS view_rate,
  ROUND(SUM(CASE WHEN r.is_accepted THEN 1 ELSE 0 END) /
    NULLIF(COUNT(*), 0) * 100, 2) AS acceptance_rate,
  -- Quality metrics
  ROUND(AVG(r.recommendation_score), 2) AS avg_recommendation_score,
  MIN(r.recommendation_score) AS min_score,
  MAX(r.recommendation_score) AS max_score,
  -- Performance
  ROUND(AVG(CASE WHEN r.is_accepted THEN r.recommendation_score ELSE NULL END), 2) AS avg_score_accepted
FROM recommendations r
LEFT JOIN workouts w ON r.workout_id = w.workout_id
LEFT JOIN diet_plans d ON r.diet_id = d.diet_id
LEFT JOIN goals g1 ON w.goal_id = g1.goal_id
LEFT JOIN goals g2 ON d.goal_id = g2.goal_id
WHERE r.recommended_on >= DATE_SUB(NOW(), INTERVAL 90 DAY)
GROUP BY r.recommendation_type, COALESCE(w.goal_id, d.goal_id)
ORDER BY total_recommendations DESC;

-- ============================================================
-- QUERY 6: Goal Achievement Analysis
-- ============================================================
SELECT
  g.goal_id,
  g.goal_name,
  g.category,
  -- Participation
  COUNT(DISTINCT ug.user_id) AS users_pursuing,
  SUM(CASE WHEN ug.status = 'Active' THEN 1 ELSE 0 END) AS currently_active,
  SUM(CASE WHEN ug.status = 'Completed' THEN 1 ELSE 0 END) AS completed,
  SUM(CASE WHEN ug.status = 'Abandoned' THEN 1 ELSE 0 END) AS abandoned,
  -- Success rate
  ROUND(SUM(CASE WHEN ug.status = 'Completed' THEN 1 ELSE 0 END) /
    NULLIF(COUNT(*), 0) * 100, 2) AS completion_rate,
  -- Workout engagement
  COUNT(DISTINCT w.workout_id) AS associated_workouts,
  SUM(CASE WHEN wh.status = 'Completed' THEN 1 ELSE 0 END) AS total_goal_workouts_completed,
  -- Average duration
  DATEDIFF(AVG(CASE WHEN ug.status IN ('Completed', 'Abandoned')
    THEN DATEDIFF(CURDATE(), ug.start_date)
    ELSE DATEDIFF(CURDATE(), ug.start_date) END), 0) AS avg_days_to_complete,
  -- Time to completion
  ROUND(AVG(CASE WHEN ug.status = 'Completed'
    THEN DATEDIFF(CURDATE(), ug.start_date) ELSE NULL END), 1) AS avg_days_completed
FROM goals g
LEFT JOIN user_goals ug ON g.goal_id = ug.goal_id
LEFT JOIN workouts w ON g.goal_id = w.goal_id
LEFT JOIN workout_history wh ON w.workout_id = wh.workout_id AND wh.status = 'Completed'
GROUP BY g.goal_id
ORDER BY users_pursuing DESC;

-- ============================================================
-- QUERY 7: Diet Plan Effectiveness Ranking
-- ============================================================
SELECT
  d.diet_id,
  d.diet_name,
  d.daily_calories,
  CONCAT(d.protein_grams, 'g P / ', d.carbs_grams, 'g C / ', d.fats_grams, 'g F') AS macro_ratio,
  -- Usage stats
  COUNT(DISTINCT r.user_id) AS users_recommended_to,
  SUM(CASE WHEN r.is_accepted THEN 1 ELSE 0 END) AS times_accepted,
  ROUND(SUM(CASE WHEN r.is_accepted THEN 1 ELSE 0 END) /
    NULLIF(COUNT(DISTINCT r.user_id), 0) * 100, 2) AS acceptance_rate,
  -- Recommendation quality
  ROUND(AVG(r.recommendation_score), 2) AS avg_recommendation_score,
  -- Users who followed it
  COUNT(DISTINCT CASE WHEN r.is_accepted THEN r.user_id END) AS followers,
  -- Goal alignment
  g.goal_name AS primary_goal,
  -- Time trending
  SUM(CASE WHEN r.recommended_on >= DATE_SUB(NOW(), INTERVAL 30 DAY) THEN 1 ELSE 0 END) AS recommended_last_30d
FROM diet_plans d
LEFT JOIN goals g ON d.goal_id = g.goal_id
LEFT JOIN recommendations r ON d.diet_id = r.diet_id
WHERE d.is_active = TRUE
GROUP BY d.diet_id
ORDER BY followers DESC, acceptance_rate DESC;

-- ============================================================
-- QUERY 8: Top Performers Leaderboard (Last 30 Days)
-- ============================================================
SELECT
  u.user_id,
  u.name,
  u.fitness_level,
  -- Workout metrics
  COUNT(DISTINCT wh.history_id) AS total_workouts,
  SUM(CASE WHEN wh.status = 'Completed' THEN 1 ELSE 0 END) AS completed_workouts,
  ROUND(SUM(wh.actual_calories_burned), 0) AS total_calories_burned,
  ROUND(AVG(wh.actual_calories_burned), 0) AS avg_calories_per_workout,
  -- Rating
  ROUND(AVG(CASE WHEN wh.rating IS NOT NULL THEN wh.rating ELSE NULL END), 2) AS avg_workout_rating,
  -- Consistency
  COUNT(DISTINCT DATE(wh.completed_at)) AS days_worked_out,
  -- Points calculation (for leaderboard)
  (COUNT(DISTINCT wh.history_id) * 10 +
   SUM(CASE WHEN wh.status = 'Completed' THEN 5 ELSE 0 END) +
   ROUND(AVG(CASE WHEN wh.rating IS NOT NULL THEN wh.rating ELSE 0 END), 0) * 20) AS total_points,
  ROW_NUMBER() OVER (ORDER BY
    (COUNT(DISTINCT wh.history_id) * 10 +
     SUM(CASE WHEN wh.status = 'Completed' THEN 5 ELSE 0 END) +
     ROUND(AVG(CASE WHEN wh.rating IS NOT NULL THEN wh.rating ELSE 0 END), 0) * 20) DESC
  ) AS leaderboard_rank
FROM users u
LEFT JOIN workout_history wh ON u.user_id = wh.user_id
  AND wh.completed_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
WHERE u.is_active = TRUE
GROUP BY u.user_id
HAVING total_workouts > 0
ORDER BY total_points DESC
LIMIT 50;

-- ============================================================
-- QUERY 9: BMI & Health Category Progression
-- ============================================================
SELECT
  u.user_id,
  u.name,
  u.age,
  u.fitness_level,
  -- Current status
  u.bmi AS current_bmi,
  CASE
    WHEN u.bmi < 18.5 THEN 'Underweight'
    WHEN u.bmi BETWEEN 18.5 AND 24.9 THEN 'Normal'
    WHEN u.bmi BETWEEN 25 AND 29.9 THEN 'Overweight'
    ELSE 'Obese'
  END AS bmi_category,
  -- Historical tracking
  (SELECT weight FROM progress WHERE user_id = u.user_id ORDER BY date_logged DESC LIMIT 1) AS current_weight,
  (SELECT weight FROM progress WHERE user_id = u.user_id ORDER BY date_logged ASC LIMIT 1) AS starting_weight,
  ROUND((SELECT weight FROM progress WHERE user_id = u.user_id ORDER BY date_logged DESC LIMIT 1) -
        (SELECT weight FROM progress WHERE user_id = u.user_id ORDER BY date_logged ASC LIMIT 1), 2) AS weight_change,
  -- Progress rate
  ROUND(
    ((SELECT weight FROM progress WHERE user_id = u.user_id ORDER BY date_logged DESC LIMIT 1) -
     (SELECT weight FROM progress WHERE user_id = u.user_id ORDER BY date_logged ASC LIMIT 1)) /
    NULLIF(DATEDIFF((SELECT date_logged FROM progress WHERE user_id = u.user_id ORDER BY date_logged DESC LIMIT 1),
                     (SELECT date_logged FROM progress WHERE user_id = u.user_id ORDER BY date_logged ASC LIMIT 1)), 0),
    3
  ) AS avg_weekly_change,
  -- Goal alignment
  (SELECT goal_name FROM user_goals ug JOIN goals g ON ug.goal_id = g.goal_id
   WHERE ug.user_id = u.user_id AND ug.status = 'Active' LIMIT 1) AS active_goal
FROM users u
WHERE u.is_active = TRUE
  AND u.user_id IN (SELECT DISTINCT user_id FROM progress)
ORDER BY CASE
  WHEN u.bmi >= 30 THEN 1
  WHEN u.bmi >= 25 THEN 2
  ELSE 3
END ASC;

-- ============================================================
-- QUERY 10: Muscle Group Training Distribution
-- ============================================================
SELECT
  e.muscle_group,
  COUNT(DISTINCT e.exercise_id) AS exercises_available,
  COUNT(DISTINCT we.workout_id) AS workouts_featuring,
  COUNT(DISTINCT wh.user_id) AS users_trained,
  SUM(CASE WHEN wh.status = 'Completed' THEN 1 ELSE 0 END) AS total_sessions,
  ROUND(AVG(CASE WHEN wh.rating IS NOT NULL THEN wh.rating ELSE NULL END), 2) AS avg_satisfaction,
  -- Difficulty distribution
  SUM(CASE WHEN e.difficulty = 'Beginner' THEN 1 ELSE 0 END) AS beginner_count,
  SUM(CASE WHEN e.difficulty = 'Intermediate' THEN 1 ELSE 0 END) AS intermediate_count,
  SUM(CASE WHEN e.difficulty = 'Advanced' THEN 1 ELSE 0 END) AS advanced_count,
  -- Calorie burn
  ROUND(SUM(e.calories_burned_per_set * 3) / COUNT(DISTINCT e.exercise_id), 2) AS avg_cal_per_exercise_3sets
FROM exercises e
LEFT JOIN workout_exercises we ON e.exercise_id = we.exercise_id
LEFT JOIN workout_history wh ON we.workout_id = wh.workout_id
WHERE e.is_active = TRUE
GROUP BY e.muscle_group
ORDER BY total_sessions DESC;

COMMIT;
