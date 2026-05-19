import axios from 'axios';

const API_BASE = import.meta.env.VITE_API_BASE || 'http://localhost:5000/api';

export const dietAPI = axios.create({
  baseURL: `${API_BASE}/diets`,
  headers: {
    'Content-Type': 'application/json',
  }
});

dietAPI.interceptors.request.use((config) => {
  const token = localStorage.getItem('accessToken');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// Get all diets
export const getAllDiets = (page = 1, limit = 10) => {
  return dietAPI.get('/', { params: { page, limit } });
};

// Get diet by ID
export const getDietById = (id) => {
  return dietAPI.get(`/${id}`);
};

// Get recommended diets for user
export const getRecommendedDiets = () => {
  return dietAPI.get('/recommended');
};

// Get diets by goal
export const getDietsByGoal = (goal) => {
  return dietAPI.get('/by-goal', { params: { goal } });
};

// Get diets by difficulty
export const getDietsByDifficulty = (difficulty) => {
  return dietAPI.get('/by-difficulty', { params: { difficulty } });
};

// Search diets
export const searchDiets = (query) => {
  return dietAPI.get('/search', { params: { q: query } });
};

// Get diet details with foods
export const getDietDetails = (id) => {
  return dietAPI.get(`/${id}/details`);
};

// Get popular diets
export const getPopularDiets = () => {
  return dietAPI.get('/popular');
};

// Follow a diet
export const followDiet = (dietId) => {
  return dietAPI.post(`/${dietId}/follow`);
};

// Get user's current diet
export const getCurrentDiet = () => {
  return dietAPI.get('/current');
};

// Get diet meals
export const getDietMeals = (dietId) => {
  return dietAPI.get(`/${dietId}/meals`);
};
