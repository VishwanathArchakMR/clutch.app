import { useEffect, useState, useCallback } from 'react';
import { motion } from 'framer-motion';
import {
  TrendingUp, TrendingDown, Flame, Target, Activity,
  Calendar, Clock, BarChart2, Zap, RefreshCw
} from 'lucide-react';
import {
  ResponsiveContainer, AreaChart, Area, LineChart, Line,
  BarChart, Bar, PieChart, Pie, Cell,
  XAxis, YAxis, CartesianGrid, Tooltip, Legend
} from 'recharts';
import Navbar from '../components/Navbar';
import LoadingSpinner from '../components/LoadingSpinner';
import { getAnalyticsDashboard } from '../services/api/analyticsAPI';
import { getWeightTrend, getWorkoutStats, getProgressSummary, getStreak } from '../services/api/progressAPI';
import { getProfile } from '../services/api/userAPI';

// ── Stat Card ─────────────────────────────────────────────────────────────────
const StatCard = ({ icon: Icon, label, value, unit = '', sub, color = 'primary', trend }) => {
  const colors = {
    primary: 'text-primary bg-primary/10',
    success: 'text-green-400 bg-green-400/10',
    warning: 'text-amber-400 bg-amber-400/10',
    danger:  'text-red-400  bg-red-400/10',
    purple:  'text-purple-400 bg-purple-400/10',
  };
  return (
    <div className="card">
      <div className="flex items-start justify-between mb-3">
        <div className={`w-10 h-10 rounded-xl flex items-center justify-center ${colors[color]}`}>
          <Icon size={20} />
        </div>
        {trend !== undefined && (
          <span className={`text-xs font-bold flex items-center gap-0.5 ${trend >= 0 ? 'text-green-400' : 'text-red-400'}`}>
            {trend >= 0 ? <TrendingUp size={12} /> : <TrendingDown size={12} />}
            {Math.abs(trend)}%
          </span>
        )}
      </div>
      <p className="text-2xl font-bold text-white">{value}{unit && <span className="text-sm text-gray-400 ml-1">{unit}</span>}</p>
      <p className="text-sm text-gray-400 mt-1">{label}</p>
      {sub && <p className="text-xs text-gray-500 mt-0.5">{sub}</p>}
    </div>
  );
};

// ── Custom Tooltip ─────────────────────────────────────────────────────────────
const CustomTooltip = ({ active, payload, label }) => {
  if (!active || !payload?.length) return null;
  return (
    <div className="bg-dark-800 border border-dark-700 rounded-lg p-3 shadow-xl">
      <p className="text-gray-400 text-xs mb-2">{label}</p>
      {payload.map((p, i) => (
        <p key={i} className="text-sm font-bold" style={{ color: p.color }}>
          {p.name}: {typeof p.value === 'number' ? p.value.toFixed(1) : p.value}
        </p>
      ))}
    </div>
  );
};

// ── Macro Pie Custom Label ────────────────────────────────────────────────────
const MacroLabel = ({ cx, cy, midAngle, innerRadius, outerRadius, percent, name }) => {
  const RADIAN = Math.PI / 180;
  const radius = innerRadius + (outerRadius - innerRadius) * 0.5;
  const x = cx + radius * Math.cos(-midAngle * RADIAN);
  const y = cy + radius * Math.sin(-midAngle * RADIAN);
  return percent > 0.08 ? (
    <text x={x} y={y} fill="white" textAnchor="middle" dominantBaseline="central" fontSize={11} fontWeight="bold">
      {`${(percent * 100).toFixed(0)}%`}
    </text>
  ) : null;
};

// ── Progress Ring ─────────────────────────────────────────────────────────────
const ProgressRing = ({ pct = 0, label, color = '#3b82f6', size = 80 }) => {
  const r = (size / 2) - 8;
  const circ = 2 * Math.PI * r;
  const dash = Math.min(pct / 100, 1) * circ;
  return (
    <div className="flex flex-col items-center gap-1">
      <svg width={size} height={size} viewBox={`0 0 ${size} ${size}`}>
        <circle cx={size/2} cy={size/2} r={r} fill="none" stroke="#1f2937" strokeWidth="7" />
        <circle cx={size/2} cy={size/2} r={r} fill="none" stroke={color} strokeWidth="7"
          strokeDasharray={`${dash} ${circ}`} strokeLinecap="round"
          transform={`rotate(-90 ${size/2} ${size/2})`} />
        <text x={size/2} y={size/2+1} textAnchor="middle" dominantBaseline="central"
          fill="white" fontSize={size * 0.18} fontWeight="bold">{pct}%</text>
      </svg>
      <p className="text-xs text-gray-400 text-center">{label}</p>
    </div>
  );
};

// ─────────────────────────────────────────────────────────────────────────────
const Analytics = () => {
  const [range, setRange]     = useState(30);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);

  // Raw data
  const [dashboard,  setDashboard]  = useState(null);
  const [weightData, setWeightData] = useState([]);
  const [wkStats,    setWkStats]    = useState([]);
  const [summary,    setSummary]    = useState({});
  const [streakData, setStreakData] = useState({});
  const [profile,    setProfile]    = useState(null);

  const loadAll = useCallback(async (showSpinner = true) => {
    if (showSpinner) setLoading(true); else setRefreshing(true);
    const days = range;

    const [dashRes, wtRes, wsRes, sumRes, strRes, profRes] = await Promise.allSettled([
      getAnalyticsDashboard(days),
      getWeightTrend(days),
      getWorkoutStats(days),
      getProgressSummary(days),
      getStreak(),
      getProfile(),
    ]);

    if (dashRes.status === 'fulfilled') setDashboard(dashRes.value?.data?.data || dashRes.value?.data || {});
    if (wtRes.status  === 'fulfilled') {
      const raw = wtRes.value?.data?.data || wtRes.value?.data || [];
      setWeightData(raw.map(r => ({
        date:    new Date(r.date || r.logged_at).toLocaleDateString('en-US', { month: 'short', day: 'numeric' }),
        weight:  parseFloat(r.weight || 0),
        calories: parseFloat(r.calories_consumed || 0),
      })));
    }
    if (wsRes.status  === 'fulfilled') {
      const raw = wsRes.value?.data?.data || wsRes.value?.data || [];
      setWkStats(raw.map(r => ({
        name:      r.day_label || r.date || r.muscle_group || r.name || 'Day',
        workouts:  r.workout_count || r.completed_count || 0,
        duration:  Math.round(r.avg_duration || r.total_duration || 0),
      })));
    }
    if (sumRes.status === 'fulfilled') setSummary(sumRes.value?.data?.data || sumRes.value?.data || {});
    if (strRes.status === 'fulfilled') setStreakData(strRes.value?.data?.data || strRes.value?.data || {});
    if (profRes.status=== 'fulfilled') setProfile(profRes.value?.data?.data || profRes.value?.data || {});

    setLoading(false);
    setRefreshing(false);
  }, [range]);

  useEffect(() => { loadAll(true); }, [loadAll]);

  // ── Derived values ──────────────────────────────────────────────────────────
  const dash = dashboard || {};

  const weightChange = weightData.length >= 2
    ? (weightData[weightData.length - 1].weight - weightData[0].weight).toFixed(1)
    : 0;

  const totalWorkouts = dash.total_workouts || summary.total_workouts || 0;
  const avgDuration   = Math.round(dash.avg_duration || summary.avg_workout_duration || 0);
  const streak        = streakData.current_streak || profile?.current_streak || 0;
  const longestStreak = streakData.longest_streak || profile?.longest_streak || 0;
  const consistency   = Math.round(dash.consistency_percent || summary.consistency_percent || 0);
  const calorieTarget = profile?.daily_calories_target || 2000;

  // Macros from profile
  const macroData = [
    { name: 'Protein', value: profile?.daily_protein || Math.round(calorieTarget * 0.30 / 4), fill: '#3b82f6' },
    { name: 'Carbs',   value: profile?.daily_carbs   || Math.round(calorieTarget * 0.45 / 4), fill: '#10b981' },
    { name: 'Fats',    value: profile?.daily_fats    || Math.round(calorieTarget * 0.25 / 9), fill: '#f59e0b' },
  ];

  // Muscle group breakdown from dashboard or empty state
  const muscleData = (dash.muscle_group_breakdown || []).map(m => ({
    name:     m.muscle_group || m.name || 'Other',
    sessions: m.session_count || m.count || 0,
    fill:     m.fill || '#6b7280',
  }));

  // Goal progress rings from dashboard
  const goalRings = [
    { label: 'Weight Goal',    pct: Math.min(100, dash.weight_goal_pct    || 0), color: '#10b981' },
    { label: 'Workout Target', pct: Math.min(100, dash.workout_target_pct || Math.round((totalWorkouts / Math.max(1, range / 7 * 3)) * 100)), color: '#3b82f6' },
    { label: 'Streak Goal',    pct: Math.min(100, dash.streak_goal_pct    || Math.min(100, streak * 5)), color: '#f59e0b' },
    { label: 'Consistency',    pct: consistency, color: '#a855f7' },
  ];

  if (loading) return <LoadingSpinner />;

  return (
    <div className="min-h-screen bg-dark-900">
      <Navbar />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">

        {/* Header */}
        <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} className="mb-8 flex items-start justify-between flex-wrap gap-4">
          <div>
            <h1 className="text-4xl font-display font-bold text-white mb-2">Analytics</h1>
            <p className="text-gray-400">Your real-time fitness progress & insights</p>
          </div>

          <div className="flex items-center gap-3">
            {/* Range selector */}
            <div className="flex gap-1 bg-dark-800 rounded-lg p-1">
              {[
                { label: '7D', value: 7 },
                { label: '30D', value: 30 },
                { label: '90D', value: 90 },
              ].map(({ label, value }) => (
                <button key={value} onClick={() => setRange(value)}
                  className={`px-3 py-1.5 rounded-md text-sm font-medium transition-all ${range === value ? 'bg-primary text-white' : 'text-gray-400 hover:text-white'}`}>
                  {label}
                </button>
              ))}
            </div>

            {/* Refresh */}
            <button onClick={() => loadAll(false)} disabled={refreshing}
              className="flex items-center gap-2 px-3 py-2 bg-dark-800 border border-dark-700 rounded-lg text-gray-400 hover:text-white hover:border-primary/50 transition-all text-sm">
              <RefreshCw size={14} className={refreshing ? 'animate-spin' : ''} />
              Refresh
            </button>
          </div>
        </motion.div>

        {/* ── Key Metrics ────────────────────────────────────────────── */}
        <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.1 }}
          className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-8">
          <StatCard icon={Flame}     label="Current Streak"  value={streak}         unit=" days"  color="warning" sub={`Longest: ${longestStreak}d`} />
          <StatCard icon={Activity}  label="Workouts Done"   value={totalWorkouts}               color="primary" sub={`Last ${range} days`} />
          <StatCard icon={Clock}     label="Avg Duration"    value={avgDuration}    unit=" min"   color="purple"  />
          <StatCard icon={TrendingUp} label="Weight Change"  value={`${weightChange > 0 ? '+' : ''}${weightChange}`} unit=" kg" color={parseFloat(weightChange) <= 0 ? 'success' : 'danger'} sub="vs period start" />
        </motion.div>

        {/* ── Weight + Calorie Charts ────────────────────────────────── */}
        <div className="grid lg:grid-cols-2 gap-6 mb-6">
          <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.2 }} className="card">
            <h3 className="font-bold text-white mb-4 flex items-center gap-2">
              <TrendingUp size={18} className="text-green-400" /> Weight Progress
            </h3>
            {weightData.length > 0 ? (
              <ResponsiveContainer width="100%" height={220}>
                <AreaChart data={weightData}>
                  <defs>
                    <linearGradient id="wGrad" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="5%"  stopColor="#10b981" stopOpacity={0.3} />
                      <stop offset="95%" stopColor="#10b981" stopOpacity={0} />
                    </linearGradient>
                  </defs>
                  <CartesianGrid strokeDasharray="3 3" stroke="#374151" />
                  <XAxis dataKey="date" tick={{ fill: '#9ca3af', fontSize: 11 }} tickLine={false} />
                  <YAxis tick={{ fill: '#9ca3af', fontSize: 11 }} tickLine={false} axisLine={false}
                    domain={['auto', 'auto']} />
                  <Tooltip content={<CustomTooltip />} />
                  <Area type="monotone" dataKey="weight" stroke="#10b981" fill="url(#wGrad)"
                    strokeWidth={2} dot={false} name="Weight (kg)" />
                </AreaChart>
              </ResponsiveContainer>
            ) : (
              <EmptyChart message="Log your weight in progress to see trends" />
            )}
          </motion.div>

          <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.25 }} className="card">
            <h3 className="font-bold text-white mb-4 flex items-center gap-2">
              <Zap size={18} className="text-blue-400" /> Calorie Intake
            </h3>
            {weightData.some(d => d.calories > 0) ? (
              <ResponsiveContainer width="100%" height={220}>
                <LineChart data={weightData}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#374151" />
                  <XAxis dataKey="date" tick={{ fill: '#9ca3af', fontSize: 11 }} tickLine={false} />
                  <YAxis tick={{ fill: '#9ca3af', fontSize: 11 }} tickLine={false} axisLine={false} />
                  <Tooltip content={<CustomTooltip />} />
                  <Line type="monotone" dataKey="calories" stroke="#3b82f6" strokeWidth={2} dot={false} name="Calories" />
                  {calorieTarget > 0 && (
                    <Line type="monotone" dataKey={() => calorieTarget} stroke="#f59e0b"
                      strokeWidth={1} strokeDasharray="5 5" dot={false} name="Target" />
                  )}
                </LineChart>
              </ResponsiveContainer>
            ) : (
              <EmptyChart message="Log daily calories in progress tracking" />
            )}
          </motion.div>
        </div>

        {/* ── Workout Activity Bar Chart ─────────────────────────────── */}
        <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.3 }} className="card mb-6">
          <h3 className="font-bold text-white mb-4 flex items-center gap-2">
            <BarChart2 size={18} className="text-purple-400" /> Workout Activity
          </h3>
          {wkStats.length > 0 ? (
            <ResponsiveContainer width="100%" height={200}>
              <BarChart data={wkStats}>
                <CartesianGrid strokeDasharray="3 3" stroke="#374151" />
                <XAxis dataKey="name" tick={{ fill: '#9ca3af', fontSize: 11 }} tickLine={false} />
                <YAxis tick={{ fill: '#9ca3af', fontSize: 11 }} tickLine={false} axisLine={false} />
                <Tooltip content={<CustomTooltip />} />
                <Legend wrapperStyle={{ color: '#9ca3af', fontSize: 12 }} />
                <Bar dataKey="workouts" name="Workouts" fill="#3b82f6" radius={[4,4,0,0]} maxBarSize={40} />
                <Bar dataKey="duration" name="Avg Min"  fill="#a855f7" radius={[4,4,0,0]} maxBarSize={40} />
              </BarChart>
            </ResponsiveContainer>
          ) : (
            <EmptyChart message="Log workouts to see your activity patterns" />
          )}
        </motion.div>

        {/* ── Macro Pie + Muscle Breakdown ──────────────────────────── */}
        <div className="grid lg:grid-cols-2 gap-6 mb-6">
          <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.35 }} className="card">
            <h3 className="font-bold text-white mb-4 flex items-center gap-2">
              <Target size={18} className="text-amber-400" /> Macro Distribution (Target)
            </h3>
            <div className="flex items-center gap-6">
              <ResponsiveContainer width="55%" height={180}>
                <PieChart>
                  <Pie data={macroData} cx="50%" cy="50%" innerRadius={45} outerRadius={75}
                    dataKey="value" labelLine={false} label={MacroLabel}>
                    {macroData.map((m, i) => <Cell key={i} fill={m.fill} />)}
                  </Pie>
                  <Tooltip formatter={(v, n) => [`${v}g`, n]} />
                </PieChart>
              </ResponsiveContainer>
              <div className="space-y-3 flex-1">
                {macroData.map(m => (
                  <div key={m.name} className="flex items-center justify-between">
                    <div className="flex items-center gap-2">
                      <div className="w-3 h-3 rounded-full" style={{ background: m.fill }} />
                      <span className="text-sm text-gray-300">{m.name}</span>
                    </div>
                    <span className="text-sm font-bold text-white">{m.value}g</span>
                  </div>
                ))}
                <div className="border-t border-dark-700 pt-2 mt-2">
                  <p className="text-xs text-gray-400">Daily Calorie Target</p>
                  <p className="text-lg font-bold text-white">{calorieTarget} kcal</p>
                </div>
              </div>
            </div>
          </motion.div>

          <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.4 }} className="card">
            <h3 className="font-bold text-white mb-4 flex items-center gap-2">
              <Dumbbell size={18} className="text-green-400" /> Muscle Group Focus
            </h3>
            {muscleData.length > 0 ? (
              <ResponsiveContainer width="100%" height={180}>
                <BarChart data={muscleData} layout="vertical">
                  <XAxis type="number" tick={{ fill: '#9ca3af', fontSize: 11 }} tickLine={false} axisLine={false} />
                  <YAxis type="category" dataKey="name" tick={{ fill: '#9ca3af', fontSize: 11 }} tickLine={false} width={80} />
                  <Tooltip content={<CustomTooltip />} />
                  <Bar dataKey="sessions" name="Sessions" radius={[0,4,4,0]} maxBarSize={24}>
                    {muscleData.map((m, i) => (
                      <Cell key={i} fill={['#3b82f6','#10b981','#f59e0b','#a855f7','#ef4444'][i % 5]} />
                    ))}
                  </Bar>
                </BarChart>
              </ResponsiveContainer>
            ) : (
              <EmptyChart message="Log workouts to see muscle group distribution" />
            )}
          </motion.div>
        </div>

        {/* ── Goal Progress Rings ────────────────────────────────────── */}
        <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.45 }} className="card mb-6">
          <h3 className="font-bold text-white mb-6 flex items-center gap-2">
            <Target size={18} className="text-primary" /> Goal Progress
          </h3>
          <div className="grid grid-cols-2 md:grid-cols-4 gap-6 justify-items-center">
            {goalRings.map((r, i) => (
              <ProgressRing key={i} pct={r.pct} label={r.label} color={r.color} size={96} />
            ))}
          </div>
        </motion.div>

        {/* ── Summary Stats ──────────────────────────────────────────── */}
        <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.5 }}
          className="grid md:grid-cols-3 gap-4">
          {[
            {
              icon: Calendar,
              label: 'Consistency Rate',
              value: `${consistency}%`,
              desc: `${totalWorkouts} workouts in ${range} days`,
              color: 'text-success',
            },
            {
              icon: Clock,
              label: 'Total Time Trained',
              value: (() => {
                const mins = totalWorkouts * avgDuration;
                return mins >= 60 ? `${(mins / 60).toFixed(1)}h` : `${mins}m`;
              })(),
              desc: `≈ ${avgDuration} min per session`,
              color: 'text-primary',
            },
            {
              icon: TrendingUp,
              label: 'Longest Streak',
              value: `${longestStreak} days`,
              desc: `Current: ${streak} day streak`,
              color: 'text-amber-400',
            },
          ].map(({ icon: Icon, label, value, desc, color }, i) => (
            <div key={i} className="card">
              <div className="flex items-center gap-3 mb-3">
                <Icon size={18} className={color} />
                <p className="text-gray-400 text-sm">{label}</p>
              </div>
              <p className={`text-3xl font-bold ${color}`}>{value}</p>
              <p className="text-xs text-gray-500 mt-1">{desc}</p>
            </div>
          ))}
        </motion.div>

      </div>
    </div>
  );
};

// ── Empty state placeholder ───────────────────────────────────────────────────
const EmptyChart = ({ message }) => (
  <div className="flex flex-col items-center justify-center h-[180px] text-gray-500">
    <BarChart2 size={32} className="mb-2 opacity-30" />
    <p className="text-sm text-center">{message}</p>
  </div>
);

// Dumbbell icon inline (lucide doesn't always tree-shake, keep import at top)
function Dumbbell({ size = 18, className = '' }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none"
      stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"
      className={className}>
      <path d="M6.5 6.5h11M6.5 17.5h11M3 9h18M3 15h18M3 9v6M21 9v6"/>
    </svg>
  );
}

export default Analytics;
