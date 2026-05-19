-- ============================================================
-- CLUTCH ADVANCED ANALYTICS QUERIES
-- ============================================================
-- This file contains advanced SQL queries for:
-- - Smart recommendations
-- - User analytics
-- - Workout tracking
-- - Progress monitoring
-- - Ranking and streaks
-- ============================================================

USE clutch_fitness;

-- ============================================================
-- 1. WORKOUT RECOMMENDATION ENGINE (Advanced)
-- ============================================================

/**
 * Intelligent Workout Recommendations
 * Recommends workouts based on:
 * - User's fitness level and goals
 * - Muscle groups needing attention
 * - Calorie burn requirements
 * - Previous workout history
 */
SELECT
    w.workout_id,
    w.name,
    w.description,
    w.difficulty,
    w.duration,
    w.calories_burned,
    COUNT(DISTINCT we.exercise_id) as exercise_count,
    -- Score calculation based on multiple factors
    ROUND((
        CASE
            WHEN w.difficulty = u.fitness_level THEN 25
            ELSE 15
        END +
        CASE
            WHEN wh.last_workout_days > 14 THEN 30
            WHEN wh.last_workout_days > 7 THEN 20
            ELSE 10
        END +
        CASE
            WHEN w.calories_burned >= (u.bmi * 10) THEN 25
            ELSE 15
        END +
        CASE
            WHEN wh.completion_rate > 80 THEN 20
            ELSE 10
        END
    ), 0) as recommendation_score,
    RANK() OVER (ORDER BY calories_burned DESC) as calorie_rank
FROM workouts w
LEFT JOIN workout_exercises we ON w.workout_id = we.workout_id
LEFT JOIN users u ON 1=1  -- User context would be added in application
LEFT JOIN (
    SELECT
        user_id,
        workout_id,
        DATEDIFF(NOW(), MAX(created_at)) as last_workout_days,
        ROUND((COUNT(*) / MAX(COUNT(*)) OVER () * 100), 2) as completion_rate
    FROM workout_history
    WHERE created_at >= DATE_SUB(NOW(), INTERVAL 90 DAY)
    GROUP BY user_id, workout_id
) wh ON u.user_id = wh.user_id AND w.workout_id = wh.workout_id
GROUP BY w.workout_id, w.name, w.description, w.difficulty, w.duration, w.calories_burned, u.fitness_level, u.bmi, wh.last_workout_days, wh.completion_rate
ORDER BY recommendation_score DESC
LIMIT 10;

-- ============================================================
-- 2. PERSONALIZED DIET RECOMMENDATION
-- ============================================================

/**
 * Smart Diet Recommendations
 * Based on:
 * - Current BMI category
 * - User goals
 * - Fitness level
 * - Progress trend
 */
SELECT
    dp.diet_plan_id,
    dp.name,
    dp.description,
    dp.daily_calories,
    dp.protein_grams,
    dp.carbs_grams,
    dp.fats_grams,
    u.goal_type,
    u.fitness_level,
    ROUND(u.bmi, 1) as current_bmi,
    CASE
        WHEN u.bmi < 18.5 THEN 'Underweight - Consider gaining'
        WHEN u.bmi BETWEEN 18.5 AND 24.9 THEN 'Normal - Maintenance focus'
        WHEN u.bmi BETWEEN 25 AND 29.9 THEN 'Overweight - Moderate deficit'
        ELSE 'Obese - Significant deficit needed'
    END as bmi_category,
    -- Calculate macros as percentage
    ROUND((dp.protein_grams * 4 / dp.daily_calories * 100), 1) as protein_percent,
    ROUND((dp.carbs_grams * 4 / dp.daily_calories * 100), 1) as carbs_percent,
    ROUND((dp.fats_grams * 9 / dp.daily_calories * 100), 1) as fats_percent,
    -- Diet suitability score
    CASE
        WHEN g.goal_type = dp.goal_type THEN 'Perfect Match'
        WHEN (g.goal_type = 'Weight Loss' AND dp.daily_calories < 2000) THEN 'Well Suited'
        WHEN (g.goal_type = 'Muscle Gain' AND dp.daily_calories > 2600) THEN 'Well Suited'
        ELSE 'Moderate Match'
    END as suitability
FROM diet_plans dp
LEFT JOIN goals g ON 1=1
LEFT JOIN users u ON 1=1
WHERE dp.is_active = TRUE
ORDER BY suitability DESC, dp.daily_calories DESC;

-- ============================================================
-- 3. USER ACTIVITY ANALYTICS
-- ============================================================

/**
 * Comprehensive User Activity Dashboard
 * Shows engagement metrics for each user
 */
SELECT
    u.user_id,
    u.name,
    u.email,
    u.fitness_level,
    u.bmi,
    -- Workout metrics
    COUNT(DISTINCT wh.workout_history_id) as total_workouts_completed,
    COUNT(DISTINCT wh.workout_id) as unique_workouts,
    ROUND(AVG(w.calories_burned), 0) as avg_calories_per_workout,
    SUM(w.calories_burned) as total_calories_burned,
    DATEDIFF(NOW(), MAX(wh.created_at)) as days_since_last_workout,
    -- Progress metrics
    COUNT(DISTINCT p.progress_id) as total_progress_logs,
    ROUND((MAX(p.weight) - MIN(p.weight)), 2) as weight_change,
    ROUND((MAX(p.calories_intake) - MIN(p.calories_intake)), 0) as calorie_trend,
    -- Goal metrics
    COUNT(DISTINCT ug.goal_id) as active_goals,
    ROUND(
        (COUNT(CASE WHEN ug.completion_status = 'Completed' THEN 1 END) /
         COUNT(DISTINCT ug.goal_id) * 100),
        1
    ) as goal_completion_rate,
    -- Streak calculation
    (
        SELECT COUNT(*)
        FROM (
            SELECT DATE(created_at) as workout_date
            FROM workout_history wh2
            WHERE wh2.user_id = u.user_id
            AND DATE(created_at) >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
            GROUP BY DATE(created_at)
        ) as daily_workouts
    ) as workouts_this_month,
    -- Engagement level
    CASE
        WHEN COUNT(DISTINCT wh.workout_history_id) >= 20 THEN 'Very Active'
        WHEN COUNT(DISTINCT wh.workout_history_id) >= 10 THEN 'Active'
        WHEN COUNT(DISTINCT wh.workout_history_id) >= 5 THEN 'Moderate'
        ELSE 'Inactive'
    END as engagement_level,
    -- User tier (based on activity)
    RANK() OVER (ORDER BY COUNT(DISTINCT wh.workout_history_id) DESC) as user_rank
FROM users u
LEFT JOIN workout_history wh ON u.user_id = wh.user_id
LEFT JOIN workouts w ON wh.workout_id = w.workout_id
LEFT JOIN progress p ON u.user_id = p.user_id
LEFT JOIN user_goals ug ON u.user_id = ug.user_id
WHERE u.is_active = TRUE
GROUP BY u.user_id, u.name, u.email, u.fitness_level, u.bmi
ORDER BY total_workouts_completed DESC;

-- ============================================================
-- 4. WORKOUT PERFORMANCE ANALYTICS
-- ============================================================

/**
 * Detailed Workout Performance Metrics
 * Analyzes which workouts are most popular and effective
 */
SELECT
    w.workout_id,
    w.name,
    w.difficulty,
    w.muscle_group,
    w.duration,
    w.calories_burned,
    -- Completion metrics
    COUNT(DISTINCT wh.workout_history_id) as total_completions,
    COUNT(DISTINCT wh.user_id) as unique_users,
    ROUND(
        (COUNT(DISTINCT wh.workout_history_id) /
         DATEDIFF(NOW(), MIN(wh.created_at)) * 30),
        2
    ) as completions_per_month,
    -- Effectiveness metrics
    ROUND(
        (SUM(CASE WHEN p.weight < LAG(p.weight) OVER (PARTITION BY wh.user_id ORDER BY p.created_at)
              THEN 1 ELSE 0 END) /
         COUNT(DISTINCT wh.workout_history_id) * 100),
        1
    ) as weight_loss_correlation_percent,
    ROUND(AVG(p.weight), 1) as avg_user_weight_on_workout,
    -- Difficulty distribution
    COUNT(CASE WHEN w.difficulty = 'Easy' THEN 1 END) as easy_count,
    COUNT(CASE WHEN w.difficulty = 'Medium' THEN 1 END) as medium_count,
    COUNT(CASE WHEN w.difficulty = 'Hard' THEN 1 END) as hard_count,
    ROUND(AVG(w.duration), 0) as avg_duration_minutes,
    -- Rating/satisfaction (based on repeat rate)
    ROUND(
        (COUNT(DISTINCT wh.user_id) /
         (SELECT COUNT(DISTINCT user_id) FROM users WHERE is_active = TRUE) * 100),
        1
    ) as user_adoption_rate,
    RANK() OVER (ORDER BY COUNT(DISTINCT wh.workout_history_id) DESC) as popularity_rank
FROM workouts w
LEFT JOIN workout_history wh ON w.workout_id = wh.workout_id
LEFT JOIN progress p ON wh.user_id = p.user_id
    AND DATE(p.created_at) BETWEEN DATE(wh.created_at) AND DATE_ADD(DATE(wh.created_at), INTERVAL 7 DAY)
GROUP BY w.workout_id, w.name, w.difficulty, w.muscle_group, w.duration, w.calories_burned
ORDER BY total_completions DESC;

-- ============================================================
-- 5. USER STREAK TRACKING
-- ============================================================

/**
 * Calculate user workout streaks
 * Shows current streak and best streak
 */
SELECT
    u.user_id,
    u.name,
    -- Current streak
    (
        SELECT COUNT(DISTINCT DATE(created_at))
        FROM (
            SELECT created_at, DATE(created_at) as workout_date,
                   ROW_NUMBER() OVER (ORDER BY DATE(created_at)) as rn
            FROM workout_history
            WHERE user_id = u.user_id
            AND created_at >= DATE_SUB(CURDATE(), INTERVAL 365 DAY)
        ) as dated_workouts
        WHERE DATE(workout_date) = DATE_SUB(CURDATE(), INTERVAL rn - 1 DAY)
        GROUP BY rn
        LIMIT 1
    ) as current_streak_days,

    -- Best streak (all time)
    (
        SELECT MAX(streak_count)
        FROM (
            SELECT
                COUNT(*) as streak_count,
                DATE(created_at) as workout_date,
                ROW_NUMBER() OVER (ORDER BY DATE(created_at)) -
                ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY DATE(created_at)) as streak_group
            FROM workout_history
            WHERE user_id = u.user_id
            GROUP BY DATE(created_at)
        ) as streaks
        GROUP BY streak_group
    ) as best_streak_days,

    -- Last workout
    MAX(wh.created_at) as last_workout_date,

    -- Consistency score (workouts per week average)
    ROUND(
        (COUNT(DISTINCT DATE(wh.created_at)) /
         (DATEDIFF(NOW(), MIN(wh.created_at)) / 7 + 1)),
        2
    ) as workouts_per_week,

    -- Status indicator
    CASE
        WHEN DATEDIFF(CURDATE(), DATE(MAX(wh.created_at))) = 0 THEN 'Worked Out Today'
        WHEN DATEDIFF(CURDATE(), DATE(MAX(wh.created_at))) = 1 THEN 'Active Streak'
        WHEN DATEDIFF(CURDATE(), DATE(MAX(wh.created_at))) <= 3 THEN 'At Risk'
        ELSE 'Inactive'
    END as streak_status
FROM users u
LEFT JOIN workout_history wh ON u.user_id = wh.user_id
WHERE u.is_active = TRUE
GROUP BY u.user_id, u.name
ORDER BY current_streak_days DESC;

-- ============================================================
-- 6. MONTHLY WEIGHT PROGRESS TRACKING
-- ============================================================

/**
 * Track weight changes month by month
 * Shows trends and progress toward goals
 */
SELECT
    u.user_id,
    u.name,
    YEAR(p.created_at) as year,
    MONTH(p.created_at) as month,
    DATE_FORMAT(p.created_at, '%Y-%m') as month_year,
    -- Weight metrics
    ROUND(MIN(p.weight), 1) as lowest_weight_month,
    ROUND(MAX(p.weight), 1) as highest_weight_month,
    ROUND(AVG(p.weight), 1) as avg_weight_month,
    ROUND(MAX(p.weight) - MIN(p.weight), 1) as weight_fluctuation_month,

    -- Progress vs previous month
    ROUND(
        AVG(p.weight) - LAG(AVG(p.weight)) OVER (PARTITION BY u.user_id ORDER BY YEAR(p.created_at), MONTH(p.created_at)),
        1
    ) as weight_change_from_prev_month,

    -- Calorie metrics
    ROUND(AVG(p.calories_intake), 0) as avg_calories_month,
    ROUND(AVG(p.calories_burned), 0) as avg_calories_burned_month,
    ROUND(AVG(p.calories_intake - p.calories_burned), 0) as avg_caloric_deficit_month,

    -- Hydration and other metrics
    ROUND(AVG(p.water_intake), 1) as avg_water_liters_month,
    COUNT(DISTINCT DATE(p.created_at)) as tracking_days_month,

    -- Progress indicator
    CASE
        WHEN AVG(p.weight) < LAG(AVG(p.weight)) OVER (PARTITION BY u.user_id ORDER BY YEAR(p.created_at), MONTH(p.created_at)) THEN '📉 Good Progress'
        WHEN AVG(p.weight) = LAG(AVG(p.weight)) OVER (PARTITION BY u.user_id ORDER BY YEAR(p.created_at), MONTH(p.created_at)) THEN '➡️ Stable'
        ELSE '📈 Gaining'
    END as progress_indicator,

    RANK() OVER (PARTITION BY u.user_id ORDER BY YEAR(p.created_at) DESC, MONTH(p.created_at) DESC) as month_rank
FROM users u
LEFT JOIN progress p ON u.user_id = p.user_id
WHERE u.is_active = TRUE
GROUP BY u.user_id, u.name, YEAR(p.created_at), MONTH(p.created_at), DATE_FORMAT(p.created_at, '%Y-%m')
ORDER BY u.user_id, year DESC, month DESC;

-- ============================================================
-- 7. MOST ACTIVE USERS LEADERBOARD
-- ============================================================

/**
 * Top performing users based on multiple metrics
 * Used for gamification and user engagement
 */
SELECT
    RANK() OVER (ORDER BY total_points DESC) as rank,
    u.user_id,
    u.name,
    u.email,
    u.fitness_level,

    -- Activity metrics
    COUNT(DISTINCT wh.workout_history_id) as workouts_completed,
    COUNT(DISTINCT wh.workout_id) as unique_workouts,

    -- Achievement metrics
    SUM(w.calories_burned) as total_calories_burned,
    COUNT(CASE WHEN ug.completion_status = 'Completed' THEN 1 END) as goals_completed,

    -- Consistency metrics
    DATEDIFF(MAX(wh.created_at), MIN(wh.created_at)) as days_active,
    ROUND(
        (COUNT(DISTINCT wh.workout_history_id) /
         (DATEDIFF(MAX(wh.created_at), MIN(wh.created_at)) + 1)),
        2
    ) as workouts_per_day,

    -- Points calculation
    (
        COUNT(DISTINCT wh.workout_history_id) * 10 +  -- 10 points per workout
        COUNT(CASE WHEN ug.completion_status = 'Completed' THEN 1 END) * 50 +  -- 50 points per goal
        SUM(w.calories_burned) / 100 +  -- 1 point per 100 calories
        DATEDIFF(MAX(wh.created_at), MIN(wh.created_at)) / 30  -- 1 point per month active
    ) as total_points,

    -- Badge achievement
    CASE
        WHEN COUNT(DISTINCT wh.workout_history_id) >= 100 THEN '🏆 Centurion'
        WHEN COUNT(DISTINCT wh.workout_history_id) >= 50 THEN '🥇 Gold'
        WHEN COUNT(DISTINCT wh.workout_history_id) >= 25 THEN '🥈 Silver'
        WHEN COUNT(DISTINCT wh.workout_history_id) >= 10 THEN '🥉 Bronze'
        ELSE '⭐ Getting Started'
    END as badge,

    -- Last activity
    MAX(wh.created_at) as last_activity
FROM users u
LEFT JOIN workout_history wh ON u.user_id = wh.user_id
LEFT JOIN workouts w ON wh.workout_id = w.workout_id
LEFT JOIN user_goals ug ON u.user_id = ug.user_id
WHERE u.is_active = TRUE
GROUP BY u.user_id, u.name, u.email, u.fitness_level
HAVING COUNT(DISTINCT wh.workout_history_id) > 0
ORDER BY total_points DESC
LIMIT 50;

-- ============================================================
-- 8. GOAL COMPLETION ANALYSIS
-- ============================================================

/**
 * Track goal completion rates and effectiveness
 */
SELECT
    g.goal_id,
    g.name,
    g.category,
    g.description,

    -- User engagement metrics
    COUNT(DISTINCT ug.user_id) as users_with_goal,
    COUNT(CASE WHEN ug.completion_status = 'Completed' THEN 1 END) as users_completed,
    ROUND(
        (COUNT(CASE WHEN ug.completion_status = 'Completed' THEN 1 END) /
         COUNT(DISTINCT ug.user_id) * 100),
        1
    ) as completion_rate,

    COUNT(CASE WHEN ug.completion_status = 'In Progress' THEN 1 END) as users_in_progress,
    COUNT(CASE WHEN ug.completion_status = 'Not Started' THEN 1 END) as users_not_started,

    -- Timeline metrics
    DATEDIFF(MAX(ug.completion_date), MIN(ug.assigned_date)) as avg_days_to_complete,

    -- Difficulty indicator
    ROUND(AVG(CASE
        WHEN ug.completion_status = 'Completed' THEN 100
        WHEN DATEDIFF(NOW(), ug.assigned_date) > 90 THEN 0
        ELSE 50
    END), 1) as goal_difficulty_score,

    -- Recommendation strength
    CASE
        WHEN COUNT(CASE WHEN ug.completion_status = 'Completed' THEN 1 END) / COUNT(DISTINCT ug.user_id) > 0.8 THEN 'Highly Recommended'
        WHEN COUNT(CASE WHEN ug.completion_status = 'Completed' THEN 1 END) / COUNT(DISTINCT ug.user_id) > 0.5 THEN 'Recommended'
        ELSE 'Challenging'
    END as recommendation_level,

    RANK() OVER (ORDER BY COUNT(CASE WHEN ug.completion_status = 'Completed' THEN 1 END) DESC) as success_rank
FROM goals g
LEFT JOIN user_goals ug ON g.goal_id = ug.goal_id
GROUP BY g.goal_id, g.name, g.category, g.description
ORDER BY completion_rate DESC;

-- ============================================================
-- 9. EXERCISE EFFECTIVENESS RANKING
-- ============================================================

/**
 * Rank exercises by effectiveness
 * Based on usage, user satisfaction (proxy: repeat usage), and results
 */
SELECT
    RANK() OVER (ORDER BY effectiveness_score DESC) as exercise_rank,
    e.exercise_id,
    e.name,
    e.muscle_group,
    e.difficulty,
    e.calories_burned,

    -- Usage metrics
    COUNT(DISTINCT we.workout_id) as included_in_workouts,
    COUNT(DISTINCT wh.user_id) as users_who_did_exercise,
    COUNT(DISTINCT wh.workout_history_id) as total_times_done,

    -- Satisfaction proxy (repeat rate = users doing it multiple times)
    ROUND(
        (COUNT(DISTINCT CASE
            WHEN (SELECT COUNT(*) FROM workout_history
                  WHERE user_id = wh.user_id AND workout_id IN
                  (SELECT workout_id FROM workout_exercises WHERE exercise_id = e.exercise_id)) > 1
            THEN wh.user_id
         END) / COUNT(DISTINCT wh.user_id) * 100),
        1
    ) as repeat_user_rate,

    -- Results proxy (weight loss correlation)
    ROUND(
        (COUNT(CASE
            WHEN (SELECT AVG(weight) FROM progress
                  WHERE user_id = wh.user_id AND created_at <= wh.created_at) >
                 (SELECT AVG(weight) FROM progress
                  WHERE user_id = wh.user_id AND created_at > wh.created_at)
            THEN 1
         END) / COUNT(DISTINCT wh.user_id) * 100),
        1
    ) as weight_loss_correlation,

    -- Effectiveness score calculation
    (
        (COUNT(DISTINCT wh.workout_history_id) / 100) * 30 +  -- Usage: 30%
        (ROUND((COUNT(DISTINCT CASE
            WHEN (SELECT COUNT(*) FROM workout_history
                  WHERE user_id = wh.user_id AND workout_id IN
                  (SELECT workout_id FROM workout_exercises WHERE exercise_id = e.exercise_id)) > 1
            THEN wh.user_id END) / COUNT(DISTINCT wh.user_id) * 100), 1) / 100) * 35 +  -- Satisfaction: 35%
        (e.calories_burned / 500) * 20 +  -- Calorie burn: 20%
        ((6 - CAST(e.difficulty AS SIGNED)) / 5) * 15  -- Accessibility: 15%
    ) as effectiveness_score
FROM exercises e
LEFT JOIN workout_exercises we ON e.exercise_id = we.exercise_id
LEFT JOIN workout_history wh ON we.workout_id = wh.workout_id
GROUP BY e.exercise_id, e.name, e.muscle_group, e.difficulty, e.calories_burned
HAVING COUNT(DISTINCT wh.workout_history_id) > 0
ORDER BY effectiveness_score DESC;

-- ============================================================
-- 10. DIET PLAN EFFECTIVENESS
-- ============================================================

/**
 * Analyze which diet plans are most effective for weight loss/gain
 */
SELECT
    dp.diet_plan_id,
    dp.name,
    dp.description,
    dp.daily_calories,
    dp.goal_type,

    -- User engagement
    COUNT(DISTINCT r.user_id) as users_recommended,
    COUNT(CASE WHEN r.status = 'accepted' THEN 1 END) as users_accepted,
    ROUND(
        (COUNT(CASE WHEN r.status = 'accepted' THEN 1 END) /
         COUNT(DISTINCT r.user_id) * 100),
        1
    ) as acceptance_rate,

    -- Effectiveness metrics
    ROUND(AVG(
        (SELECT MAX(weight) - MIN(weight) FROM progress
         WHERE user_id = r.user_id
         AND created_at >= r.created_at
         AND created_at <= DATE_ADD(r.created_at, INTERVAL 30 DAY))
    ), 2) as avg_weight_change_30days,

    -- Compliance (continued usage)
    ROUND(
        (COUNT(CASE
            WHEN (SELECT COUNT(*) FROM progress
                  WHERE user_id = r.user_id
                  AND created_at >= r.created_at
                  AND created_at <= DATE_ADD(r.created_at, INTERVAL 30 DAY)) >= 15
            THEN 1 END) /
         COUNT(CASE WHEN r.status = 'accepted' THEN 1 END) * 100),
        1
    ) as compliance_rate,

    -- Results for goal type
    ROUND(AVG(
        CASE
            WHEN dp.goal_type = 'Weight Loss' AND
                 (SELECT MAX(weight) - MIN(weight) FROM progress WHERE user_id = r.user_id) < -2 THEN 1
            WHEN dp.goal_type = 'Muscle Gain' AND
                 (SELECT MAX(weight) - MIN(weight) FROM progress WHERE user_id = r.user_id) > 2 THEN 1
            ELSE 0
        END
    ) * 100, 1) as goal_achievement_rate,

    RANK() OVER (ORDER BY COUNT(CASE WHEN r.status = 'accepted' THEN 1 END) DESC) as effectiveness_rank
FROM diet_plans dp
LEFT JOIN recommendations r ON dp.diet_plan_id = r.item_id AND r.item_type = 'diet'
GROUP BY dp.diet_plan_id, dp.name, dp.description, dp.daily_calories, dp.goal_type
ORDER BY effectiveness_rank;

-- ============================================================
-- 11. REAL-TIME USER SUMMARY DASHBOARD
-- ============================================================

/**
 * Complete snapshot of all user metrics for dashboard display
 * Used by frontend for real-time analytics
 */
CREATE OR REPLACE VIEW v_user_dashboard_summary AS
SELECT
    u.user_id,
    u.name,
    u.email,
    u.fitness_level,
    u.age,
    u.gender,
    u.height,
    u.weight,
    u.bmi,
    -- Current status
    CASE
        WHEN u.bmi < 18.5 THEN 'Underweight'
        WHEN u.bmi BETWEEN 18.5 AND 24.9 THEN 'Normal'
        WHEN u.bmi BETWEEN 25 AND 29.9 THEN 'Overweight'
        ELSE 'Obese'
    END as bmi_status,

    -- This month stats
    (SELECT COUNT(*) FROM workout_history WHERE user_id = u.user_id AND MONTH(created_at) = MONTH(NOW())) as workouts_this_month,
    (SELECT ROUND(SUM(calories_burned), 0) FROM workout_history wh
     JOIN workouts w ON wh.workout_id = w.workout_id
     WHERE wh.user_id = u.user_id AND MONTH(wh.created_at) = MONTH(NOW())) as calories_this_month,

    -- Weight trend
    (SELECT ROUND(MAX(weight) - MIN(weight), 1) FROM progress WHERE user_id = u.user_id AND created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)) as weight_change_month,

    -- Goal progress
    (SELECT COUNT(*) FROM user_goals WHERE user_id = u.user_id AND completion_status = 'Completed') as completed_goals,
    (SELECT COUNT(*) FROM user_goals WHERE user_id = u.user_id AND completion_status = 'In Progress') as active_goals,

    -- Last activity
    (SELECT MAX(created_at) FROM workout_history WHERE user_id = u.user_id) as last_workout,
    (SELECT MAX(created_at) FROM progress WHERE user_id = u.user_id) as last_progress_log,

    -- Account info
    u.created_at as member_since,
    u.is_active,
    NOW() as report_generated_at
FROM users u
WHERE u.is_active = TRUE;

-- ============================================================
-- 12. PERFORMANCE OPTIMIZATION - INDEXES
-- ============================================================

/**
 * Create indexes for optimal query performance
 * Indexes are critical for:
 * - Fast filtering (WHERE clauses)
 * - Efficient joins
 * - Range queries
 * - Sorting operations
 */

-- User performance indexes
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_fitness_level ON users(fitness_level);
CREATE INDEX idx_users_is_active ON users(is_active);
CREATE INDEX idx_users_created_at ON users(created_at);

-- Workout history indexes for analytics
CREATE INDEX idx_workout_history_user_id ON workout_history(user_id);
CREATE INDEX idx_workout_history_workout_id ON workout_history(workout_id);
CREATE INDEX idx_workout_history_created_at ON workout_history(created_at);
CREATE INDEX idx_workout_history_user_date ON workout_history(user_id, created_at);

-- Progress tracking indexes
CREATE INDEX idx_progress_user_id ON progress(user_id);
CREATE INDEX idx_progress_created_at ON progress(created_at);
CREATE INDEX idx_progress_user_date ON progress(user_id, created_at);

-- Goal and recommendation indexes
CREATE INDEX idx_user_goals_user_id ON user_goals(user_id);
CREATE INDEX idx_user_goals_status ON user_goals(completion_status);
CREATE INDEX idx_recommendations_user_id ON recommendations(user_id);
CREATE INDEX idx_recommendations_status ON recommendations(status);
CREATE INDEX idx_recommendations_created_at ON recommendations(created_at);

-- Exercise and workout indexes
CREATE INDEX idx_workout_exercises_workout_id ON workout_exercises(workout_id);
CREATE INDEX idx_workout_exercises_exercise_id ON workout_exercises(exercise_id);
CREATE INDEX idx_exercises_muscle_group ON exercises(muscle_group);
CREATE INDEX idx_exercises_difficulty ON exercises(difficulty);

-- Diet plan indexes
CREATE INDEX idx_diet_plans_goal_type ON diet_plans(goal_type);
CREATE INDEX idx_diet_plans_is_active ON diet_plans(is_active);

-- ============================================================
-- EXPLAIN and ANALYZE for query optimization
-- ============================================================

-- Use this to check query execution plans:
-- EXPLAIN <SELECT query>;
-- ANALYZE TABLE users;
-- ANALYZE TABLE workout_history;
-- ANALYZE TABLE progress;

-- ============================================================
-- END OF ADVANCED ANALYTICS
-- ============================================================
