import api from '../api';

export const getRecommendedWorkouts  = (limit = 6)  => api.get('/recommendations/workouts', { params: { limit } });
export const getRecommendedDiets     = ()            => api.get('/recommendations/diets');
export const getAllRecommendations    = (limit = 10) => api.get('/recommendations/all',      { params: { limit } });
export const getRecommendedExercises = (limit = 10) => api.get('/recommendations/exercises',{ params: { limit } });
export const refreshRecommendations  = ()            => api.post('/recommendations/refresh');
export const acceptRecommendation    = (id)          => api.put(`/recommendations/${id}/accept`);
export const rejectRecommendation    = (id)          => api.put(`/recommendations/${id}/reject`);
