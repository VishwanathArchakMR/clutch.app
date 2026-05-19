import api from '../api';

// ── Profile ──────────────────────────────────────────────────
export const getProfile           = ()       => api.get('/users/profile');
export const updateProfile        = (data)   => api.put('/users/profile', data);
export const updateExtendedProfile= (data)   => api.put('/users/profile/extended', data);

// ── Preferences ──────────────────────────────────────────────
export const getPreferences       = ()       => api.get('/users/preferences');
export const updatePreferences    = (data)   => api.put('/users/preferences', data);

// ── Onboarding ───────────────────────────────────────────────
export const completeOnboarding   = (data)   => api.post('/users/onboarding', data);

// ── Profile score / completion ───────────────────────────────
export const getProfileScore      = ()       => api.get('/users/profile-score');

// ── Stats & BMI ──────────────────────────────────────────────
export const getUserStats         = ()       => api.get('/users/stats');
export const calculateBMI         = ()       => api.post('/users/calculate-bmi');

// ── Goals ────────────────────────────────────────────────────
export const getUserGoals         = ()       => api.get('/users/goals');

// ── Progress ─────────────────────────────────────────────────
export const getProgressLogs      = (days)   => api.get('/users/progress', { params: { days } });

// ── Account ──────────────────────────────────────────────────
export const deactivateAccount    = ()       => api.delete('/users/account');
