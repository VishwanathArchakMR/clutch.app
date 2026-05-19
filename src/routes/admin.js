// ================================================================================
// ADMIN ROUTES
// Comprehensive admin management endpoints for exercises, workouts, diets, etc.
// ================================================================================

const express = require('express');
const router = express.Router();
const { requireAdmin } = require('../middleware/auth');
let uploadVideoMiddleware = (req, res, next) => next();
try {
  const multer = require('multer');
  const upload = multer({ dest: 'C:\\tmp' });
  uploadVideoMiddleware = upload.single('video');
} catch (_err) {
  // Optional dependency in local-dev: API still supports `video_url` body fallback.
}

// Import admin controller functions
const {
  // Exercise Management
  getAllExercises,
  getExerciseById,
  createExercise,
  updateExercise,
  deleteExercise,
  uploadExerciseVideo,
  deleteExerciseMedia,

  // Workout Management
  getAllWorkouts,
  getWorkoutById,
  createWorkout,
  updateWorkout,
  deleteWorkout,
  uploadWorkoutVideo,

  // Diet Plan Management
  getAllDietPlans,
  createDietPlan,
  updateDietPlan,
  deleteDietPlan,

  // Recommendation Management
  getRecommendationMappings,
  createRecommendationMapping,
  updateRecommendationMapping,
  deleteRecommendationMapping,

  // Admin Analytics
  getAdminDashboardStats,
  getAuditLogs,

  // User Management
  getAllUsers,
  updateUserRole,
  deactivateUser
} = require('../controllers/adminController.js');

// ================================================================================
// MIDDLEWARE PROTECTION: All admin routes require admin role
// ================================================================================
router.use(requireAdmin);

// ================================================================================
// EXERCISE MANAGEMENT ENDPOINTS
// ================================================================================

/**
 * GET /api/admin/exercises
 * Retrieve all exercises with pagination, search, filters
 * Query params: page, limit, search, category, muscle, difficulty
 */
router.get('/exercises', getAllExercises);

/**
 * GET /api/admin/exercises/:exerciseId
 * Retrieve single exercise with full details and media
 */
router.get('/exercises/:exerciseId', getExerciseById);

/**
 * POST /api/admin/exercises
 * Create new exercise
 * Body: { name, description, muscle_id, primary_equipment_id, difficulty_level, ... }
 */
router.post('/exercises', createExercise);

/**
 * PUT /api/admin/exercises/:exerciseId
 * Update exercise details
 */
router.put('/exercises/:exerciseId', updateExercise);

/**
 * DELETE /api/admin/exercises/:exerciseId
 * Soft delete exercise (marks as inactive)
 */
router.delete('/exercises/:exerciseId', deleteExercise);

/**
 * POST /api/admin/exercises/:exerciseId/upload-video
 * Upload exercise video to Cloudinary
 * Form data: video (multipart file)
 */
router.post('/exercises/:exerciseId/upload-video', uploadVideoMiddleware, uploadExerciseVideo);

/**
 * DELETE /api/admin/exercises/:exerciseId/media/:mediaId
 * Delete exercise media from Cloudinary
 */
router.delete('/exercises/:exerciseId/media/:mediaId', deleteExerciseMedia);

// ================================================================================
// WORKOUT MANAGEMENT ENDPOINTS
// ================================================================================

/**
 * GET /api/admin/workouts
 * Retrieve all workouts with pagination and filters
 * Query params: page, limit, category, difficulty
 */
router.get('/workouts', getAllWorkouts);

/**
 * GET /api/admin/workouts/:workoutId
 * Retrieve single workout with full exercises_data
 */
router.get('/workouts/:workoutId', getWorkoutById);

/**
 * POST /api/admin/workouts
 * Create new workout program
 * Body: { name, description, category_id, exercises: [...] }
 */
router.post('/workouts', createWorkout);

/**
 * PUT /api/admin/workouts/:workoutId
 * Update workout details and exercise mapping
 */
router.put('/workouts/:workoutId', updateWorkout);

/**
 * DELETE /api/admin/workouts/:workoutId
 * Soft delete workout
 */
router.delete('/workouts/:workoutId', deleteWorkout);
router.post('/workouts/:workoutId/upload-video', uploadVideoMiddleware, uploadWorkoutVideo);

// ================================================================================
// DIET PLAN MANAGEMENT ENDPOINTS
// ================================================================================

/**
 * GET /api/admin/diet-plans
 * Retrieve all diet plans with pagination
 * Query params: page, limit, category
 */
router.get('/diet-plans', getAllDietPlans);

/**
 * POST /api/admin/diet-plans
 * Create new diet plan
 * Body: { name, description, category_id, macros: { protein, carbs, fat }, calories, ... }
 */
router.post('/diet-plans', createDietPlan);

/**
 * PUT /api/admin/diet-plans/:dietPlanId
 * Update diet plan details
 */
router.put('/diet-plans/:dietPlanId', updateDietPlan);

/**
 * DELETE /api/admin/diet-plans/:dietPlanId
 * Soft delete diet plan
 */
router.delete('/diet-plans/:dietPlanId', deleteDietPlan);

// ================================================================================
// RECOMMENDATION MAPPING MANAGEMENT
// ================================================================================

/**
 * GET /api/admin/recommendations/mappings
 * Retrieve all recommendation mappings
 * Shows the logic for auto-generating recommendations based on user profile
 */
router.get('/recommendations/mappings', getRecommendationMappings);

/**
 * POST /api/admin/recommendations/mappings
 * Create new recommendation mapping rule
 * Body: { goal_id, bmi_min, bmi_max, fitness_level, exercise_id, weight, diet_plan_id }
 */
router.post('/recommendations/mappings', createRecommendationMapping);

/**
 * PUT /api/admin/recommendations/mappings/:mappingId
 * Update recommendation mapping rule
 */
router.put('/recommendations/mappings/:mappingId', updateRecommendationMapping);

/**
 * DELETE /api/admin/recommendations/mappings/:mappingId
 * Delete recommendation mapping rule
 */
router.delete('/recommendations/mappings/:mappingId', deleteRecommendationMapping);

// ================================================================================
// USER MANAGEMENT ENDPOINTS
// ================================================================================

/**
 * GET /api/admin/users
 * Retrieve all users with pagination
 * Query params: page, limit, search, status
 */
router.get('/users', getAllUsers);

/**
 * PUT /api/admin/users/:userId/role
 * Update user role (user, admin, moderator)
 * Body: { role }
 */
router.put('/users/:userId/role', updateUserRole);

/**
 * PUT /api/admin/users/:userId/deactivate
 * Deactivate user account
 */
router.put('/users/:userId/deactivate', deactivateUser);

// ================================================================================
// ADMIN ANALYTICS & REPORTING
// ================================================================================

/**
 * GET /api/admin/dashboard/stats
 * Retrieve dashboard statistics
 * Returns: total users, workouts, calories, exercises, diets, recommendations, etc.
 */
router.get('/dashboard/stats', getAdminDashboardStats);

/**
 * GET /api/admin/audit-logs
 * Retrieve audit logs of all admin actions
 * Query params: page, limit, admin_id, action_type, startDate, endDate
 * Shows: what was changed, by whom, when, before/after values
 */
router.get('/audit-logs', getAuditLogs);

// ================================================================================
// ERROR HANDLING FOR ADMIN ROUTES
// ================================================================================
router.use((error, req, res, next) => {
  console.error('Admin route error:', error);

  res.status(error.statusCode || 500).json({
    success: false,
    message: error.message || 'Admin operation failed',
    error: process.env.NODE_ENV === 'development' ? error.stack : undefined
  });
});

module.exports = router;
