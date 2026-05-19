import React, { useEffect, useState } from 'react';
import { motion } from 'framer-motion';
import { Users, Dumbbell, Apple, Activity } from 'lucide-react';
import StatCard from '../../../components/StatCard';
import BarChartComponent from '../../../components/BarChartComponent';
import { getDashboardStats, getAllUsers } from '../../../services/api/adminAPI';

export default function DashboardOverview() {
  const [stats, setStats] = useState(null);
  const [recentUsers, setRecentUsers] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const load = async () => {
      try {
        const [statsRes, usersRes] = await Promise.all([getDashboardStats(), getAllUsers(1, 6)]);
        setStats(statsRes.data?.data || {});
        setRecentUsers(usersRes.data?.data || []);
      } finally {
        setLoading(false);
      }
    };
    load();
  }, []);

  if (loading) return <div className="text-gray-400">Loading...</div>;

  const userGrowthData = [{ month: 'Now', users: Number(stats?.total_users || 0) }];

  return (
    <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ duration: 0.6 }}>
      <h2 className="text-3xl font-bold text-white mb-8">Dashboard Overview</h2>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4 mb-8">
        <StatCard icon={Users} label="Total Users" value={Number(stats?.total_users || 0)} color="primary" />
        <StatCard icon={Dumbbell} label="Total Exercises" value={Number(stats?.total_exercises || 0)} color="secondary" />
        <StatCard icon={Apple} label="Total Diets" value={Number(stats?.total_diets || 0)} color="success" />
        <StatCard icon={Activity} label="Active Workouts" value={Number(stats?.total_workouts || 0)} color="warning" />
      </div>

      <div className="grid lg:grid-cols-2 gap-8">
        <BarChartComponent data={userGrowthData} title="User Count" dataKey="users" barColor="#a855f7" xAxisKey="month" />

        <div className="bg-gray-800 border border-purple-500 rounded-lg p-6">
          <h3 className="font-bold text-white mb-4">Recent Users</h3>
          <div className="space-y-3">
            {recentUsers.map((user) => (
              <div key={user.user_id} className="flex items-center justify-between p-2 bg-gray-700 rounded">
                <div>
                  <p className="font-medium text-white">{user.name}</p>
                  <p className="text-xs text-gray-400">{user.email}</p>
                </div>
                <span className={`inline-block px-2 py-1 rounded text-xs font-bold ${user.is_active ? 'bg-green-900 text-green-400' : 'bg-red-900 text-red-400'}`}>
                  {user.is_active ? 'Active' : 'Inactive'}
                </span>
              </div>
            ))}
          </div>
        </div>
      </div>
    </motion.div>
  );
}
