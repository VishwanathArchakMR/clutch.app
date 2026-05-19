import axios from 'axios';

const API_BASE = import.meta.env.VITE_API_BASE || 'http://localhost:5000/api';

export const workoutAPI = axios.create({
  baseURL: `${API_BASE}/workouts`,
  headers: {
    'Content-Type': 'application/json',
  }
});

workoutAPI.interceptors.request.use((config) => {
  const token = localStorage.getItem('accessToken');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// Get all workouts
export const getAllWorkouts = (page = 1, limit = 10) => {
  return workoutAPI.get('/', { params: { page, limit } });
};

export const getMyWorkoutPlan = () => {
  return workoutAPI.get('/my-plan');
};

export const regenerateMyWorkoutPlan = () => {
  return workoutAPI.post('/my-plan/regenerate');
};

export const getExploreLibrary = (params = {}) => {
  return workoutAPI.get('/explore-library', { params });
};

// Get workout by ID
export const getWorkoutById = (id) => {
  return workoutAPI.get(`/${id}`);
};

// Get recommended workouts for user
export const getRecommendedWorkouts = () => {
  return workoutAPI.get('/recommended');
};

// Get workouts by difficulty
export const getWorkoutsByDifficulty = (difficulty) => {
  return workoutAPI.get('/by-difficulty', { params: { difficulty } });
};

// Get workouts by duration
export const getWorkoutsByDuration = (minMins, maxMins) => {
  return workoutAPI.get('/by-duration', { params: { min: minMins, max: maxMins } });
};

// Get workouts by muscle group
export const getWorkoutsByMuscle = (muscle) => {
  return workoutAPI.get('/by-muscle', { params: { muscle } });
};

// Search workouts
export const searchWorkouts = (query) => {
  return workoutAPI.get('/search', { params: { q: query } });
};

// Get workout exercises
export const getWorkoutExercises = (workoutId) => {
  return workoutAPI.get(`/${workoutId}/exercises`);
};

// Start a workout
export const startWorkout = (workoutId) => {
  return workoutAPI.post(`/${workoutId}/start`);
};

// Complete a workout
export const completeWorkout = (workoutId, data) => {
  return workoutAPI.post(`/${workoutId}/complete`, data);
};

// Get user's workout history
export const getWorkoutHistory = (limit = 20) => {
  return workoutAPI.get('/user/history', { params: { limit } });
};

// Get popular workouts
export const getPopularWorkouts = () => {
  return workoutAPI.get('/popular');
};

// Save/bookmark a workout
export const saveWorkout = (workoutId) => {
  return workoutAPI.post(`/${workoutId}/save`);
};

// Get saved workouts
export const getSavedWorkouts = () => {
  return workoutAPI.get('/user/saved');
};

// Rate a workout
export const rateWorkout = (workoutId, rating) => {
  return workoutAPI.post(`/${workoutId}/rate`, { rating });
};
