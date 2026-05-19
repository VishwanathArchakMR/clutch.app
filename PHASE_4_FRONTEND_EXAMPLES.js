/**
 * Phase 4: Frontend Integration Examples
 * React/JavaScript code examples for calling all 19 API endpoints
 *
 * Usage: Copy these examples and adapt them to your frontend components
 */

// ============================================
// API CLIENT CONFIGURATION
// ============================================

import axios from 'axios';

const API_BASE_URL = process.env.REACT_APP_API_URL || 'http://localhost:5000/api';

// Create axios instance with default config
const apiClient = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json'
  }
});

// Add token to requests
apiClient.interceptors.request.use((config) => {
  const token = localStorage.getItem('authToken');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

export default apiClient;

// ============================================
// USER PROFILE & ONBOARDING SERVICES
// ============================================

/**
 * 1. Get User Complete Profile
 * GET /api/users/:id/profile
 */
export async function getUserProfile(userId) {
  try {
    const response = await apiClient.get(`/users/${userId}/profile`);
    return response.data.data;
  } catch (error) {
    console.error('Error fetching user profile:', error);
    throw error;
  }
}

/**
 * 2. Update User Profile
 * PUT /api/users/:id/profile
 */
export async function updateUserProfile(userId, profileData) {
  try {
    const response = await apiClient.put(`/users/${userId}/profile`, profileData);
    return response.data;
  } catch (error) {
    console.error('Error updating user profile:', error);
    throw error;
  }
}

/**
 * Example: Update user profile
 */
export async function updateUserProfileExample(userId) {
  const profileData = {
    height: 175,
    weight: 75.5,
    age: 28,
    gender: 'Male',
    fitness_level: 'Intermediate',
    workout_frequency_per_week: 4,
    body_condition: 'Moderately Active',
    target_body_type: 'Athletic',
    workout_preference: 'Gym',
    available_workout_time: 60, // minutes
    expected_timeline_weeks: 12,
    medical_limitations: 'None',
    body_fat_percentage: 18.5,
    chest_measurement: 95,
    waist_measurement: 80,
    hip_measurement: 90,
    arm_measurement: 32,
    thigh_measurement: 55
  };

  return updateUserProfile(userId, profileData);
}

/**
 * 3. Get Onboarding Progress
 * GET /api/users/:id/onboarding/progress
 */
export async function getOnboardingProgress(userId) {
  try {
    const response = await apiClient.get(`/users/${userId}/onboarding/progress`);
    return response.data.data;
  } catch (error) {
    console.error('Error fetching onboarding progress:', error);
    throw error;
  }
}

/**
 * 4. Update Onboarding Step
 * PUT /api/users/:id/onboarding/:step
 */
export async function updateOnboardingStep(userId, step, stepData = {}) {
  try {
    const response = await apiClient.put(
      `/users/${userId}/onboarding/${step}`,
      stepData
    );
    return response.data;
  } catch (error) {
    console.error(`Error updating onboarding ${step}:`, error);
    throw error;
  }
}

/**
 * Example: Complete onboarding steps
 */
export async function completeOnboardingSteps(userId) {
  // Step 1: Basic Info
  await updateOnboardingStep(userId, 'step_1', {
    age: 28,
    gender: 'Male'
  });

  // Step 2: Physical Profile
  await updateOnboardingStep(userId, 'step_2', {
    height: 175,
    weight: 75.5,
    body_fat_percentage: 18.5
  });

  // Step 3: Fitness Profile
  await updateOnboardingStep(userId, 'step_3', {
    fitness_level: 'Intermediate',
    workout_frequency_per_week: 4
  });

  // Step 4: Goals
  await updateOnboardingStep(userId, 'step_4', {
    goal_id: 1 // Muscle Gain
  });

  // Step 5: Preferences
  await updateOnboardingStep(userId, 'step_5', {
    workout_preference: 'Gym',
    available_workout_time: 60
  });

  // Step 6: Medical (Optional)
  await updateOnboardingStep(userId, 'step_6', {
    medical_limitations: 'None'
  });
}

/**
 * 5. Get Profile Completion Percentage
 * GET /api/users/:id/profile/completion
 */
export async function getProfileCompletion(userId) {
  try {
    const response = await apiClient.get(`/users/${userId}/profile/completion`);
    return response.data.data.profile_completion_percentage;
  } catch (error) {
    console.error('Error fetching profile completion:', error);
    throw error;
  }
}

// ============================================
// RECOMMENDATIONS SERVICES
// ============================================

/**
 * 6. Get Recommended Workouts
 * GET /api/recommendations/workouts?limit=6
 */
export async function getRecommendedWorkouts(limit = 6) {
  try {
    const response = await apiClient.get(
      `/recommendations/workouts?limit=${limit}`
    );
    return response.data.data;
  } catch (error) {
    console.error('Error fetching workout recommendations:', error);
    throw error;
  }
}

/**
 * 7. Get Recommended Diets
 * GET /api/recommendations/diets?limit=5
 */
export async function getRecommendedDiets(limit = 5) {
  try {
    const response = await apiClient.get(
      `/recommendations/diets?limit=${limit}`
    );
    return response.data.data;
  } catch (error) {
    console.error('Error fetching diet recommendations:', error);
    throw error;
  }
}

// ============================================
// PROGRESS & ANALYTICS SERVICES
// ============================================

/**
 * 8. Log Daily Progress
 * POST /api/progress/daily-log
 */
export async function logDailyProgress(progressData) {
  try {
    const response = await apiClient.post('/progress/daily-log', progressData);
    return response.data;
  } catch (error) {
    console.error('Error logging daily progress:', error);
    throw error;
  }
}

/**
 * Example: Log daily progress
 */
export async function logDailyProgressExample() {
  const progressData = {
    weight: 75.5,
    body_fat_percentage: 18.5,
    water_intake_liters: 3.5,
    calories_consumed: 2000,
    calories_burned: 500,
    workouts_completed: 2,
    diet_plans_completed: 1,
    mood: 'Great',
    energy_level: 8,
    sleep_hours: 8.0,
    notes: 'Great workout today, feeling energized'
  };

  return logDailyProgress(progressData);
}

/**
 * 9. Get Progress Analytics
 * GET /api/progress/analytics
 */
export async function getProgressAnalytics() {
  try {
    const response = await apiClient.get('/progress/analytics');
    return response.data.data;
  } catch (error) {
    console.error('Error fetching progress analytics:', error);
    throw error;
  }
}

/**
 * 10. Get Goal Progress
 * GET /api/progress/goal-progress
 */
export async function getGoalProgress() {
  try {
    const response = await apiClient.get('/progress/goal-progress');
    return response.data.data.progress_percentage;
  } catch (error) {
    console.error('Error fetching goal progress:', error);
    throw error;
  }
}

/**
 * 11. Get Weight Trend Data
 * GET /api/progress/weight-trend?days=30
 */
export async function getWeightTrend(days = 30) {
  try {
    const response = await apiClient.get(`/progress/weight-trend?days=${days}`);
    return response.data.data;
  } catch (error) {
    console.error('Error fetching weight trend:', error);
    throw error;
  }
}

// ============================================
// NOTIFICATIONS SERVICES
// ============================================

/**
 * 12. Get User Notifications
 * GET /api/notifications?limit=10&unread_only=false
 */
export async function getNotifications(limit = 10, unreadOnly = false) {
  try {
    const response = await apiClient.get(
      `/notifications?limit=${limit}&unread_only=${unreadOnly}`
    );
    return response.data.data;
  } catch (error) {
    console.error('Error fetching notifications:', error);
    throw error;
  }
}

/**
 * 13. Mark Notification as Read
 * PUT /api/notifications/:id/read
 */
export async function markNotificationAsRead(notificationId) {
  try {
    const response = await apiClient.put(`/notifications/${notificationId}/read`);
    return response.data;
  } catch (error) {
    console.error('Error marking notification as read:', error);
    throw error;
  }
}

/**
 * 14. Delete Notification
 * DELETE /api/notifications/:id
 */
export async function deleteNotification(notificationId) {
  try {
    const response = await apiClient.delete(`/notifications/${notificationId}`);
    return response.data;
  } catch (error) {
    console.error('Error deleting notification:', error);
    throw error;
  }
}

// ============================================
// ADMIN SERVICES (Admin Only)
// ============================================

/**
 * 15. Upload Exercise Video
 * POST /api/admin/exercises/:id/upload-video
 */
export async function uploadExerciseVideo(exerciseId, videoFile, thumbnailFile) {
  try {
    const formData = new FormData();
    formData.append('video', videoFile);
    if (thumbnailFile) {
      formData.append('thumbnail', thumbnailFile);
    }

    const response = await apiClient.post(
      `/admin/exercises/${exerciseId}/upload-video`,
      formData,
      {
        headers: { 'Content-Type': 'multipart/form-data' }
      }
    );
    return response.data;
  } catch (error) {
    console.error('Error uploading exercise video:', error);
    throw error;
  }
}

/**
 * 16. Create Meal
 * POST /api/admin/meals
 */
export async function createMeal(mealData) {
  try {
    const response = await apiClient.post('/admin/meals', mealData);
    return response.data;
  } catch (error) {
    console.error('Error creating meal:', error);
    throw error;
  }
}

/**
 * Example: Create meal
 */
export async function createMealExample() {
  const mealData = {
    meal_name: 'Grilled Chicken Salad',
    meal_type: 'Lunch',
    description: 'Healthy chicken salad with fresh vegetables',
    calories: 450,
    protein_grams: 42,
    carbs_grams: 32,
    fats_grams: 14,
    ingredients: 'Chicken Breast, Mixed Greens, Vegetables, Olive Oil',
    prep_time_minutes: 15,
    difficulty: 'Easy',
    cuisine_type: 'Western',
    is_vegetarian: false,
    is_vegan: false
  };

  return createMeal(mealData);
}

/**
 * 17. Create Diet Plan
 * POST /api/admin/diet-plans
 */
export async function createDietPlan(dietPlanData) {
  try {
    const response = await apiClient.post('/admin/diet-plans', dietPlanData);
    return response.data;
  } catch (error) {
    console.error('Error creating diet plan:', error);
    throw error;
  }
}

/**
 * Example: Create diet plan
 */
export async function createDietPlanExample() {
  const dietPlanData = {
    goal_id: 1, // Muscle Gain
    diet_name: 'Premium Muscle Gain',
    description: 'High calorie muscle building plan with proper macros',
    daily_calories: 3200,
    protein_grams: 220,
    carbs_grams: 380,
    fats_grams: 85,
    meal_count: 5,
    difficulty: 'Medium',
    diet_type: 'Muscle Gain',
    duration_days: 30
  };

  return createDietPlan(dietPlanData);
}

/**
 * 18. Create Workout Type
 * POST /api/admin/workout-types
 */
export async function createWorkoutType(workoutTypeData) {
  try {
    const response = await apiClient.post('/admin/workout-types', workoutTypeData);
    return response.data;
  } catch (error) {
    console.error('Error creating workout type:', error);
    throw error;
  }
}

/**
 * Example: Create workout type
 */
export async function createWorkoutTypeExample() {
  const workoutTypeData = {
    type_name: 'Custom Split',
    description: 'Custom workout split for advanced users',
    icon_name: 'dumbbell',
    color_code: '#FF6B6B',
    is_active: true
  };

  return createWorkoutType(workoutTypeData);
}

/**
 * 19. Get Admin Activity Log
 * GET /api/admin/activity-log?limit=50&entity_type=Workout
 */
export async function getAdminActivityLog(limit = 50, entityType = null, actionType = null) {
  try {
    let url = `/admin/activity-log?limit=${limit}`;
    if (entityType) url += `&entity_type=${entityType}`;
    if (actionType) url += `&action_type=${actionType}`;

    const response = await apiClient.get(url);
    return response.data.data;
  } catch (error) {
    console.error('Error fetching admin activity log:', error);
    throw error;
  }
}

// ============================================
// REACT HOOKS FOR COMMON OPERATIONS
// ============================================

import { useState, useEffect } from 'react';

/**
 * Hook: Fetch user profile
 */
export function useUserProfile(userId) {
  const [profile, setProfile] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    if (!userId) return;

    const fetchProfile = async () => {
      try {
        setLoading(true);
        const data = await getUserProfile(userId);
        setProfile(data);
      } catch (err) {
        setError(err);
      } finally {
        setLoading(false);
      }
    };

    fetchProfile();
  }, [userId]);

  return { profile, loading, error };
}

/**
 * Hook: Fetch recommendations
 */
export function useRecommendations() {
  const [workouts, setWorkouts] = useState([]);
  const [diets, setDiets] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    const fetchRecommendations = async () => {
      try {
        setLoading(true);
        const [workoutData, dietData] = await Promise.all([
          getRecommendedWorkouts(6),
          getRecommendedDiets(5)
        ]);
        setWorkouts(workoutData);
        setDiets(dietData);
      } catch (err) {
        setError(err);
      } finally {
        setLoading(false);
      }
    };

    fetchRecommendations();
  }, []);

  return { workouts, diets, loading, error };
}

/**
 * Hook: Fetch progress analytics
 */
export function useProgressAnalytics() {
  const [analytics, setAnalytics] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    const fetchAnalytics = async () => {
      try {
        setLoading(true);
        const data = await getProgressAnalytics();
        setAnalytics(data);
      } catch (err) {
        setError(err);
      } finally {
        setLoading(false);
      }
    };

    fetchAnalytics();
  }, []);

  return { analytics, loading, error };
}

/**
 * Hook: Fetch notifications
 */
export function useNotifications() {
  const [notifications, setNotifications] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    const fetchNotifications = async () => {
      try {
        setLoading(true);
        const data = await getNotifications(10, false);
        setNotifications(data);
      } catch (err) {
        setError(err);
      } finally {
        setLoading(false);
      }
    };

    fetchNotifications();
  }, []);

  return { notifications, loading, error };
}

// ============================================
// REACT COMPONENT EXAMPLES
// ============================================

/**
 * Example: User Dashboard Component
 */
export function UserDashboard() {
  const userId = parseInt(localStorage.getItem('userId'));
  const { profile, loading: profileLoading } = useUserProfile(userId);
  const { workouts, diets, loading: recsLoading } = useRecommendations();
  const { analytics, loading: analyticsLoading } = useProgressAnalytics();
  const { notifications } = useNotifications();

  if (profileLoading || recsLoading || analyticsLoading) {
    return <div>Loading...</div>;
  }

  return (
    <div className="dashboard">
      <h1>Welcome, {profile?.name}</h1>

      {/* Profile Completion */}
      <div className="card">
        <h2>Profile Completion: {profile?.profile_completion_percentage}%</h2>
      </div>

      {/* Recommended Workouts */}
      <div className="card">
        <h2>Recommended Workouts</h2>
        {workouts?.map(w => (
          <div key={w.workout_id}>
            <h3>{w.workout_name}</h3>
            <p>Match Score: {w.match_score}</p>
          </div>
        ))}
      </div>

      {/* Recommended Diets */}
      <div className="card">
        <h2>Recommended Diets</h2>
        {diets?.map(d => (
          <div key={d.diet_id}>
            <h3>{d.diet_name}</h3>
            <p>Calories: {d.daily_calories}</p>
            <p>Protein: {d.protein_grams}g</p>
          </div>
        ))}
      </div>

      {/* Analytics */}
      <div className="card">
        <h2>7-Day Analytics</h2>
        {analytics?.[0] && (
          <div>
            <p>Average Weight: {analytics[0].avg_weight} kg</p>
            <p>Days Logged: {analytics[0].days_logged}</p>
            <p>Average Sleep: {analytics[0].avg_sleep} hours</p>
          </div>
        )}
      </div>

      {/* Notifications */}
      <div className="card">
        <h2>Notifications ({notifications?.length})</h2>
        {notifications?.map(n => (
          <div key={n.notification_id}>
            <p>{n.title}</p>
            <small>{n.message}</small>
          </div>
        ))}
      </div>
    </div>
  );
}

/**
 * Example: Daily Progress Logger Component
 */
export function DailyProgressLogger() {
  const [formData, setFormData] = useState({
    weight: '',
    calories_consumed: '',
    calories_burned: '',
    water_intake_liters: '',
    workouts_completed: '',
    mood: 'Good',
    energy_level: 5,
    sleep_hours: '',
    notes: ''
  });
  const [submitting, setSubmitting] = useState(false);

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData(prev => ({
      ...prev,
      [name]: value
    }));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setSubmitting(true);

    try {
      await logDailyProgress(formData);
      alert('Progress logged successfully!');
      setFormData({
        weight: '',
        calories_consumed: '',
        calories_burned: '',
        water_intake_liters: '',
        workouts_completed: '',
        mood: 'Good',
        energy_level: 5,
        sleep_hours: '',
        notes: ''
      });
    } catch (error) {
      alert('Error logging progress');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <form onSubmit={handleSubmit}>
      <input
        name="weight"
        type="number"
        placeholder="Weight (kg)"
        value={formData.weight}
        onChange={handleChange}
        required
      />
      <input
        name="calories_consumed"
        type="number"
        placeholder="Calories Consumed"
        value={formData.calories_consumed}
        onChange={handleChange}
      />
      <input
        name="calories_burned"
        type="number"
        placeholder="Calories Burned"
        value={formData.calories_burned}
        onChange={handleChange}
      />
      <input
        name="water_intake_liters"
        type="number"
        placeholder="Water (liters)"
        value={formData.water_intake_liters}
        onChange={handleChange}
      />
      <input
        name="sleep_hours"
        type="number"
        placeholder="Sleep (hours)"
        value={formData.sleep_hours}
        onChange={handleChange}
      />
      <select name="mood" value={formData.mood} onChange={handleChange}>
        <option value="Great">Great</option>
        <option value="Good">Good</option>
        <option value="Neutral">Neutral</option>
        <option value="Bad">Bad</option>
      </select>
      <input
        name="energy_level"
        type="range"
        min="1"
        max="10"
        value={formData.energy_level}
        onChange={handleChange}
      />
      <textarea
        name="notes"
        placeholder="Notes"
        value={formData.notes}
        onChange={handleChange}
      />
      <button type="submit" disabled={submitting}>
        {submitting ? 'Logging...' : 'Log Progress'}
      </button>
    </form>
  );
}

export default apiClient;
