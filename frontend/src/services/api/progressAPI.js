import api from '../api';

export const logProgress        = (data)          => api.post('/progress', data);
export const getProgressHistory = (days = 30)     => api.get('/progress',               { params: { days } });
export const getProgressSummary = (days = 30)     => api.get('/progress/summary',       { params: { days } });
export const getWeightTrend     = (days = 30)     => api.get('/progress/weight-trend',  { params: { days } });
export const getWorkoutStats    = (days = 7)      => api.get('/progress/workout-stats', { params: { days } });
export const getStreak          = ()              => api.get('/progress/streak');
export const logWorkout         = (data)          => api.post('/progress/log-workout', data);
export const getWorkoutHistory  = (limit = 10)    => api.get('/progress/workout-history', { params: { limit } });
