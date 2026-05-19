import axios from 'axios';

const API_BASE = import.meta.env.VITE_API_BASE || 'http://localhost:5000/api';

export const exerciseAPI = axios.create({
  baseURL: `${API_BASE}/exercises`,
  headers: {
    'Content-Type': 'application/json',
  }
});

// Add auth token to requests
exerciseAPI.interceptors.request.use((config) => {
  const token = localStorage.getItem('accessToken');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

export const getAllExercises = (page = 1, limit = 20) => {
  return exerciseAPI.get('/', { params: { page, limit } });
};

export const getExerciseById = (id) => {
  return exerciseAPI.get(`/${id}`);
};

export const searchExercises = (term) => {
  return exerciseAPI.get('/search', { params: { q: term } });
};

export const filterByMuscle = (muscle) => {
  return exerciseAPI.get('/filter', { params: { muscle } });
};

export const getPopularExercises = () => {
  return exerciseAPI.get('/popular');
};
