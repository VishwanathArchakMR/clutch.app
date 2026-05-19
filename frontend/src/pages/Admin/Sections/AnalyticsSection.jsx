import React, { useEffect, useState } from 'react';
import { BarChart3 } from 'lucide-react';
import { motion } from 'framer-motion';
import AnalyticsWidget from '../../../components/AnalyticsWidget';

export default function AnalyticsSection() {
  const [loading, setLoading] = useState(true);
  const [analyticsData, setAnalyticsData] = useState(null);

  useEffect(() => {
    // Fetch analytics from API
    setTimeout(() => {
      setAnalyticsData({
        userGrowth: [
          { date: 'Week 1', users: 120 },
          { date: 'Week 2', users: 250 },
          { date: 'Week 3', users: 380 },
          { date: 'Week 4', users: 620 },
          { date: 'Week 5', users: 890 },
          { date: 'Week 6', users: 1250 },
        ],
        workoutCompletion: [
          { date: 'Week 1', completions: 450 },
          { date: 'Week 2', completions: 620 },
          { date: 'Week 3', completions: 780 },
          { date: 'Week 4', completions: 950 },
          { date: 'Week 5', completions: 1120 },
          { date: 'Week 6', completions: 1320 },
        ],
      });
      setLoading(false);
    }, 500);
  }, []);

  if (loading) return <p className="text-gray-400">Loading analytics...</p>;

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.6 }}
    >
      <div className="flex items-center gap-2 mb-8">
        <h2 className="text-3xl font-bold text-white flex items-center gap-2">
          <BarChart3 size={28} />
          Analytics Dashboard
        </h2>
      </div>

      <div className="grid lg:grid-cols-2 gap-8">
        {analyticsData && (
          <>
            <AnalyticsWidget
              type="line"
              data={analyticsData.userGrowth}
              title="User Growth Trend"
              dataKey="users"
              xAxisKey="date"
            />
            <AnalyticsWidget
              type="bar"
              data={analyticsData.workoutCompletion}
              title="Workout Completions"
              dataKey="completions"
              xAxisKey="date"
            />
          </>
        )}
      </div>

      {/* Summary Stats */}
      <div className="grid md:grid-cols-3 gap-4 mt-8">
        <div className="bg-gray-800 border border-purple-500 rounded-lg p-6">
          <p className="text-gray-400 text-sm mb-2">Total Users</p>
          <p className="text-3xl font-bold text-white">1,250</p>
          <p className="text-green-400 text-sm mt-2">↑ 12% from last week</p>
        </div>
        <div className="bg-gray-800 border border-purple-500 rounded-lg p-6">
          <p className="text-gray-400 text-sm mb-2">Avg Session Duration</p>
          <p className="text-3xl font-bold text-white">45 min</p>
          <p className="text-green-400 text-sm mt-2">↑ 8% from last week</p>
        </div>
        <div className="bg-gray-800 border border-purple-500 rounded-lg p-6">
          <p className="text-gray-400 text-sm mb-2">Active Users (7-day)</p>
          <p className="text-3xl font-bold text-white">892</p>
          <p className="text-green-400 text-sm mt-2">↑ 15% from last week</p>
        </div>
      </div>
    </motion.div>
  );
}
