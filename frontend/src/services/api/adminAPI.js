import axios from 'axios';

const API_BASE = import.meta.env.VITE_API_BASE || 'http://localhost:5000/api';

export const adminAPI = axios.create({
  baseURL: `${API_BASE}/admin`,
  headers: {
    'Content-Type': 'application/json',
  }
});

adminAPI.interceptors.request.use((config) => {
  const token = localStorage.getItem('accessToken');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// Exercise Management
export const getAllExercises = (page = 1, limit = 20) => {
  return adminAPI.get('/exercises', { params: { page, limit } });
};

export const createExercise = (data) => {
  return adminAPI.post('/exercises', data);
};

export const updateExercise = (id, data) => {
  return adminAPI.put(`/exercises/${id}`, data);
};

export const deleteExercise = (id) => {
  return adminAPI.delete(`/exercises/${id}`);
};

export const uploadExerciseVideo = (exerciseId, file) => {
  const formData = new FormData();
  formData.append('video', file);
  return adminAPI.post(`/exercises/${exerciseId}/upload-video`, formData, {
    headers: { 'Content-Type': 'multipart/form-data' }
  });
};

// Workout Management
export const getAllWorkouts = (page = 1, limit = 20) => {
  return adminAPI.get('/workouts', { params: { page, limit } });
};

export const getWorkoutById = (id) => {
  return adminAPI.get(`/workouts/${id}`);
};

export const createWorkout = (data) => {
  return adminAPI.post('/workouts', data);
};

export const updateWorkout = (id, data) => {
  return adminAPI.put(`/workouts/${id}`, data);
};

export const deleteWorkout = (id) => {
  return adminAPI.delete(`/workouts/${id}`);
};

export const uploadWorkoutVideo = (workoutId, file) => {
  const formData = new FormData();
  formData.append('video', file);
  return adminAPI.post(`/workouts/${workoutId}/upload-video`, formData, {
    headers: { 'Content-Type': 'multipart/form-data' }
  });
};

// Diet Management
export const getAllDietPlans = (page = 1, limit = 20) => {
  return adminAPI.get('/diet-plans', { params: { page, limit } });
};

export const createDietPlan = (data) => {
  return adminAPI.post('/diet-plans', data);
};

export const updateDietPlan = (id, data) => {
  return adminAPI.put(`/diet-plans/${id}`, data);
};

export const deleteDietPlan = (id) => {
  return adminAPI.delete(`/diet-plans/${id}`);
};

// Recommendation Management
export const getRecommendationMappings = (page = 1, limit = 20) => {
  return adminAPI.get('/recommendations/mappings', { params: { page, limit } });
};

export const createRecommendationMapping = (data) => {
  return adminAPI.post('/recommendations/mappings', data);
};

export const updateRecommendationMapping = (id, data) => {
  return adminAPI.put(`/recommendations/mappings/${id}`, data);
};

export const deleteRecommendationMapping = (id) => {
  return adminAPI.delete(`/recommendations/mappings/${id}`);
};

// User Management
export const getAllUsers = (page = 1, limit = 20) => {
  return adminAPI.get('/users', { params: { page, limit } });
};

export const updateUserRole = (userId, role) => {
  return adminAPI.put(`/users/${userId}/role`, { role });
};

export const deactivateUser = (userId) => {
  return adminAPI.put(`/users/${userId}/deactivate`);
};

// Analytics
export const getDashboardStats = () => {
  return adminAPI.get('/dashboard/stats');
};

export const getAuditLogs = (page = 1, limit = 50) => {
  return adminAPI.get('/audit-logs', { params: { page, limit } });
};
