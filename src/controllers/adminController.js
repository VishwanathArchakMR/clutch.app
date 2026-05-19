const db = require('../config/database');
const cloudinary = require('cloudinary').v2;

cloudinary.config({
  cloud_name: process.env.CLOUDINARY_CLOUD_NAME,
  api_key: process.env.CLOUDINARY_API_KEY,
  api_secret: process.env.CLOUDINARY_API_SECRET,
});

const toPagination = (page, limit, total) => ({ page, limit, total, pages: Math.ceil(total / limit) });
const hasCloudinaryConfig = () => !!(process.env.CLOUDINARY_CLOUD_NAME && process.env.CLOUDINARY_API_KEY && process.env.CLOUDINARY_API_SECRET);

const getAllExercises = async (req, res) => {
  try {
    const page = parseInt(req.query.page, 10) || 1;
    const limit = parseInt(req.query.limit, 10) || 20;
    const offset = (page - 1) * limit;
    const search = (req.query.search || '').trim();

    const where = ['e.is_active = TRUE'];
    const params = [];
    if (search) {
      where.push('(e.exercise_name LIKE ? OR e.muscle_group LIKE ? OR e.equipment LIKE ?)');
      params.push(`%${search}%`, `%${search}%`, `%${search}%`);
    }

    const rows = await db.query(`SELECT e.exercise_id AS id,e.exercise_name AS name,e.muscle_group,e.body_part,e.equipment,e.difficulty,e.calories_burned_per_set,e.duration_seconds,e.exercise_video_url AS video_url,e.thumbnail_url,e.instructions,e.common_mistakes,e.is_active,e.created_at,COUNT(DISTINCT we.workout_id) AS workout_count FROM exercises e LEFT JOIN workout_exercises we ON we.exercise_id = e.exercise_id WHERE ${where.join(' AND ')} GROUP BY e.exercise_id ORDER BY e.created_at DESC LIMIT ? OFFSET ?`, [...params, limit, offset]);
    const count = await db.query(`SELECT COUNT(*) AS total FROM exercises e WHERE ${where.join(' AND ')}`, params);
    return res.json({ success: true, data: rows, pagination: toPagination(page, limit, count[0].total) });
  } catch (error) {
    return res.status(500).json({ success: false, message: 'Failed to fetch exercises', error: error.message });
  }
};

const getExerciseById = async (req, res) => {
  try {
    const rows = await db.query(`SELECT exercise_id AS id,exercise_name AS name,muscle_group,body_part,equipment,difficulty,calories_burned_per_set,duration_seconds,exercise_video_url AS video_url,thumbnail_url,instructions,common_mistakes,is_active FROM exercises WHERE exercise_id = ?`, [req.params.exerciseId]);
    if (!rows.length) return res.status(404).json({ success: false, message: 'Exercise not found' });
    return res.json({ success: true, data: rows[0] });
  } catch (error) {
    return res.status(500).json({ success: false, message: 'Failed to fetch exercise', error: error.message });
  }
};

const createExercise = async (req, res) => {
  try {
    const { name, muscle_group, body_part, equipment, difficulty, calories_burned, duration_seconds, video_url, thumbnail_url, instructions, common_mistakes, is_active } = req.body;
    if (!name || !muscle_group || !body_part || !equipment || !instructions) return res.status(400).json({ success: false, message: 'Missing required fields' });
    const result = await db.query(`INSERT INTO exercises (exercise_name,muscle_group,body_part,equipment,difficulty,calories_burned_per_set,duration_seconds,exercise_video_url,thumbnail_url,instructions,common_mistakes,is_active) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`, [name, muscle_group, body_part, equipment, difficulty || 'Intermediate', Number(calories_burned || 0), duration_seconds ? Number(duration_seconds) : null, video_url || null, thumbnail_url || null, instructions, common_mistakes || null, is_active === 0 || is_active === false ? 0 : 1]);
    return res.status(201).json({ success: true, message: 'Exercise created', data: { exercise_id: result.insertId } });
  } catch (error) {
    return res.status(500).json({ success: false, message: 'Failed to create exercise', error: error.message });
  }
};

const updateExercise = async (req, res) => {
  try {
    const { exerciseId } = req.params;
    const { name, muscle_group, body_part, equipment, difficulty, calories_burned, duration_seconds, video_url, thumbnail_url, instructions, common_mistakes, is_active } = req.body;
    await db.query(`UPDATE exercises SET exercise_name = COALESCE(?, exercise_name),muscle_group = COALESCE(?, muscle_group),body_part = COALESCE(?, body_part),equipment = COALESCE(?, equipment),difficulty = COALESCE(?, difficulty),calories_burned_per_set = COALESCE(?, calories_burned_per_set),duration_seconds = COALESCE(?, duration_seconds),exercise_video_url = COALESCE(?, exercise_video_url),thumbnail_url = COALESCE(?, thumbnail_url),instructions = COALESCE(?, instructions),common_mistakes = COALESCE(?, common_mistakes),is_active = COALESCE(?, is_active) WHERE exercise_id = ?`, [name, muscle_group, body_part, equipment, difficulty, calories_burned !== undefined ? Number(calories_burned) : null, duration_seconds !== undefined ? Number(duration_seconds) : null, video_url, thumbnail_url, instructions, common_mistakes, is_active !== undefined ? (is_active ? 1 : 0) : null, exerciseId]);
    return res.json({ success: true, message: 'Exercise updated' });
  } catch (error) {
    return res.status(500).json({ success: false, message: 'Failed to update exercise', error: error.message });
  }
};

const deleteExercise = async (req, res) => { try { await db.query('UPDATE exercises SET is_active = FALSE WHERE exercise_id = ?', [req.params.exerciseId]); return res.json({ success: true, message: 'Exercise deleted' }); } catch (error) { return res.status(500).json({ success: false, message: 'Failed to delete exercise', error: error.message }); } };

const uploadExerciseVideo = async (req, res) => {
  try {
    const { exerciseId } = req.params;
    let videoUrl = req.body.video_url || req.body.videoUrl || null;
    let cloudinaryId = null;
    if (!videoUrl && req.file?.path) {
      const uploadResult = await cloudinary.uploader.upload(req.file.path, { resource_type: 'video', folder: `clutch/exercises/${exerciseId}` });
      videoUrl = uploadResult.secure_url;
      cloudinaryId = uploadResult.public_id;
    }
    if (!videoUrl) return res.status(400).json({ success: false, message: 'No video file/url provided. Pass video_url or configure multipart middleware.' });
    await db.query('UPDATE exercises SET exercise_video_url = ? WHERE exercise_id = ?', [videoUrl, exerciseId]);
    return res.json({ success: true, message: 'Video saved', video_url: videoUrl, cloudinary_id: cloudinaryId, data: { video_url: videoUrl, cloudinary_id: cloudinaryId } });
  } catch (error) {
    return res.status(500).json({ success: false, message: 'Failed to upload video', error: error.message });
  }
};

const deleteExerciseMedia = async (_req, res) => res.status(501).json({ success: false, message: 'Not implemented for current schema' });

const getAllWorkouts = async (req, res) => {
  try {
    const page = parseInt(req.query.page, 10) || 1; const limit = parseInt(req.query.limit, 10) || 20; const offset = (page - 1) * limit;
    const rows = await db.query(`SELECT w.workout_id AS id,w.workout_id,w.workout_name AS name,w.description,w.goal_id,w.duration_minutes AS duration,w.duration_minutes,w.difficulty,w.estimated_calories,w.recommended_frequency,w.workout_schedule,w.progression_structure,w.category,w.target_goal,w.fitness_level,w.workout_video_url AS video_url,w.thumbnail_url,g.goal_name,COUNT(DISTINCT we.exercise_id) AS exercises FROM workouts w LEFT JOIN goals g ON g.goal_id = w.goal_id LEFT JOIN workout_exercises we ON we.workout_id = w.workout_id WHERE w.is_active = TRUE GROUP BY w.workout_id, g.goal_name ORDER BY w.created_at DESC LIMIT ? OFFSET ?`, [limit, offset]);
    const count = await db.query('SELECT COUNT(*) AS total FROM workouts WHERE is_active = TRUE');
    return res.json({ success: true, data: rows, pagination: toPagination(page, limit, count[0].total) });
  } catch (error) { return res.status(500).json({ success: false, message: 'Failed to fetch workouts', error: error.message }); }
};

const getWorkoutById = async (req, res) => {
  try {
    const { workoutId } = req.params;
    const rows = await db.query(
      `SELECT w.workout_id AS id,w.workout_id,w.workout_name AS name,w.description,w.goal_id,
        w.duration_minutes AS duration,w.difficulty,w.estimated_calories,w.recommended_frequency,
        w.workout_schedule,w.progression_structure,w.category,w.target_goal,w.fitness_level,
        w.workout_video_url AS video_url,w.thumbnail_url,g.goal_name
       FROM workouts w LEFT JOIN goals g ON g.goal_id = w.goal_id
       WHERE w.workout_id = ? AND w.is_active = TRUE`, [workoutId]);
    if (!rows.length) return res.status(404).json({ success: false, message: 'Workout not found' });
    const workout = rows[0];
    // Fetch exercise mappings
    const exercises = await db.query(
      `SELECT we.workout_exercise_id,we.exercise_id,we.sequence_order,we.sets,we.reps,
        we.rest_time_seconds,we.notes,e.exercise_name AS name,e.muscle_group,e.equipment,e.difficulty
       FROM workout_exercises we
       LEFT JOIN exercises e ON e.exercise_id = we.exercise_id
       WHERE we.workout_id = ?
       ORDER BY we.sequence_order ASC`, [workoutId]);
    workout.exercises_data = exercises;
    return res.json({ success: true, data: workout });
  } catch (error) { return res.status(500).json({ success: false, message: 'Failed to fetch workout', error: error.message }); }
};

const createWorkout = async (req, res) => {
  const connection = await db.getConnection();
  try {
    await connection.beginTransaction();
    const {
      name, workout_name, description, duration, duration_minutes, difficulty, estimated_calories,
      goal_id, category, target_goal, fitness_level, workout_schedule, progression_structure,
      recommended_frequency, video_url, workout_video_url, thumbnail_url, exercises = []
    } = req.body;
    const finalName = name || workout_name;
    const finalDuration = duration ?? duration_minutes;
    const finalVideoUrl = video_url || workout_video_url || null;
    if (!finalName || !goal_id || !finalDuration) return res.status(400).json({ success: false, message: 'Missing required fields: name, goal_id, duration' });
    const [result] = await connection.execute(`INSERT INTO workouts (workout_name, goal_id, description, duration_minutes, difficulty, estimated_calories, category, target_goal, fitness_level, workout_schedule, progression_structure, recommended_frequency, workout_video_url, thumbnail_url, is_active) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, TRUE)`, [finalName, goal_id, description || null, Number(finalDuration), difficulty || 'Intermediate', Number(estimated_calories || 0), category || null, target_goal || null, fitness_level || null, workout_schedule || null, progression_structure || null, recommended_frequency || null, finalVideoUrl, thumbnail_url || null]);
    for (let i = 0; i < exercises.length; i += 1) {
      const ex = exercises[i];
      await connection.execute(`INSERT INTO workout_exercises (workout_id, exercise_id, sequence_order, sets, reps, rest_time_seconds, notes) VALUES (?, ?, ?, ?, ?, ?, ?)`, [result.insertId, ex.exercise_id, i + 1, ex.sets || 3, ex.reps || 10, ex.rest_time_seconds || 60, ex.notes || null]);
    }
    await connection.commit();
    return res.status(201).json({ success: true, message: 'Workout created', data: { workout_id: result.insertId } });
  } catch (error) {
    await connection.rollback();
    return res.status(500).json({ success: false, message: 'Failed to create workout', error: error.message });
  } finally { connection.release(); }
};

const updateWorkout = async (req, res) => {
  const connection = await db.getConnection();
  try {
    const { workoutId } = req.params;
    const {
      name, workout_name, description, duration, duration_minutes, difficulty, estimated_calories, goal_id,
      category, target_goal, fitness_level, workout_schedule, progression_structure, recommended_frequency,
      video_url, workout_video_url, thumbnail_url, exercises
    } = req.body;

    await connection.beginTransaction();
    await connection.execute(
      `UPDATE workouts SET workout_name = COALESCE(?, workout_name),description = COALESCE(?, description),duration_minutes = COALESCE(?, duration_minutes),difficulty = COALESCE(?, difficulty),estimated_calories = COALESCE(?, estimated_calories),goal_id = COALESCE(?, goal_id),category = COALESCE(?, category),target_goal = COALESCE(?, target_goal),fitness_level = COALESCE(?, fitness_level),workout_schedule = COALESCE(?, workout_schedule),progression_structure = COALESCE(?, progression_structure),recommended_frequency = COALESCE(?, recommended_frequency),workout_video_url = COALESCE(?, workout_video_url),thumbnail_url = COALESCE(?, thumbnail_url),updated_at = NOW() WHERE workout_id = ?`,
      [name || workout_name, description, (duration ?? duration_minutes) !== undefined ? Number(duration ?? duration_minutes) : null, difficulty, estimated_calories !== undefined ? Number(estimated_calories) : null, goal_id, category, target_goal, fitness_level, workout_schedule, progression_structure, recommended_frequency, video_url || workout_video_url || null, thumbnail_url, workoutId]
    );

    if (Array.isArray(exercises)) {
      await connection.execute(`DELETE FROM workout_exercises WHERE workout_id = ?`, [workoutId]);
      for (let i = 0; i < exercises.length; i += 1) {
        const ex = exercises[i];
        if (!ex?.exercise_id) continue;
        await connection.execute(
          `INSERT INTO workout_exercises (workout_id, exercise_id, sequence_order, sets, reps, rest_time_seconds, notes) VALUES (?, ?, ?, ?, ?, ?, ?)`,
          [workoutId, ex.exercise_id, i + 1, ex.sets || 3, ex.reps || 10, ex.rest_time_seconds || 60, ex.notes || null]
        );
      }
    }

    await connection.commit();
    return res.json({ success: true, message: 'Workout updated' });
  } catch (error) {
    await connection.rollback();
    return res.status(500).json({ success: false, message: 'Failed to update workout', error: error.message });
  } finally {
    connection.release();
  }
};
const uploadWorkoutVideo = async (req, res) => {
  try {
    const { workoutId } = req.params;
    let videoUrl = req.body.video_url || req.body.videoUrl || null;
    let cloudinaryId = null;
    if (!videoUrl && req.file?.path) {
      if (!hasCloudinaryConfig()) {
        return res.status(400).json({ success: false, message: 'Cloudinary not configured. Set CLOUDINARY_CLOUD_NAME/API_KEY/API_SECRET.' });
      }
      const uploadResult = await cloudinary.uploader.upload(req.file.path, { resource_type: 'video', folder: `clutch/workouts/${workoutId}` });
      videoUrl = uploadResult.secure_url;
      cloudinaryId = uploadResult.public_id;
    }
    if (!videoUrl) return res.status(400).json({ success: false, message: 'No video file/url provided. Pass video_url or configure multipart middleware.' });
    await db.query('UPDATE workouts SET workout_video_url = ? WHERE workout_id = ?', [videoUrl, workoutId]);
    return res.json({ success: true, message: 'Workout video saved', video_url: videoUrl, cloudinary_id: cloudinaryId, data: { video_url: videoUrl, cloudinary_id: cloudinaryId } });
  } catch (error) {
    return res.status(500).json({ success: false, message: 'Failed to upload workout video', error: error.message });
  }
};
const deleteWorkout = async (req, res) => { try { await db.query('UPDATE workouts SET is_active = FALSE WHERE workout_id = ?', [req.params.workoutId]); return res.json({ success: true, message: 'Workout deleted' }); } catch (error) { return res.status(500).json({ success: false, message: 'Failed to delete workout', error: error.message }); } };

const getAllDietPlans = async (req, res) => {
  try {
    const page = parseInt(req.query.page, 10) || 1; const limit = parseInt(req.query.limit, 10) || 20; const offset = (page - 1) * limit;
    const rows = await db.query(`SELECT d.diet_id AS id, d.diet_name AS name, d.description, d.daily_calories AS calories,d.protein_grams AS protein, d.carbs_grams AS carbs, d.fats_grams AS fats,d.meal_count, d.is_active, g.goal_name FROM diet_plans d LEFT JOIN goals g ON g.goal_id = d.goal_id WHERE d.is_active = TRUE ORDER BY d.created_at DESC LIMIT ? OFFSET ?`, [limit, offset]);
    const count = await db.query('SELECT COUNT(*) AS total FROM diet_plans WHERE is_active = TRUE');
    return res.json({ success: true, data: rows, pagination: toPagination(page, limit, count[0].total) });
  } catch (error) { return res.status(500).json({ success: false, message: 'Failed to fetch diet plans', error: error.message }); }
};

const createDietPlan = async (req, res) => { try { const { name, description, goal_id, calories, protein, carbs, fats, meal_count, meal_plan } = req.body; if (!name || !goal_id || !calories) return res.status(400).json({ success: false, message: 'Missing required fields' }); const result = await db.query(`INSERT INTO diet_plans (goal_id, diet_name, description, daily_calories, protein_grams, carbs_grams, fats_grams, meal_count, meal_plan, is_active) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, TRUE)`, [goal_id, name, description || null, Number(calories), Number(protein || 0), Number(carbs || 0), Number(fats || 0), Number(meal_count || 3), meal_plan ? JSON.stringify(meal_plan) : null]); return res.status(201).json({ success: true, message: 'Diet created', data: { diet_id: result.insertId } }); } catch (error) { return res.status(500).json({ success: false, message: 'Failed to create diet plan', error: error.message }); } };
const updateDietPlan = async (req, res) => { try { const { dietPlanId } = req.params; const { name, description, goal_id, calories, protein, carbs, fats, meal_count, meal_plan, is_active } = req.body; await db.query(`UPDATE diet_plans SET diet_name = COALESCE(?, diet_name),description = COALESCE(?, description),goal_id = COALESCE(?, goal_id),daily_calories = COALESCE(?, daily_calories),protein_grams = COALESCE(?, protein_grams),carbs_grams = COALESCE(?, carbs_grams),fats_grams = COALESCE(?, fats_grams),meal_count = COALESCE(?, meal_count),meal_plan = COALESCE(?, meal_plan),is_active = COALESCE(?, is_active),updated_at = NOW() WHERE diet_id = ?`, [name, description, goal_id, calories !== undefined ? Number(calories) : null, protein !== undefined ? Number(protein) : null, carbs !== undefined ? Number(carbs) : null, fats !== undefined ? Number(fats) : null, meal_count !== undefined ? Number(meal_count) : null, meal_plan !== undefined ? JSON.stringify(meal_plan) : null, is_active !== undefined ? (is_active ? 1 : 0) : null, dietPlanId]); return res.json({ success: true, message: 'Diet updated' }); } catch (error) { return res.status(500).json({ success: false, message: 'Failed to update diet plan', error: error.message }); } };
const deleteDietPlan = async (req, res) => { try { await db.query('UPDATE diet_plans SET is_active = FALSE WHERE diet_id = ?', [req.params.dietPlanId]); return res.json({ success: true, message: 'Diet deleted' }); } catch (error) { return res.status(500).json({ success: false, message: 'Failed to delete diet plan', error: error.message }); } };

const getRecommendationMappings = async (_req, res) => { try { const hasTable = await db.query("SHOW TABLES LIKE 'recommendation_mappings'"); if (!hasTable.length) return res.json({ success: true, data: [] }); const rows = await db.query(`SELECT rm.mapping_id, rm.goal, rm.fitness_level, rm.bmi_range_min, rm.bmi_range_max,rm.workout_id, w.workout_name, rm.diet_id, d.diet_name, rm.is_active FROM recommendation_mappings rm LEFT JOIN workouts w ON w.workout_id = rm.workout_id LEFT JOIN diet_plans d ON d.diet_id = rm.diet_id ORDER BY rm.mapping_id DESC`); return res.json({ success: true, data: rows }); } catch (error) { return res.status(500).json({ success: false, message: 'Failed to fetch mappings', error: error.message }); } };
const createRecommendationMapping = async (req, res) => { try { const hasTable = await db.query("SHOW TABLES LIKE 'recommendation_mappings'"); if (!hasTable.length) return res.status(400).json({ success: false, message: 'recommendation_mappings table not found. Run extended schema first.' }); const { goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id } = req.body; const result = await db.query(`INSERT INTO recommendation_mappings (goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active) VALUES (?, ?, ?, ?, ?, ?, TRUE)`, [goal || null, fitness_level || null, bmi_range_min || null, bmi_range_max || null, workout_id || null, diet_id || null]); return res.status(201).json({ success: true, data: { mapping_id: result.insertId } }); } catch (error) { return res.status(500).json({ success: false, message: 'Failed to create mapping', error: error.message }); } };
const updateRecommendationMapping = async (req, res) => { try { const { mappingId } = req.params; const { goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active } = req.body; await db.query(`UPDATE recommendation_mappings SET goal = COALESCE(?, goal),fitness_level = COALESCE(?, fitness_level),bmi_range_min = COALESCE(?, bmi_range_min),bmi_range_max = COALESCE(?, bmi_range_max),workout_id = COALESCE(?, workout_id),diet_id = COALESCE(?, diet_id),is_active = COALESCE(?, is_active) WHERE mapping_id = ?`, [goal, fitness_level, bmi_range_min, bmi_range_max, workout_id, diet_id, is_active !== undefined ? (is_active ? 1 : 0) : null, mappingId]); return res.json({ success: true, message: 'Mapping updated' }); } catch (error) { return res.status(500).json({ success: false, message: 'Failed to update mapping', error: error.message }); } };
const deleteRecommendationMapping = async (req, res) => { try { await db.query('UPDATE recommendation_mappings SET is_active = FALSE WHERE mapping_id = ?', [req.params.mappingId]); return res.json({ success: true, message: 'Mapping deleted' }); } catch (error) { return res.status(500).json({ success: false, message: 'Failed to delete mapping', error: error.message }); } };

const getAllUsers = async (req, res) => {
  try {
    const page = parseInt(req.query.page, 10) || 1; const limit = parseInt(req.query.limit, 10) || 20; const offset = (page - 1) * limit;
    const rows = await db.query(`SELECT u.user_id,u.name,u.email,IF(u.is_admin = TRUE, 'admin', 'user') AS role,u.is_active,u.created_at,COUNT(DISTINCT wh.history_id) AS workouts_logged,COALESCE(SUM(wh.actual_calories_burned), 0) AS total_calories FROM users u LEFT JOIN workout_history wh ON wh.user_id = u.user_id GROUP BY u.user_id ORDER BY u.created_at DESC LIMIT ? OFFSET ?`, [limit, offset]);
    const count = await db.query('SELECT COUNT(*) AS total FROM users');
    return res.json({ success: true, data: rows, pagination: toPagination(page, limit, count[0].total) });
  } catch (error) { return res.status(500).json({ success: false, message: 'Failed to fetch users', error: error.message }); }
};

const updateUserRole = async (req, res) => { try { const { role } = req.body; if (!['user', 'admin'].includes(role)) return res.status(400).json({ success: false, message: 'Role must be user or admin' }); await db.query('UPDATE users SET is_admin = ?, updated_at = NOW() WHERE user_id = ?', [role === 'admin' ? 1 : 0, req.params.userId]); return res.json({ success: true, message: 'User role updated' }); } catch (error) { return res.status(500).json({ success: false, message: 'Failed to update role', error: error.message }); } };
const deactivateUser = async (req, res) => { try { await db.query('UPDATE users SET is_active = FALSE, updated_at = NOW() WHERE user_id = ?', [req.params.userId]); return res.json({ success: true, message: 'User deactivated' }); } catch (error) { return res.status(500).json({ success: false, message: 'Failed to deactivate user', error: error.message }); } };

const getAdminDashboardStats = async (_req, res) => { try { const stats = await db.query(`SELECT (SELECT COUNT(*) FROM users) AS total_users,(SELECT COUNT(*) FROM users WHERE is_active = TRUE) AS active_users,(SELECT COUNT(*) FROM exercises WHERE is_active = TRUE) AS total_exercises,(SELECT COUNT(*) FROM workouts WHERE is_active = TRUE) AS total_workouts,(SELECT COUNT(*) FROM diet_plans WHERE is_active = TRUE) AS total_diets,(SELECT COUNT(*) FROM workout_history WHERE DATE(created_at) = CURDATE()) AS workouts_today,(SELECT COALESCE(SUM(actual_calories_burned), 0) FROM workout_history WHERE DATE(created_at) = CURDATE()) AS calories_today,(SELECT COUNT(*) FROM recommendations WHERE is_viewed = FALSE) AS pending_recommendations`); return res.json({ success: true, data: stats[0] }); } catch (error) { return res.status(500).json({ success: false, message: 'Failed to fetch dashboard stats', error: error.message }); } };
const getAuditLogs = async (_req, res) => res.json({ success: true, data: [], pagination: { page: 1, limit: 50, total: 0, pages: 0 } });

module.exports = { getAllExercises, getExerciseById, createExercise, updateExercise, deleteExercise, uploadExerciseVideo, deleteExerciseMedia, getAllWorkouts, getWorkoutById, createWorkout, updateWorkout, deleteWorkout, uploadWorkoutVideo, getAllDietPlans, createDietPlan, updateDietPlan, deleteDietPlan, getRecommendationMappings, createRecommendationMapping, updateRecommendationMapping, deleteRecommendationMapping, getAllUsers, updateUserRole, deactivateUser, getAdminDashboardStats, getAuditLogs };
