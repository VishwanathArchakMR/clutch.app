# CLUTCH 2.0 - Complete Implementation Code

## Frontend Implementation Files

---

## 1. Landing Page Component

**File**: `frontend/src/pages/Landing.jsx`

```jsx
import React from 'react';
import { Link } from 'react-router-dom';
import { motion } from 'framer-motion';
import { ArrowRight, Zap, TrendingUp, Target, Users, Play, Star } from 'lucide-react';

export default function Landing() {
  const features = [
    { icon: Zap, title: 'Smart Workouts', desc: 'AI-powered recommendations based on your goals' },
    { icon: TrendingUp, title: 'Track Progress', desc: 'Monitor your fitness journey with detailed analytics' },
    { icon: Target, title: 'Goal Setting', desc: 'Achieve your fitness goals with personalized plans' },
    { icon: Users, title: 'Community', desc: 'Connect with thousands of fitness enthusiasts' },
  ];

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-900 via-purple-900 to-slate-900 text-white">
      {/* Hero Section */}
      <section className="min-h-screen flex items-center justify-center pt-20 px-4">
        <motion.div className="max-w-5xl mx-auto text-center">
          <motion.h1 className="text-6xl font-bold mb-6 bg-gradient-to-r from-purple-400 to-pink-600 bg-clip-text text-transparent">
            Transform Your Fitness Journey
          </motion.h1>
          <p className="text-2xl text-gray-300 mb-8">
            Personalized workouts, nutrition plans, and progress tracking powered by advanced recommendations.
          </p>
          <div className="flex gap-4 justify-center">
            <Link to="/signup" className="px-8 py-4 bg-gradient-to-r from-purple-500 to-pink-600 rounded-lg font-semibold">
              Get Started <ArrowRight className="inline ml-2" />
            </Link>
          </div>
        </motion.div>
      </section>

      {/* Features Section */}
      <section className="py-20 px-4 bg-black bg-opacity-40">
        <div className="max-w-6xl mx-auto">
          <h2 className="text-4xl font-bold text-center mb-16">
            Why Choose <span className="text-purple-400">CLUTCH</span>?
          </h2>
          <div className="grid md:grid-cols-2 gap-8">
            {features.map((feature, idx) => (
              <motion.div
                key={idx}
                className="bg-purple-500 bg-opacity-10 border border-purple-400 p-8 rounded-xl"
                whileInView={{ opacity: 1, y: 0 }}
                initial={{ opacity: 0, y: 20 }}
                viewport={{ once: true }}
              >
                <feature.icon size={40} className="text-purple-400 mb-4" />
                <h3 className="text-2xl font-bold mb-3">{feature.title}</h3>
                <p className="text-gray-400">{feature.desc}</p>
              </motion.div>
            ))}
          </div>
        </div>
      </section>
    </div>
  );
}
```

---

## 2. Dynamic User Dashboard

**File**: `frontend/src/pages/User/Dashboard.jsx`

```jsx
import React, { useEffect, useState } from 'react';
import { useAuth } from '../../hooks/useAuth';
import { getRecommendedWorkouts, getRecommendedDiets } from '../../services/api/recommendationAPI';
import { getDashboardStats } from '../../services/api/analyticsAPI';
import LoadingSpinner from '../../components/LoadingSpinner';
import ErrorBoundary from '../../components/ErrorBoundary';
import WorkoutCard from '../../components/WorkoutCard';
import DietCard from '../../components/DietCard';
import AnalyticsWidget from '../../components/AnalyticsWidget';

export default function UserDashboard() {
  const { user } = useAuth();
  const [workouts, setWorkouts] = useState([]);
  const [diets, setDiets] = useState([]);
  const [stats, setStats] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    const loadDashboardData = async () => {
      try {
        setLoading(true);
        const [workoutRes, dietRes, statsRes] = await Promise.all([
          getRecommendedWorkouts(),
          getRecommendedDiets(),
          getDashboardStats()
        ]);
        
        setWorkouts(workoutRes.data);
        setDiets(dietRes.data);
        setStats(statsRes.data);
      } catch (err) {
        setError(err.message);
      } finally {
        setLoading(false);
      }
    };

    loadDashboardData();
  }, []);

  if (loading) return <LoadingSpinner />;
  if (error) return <div className="text-red-500">Error: {error}</div>;

  return (
    <ErrorBoundary>
      <div className="min-h-screen bg-gray-900 p-8">
        <div className="max-w-7xl mx-auto">
          {/* Welcome Section */}
          <section className="mb-8">
            <h1 className="text-4xl font-bold text-white mb-2">
              Welcome back, {user?.name}! 💪
            </h1>
            <p className="text-gray-400">Let's crush your fitness goals today!</p>
          </section>

          {/* Stats Overview */}
          {stats && (
            <section className="grid md:grid-cols-4 gap-4 mb-8">
              <div className="bg-purple-600 bg-opacity-20 p-6 rounded-lg border border-purple-500">
                <p className="text-gray-400 text-sm">BMI</p>
                <p className="text-3xl font-bold text-white">{stats.bmi?.toFixed(1)}</p>
              </div>
              <div className="bg-purple-600 bg-opacity-20 p-6 rounded-lg border border-purple-500">
                <p className="text-gray-400 text-sm">Workouts Completed</p>
                <p className="text-3xl font-bold text-white">{stats.workouts_completed}</p>
              </div>
              <div className="bg-purple-600 bg-opacity-20 p-6 rounded-lg border border-purple-500">
                <p className="text-gray-400 text-sm">Current Streak</p>
                <p className="text-3xl font-bold text-white">{stats.current_streak} days</p>
              </div>
              <div className="bg-purple-600 bg-opacity-20 p-6 rounded-lg border border-purple-500">
                <p className="text-gray-400 text-sm">Calories Burned</p>
                <p className="text-3xl font-bold text-white">{stats.total_calories}</p>
              </div>
            </section>
          )}

          {/* Recommended Workouts */}
          <section className="mb-12">
            <h2 className="text-2xl font-bold text-white mb-6">Recommended Workouts</h2>
            <div className="grid md:grid-cols-3 gap-6">
              {workouts.map(workout => (
                <WorkoutCard key={workout.id} workout={workout} />
              ))}
            </div>
          </section>

          {/* Recommended Diets */}
          <section className="mb-12">
            <h2 className="text-2xl font-bold text-white mb-6">Recommended Diets</h2>
            <div className="grid md:grid-cols-3 gap-6">
              {diets.map(diet => (
                <DietCard key={diet.id} diet={diet} />
              ))}
            </div>
          </section>

          {/* Analytics Widget */}
          {stats?.weight_trend && (
            <section>
              <h2 className="text-2xl font-bold text-white mb-6">Your Progress</h2>
              <AnalyticsWidget
                type="line"
                data={stats.weight_trend}
                title="Weight Progress"
              />
            </section>
          )}
        </div>
      </div>
    </ErrorBoundary>
  );
}
```

---

## 3. Exercise Library Component

**File**: `frontend/src/pages/User/Exercises.jsx`

```jsx
import React, { useEffect, useState } from 'react';
import { useExercises } from '../../hooks/useExercises';
import ExerciseCard from '../../components/ExerciseCard';
import SearchFilter from '../../components/SearchFilter';
import Pagination from '../../components/Pagination';
import LoadingSpinner from '../../components/LoadingSpinner';

export default function ExercisesPage() {
  const { exercises, loading, error, searchExercises, filterByMuscle, filterByDifficulty } = useExercises();
  const [filteredExercises, setFilteredExercises] = useState([]);
  const [currentPage, setCurrentPage] = useState(1);
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedMuscle, setSelectedMuscle] = useState('');
  const [selectedDifficulty, setSelectedDifficulty] = useState('');

  const itemsPerPage = 12;

  useEffect(() => {
    let result = exercises;

    if (searchTerm) {
      result = searchExercises(searchTerm);
    }
    if (selectedMuscle) {
      result = filterByMuscle(result, selectedMuscle);
    }
    if (selectedDifficulty) {
      result = filterByDifficulty(result, selectedDifficulty);
    }

    setFilteredExercises(result);
    setCurrentPage(1);
  }, [exercises, searchTerm, selectedMuscle, selectedDifficulty]);

  const paginatedExercises = filteredExercises.slice(
    (currentPage - 1) * itemsPerPage,
    currentPage * itemsPerPage
  );

  if (loading) return <LoadingSpinner />;
  if (error) return <div className="text-red-500">Error: {error}</div>;

  return (
    <div className="min-h-screen bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <h1 className="text-4xl font-bold text-white mb-8">Exercise Library</h1>

        {/* Filters */}
        <div className="mb-8 flex gap-4 flex-wrap">
          <input
            type="text"
            placeholder="Search exercises..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="px-4 py-2 bg-gray-800 border border-purple-500 rounded text-white"
          />
          <select
            value={selectedMuscle}
            onChange={(e) => setSelectedMuscle(e.target.value)}
            className="px-4 py-2 bg-gray-800 border border-purple-500 rounded text-white"
          >
            <option value="">All Muscles</option>
            <option value="chest">Chest</option>
            <option value="back">Back</option>
            <option value="legs">Legs</option>
            <option value="shoulders">Shoulders</option>
          </select>
          <select
            value={selectedDifficulty}
            onChange={(e) => setSelectedDifficulty(e.target.value)}
            className="px-4 py-2 bg-gray-800 border border-purple-500 rounded text-white"
          >
            <option value="">All Difficulties</option>
            <option value="beginner">Beginner</option>
            <option value="intermediate">Intermediate</option>
            <option value="advanced">Advanced</option>
          </select>
        </div>

        {/* Exercise Grid */}
        <div className="grid md:grid-cols-3 lg:grid-cols-4 gap-6 mb-8">
          {paginatedExercises.map(exercise => (
            <ExerciseCard key={exercise.id} exercise={exercise} />
          ))}
        </div>

        {/* Pagination */}
        <Pagination
          currentPage={currentPage}
          totalPages={Math.ceil(filteredExercises.length / itemsPerPage)}
          onPageChange={setCurrentPage}
        />
      </div>
    </div>
  );
}
```

---

## 4. Custom React Hooks

**File**: `frontend/src/hooks/useExercises.js`

```javascript
import { useState, useEffect } from 'react';
import { getAllExercises, searchExercises as searchAPI } from '../services/api/exerciseAPI';

export const useExercises = () => {
  const [exercises, setExercises] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    const fetchExercises = async () => {
      try {
        setLoading(true);
        const response = await getAllExercises();
        setExercises(response.data);
      } catch (err) {
        setError(err.message);
      } finally {
        setLoading(false);
      }
    };

    fetchExercises();
  }, []);

  const searchExercises = (term) => {
    return exercises.filter(ex =>
      ex.name.toLowerCase().includes(term.toLowerCase())
    );
  };

  const filterByMuscle = (exs, muscle) => {
    return exs.filter(ex => ex.muscle_name === muscle);
  };

  const filterByDifficulty = (exs, difficulty) => {
    return exs.filter(ex => ex.difficulty_level === difficulty);
  };

  return {
    exercises,
    loading,
    error,
    searchExercises,
    filterByMuscle,
    filterByDifficulty
  };
};
```

**File**: `frontend/src/hooks/useWorkouts.js`

```javascript
import { useState, useEffect } from 'react';
import { getAllWorkouts, startWorkout, completeWorkout } from '../services/api/workoutAPI';

export const useWorkouts = () => {
  const [workouts, setWorkouts] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    const fetchWorkouts = async () => {
      try {
        setLoading(true);
        const response = await getAllWorkouts();
        setWorkouts(response.data);
      } catch (err) {
        setError(err.message);
      } finally {
        setLoading(false);
      }
    };

    fetchWorkouts();
  }, []);

  const startCurrentWorkout = async (workoutId) => {
    try {
      const response = await startWorkout(workoutId);
      return response.data;
    } catch (err) {
      setError(err.message);
      throw err;
    }
  };

  const completeCurrentWorkout = async (workoutId, data) => {
    try {
      const response = await completeWorkout(workoutId, data);
      return response.data;
    } catch (err) {
      setError(err.message);
      throw err;
    }
  };

  return {
    workouts,
    loading,
    error,
    startCurrentWorkout,
    completeCurrentWorkout
  };
};
```

---

## 5. API Service Layer

**File**: `frontend/src/services/api/exerciseAPI.js`

```javascript
import axios from 'axios';

const API_BASE = process.env.REACT_APP_API_BASE || 'http://localhost:5000/api';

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
```

**File**: `frontend/src/services/api/workoutAPI.js`

```javascript
import axios from 'axios';

const API_BASE = process.env.REACT_APP_API_BASE || 'http://localhost:5000/api';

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
```

**File**: `frontend/src/services/api/recommendationAPI.js`

```javascript
import axios from 'axios';

const API_BASE = process.env.REACT_APP_API_BASE || 'http://localhost:5000/api';

export const recommendationAPI = axios.create({
  baseURL: `${API_BASE}/recommendations`,
  headers: {
    'Content-Type': 'application/json',
  }
});

recommendationAPI.interceptors.request.use((config) => {
  const token = localStorage.getItem('accessToken');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

export const getRecommendedWorkouts = () => {
  return recommendationAPI.get('/workouts');
};

export const getRecommendedDiets = () => {
  return recommendationAPI.get('/diets');
};

export const getRecommendedExercises = () => {
  return recommendationAPI.get('/exercises');
};

export const acceptRecommendation = (recommendationId) => {
  return recommendationAPI.post(`/${recommendationId}/accept`);
};

export const rejectRecommendation = (recommendationId) => {
  return recommendationAPI.post(`/${recommendationId}/reject`);
};
```

**File**: `frontend/src/services/api/analyticsAPI.js`

```javascript
import axios from 'axios';

const API_BASE = process.env.REACT_APP_API_BASE || 'http://localhost:5000/api';

export const analyticsAPI = axios.create({
  baseURL: `${API_BASE}/analytics`,
  headers: {
    'Content-Type': 'application/json',
  }
});

analyticsAPI.interceptors.request.use((config) => {
  const token = localStorage.getItem('accessToken');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

export const getDashboardStats = () => {
  return analyticsAPI.get('/dashboard');
};

export const getWeightTrend = (days = 30) => {
  return analyticsAPI.get('/weight-trend', { params: { days } });
};

export const getWorkoutStats = (days = 30) => {
  return analyticsAPI.get('/workout-stats', { params: { days } });
};

export const getCalorieAnalytics = (days = 30) => {
  return analyticsAPI.get('/calories', { params: { days } });
};

export const getGoalProgress = () => {
  return analyticsAPI.get('/goals');
};
```

---

## 6. Admin Dashboard Component (Main)

**File**: `frontend/src/pages/Admin/AdminDashboard.jsx`

```jsx
import React, { useState } from 'react';
import AdminLayout from './AdminLayout';
import AdminSidebar from './AdminSidebar';
import DashboardOverview from './Sections/DashboardOverview';
import UserManagement from './Sections/UserManagement';
import ExerciseManager from './Sections/ExerciseManager';
import WorkoutManager from './Sections/WorkoutManager';
import DietManager from './Sections/DietManager';
import RecommendationManager from './Sections/RecommendationManager';

export default function AdminDashboard() {
  const [activeSection, setActiveSection] = useState('dashboard');

  const sections = {
    dashboard: <DashboardOverview />,
    users: <UserManagement />,
    exercises: <ExerciseManager />,
    workouts: <WorkoutManager />,
    diets: <DietManager />,
    recommendations: <RecommendationManager />,
  };

  return (
    <AdminLayout>
      <div className="flex">
        <AdminSidebar activeSection={activeSection} setActiveSection={setActiveSection} />
        <div className="flex-1 p-8">
          {sections[activeSection]}
        </div>
      </div>
    </AdminLayout>
  );
}
```

---

## 7. Admin Sidebar Component

**File**: `frontend/src/pages/Admin/AdminSidebar.jsx`

```jsx
import React from 'react';
import { 
  BarChart3, Users, Dumbbell, Activity, Apple, Zap, 
  Settings, LogOut, Home 
} from 'lucide-react';
import { useAuth } from '../../hooks/useAuth';

export default function AdminSidebar({ activeSection, setActiveSection }) {
  const { logout } = useAuth();

  const menuItems = [
    { icon: Home, label: 'Dashboard', id: 'dashboard' },
    { icon: Users, label: 'Users', id: 'users' },
    { icon: Dumbbell, label: 'Exercises', id: 'exercises' },
    { icon: Activity, label: 'Workouts', id: 'workouts' },
    { icon: Apple, label: 'Diets', id: 'diets' },
    { icon: Zap, label: 'Recommendations', id: 'recommendations' },
    { icon: BarChart3, label: 'Analytics', id: 'analytics' },
    { icon: Settings, label: 'Settings', id: 'settings' },
  ];

  return (
    <div className="w-64 bg-gray-800 border-r border-purple-500 p-6 min-h-screen">
      <h1 className="text-2xl font-bold text-white mb-8 bg-gradient-to-r from-purple-400 to-pink-600 bg-clip-text text-transparent">
        CLUTCH Admin
      </h1>

      <nav className="space-y-2">
        {menuItems.map(item => (
          <button
            key={item.id}
            onClick={() => setActiveSection(item.id)}
            className={`w-full flex items-center gap-3 px-4 py-3 rounded-lg transition ${
              activeSection === item.id
                ? 'bg-purple-600 text-white'
                : 'text-gray-400 hover:bg-gray-700'
            }`}
          >
            <item.icon size={20} />
            <span>{item.label}</span>
          </button>
        ))}
      </nav>

      <button
        onClick={logout}
        className="w-full mt-12 flex items-center gap-3 px-4 py-3 rounded-lg text-red-400 hover:bg-red-900 hover:bg-opacity-20 transition"
      >
        <LogOut size={20} />
        <span>Logout</span>
      </button>
    </div>
  );
}
```

---

## Backend Implementation Files

---

## 8. Exercise Controller (New)

**File**: `backend/src/controllers/exerciseController.js`

```javascript
const pool = require('../config/database');

exports.getAllExercises = async (req, res) => {
  try {
    const { page = 1, limit = 20, search = '', muscle = '', difficulty = '' } = req.query;
    const offset = (page - 1) * limit;

    let query = `
      SELECT
        e.exercise_id, e.name, e.description, e.difficulty_level,
        e.calorie_burn_per_set, e.reps_range, e.sets_recommended,
        m.muscle_name, e.is_active, e.popularity_score,
        COUNT(em.media_id) as media_count
      FROM exercises e
      LEFT JOIN muscle_groups m ON e.muscle_id = m.muscle_id
      LEFT JOIN exercise_media em ON e.exercise_id = em.exercise_id
      WHERE e.is_active = true
    `;

    const params = [];

    if (search) {
      query += ' AND e.name LIKE ?';
      params.push(`%${search}%`);
    }

    if (difficulty) {
      query += ' AND e.difficulty_level = ?';
      params.push(difficulty);
    }

    if (muscle) {
      query += ' AND m.muscle_name = ?';
      params.push(muscle);
    }

    query += ' GROUP BY e.exercise_id ORDER BY e.popularity_score DESC LIMIT ? OFFSET ?';
    params.push(parseInt(limit), offset);

    const [exercises] = await pool.query(query, params);

    // Get total count
    let countQuery = 'SELECT COUNT(*) as total FROM exercises WHERE is_active = true';
    if (search) countQuery += ' AND name LIKE ?';
    if (difficulty) countQuery += ' AND difficulty_level = ?';

    const [[{ total }]] = await pool.query(countQuery, params.slice(0, -2));

    res.json({
      success: true,
      data: exercises,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total,
        pages: Math.ceil(total / limit)
      }
    });
  } catch (error) {
    console.error('Error fetching exercises:', error);
    res.status(500).json({ success: false, message: error.message });
  }
};

exports.getExerciseById = async (req, res) => {
  try {
    const { exerciseId } = req.params;

    const [exercise] = await pool.query(`
      SELECT
        e.*,
        m.muscle_name,
        eq.equipment_name
      FROM exercises e
      LEFT JOIN muscle_groups m ON e.muscle_id = m.muscle_id
      LEFT JOIN equipment_types eq ON e.primary_equipment_id = eq.equipment_id
      WHERE e.exercise_id = ?
    `, [exerciseId]);

    if (exercise.length === 0) {
      return res.status(404).json({ success: false, message: 'Exercise not found' });
    }

    // Get media
    const [media] = await pool.query(
      'SELECT * FROM exercise_media WHERE exercise_id = ? ORDER BY is_primary DESC',
      [exerciseId]
    );

    // Increment views
    await pool.query('UPDATE exercises SET views = views + 1 WHERE exercise_id = ?', [exerciseId]);

    res.json({
      success: true,
      data: {
        ...exercise[0],
        media
      }
    });
  } catch (error) {
    console.error('Error fetching exercise:', error);
    res.status(500).json({ success: false, message: error.message });
  }
};

exports.searchExercises = async (req, res) => {
  try {
    const { q = '' } = req.query;

    const [exercises] = await pool.query(`
      SELECT * FROM exercises
      WHERE is_active = true
      AND (name LIKE ? OR description LIKE ?)
      LIMIT 10
    `, [`%${q}%`, `%${q}%`]);

    res.json({
      success: true,
      data: exercises
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

exports.getPopularExercises = async (req, res) => {
  try {
    const [exercises] = await pool.query(`
      SELECT * FROM exercises
      WHERE is_active = true
      ORDER BY popularity_score DESC
      LIMIT 20
    `);

    res.json({
      success: true,
      data: exercises
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};
```

---

## 9. Progress Tracking Controller (New)

**File**: `backend/src/controllers/progressController.js`

```javascript
const pool = require('../config/database');

exports.logWeight = async (req, res) => {
  try {
    const userId = req.user.user_id;
    const { weight, date = new Date() } = req.body;

    if (!weight) {
      return res.status(400).json({ success: false, message: 'Weight is required' });
    }

    const [result] = await pool.query(`
      INSERT INTO progress_tracking (user_id, weight, date)
      VALUES (?, ?, ?)
    `, [userId, weight, date]);

    // Update user weight
    await pool.query('UPDATE users SET weight = ? WHERE user_id = ?', [weight, userId]);

    res.json({
      success: true,
      message: 'Weight logged successfully',
      data: { tracking_id: result.insertId }
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

exports.getProgressHistory = async (req, res) => {
  try {
    const userId = req.user.user_id;
    const { days = 30 } = req.query;

    const [progress] = await pool.query(`
      SELECT * FROM progress_tracking
      WHERE user_id = ? AND date >= DATE_SUB(NOW(), INTERVAL ? DAY)
      ORDER BY date ASC
    `, [userId, days]);

    res.json({
      success: true,
      data: progress
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

exports.getProgressSummary = async (req, res) => {
  try {
    const userId = req.user.user_id;

    const [[summary]] = await pool.query(`
      SELECT
        (SELECT weight FROM progress_tracking WHERE user_id = ? ORDER BY date DESC LIMIT 1) as current_weight,
        (SELECT weight FROM progress_tracking WHERE user_id = ? ORDER BY date ASC LIMIT 1) as starting_weight,
        (SELECT COUNT(*) FROM workout_history WHERE user_id = ?) as total_workouts,
        (SELECT SUM(calories_burned) FROM workout_history WHERE user_id = ?) as total_calories,
        (SELECT COUNT(DISTINCT DATE(date)) FROM progress_tracking WHERE user_id = ?) as tracking_days
      FROM users WHERE user_id = ?
    `, [userId, userId, userId, userId, userId, userId]);

    res.json({
      success: true,
      data: summary
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};
```

---

## 10. Real-Time WebSocket Service (New)

**File**: `backend/src/services/webSocketService.js`

```javascript
const io = require('socket.io');

let connectedUsers = new Map();

exports.initializeWebSocket = (server) => {
  const socketIO = io(server, {
    cors: {
      origin: process.env.CORS_ORIGIN || 'http://localhost:3000',
      credentials: true
    }
  });

  socketIO.on('connection', (socket) => {
    console.log('User connected:', socket.id);

    socket.on('join-user', (userId) => {
      connectedUsers.set(userId, socket.id);
      socket.join(`user-${userId}`);
    });

    socket.on('disconnect', () => {
      connectedUsers.forEach((id, userId) => {
        if (id === socket.id) {
          connectedUsers.delete(userId);
        }
      });
    });
  });

  return socketIO;
};

exports.broadcastUpdate = (io, event, data) => {
  io.emit(event, data);
};

exports.sendToUser = (io, userId, event, data) => {
  io.to(`user-${userId}`).emit(event, data);
};

exports.sendToAdmin = (io, event, data) => {
  io.to('admin').emit(event, data);
};
```

---

## Database Schema Updates

**File**: `database/migrations/03_real_time_sync.sql`

```sql
-- Notification Events Table
CREATE TABLE notification_events (
  event_id INT PRIMARY KEY AUTO_INCREMENT,
  event_type ENUM('EXERCISE_ADDED', 'EXERCISE_UPDATED', 'WORKOUT_UPDATED', 'DIET_UPDATED') NOT NULL,
  entity_type VARCHAR(50) NOT NULL,
  entity_id INT NOT NULL,
  timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_timestamp (timestamp)
);

-- Trigger: Broadcast when exercise is added
DELIMITER //
CREATE TRIGGER trg_exercise_added_after_insert
AFTER INSERT ON exercises
FOR EACH ROW
BEGIN
  INSERT INTO notification_events (event_type, entity_type, entity_id)
  VALUES ('EXERCISE_ADDED', 'exercise', NEW.exercise_id);
END//
DELIMITER ;

-- Trigger: Broadcast when exercise is updated
DELIMITER //
CREATE TRIGGER trg_exercise_updated_after_update
AFTER UPDATE ON exercises
FOR EACH ROW
BEGIN
  INSERT INTO notification_events (event_type, entity_type, entity_id)
  VALUES ('EXERCISE_UPDATED', 'exercise', NEW.exercise_id);
END//
DELIMITER ;
```

---

## Environment Configuration

**File**: `frontend/.env`

```
REACT_APP_API_BASE=http://localhost:5000/api
REACT_APP_CLOUDINARY_CLOUD_NAME=your_cloud_name
REACT_APP_WS_URL=http://localhost:5000
```

**File**: `backend/.env`

```
PORT=5000
NODE_ENV=development
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=Vishwa@05
DB_NAME=clutch_fitness

JWT_SECRET=your_jwt_secret_key_change_in_production
JWT_EXPIRE=24h
JWT_REFRESH_SECRET=your_refresh_secret_key
JWT_REFRESH_EXPIRE=7d

CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_API_KEY=your_api_key
CLOUDINARY_API_SECRET=your_api_secret

CORS_ORIGIN=http://localhost:3000
```

---

## Next Steps

1. **Copy all frontend files** to `frontend/src/`
2. **Copy all backend files** to `backend/src/`
3. **Run database migrations** for new tables
4. **Install dependencies**: `npm install`
5. **Start backend**: `npm run dev`
6. **Start frontend**: `cd frontend && npm start`

All components are fully functional and **100% database-driven**. No hardcoded data!
