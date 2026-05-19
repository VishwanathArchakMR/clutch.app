const express = require('express');
const router = express.Router();
const { query } = require('../config/database');

// ============================================================
// GET ALL EXERCISES
// ============================================================
router.get('/', async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 10;
    const offset = (page - 1) * limit;
    const { muscle_group, difficulty } = req.query;

    // Build filter conditions
    let whereClause = 'WHERE e.is_active = 1';
    const params = [];

    if (muscle_group) {
      whereClause += ' AND e.muscle_group = ?';
      params.push(muscle_group);
    }

    if (difficulty) {
      whereClause += ' AND e.difficulty = ?';
      params.push(difficulty);
    }

    // Get total count
    const countSql = `SELECT COUNT(*) as total FROM exercises e ${whereClause}`;
    const countResult = await query(countSql, params);
    const total = countResult[0].total;

    // Get paginated exercises
    const sql = `
      SELECT
        e.exercise_id,
        e.exercise_name,
        e.muscle_group,
        e.body_part,
        e.equipment,
        e.difficulty,
        e.calories_burned_per_set,
        e.instructions,
        e.common_mistakes,
        e.exercise_video_url,
        e.thumbnail_url,
        e.created_at
      FROM exercises e
      ${whereClause}
      ORDER BY e.created_at DESC
      LIMIT ? OFFSET ?
    `;

    params.push(limit, offset);
    const results = await query(sql, params);

    res.json({
      success: true,
      data: results,
      pagination: {
        page,
        limit,
        total,
        pages: Math.ceil(total / limit)
      }
    });
  } catch (error) {
    console.error('Error fetching exercises:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch exercises',
      error: error.message
    });
  }
});

// ============================================================
// GET EXERCISE BY ID
// ============================================================
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;

    const sql = `
      SELECT
        e.exercise_id,
        e.exercise_name,
        e.muscle_group,
        e.body_part,
        e.equipment,
        e.difficulty,
        e.calories_burned_per_set,
        e.duration_seconds,
        e.instructions,
        e.common_mistakes,
        e.exercise_video_url,
        e.thumbnail_url,
        e.created_at
      FROM exercises e
      WHERE e.exercise_id = ? AND e.is_active = 1
    `;

    const results = await query(sql, [id]);

    if (!results || results.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Exercise not found'
      });
    }

    res.json({
      success: true,
      data: results[0]
    });
  } catch (error) {
    console.error('Error fetching exercise:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch exercise',
      error: error.message
    });
  }
});

// ============================================================
// CREATE NEW EXERCISE
// ============================================================
router.post('/', async (req, res) => {
  try {
    const { exercise_name, muscle_group, body_part, equipment, difficulty, calories_burned_per_set, instructions, common_mistakes } = req.body;

    // Validation
    if (!exercise_name || !muscle_group || !body_part || !equipment || !calories_burned_per_set || !instructions) {
      return res.status(400).json({
        success: false,
        message: 'Missing required fields'
      });
    }

    const sql = `
      INSERT INTO exercises (
        exercise_name,
        muscle_group,
        body_part,
        equipment,
        difficulty,
        calories_burned_per_set,
        instructions,
        common_mistakes,
        is_active
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1)
    `;

    const results = await query(sql, [
      exercise_name,
      muscle_group,
      body_part,
      equipment,
      difficulty || 'Beginner',
      calories_burned_per_set,
      instructions,
      common_mistakes || null
    ]);

    res.status(201).json({
      success: true,
      message: 'Exercise created successfully',
      data: {
        exercise_id: results.insertId,
        exercise_name
      }
    });
  } catch (error) {
    console.error('Error creating exercise:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to create exercise',
      error: error.message
    });
  }
});

module.exports = router;
