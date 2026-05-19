import React, { useEffect, useMemo, useState } from 'react';
import { Zap, Search } from 'lucide-react';
import { motion } from 'framer-motion';
import { getRecommendationMappings } from '../../../services/api/adminAPI';

export default function RecommendationManager() {
  const [recommendations, setRecommendations] = useState([]);
  const [search, setSearch] = useState('');
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const load = async () => {
      try {
        const res = await getRecommendationMappings(1, 100);
        setRecommendations(res.data?.data || []);
      } finally {
        setLoading(false);
      }
    };
    load();
  }, []);

  const filtered = useMemo(() => recommendations.filter((r) =>
    (r.goal || '').toLowerCase().includes(search.toLowerCase()) ||
    (r.fitness_level || '').toLowerCase().includes(search.toLowerCase()) ||
    (r.workout_name || '').toLowerCase().includes(search.toLowerCase())
  ), [recommendations, search]);

  return (
    <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ duration: 0.6 }}>
      <h2 className="text-3xl font-bold text-white flex items-center gap-2 mb-6"><Zap size={28} />Manage Recommendations</h2>
      <div className="mb-4 relative">
        <Search size={16} className="absolute left-3 top-3 text-gray-500" />
        <input value={search} onChange={(e) => setSearch(e.target.value)} placeholder="Search goal/fitness/workout" className="w-full pl-9 pr-3 py-2 rounded bg-gray-800 border border-gray-700 text-white" />
      </div>
      {loading ? <p className="text-gray-400">Loading...</p> : (
        <div className="overflow-x-auto">
          <table className="w-full bg-gray-800 border border-purple-500 rounded-lg overflow-hidden">
            <thead><tr className="border-b border-purple-500 bg-gray-700"><th className="text-left py-3 px-4 font-bold text-gray-300">Goal</th><th className="text-left py-3 px-4 font-bold text-gray-300">BMI Range</th><th className="text-left py-3 px-4 font-bold text-gray-300">Fitness Level</th><th className="text-left py-3 px-4 font-bold text-gray-300">Workout</th></tr></thead>
            <tbody>
              {filtered.map((rec) => (
                <tr key={rec.mapping_id} className="border-b border-purple-500 hover:bg-gray-700 transition-colors">
                  <td className="py-3 px-4 text-white font-medium">{rec.goal || '-'}</td>
                  <td className="py-3 px-4 text-gray-300">{rec.bmi_range_min ?? '-'} - {rec.bmi_range_max ?? '-'}</td>
                  <td className="py-3 px-4 text-gray-300">{rec.fitness_level || '-'}</td>
                  <td className="py-3 px-4 text-gray-300">{rec.workout_name || '-'}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </motion.div>
  );
}
