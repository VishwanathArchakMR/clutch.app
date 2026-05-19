import { useEffect, useState } from 'react';
import { motion } from 'framer-motion';
import { Save, TrendingDown, TrendingUp, Zap, Calendar } from 'lucide-react';
import Navbar from '../components/Navbar';
import AnalyticsWidget from '../components/AnalyticsWidget';
import LoadingSpinner from '../components/LoadingSpinner';
import { logProgress, getProgressHistory, getWeightTrend, getWorkoutHistory } from '../services/api/progressAPI';

export default function Progress() {
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [weight, setWeight] = useState('');
  const [newWeight, setNewWeight] = useState('');
  const [progressData, setProgressData] = useState({
    history: [],
    weightTrend: [],
    workoutHistory: [],
  });

  useEffect(() => {
    loadProgressData();
  }, []);

  const loadProgressData = async () => {
    try {
      setLoading(true);
      const [historyRes, trendRes, workoutRes] = await Promise.all([
        getProgressHistory(30).catch(err => ({ data: null })),
        getWeightTrend(30).catch(err => ({ data: null })),
        getWorkoutHistory(10).catch(err => ({ data: null })),
      ]);

      setProgressData({
        history: historyRes.data || [],
        weightTrend: trendRes.data || [],
        workoutHistory: workoutRes.data || [],
      });

      if (historyRes.data?.[0]) {
        setWeight(historyRes.data[0].weight);
      }

      setError(null);
    } catch (err) {
      console.error('Progress load error:', err);
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const handleLogWeight = async () => {
    if (!newWeight) {
      alert('Please enter a weight');
      return;
    }

    try {
      setLoading(true);
      await logProgress({ weight: parseFloat(newWeight) });
      setNewWeight('');
      await loadProgressData();
    } catch (err) {
      alert('Error logging weight: ' + err.message);
    } finally {
      setLoading(false);
    }
  };

  if (loading) return <LoadingSpinner />;

  return (
    <div className="min-h-screen bg-dark-900">
      <Navbar />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        {/* Header */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6 }}
          className="mb-8"
        >
          <h1 className="text-4xl font-display font-bold text-white mb-2">Progress Tracking</h1>
          <p className="text-gray-400">Monitor your fitness journey</p>
        </motion.div>

        {error && (
          <div className="bg-red-900 bg-opacity-20 border border-red-500 rounded-lg p-4 mb-8 text-red-400">
            Error: {error}
          </div>
        )}

        {/* Log Weight Card */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.1, duration: 0.6 }}
          className="card p-8 mb-8"
        >
          <h2 className="text-2xl font-bold text-white mb-4 flex items-center gap-2">
            <TrendingDown className="text-primary" />
            Log Weight
          </h2>

          <div className="grid md:grid-cols-2 gap-6">
            <div>
              <p className="text-gray-400 text-sm mb-2">Current Weight</p>
              <p className="text-4xl font-bold text-white">{weight} kg</p>
            </div>

            <div className="flex flex-col gap-2">
              <input
                type="number"
                step="0.1"
                value={newWeight}
                onChange={(e) => setNewWeight(e.target.value)}
                placeholder="Enter weight (kg)"
                className="px-4 py-3 bg-dark-800 border border-dark-700 rounded-lg text-white placeholder-gray-500 focus:outline-none focus:border-primary"
              />
              <button
                onClick={handleLogWeight}
                className="px-6 py-3 bg-primary hover:bg-secondary text-white font-bold rounded-lg transition-all flex items-center justify-center gap-2"
              >
                <Save size={18} />
                Log Weight
              </button>
            </div>
          </div>
        </motion.div>

        {/* Charts */}
        <div className="grid lg:grid-cols-2 gap-8 mb-8">
          {/* Weight Trend */}
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.2, duration: 0.6 }}
          >
            <AnalyticsWidget
              type="line"
              data={progressData.weightTrend.length > 0 ? progressData.weightTrend : []}
              title="Weight Trend (30 Days)"
              dataKey="weight"
              xAxisKey="date"
            />
          </motion.div>

          {/* Progress Stats */}
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.3, duration: 0.6 }}
            className="card p-6"
          >
            <h3 className="text-xl font-bold text-white mb-6">Progress Summary</h3>
            <div className="space-y-4">
              <div className="flex justify-between items-center p-3 bg-dark-800 rounded-lg">
                <span className="text-gray-400">Total Progress</span>
                <span className="text-2xl font-bold text-primary">
                  {weight > 0 ? (parseFloat(weight) * 1 - parseFloat(weight)).toFixed(1) : 0} kg
                </span>
              </div>
              <div className="flex justify-between items-center p-3 bg-dark-800 rounded-lg">
                <span className="text-gray-400">Last Updated</span>
                <span className="text-white font-bold">Today</span>
              </div>
              <div className="flex justify-between items-center p-3 bg-dark-800 rounded-lg">
                <span className="text-gray-400">Days Tracked</span>
                <span className="text-white font-bold">{progressData.history.length}</span>
              </div>
            </div>
          </motion.div>
        </div>

        {/* Workout History */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.4, duration: 0.6 }}
          className="card p-8"
        >
          <h2 className="text-2xl font-bold text-white mb-6 flex items-center gap-2">
            <Zap className="text-primary" />
            Recent Workouts
          </h2>

          {progressData.workoutHistory.length > 0 ? (
            <div className="overflow-x-auto">
              <table className="w-full">
                <thead>
                  <tr className="border-b border-dark-700">
                    <th className="text-left py-3 px-4 text-gray-400 font-semibold">Date</th>
                    <th className="text-left py-3 px-4 text-gray-400 font-semibold">Workout</th>
                    <th className="text-left py-3 px-4 text-gray-400 font-semibold">Duration</th>
                    <th className="text-left py-3 px-4 text-gray-400 font-semibold">Calories</th>
                  </tr>
                </thead>
                <tbody>
                  {progressData.workoutHistory.map((workout, idx) => (
                    <tr key={idx} className="border-b border-dark-700 hover:bg-dark-800 transition">
                      <td className="py-3 px-4 text-white text-sm">{new Date(workout.date).toLocaleDateString()}</td>
                      <td className="py-3 px-4 text-white font-medium">{workout.workout_name}</td>
                      <td className="py-3 px-4 text-gray-300">{workout.duration} min</td>
                      <td className="py-3 px-4 text-primary font-bold">{workout.calories_burned} kcal</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          ) : (
            <p className="text-gray-400 text-center py-8">No workout history yet. Start a workout to see it here!</p>
          )}
        </motion.div>
      </div>
    </div>
  );
}
