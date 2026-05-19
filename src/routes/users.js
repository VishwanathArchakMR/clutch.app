const express = require('express');
const router = express.Router();
const userController = require('../controllers/userController');
const { verifyToken } = require('../middleware/auth');

// All user routes require authentication
router.use(verifyToken);

// Profile
router.get('/profile',          userController.getProfile);
router.put('/profile',          userController.updateProfile);

// Extended profile (new fields)
router.put('/profile/extended', userController.updateExtendedProfile);

// Preferences
router.get('/preferences',      userController.getPreferences);
router.put('/preferences',      userController.updatePreferences);

// Onboarding
router.post('/onboarding',      userController.completeOnboarding);

// Stats & BMI
router.get('/stats',            userController.getStats);
router.post('/calculate-bmi',   userController.calculateBMI);

// Profile completion
router.get('/profile-score',    userController.getProfileScore);

// Goals
router.get('/goals',            userController.getUserGoals);

// Progress
router.get('/progress',         userController.getProgressLogs);

// Account management
router.delete('/account',       userController.deactivateAccount);

module.exports = router;
