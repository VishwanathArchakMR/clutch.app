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

export const getAllWorkouts = (page = 1, limit = 20) => {
  return workoutAPI.get('/', { params: { page, limit } });
};

export const getWorkoutById = (id) => {
  return workoutAPI.get(`/${id}`);
};

export const getWorkoutExercises = (workoutId) => {
  return workoutAPI.get(`/${workoutId}/exercises`);
};

export const startWorkout = (workoutId) => {
  return workoutAPI.post(`/${workoutId}/start`);
};

export const completeWorkout = (workoutId, data) => {
  return workoutAPI.post(`/${workoutId}/complete`, data);
};

export const getUserWorkoutHistory = () => {
  return workoutAPI.get('/user/history');
};
