import api from '../api';

export const getAnalyticsDashboard = (days = 30)           => api.get('/analytics/dashboard',    { params: { days } });
export const getLeaderboard        = (metric, limit = 10)  => api.get('/analytics/leaderboard', { params: { metric, limit } });
export const getUserActivity       = (days = 7)            => api.get('/analytics/user-activity',{ params: { days } });
