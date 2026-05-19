import { useEffect, useState, useCallback } from 'react';
import { useNavigate, useLocation } from 'react-router-dom';
import { motion } from 'framer-motion';
import {
  Activity, Flame, Target, TrendingUp, Zap,
  Heart, Award, AlertTriangle, RefreshCw, CheckCircle,
  Dumbbell, User, ChevronRight, Clock, Calendar
} from 'lucide-react';
import Navbar            from '../components/Navbar';
import StatCard          from '../components/StatCard';
import WorkoutCard       from '../components/WorkoutCard';
import DietCard          from '../components/DietCard';
import ProgressChart     from '../components/ProgressChart';
import BarChartComponent from '../components/BarChartComponent';
import LoadingSpinner    from '../components/LoadingSpinner';
import { useAuth }       from '../hooks/useAuth';
import { formatBMI, formatWeight, getBMICategory } from '../utils/formatters';
import { getProfile }           from '../services/api/userAPI';
import { getRecommendedWorkouts, getRecommendedDiets, refreshRecommendations } from '../services/api/recommendationAPI';
import { getWeightTrend, getWorkoutStats, getStreak } from '../services/api/progressAPI';

// ── Profile completion reminder banner ──────────────────────
const ProfileReminderBanner = ({ missingFields = [], score = 0, onDismiss }) => {
  const navigate = useNavigate();
  if (!missingFields.length || score >= 90) return null;

  const labels = missingFields.map(f =>
    f === 'onboarding'        ? 'Complete Onboarding'
    : f === 'physical_condition' ? 'Physical Condition'
    : f === 'workout_preference' ? 'Workout Preference'
    : f === 'workout_frequency'  ? 'Workout Frequency'
    : f === 'available_time_mins'? 'Available Time'
    : f === 'timeline_weeks'     ? 'Goal Timeline'
    : f.charAt(0).toUpperCase() + f.slice(1)
  );

  return (
    <motion.div
      initial={{ opacity: 0, y: -10 }}
      animate={{ opacity: 1, y: 0 }}
      className="mb-6 p-4 bg-amber-900/20 border border-amber-500/40 rounded-xl flex flex-col sm:flex-row items-start sm:items-center gap-4"
    >
      <AlertTriangle className="text-amber-400 shrink-0" size={22} />
      <div className="flex-1 min-w-0">
        <p className="text-amber-300 font-bold text-sm">Complete your profile for better recommendations</p>
        <p className="text-amber-400/70 text-xs mt-0.5">
          Missing: {labels.slice(0, 4).join(', ')}{labels.length > 4 ? ` +${labels.length - 4} more` : ''}
        </p>
        <div className="mt-2 flex items-center gap-2">
          <div className="flex-1 h-1.5 bg-dark-700 rounded-full overflow-hidden">
            <div className="h-full bg-amber-400 rounded-full" style={{ width: `${score}%` }} />
          </div>
          <span className="text-amber-400 text-xs font-bold">{score}%</span>
        </div>
      </div>
      <div className="flex gap-2 shrink-0">
        <button
          onClick={() => navigate('/profile')}
          className="px-3 py-1.5 bg-amber-500/20 hover:bg-amber-500/30 text-amber-300 text-xs font-bold rounded-lg transition-colors"
        >
          Complete Now
        </button>
        <button
          onClick={onDismiss}
          className="px-3 py-1.5 bg-dark-800 hover:bg-dark-700 text-gray-400 text-xs rounded-lg transition-colors"
        >
          Dismiss
        </button>
      </div>
    </motion.div>
  );
};

// ── BMI colour helper ────────────────────────────────────────
const bmiBadge = (bmi) => {
  if (!bmi || bmi === 0) return { label: 'N/A',         cls: 'text-gray-400 bg-gray-800' };
  if (bmi < 18.5)         return { label: 'Underweight', cls: 'text-blue-400  bg-blue-900/30' };
  if (bmi < 25)           return { label: 'Normal',      cls: 'text-green-400 bg-green-900/30' };
  if (bmi < 30)           return { label: 'Overweight',  cls: 'text-amber-400 bg-amber-900/30' };
  return                         { label: 'Obese',       cls: 'text-red-400   bg-red-900/30' };
};

const Dashboard = () => {
  const { user }   = useAuth();
  const navigate   = useNavigate();
  const location = useLocation();
  const [loading,     setLoading]     = useState(true);
  const [refreshing,  setRefreshing]  = useState(false);
  const [error,       setError]       = useState(null);
  const [showBanner,  setShowBanner]  = useState(true);
  const [data, setData] = useState({
    profile:      null,
    workouts:     [],
    diets:        [],
    weightTrend:  [],
    workoutStats: [],
    streak:       { current_streak: 0, longest_streak: 0 },
  });

  const loadAll = useCallback(async () => {
    if (!user) return;
    try {
      setLoading(true);
      const [profRes, wRes, dRes, wtRes, wsRes, strRes] = await Promise.allSettled([
        getProfile(),
        getRecommendedWorkouts(3),
        getRecommendedDiets(),
        getWeightTrend(7),
        getWorkoutStats(7),
        getStreak(),
      ]);

      setData({
        profile:      profRes.status  === 'fulfilled' ? (profRes.value.data?.data || null) : null,
        workouts:     wRes.status     === 'fulfilled' ? (wRes.value.data?.data || []) : [],
        diets:        dRes.status     === 'fulfilled' ? (dRes.value.data?.data || []) : [],
        weightTrend:  wtRes.status    === 'fulfilled' ? (wtRes.value.data?.data || []) : [],
        workoutStats: wsRes.status    === 'fulfilled' ? (wsRes.value.data?.data || []) : [],
        streak:       strRes.status   === 'fulfilled' ? (strRes.value.data?.data || { current_streak: 0 }) : { current_streak: 0 },
      });
      setError(null);
    } catch (err) {
      console.error('Dashboard load error:', err);
      setError(err.message);
    } finally {
      setLoading(false);
    }
  }, [user]);

  useEffect(() => { loadAll(); }, [loadAll]);

  useEffect(() => {
    const setupCompleted = new URLSearchParams(location.search).get('setup') === 'completed';
    if (!setupCompleted) return;
    (async () => {
      try {
        await refreshRecommendations();
        await loadAll();
      } catch (_) {}
    })();
  }, [location.search, loadAll]);

  const handleRefreshRecs = async () => {
    try {
      setRefreshing(true);
      await refreshRecommendations();
      const [wRes, dRes] = await Promise.all([getRecommendedWorkouts(3), getRecommendedDiets()]);
      setData(prev => ({
        ...prev,
        workouts: wRes.data?.data || [],
        diets:    dRes.data?.data || [],
      }));
    } catch (err) {
      console.error('Refresh error:', err);
    } finally {
      setRefreshing(false);
    }
  };

  if (loading) return <LoadingSpinner />;

  const prof       = data.profile || {};
  const bmi        = prof.calculated_bmi || prof.bmi || 0;
  const bmiInfo    = bmiBadge(bmi);
  const bmiCat     = getBMICategory(bmi);
  const missing    = prof.missing_fields || [];
  const profScore  = prof.profile_score  || 0;
  const streak     = data.streak?.current_streak || prof.current_streak || 0;

  // Chart data – fallback empty state labels
  const weightChartData = data.weightTrend.length
    ? data.weightTrend
    : [{ date: 'No data', weight: 0 }];

  const workoutChartData = data.workoutStats.length
    ? data.workoutStats
    : [{ name: 'No data', completed: 0, planned: 0 }];

  return (
    <div className="min-h-screen bg-dark-900">
      <Navbar />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">

        {/* ── Error state ──────────────────────────────── */}
        {error && (
          <div className="mb-6 p-4 bg-red-900/20 border border-red-500/40 rounded-xl text-red-400 text-sm">
            {error}
          </div>
        )}

        {/* ── Profile completion banner ─────────────── */}
        {showBanner && (
          <ProfileReminderBanner
            missingFields={missing}
            score={profScore}
            onDismiss={() => setShowBanner(false)}
          />
        )}

        {/* ── Welcome header ────────────────────────── */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          className="mb-8 flex flex-col sm:flex-row items-start sm:items-end justify-between gap-4"
        >
          <div>
            <h1 className="text-3xl sm:text-4xl font-display font-bold text-white mb-1">
              Welcome back, {prof.name || user?.name}! 💪
            </h1>
            <p className="text-gray-400 text-sm">
              {prof.active_goal_name
                ? `Training for: ${prof.active_goal_name} · ${prof.active_goal_category}`
                : 'Set a goal to get personalized recommendations'}
            </p>
          </div>
          <div className="text-right">
            <div className="text-3xl font-bold text-primary">{streak}</div>
            <p className="text-gray-400 text-xs">Day Streak 🔥</p>
          </div>
        </motion.div>

        {/* ── Stat cards ────────────────────────────── */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.1 }}
          className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-8"
        >
          <StatCard
            icon={Activity}
            label="Current Weight"
            value={formatWeight(prof.current_weight || prof.weight || 0)}
            unit="kg"
            color="primary"
          />
          <StatCard
            icon={Heart}
            label="BMI"
            value={bmi ? formatBMI(bmi) : '–'}
            unit={bmiCat.label}
            color="success"
          />
          <StatCard
            icon={Flame}
            label="Workouts Done"
            value={prof.completed_workouts || 0}
            unit="total"
            color="warning"
          />
          <StatCard
            icon={Award}
            label="Profile Complete"
            value={profScore}
            unit="%"
            color={profScore >= 80 ? 'success' : 'primary'}
          />
        </motion.div>

        {/* ── Charts row ────────────────────────────── */}
        <div className="grid lg:grid-cols-3 gap-6 mb-8">
          {/* Weight trend chart */}
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.2 }}
            className="lg:col-span-2"
          >
            <ProgressChart
              data={weightChartData}
              type="area"
              title="Weight Progress (Last 7 Days)"
              dataKey="weight"
              strokeColor="#10b981"
            />
          </motion.div>

          {/* Profile snapshot card */}
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.3 }}
            className="card"
          >
            <div className="flex items-center gap-2 mb-5">
              <User size={18} className="text-primary" />
              <h3 className="font-bold text-white">Your Profile</h3>
            </div>

            <div className="space-y-3">
              {[
                { label: 'Level',     value: prof.fitness_level    || '–' },
                { label: 'Goal',      value: prof.active_goal_name || 'Not set' },
                { label: 'Sessions/wk', value: prof.workout_frequency ? `${prof.workout_frequency}x` : '–' },
                { label: 'Time/session', value: prof.available_time_mins ? `${prof.available_time_mins} min` : '–' },
                { label: 'Timeline',  value: prof.timeline_weeks   ? `${prof.timeline_weeks} weeks` : '–' },
              ].map(({ label, value }) => (
                <div key={label} className="flex justify-between items-center py-1 border-b border-dark-700/50 last:border-0">
                  <span className="text-xs text-gray-400">{label}</span>
                  <span className="text-sm font-bold text-white truncate ml-2 max-w-[120px] text-right">{value}</span>
                </div>
              ))}

              {bmi > 0 && (
                <div className="pt-2">
                  <span className={`inline-block px-3 py-1 rounded-full text-xs font-bold ${bmiInfo.cls}`}>
                    BMI {formatBMI(bmi)} – {bmiInfo.label}
                  </span>
                </div>
              )}
            </div>

            {!prof.onboarding_completed && (
              <button
                onClick={() => navigate('/onboarding')}
                className="mt-4 w-full flex items-center justify-center gap-2 py-2 bg-primary/20 hover:bg-primary/30 text-primary text-xs font-bold rounded-lg transition-colors"
              >
                <Zap size={14} /> Complete Setup
              </button>
            )}
          </motion.div>
        </div>

        {/* ── Weekly workout bar chart ───────────────── */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.4 }}
          className="mb-8"
        >
          <BarChartComponent
            data={workoutChartData}
            title="Workout Completion This Week"
            dataKey={['completed', 'planned']}
            barColor={['#3b82f6', '#374151']}
            xAxisKey="name"
          />
        </motion.div>

        {/* ── Recommended Workouts ──────────────────── */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.5 }}
          className="mb-10"
        >
          <div className="flex items-center justify-between mb-5">
            <h2 className="text-xl font-display font-bold text-white flex items-center gap-2">
              <Zap size={20} className="text-primary" /> Recommended Workouts
            </h2>
            <div className="flex items-center gap-3">
              <button
                onClick={handleRefreshRecs}
                disabled={refreshing}
                className="flex items-center gap-1.5 text-xs text-gray-400 hover:text-primary transition-colors disabled:opacity-50"
              >
                <RefreshCw size={14} className={refreshing ? 'animate-spin' : ''} />
                {refreshing ? 'Refreshing…' : 'Refresh'}
              </button>
              <a href="/workouts" className="text-primary hover:text-secondary text-sm font-medium flex items-center gap-1">
                View All <ChevronRight size={14} />
              </a>
            </div>
          </div>

          {data.workouts.length > 0 ? (
            <div className="grid sm:grid-cols-2 lg:grid-cols-3 gap-5">
              {data.workouts.map((workout) => (
                <WorkoutCard key={workout.workout_id || workout.id} workout={workout} />
              ))}
            </div>
          ) : (
            <div className="card text-center py-10">
              <Dumbbell size={36} className="text-gray-600 mx-auto mb-3" />
              <p className="text-gray-400 text-sm">
                {prof.onboarding_completed
                  ? 'No recommendations yet — try refreshing.'
                  : 'Complete your profile to unlock personalized workout recommendations.'}
              </p>
              {!prof.onboarding_completed && (
                <button
                  onClick={() => navigate('/onboarding')}
                  className="mt-4 px-5 py-2 bg-primary text-white text-sm font-bold rounded-lg"
                >
                  Complete Setup
                </button>
              )}
            </div>
          )}
        </motion.div>

        {/* ── Recommended Diets ─────────────────────── */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.6 }}
        >
          <div className="flex items-center justify-between mb-5">
            <h2 className="text-xl font-display font-bold text-white flex items-center gap-2">
              <Target size={20} className="text-primary" /> Recommended Nutrition
            </h2>
            <a href="/diets" className="text-primary hover:text-secondary text-sm font-medium flex items-center gap-1">
              View All <ChevronRight size={14} />
            </a>
          </div>

          {data.diets.length > 0 ? (
            <div className="grid sm:grid-cols-2 gap-5">
              {data.diets.slice(0, 2).map((diet) => (
                <DietCard key={diet.diet_id || diet.id} diet={diet} />
              ))}
            </div>
          ) : (
            <div className="card text-center py-10">
              <Target size={36} className="text-gray-600 mx-auto mb-3" />
              <p className="text-gray-400 text-sm">
                {prof.onboarding_completed
                  ? 'No diet plans matched yet — try refreshing recommendations.'
                  : 'Set your goal and diet preference during onboarding to get meal plan suggestions.'}
              </p>
            </div>
          )}
        </motion.div>

      </div>
    </div>
  );
};

export default Dashboard;
