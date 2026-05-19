// ================================================================================
// CLUTCH ADMIN CONTROLLER
// Comprehensive admin operations for exercise, workout, diet management
// ================================================================================

import pool from '../config/database.js';
import cloudinary from 'cloudinary';

// Configure Cloudinary
cloudinary.config({
  cloud_name: process.env.CLOUDINARY_CLOUD_NAME,
  api_key: process.env.CLOUDINARY_API_KEY,
  api_secret: process.env.CLOUDINARY_API_SECRET,
});

// ================================================================================
// EXERCISE MANAGEMENT APIs
// ================================================================================

export const getAllExercises = async (req, res) => {
  try {
    const { page = 1, limit = 20, search = '', category = '', muscle = '', difficulty = '' } = req.query;
    const offset = (page - 1) * limit;

    let query = `
      SELECT
        e.exercise_id, e.name, e.description, e.difficulty_level,
        e.calorie_burn_per_set, e.reps_range, e.sets_recommended,
        m.muscle_name, e.is_active, e.popularity_score, COUNT(em.media_id) as media_count
      FROM exercises e
      LEFT JOIN muscle_groups m ON e.muscle_id = m.muscle_id
      LEFT JOIN exercise_media em ON e.exercise_id = em.exercise_id
      WHERE 1=1
    `;

    const params = [];

    if (search) {
      query += ' AND e.name LIKE ?';
      params.push(`%${search}%`);
    }

    if (difficulty) {
      query += ' AND e.difficulty_level = ?';
      params.push(difficulty);
    }

    if (muscle) {
      query += ' AND m.muscle_name = ?';
      params.push(muscle);
    }

    query += ' GROUP BY e.exercise_id ORDER BY e.popularity_score DESC LIMIT ? OFFSET ?';
    params.push(parseInt(limit), offset);

    const [exercises] = await pool.query(query, params);

    // Get total count
    let countQuery = 'SELECT COUNT(*) as total FROM exercises e WHERE 1=1';
    if (search) countQuery += ' AND e.name LIKE ?';
    if (difficulty) countQuery += ' AND e.difficulty_level = ?';
    if (muscle) countQuery += ' AND e.muscle_id = ?';

    const [[{ total }]] = await pool.query(countQuery, params.slice(0, -2));

    res.json({
      success: true,
      data: exercises,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total,
        pages: Math.ceil(total / limit)
      }
    });
  } catch (error) {
    console.error('Error fetching exercises:', error);
    res.status(500).json({ success: false, message: error.message });
  }
};

export const getExerciseById = async (req, res) => {
  try {
    const { exerciseId } = req.params;

    const [exercise] = await pool.query(`
      SELECT
        e.*,
        m.muscle_name,
        eq.equipment_name
      FROM exercises e
      LEFT JOIN muscle_groups m ON e.muscle_id = m.muscle_id
      LEFT JOIN equipment_types eq ON e.primary_equipment_id = eq.equipment_id
      WHERE e.exercise_id = ?
    `, [exerciseId]);

    if (exercise.length === 0) {
      return res.status(404).json({ success: false, message: 'Exercise not found' });
    }

    // Get media files
    const [media] = await pool.query(
      'SELECT * FROM exercise_media WHERE exercise_id = ? ORDER BY is_primary DESC',
      [exerciseId]
    );

    res.json({
      success: true,
      data: {
        ...exercise[0],
        media
      }
    });
  } catch (error) {
    console.error('Error fetching exercise:', error);
    res.status(500).json({ success: false, message: error.message });
  }
};

export const createExercise = async (req, res) => {
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    const {
      name, description, muscle_id, difficulty_level,
      calorie_burn_per_set, reps_range, sets_recommended,
      rest_seconds, form_tips, common_mistakes
    } = req.body;

    // Validate required fields
    if (!name || !muscle_id) {
      return res.status(400).json({
        success: false,
        message: 'Name and muscle group are required'
      });
    }

    const [result] = await connection.query(`
      INSERT INTO exercises (
        name, description, muscle_id, difficulty_level,
        calorie_burn_per_set, reps_range, sets_recommended,
        rest_seconds, form_tips, common_mistakes, is_active
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `, [
      name, description, muscle_id, difficulty_level || 'Beginner',
      calorie_burn_per_set || 5, reps_range || '10-12', sets_recommended || 3,
      rest_seconds || 60, form_tips, common_mistakes, true
    ]);

    // Log admin action
    await connection.query(`
      INSERT INTO admin_audit_logs (
        admin_user_id, action_type, entity_type, entity_id, entity_name, new_values, status
      ) VALUES (?, ?, ?, ?, ?, ?, ?)
    `, [
      req.user.user_id, 'CREATE', 'Exercise', result.insertId, name,
      JSON.stringify(req.body), 'Success'
    ]);

    await connection.commit();

    res.status(201).json({
      success: true,
      message: 'Exercise created successfully',
      data: { exercise_id: result.insertId }
    });

  } catch (error) {
    await connection.rollback();
    console.error('Error creating exercise:', error);
    res.status(500).json({ success: false, message: error.message });
  } finally {
    connection.release();
  }
};

export const updateExercise = async (req, res) => {
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    const { exerciseId } = req.params;
    const updates = req.body;

    // Get old values for audit
    const [oldExercise] = await connection.query(
      'SELECT * FROM exercises WHERE exercise_id = ?',
      [exerciseId]
    );

    if (oldExercise.length === 0) {
      return res.status(404).json({ success: false, message: 'Exercise not found' });
    }

    // Build update query
    const updateFields = Object.keys(updates)
      .filter(key => key !== 'exercise_id')
      .map(key => `${key} = ?`)
      .join(', ');

    const updateValues = Object.values(updates).filter((_, idx) => !Object.keys(updates)[idx].includes('exercise_id'));

    if (updateFields) {
      await connection.query(
        `UPDATE exercises SET ${updateFields}, updated_at = NOW() WHERE exercise_id = ?`,
        [...updateValues, exerciseId]
      );
    }

    // Log admin action
    await connection.query(`
      INSERT INTO admin_audit_logs (
        admin_user_id, action_type, entity_type, entity_id, entity_name,
        old_values, new_values, status
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    `, [
      req.user.user_id, 'UPDATE', 'Exercise', exerciseId,
      oldExercise[0].name, JSON.stringify(oldExercise[0]),
      JSON.stringify(updates), 'Success'
    ]);

    await connection.commit();

    res.json({
      success: true,
      message: 'Exercise updated successfully'
    });

  } catch (error) {
    await connection.rollback();
    console.error('Error updating exercise:', error);
    res.status(500).json({ success: false, message: error.message });
  } finally {
    connection.release();
  }
};

export const deleteExercise = async (req, res) => {
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    const { exerciseId } = req.params;

    const [exercise] = await connection.query(
      'SELECT * FROM exercises WHERE exercise_id = ?',
      [exerciseId]
    );

    if (exercise.length === 0) {
      return res.status(404).json({ success: false, message: 'Exercise not found' });
    }

    // Soft delete
    await connection.query(
      'UPDATE exercises SET is_active = FALSE WHERE exercise_id = ?',
      [exerciseId]
    );

    // Log admin action
    await connection.query(`
      INSERT INTO admin_audit_logs (
        admin_user_id, action_type, entity_type, entity_id, entity_name,
        old_values, status
      ) VALUES (?, ?, ?, ?, ?, ?, ?)
    `, [
      req.user.user_id, 'DELETE', 'Exercise', exerciseId,
      exercise[0].name, JSON.stringify(exercise[0]), 'Success'
    ]);

    await connection.commit();

    res.json({
      success: true,
      message: 'Exercise deleted successfully'
    });

  } catch (error) {
    await connection.rollback();
    console.error('Error deleting exercise:', error);
    res.status(500).json({ success: false, message: error.message });
  } finally {
    connection.release();
  }
};

// ================================================================================
// EXERCISE MEDIA MANAGEMENT (Cloudinary Integration)
// ================================================================================

export const uploadExerciseVideo = async (req, res) => {
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    const { exerciseId } = req.params;
    const { title = '', description = '' } = req.body;

    if (!req.file) {
      return res.status(400).json({ success: false, message: 'No file provided' });
    }

    // Upload to Cloudinary
    const uploadResult = await cloudinary.v2.uploader.upload(req.file.path, {
      resource_type: 'video',
      folder: `clutch-fitness/exercises/${exerciseId}`,
      public_id: `${Date.now()}`,
      eager: [
        { width: 300, height: 300, crop: 'fill', quality: 'auto' }
      ]
    });

    // Delete temporary file
    fs.unlinkSync(req.file.path);

    // Save to database
    const [result] = await connection.query(`
      INSERT INTO exercise_media (
        exercise_id, media_type, media_url, cloudinary_id,
        title, description, duration_seconds, upload_date, uploaded_by, is_active
      ) VALUES (?, ?, ?, ?, ?, ?, ?, NOW(), ?, ?)
    `, [
      exerciseId, 'video', uploadResult.secure_url,
      uploadResult.public_id, title, description,
      uploadResult.duration || 0, req.user.user_id, true
    ]);

    // Log admin action
    await connection.query(`
      INSERT INTO admin_audit_logs (
        admin_user_id, action_type, entity_type, entity_id, entity_name, new_values, status
      ) VALUES (?, ?, ?, ?, ?, ?, ?)
    `, [
      req.user.user_id, 'UPLOAD_MEDIA', 'ExerciseMedia', result.insertId,
      `${exerciseId}-video`, JSON.stringify({ cloudinary_id: uploadResult.public_id }),
      'Success'
    ]);

    await connection.commit();

    res.json({
      success: true,
      message: 'Video uploaded successfully',
      data: {
        media_id: result.insertId,
        url: uploadResult.secure_url,
        cloudinary_id: uploadResult.public_id
      }
    });

  } catch (error) {
    await connection.rollback();
    console.error('Error uploading video:', error);
    res.status(500).json({ success: false, message: error.message });
  } finally {
    connection.release();
  }
};

export const deleteExerciseMedia = async (req, res) => {
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    const { mediaId } = req.params;

    const [media] = await connection.query(
      'SELECT * FROM exercise_media WHERE media_id = ?',
      [mediaId]
    );

    if (media.length === 0) {
      return res.status(404).json({ success: false, message: 'Media not found' });
    }

    // Delete from Cloudinary
    if (media[0].cloudinary_id) {
      await cloudinary.v2.uploader.destroy(media[0].cloudinary_id, {
        resource_type: 'video'
      });
    }

    // Delete from database
    await connection.query(
      'DELETE FROM exercise_media WHERE media_id = ?',
      [mediaId]
    );

    // Log admin action
    await connection.query(`
      INSERT INTO admin_audit_logs (
        admin_user_id, action_type, entity_type, entity_id, old_values, status
      ) VALUES (?, ?, ?, ?, ?, ?)
    `, [
      req.user.user_id, 'DELETE_MEDIA', 'ExerciseMedia', mediaId,
      JSON.stringify(media[0]), 'Success'
    ]);

    await connection.commit();

    res.json({
      success: true,
      message: 'Media deleted successfully'
    });

  } catch (error) {
    await connection.rollback();
    console.error('Error deleting media:', error);
    res.status(500).json({ success: false, message: error.message });
  } finally {
    connection.release();
  }
};

// ================================================================================
// WORKOUT MANAGEMENT APIs
// ================================================================================

export const getAllWorkouts = async (req, res) => {
  try {
    const { page = 1, limit = 20, search = '', category = '', difficulty = '' } = req.query;
    const offset = (page - 1) * limit;

    let query = `
      SELECT
        w.workout_id, w.name, w.description, w.difficulty,
        w.duration, w.calories_burn, w.workout_type,
        wc.category_name, w.is_active, w.popularity_score,
        COUNT(DISTINCT we.exercise_id) as exercise_count
      FROM workouts w
      LEFT JOIN workout_categories wc ON w.workout_category_id = wc.workout_category_id
      LEFT JOIN workout_exercises we ON w.workout_id = we.workout_id
      WHERE 1=1
    `;

    const params = [];

    if (search) {
      query += ' AND w.name LIKE ?';
      params.push(`%${search}%`);
    }

    if (difficulty) {
      query += ' AND w.difficulty = ?';
      params.push(difficulty);
    }

    if (category) {
      query += ' AND wc.category_name = ?';
      params.push(category);
    }

    query += ' GROUP BY w.workout_id ORDER BY w.popularity_score DESC LIMIT ? OFFSET ?';
    params.push(parseInt(limit), offset);

    const [workouts] = await pool.query(query, params);

    // Get total count
    let countQuery = 'SELECT COUNT(*) as total FROM workouts w WHERE 1=1';
    if (search) countQuery += ' AND w.name LIKE ?';
    if (difficulty) countQuery += ' AND w.difficulty = ?';
    if (category) countQuery += ' AND w.workout_category_id = ?';

    const [[{ total }]] = await pool.query(countQuery, params.slice(0, -2));

    res.json({
      success: true,
      data: workouts,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total,
        pages: Math.ceil(total / limit)
      }
    });
  } catch (error) {
    console.error('Error fetching workouts:', error);
    res.status(500).json({ success: false, message: error.message });
  }
};

export const createWorkout = async (req, res) => {
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    const {
      name, description, duration, difficulty,
      workout_category_id, intensity_level, workout_type,
      experience_level, estimated_calories_burned,
      exercises // Array of {exercise_id, sets, reps, weight}
    } = req.body;

    if (!name) {
      return res.status(400).json({ success: false, message: 'Workout name is required' });
    }

    const [result] = await connection.query(`
      INSERT INTO workouts (
        name, description, duration, difficulty,
        workout_category_id, intensity_level, workout_type,
        experience_level, estimated_calories_burned, is_active
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `, [
      name, description, duration || 60, difficulty || 'Intermediate',
      workout_category_id || null, intensity_level || 'Medium',
      workout_type || 'Mixed', experience_level || 'Beginner',
      estimated_calories_burned || 400, true
    ]);

    const workoutId = result.insertId;

    // Add exercises
    if (exercises && exercises.length > 0) {
      for (const exercise of exercises) {
        await connection.query(`
          INSERT INTO workout_exercises (workout_id, exercise_id, sets, reps, weight)
          VALUES (?, ?, ?, ?, ?)
        `, [workoutId, exercise.exercise_id, exercise.sets || 3, exercise.reps || 10, exercise.weight || null]);
      }
    }

    // Log admin action
    await connection.query(`
      INSERT INTO admin_audit_logs (
        admin_user_id, action_type, entity_type, entity_id, entity_name, new_values, status
      ) VALUES (?, ?, ?, ?, ?, ?, ?)
    `, [
      req.user.user_id, 'CREATE', 'Workout', workoutId, name,
      JSON.stringify(req.body), 'Success'
    ]);

    await connection.commit();

    res.status(201).json({
      success: true,
      message: 'Workout created successfully',
      data: { workout_id: workoutId }
    });

  } catch (error) {
    await connection.rollback();
    console.error('Error creating workout:', error);
    res.status(500).json({ success: false, message: error.message });
  } finally {
    connection.release();
  }
};

// Similar pattern for updateWorkout, deleteWorkout...
// (Code continues with similar patterns for Diet Plans, Recommendations, Users)

// ================================================================================
// DIET PLAN MANAGEMENT APIs
// ================================================================================

export const getAllDietPlans = async (req, res) => {
  try {
    const { page = 1, limit = 20, search = '', goal = '', fitness_level = '' } = req.query;
    const offset = (page - 1) * limit;

    let query = `
      SELECT
        d.diet_id, d.plan_name, d.goal_type, d.fitness_level,
        d.calories, d.protein, d.carbs, d.fat,
        d.difficulty_level, d.is_active, d.views,
        dc.category_name
      FROM diet_plans d
      LEFT JOIN diet_categories dc ON d.diet_category_id = dc.diet_category_id
      WHERE 1=1
    `;

    const params = [];

    if (search) {
      query += ' AND d.plan_name LIKE ?';
      params.push(`%${search}%`);
    }

    if (goal) {
      query += ' AND d.goal_type = ?';
      params.push(goal);
    }

    if (fitness_level) {
      query += ' AND d.fitness_level = ?';
      params.push(fitness_level);
    }

    query += ' ORDER BY d.views DESC LIMIT ? OFFSET ?';
    params.push(parseInt(limit), offset);

    const [diets] = await pool.query(query, params);

    // Get total count
    let countQuery = 'SELECT COUNT(*) as total FROM diet_plans d WHERE 1=1';
    if (search) countQuery += ' AND d.plan_name LIKE ?';
    if (goal) countQuery += ' AND d.goal_type = ?';
    if (fitness_level) countQuery += ' AND d.fitness_level = ?';

    const [[{ total }]] = await pool.query(countQuery, params.slice(0, -2));

    res.json({
      success: true,
      data: diets,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total,
        pages: Math.ceil(total / limit)
      }
    });
  } catch (error) {
    console.error('Error fetching diet plans:', error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// ================================================================================
// RECOMMENDATION MANAGEMENT APIs
// ================================================================================

export const getRecommendationMappings = async (req, res) => {
  try {
    const { goal_type = '', fitness_level = '', recommendation_type = '' } = req.query;

    let query = `
      SELECT
        rm.mapping_id, rm.goal_type, rm.fitness_level,
        rm.bmi_min, rm.bmi_max, rm.recommendation_type,
        rm.priority_score, rm.confidence_level,
        COALESCE(w.name, e.name, d.plan_name) as entity_name,
        rm.is_active, rm.created_at, rm.updated_at
      FROM recommendation_mappings rm
      LEFT JOIN workouts w ON rm.workout_id = w.workout_id
      LEFT JOIN exercises e ON rm.exercise_id = e.exercise_id
      LEFT JOIN diet_plans d ON rm.diet_id = d.diet_id
      WHERE 1=1
    `;

    const params = [];

    if (goal_type) {
      query += ' AND rm.goal_type = ?';
      params.push(goal_type);
    }

    if (fitness_level) {
      query += ' AND rm.fitness_level = ?';
      params.push(fitness_level);
    }

    if (recommendation_type) {
      query += ' AND rm.recommendation_type = ?';
      params.push(recommendation_type);
    }

    query += ' ORDER BY rm.priority_score DESC';

    const [mappings] = await pool.query(query, params);

    res.json({
      success: true,
      data: mappings
    });
  } catch (error) {
    console.error('Error fetching recommendations:', error);
    res.status(500).json({ success: false, message: error.message });
  }
};

export const createRecommendationMapping = async (req, res) => {
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    const {
      goal_type, fitness_level, bmi_min, bmi_max,
      workout_id, exercise_id, diet_id,
      recommendation_type, priority_score, confidence_level,
      rationale
    } = req.body;

    if (!recommendation_type) {
      return res.status(400).json({
        success: false,
        message: 'Recommendation type is required'
      });
    }

    const [result] = await connection.query(`
      INSERT INTO recommendation_mappings (
        goal_type, fitness_level, bmi_min, bmi_max,
        workout_id, exercise_id, diet_id,
        recommendation_type, priority_score, confidence_level,
        rationale, is_active, created_by, updated_by
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `, [
      goal_type || null, fitness_level || null,
      bmi_min || 0, bmi_max || 100,
      workout_id || null, exercise_id || null, diet_id || null,
      recommendation_type, priority_score || 50, confidence_level || 0.80,
      rationale || null, true, req.user.user_id, req.user.user_id
    ]);

    // Log admin action
    await connection.query(`
      INSERT INTO admin_audit_logs (
        admin_user_id, action_type, entity_type, entity_id, new_values, status
      ) VALUES (?, ?, ?, ?, ?, ?)
    `, [
      req.user.user_id, 'CREATE', 'RecommendationMapping',
      result.insertId, JSON.stringify(req.body), 'Success'
    ]);

    await connection.commit();

    res.status(201).json({
      success: true,
      message: 'Recommendation mapping created',
      data: { mapping_id: result.insertId }
    });

  } catch (error) {
    await connection.rollback();
    console.error('Error creating recommendation:', error);
    res.status(500).json({ success: false, message: error.message });
  } finally {
    connection.release();
  }
};

// ================================================================================
// ADMIN ANALYTICS APIs
// ================================================================================

export const getAdminDashboardStats = async (req, res) => {
  try {
    const [[stats]] = await pool.query(`
      SELECT
        (SELECT COUNT(*) FROM users) as total_users,
        (SELECT COUNT(*) FROM exercises WHERE is_active = true) as total_exercises,
        (SELECT COUNT(*) FROM workouts WHERE is_active = true) as total_workouts,
        (SELECT COUNT(*) FROM diet_plans WHERE is_active = true) as total_diets,
        (SELECT COUNT(*) FROM workout_history) as total_workouts_logged,
        (SELECT SUM(calories_burned) FROM workout_history) as total_calories_burned,
        (SELECT COUNT(*) FROM recommendations) as pending_recommendations,
        (SELECT COUNT(*) FROM admin_audit_logs WHERE DATE(created_at) = CURDATE()) as today_admin_actions
    `);

    res.json({
      success: true,
      data: stats
    });
  } catch (error) {
    console.error('Error fetching stats:', error);
    res.status(500).json({ success: false, message: error.message });
  }
};

export const getAuditLogs = async (req, res) => {
  try {
    const { page = 1, limit = 50, action = '', entity_type = '' } = req.query;
    const offset = (page - 1) * limit;

    let query = `
      SELECT
        l.log_id, l.action_type, l.entity_type, l.entity_id,
        l.entity_name, u.name as admin_name, l.status,
        l.created_at
      FROM admin_audit_logs l
      JOIN users u ON l.admin_user_id = u.user_id
      WHERE 1=1
    `;

    const params = [];

    if (action) {
      query += ' AND l.action_type = ?';
      params.push(action);
    }

    if (entity_type) {
      query += ' AND l.entity_type = ?';
      params.push(entity_type);
    }

    query += ' ORDER BY l.created_at DESC LIMIT ? OFFSET ?';
    params.push(parseInt(limit), offset);

    const [logs] = await pool.query(query, params);

    // Get total
    const [[{ total }]] = await pool.query(
      'SELECT COUNT(*) as total FROM admin_audit_logs'
    );

    res.json({
      success: true,
      data: logs,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total,
        pages: Math.ceil(total / limit)
      }
    });
  } catch (error) {
    console.error('Error fetching audit logs:', error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// Export all controllers
export default {
  // Exercise Management
  getAllExercises, getExerciseById, createExercise,
  updateExercise, deleteExercise,
  uploadExerciseVideo, deleteExerciseMedia,

  // Workout Management
  getAllWorkouts, createWorkout,

  // Diet Management
  getAllDietPlans,

  // Recommendation Management
  getRecommendationMappings, createRecommendationMapping,

  // Admin Analytics
  getAdminDashboardStats, getAuditLogs
};
