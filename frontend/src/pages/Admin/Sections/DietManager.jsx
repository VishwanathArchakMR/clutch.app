import React, { useEffect, useMemo, useState } from 'react';
import { Apple, Search } from 'lucide-react';
import { motion } from 'framer-motion';
import { getAllDietPlans } from '../../../services/api/adminAPI';

export default function DietManager() {
  const [diets, setDiets] = useState([]);
  const [total, setTotal] = useState(0);
  const [page, setPage] = useState(1);
  const [search, setSearch] = useState('');
  const [loading, setLoading] = useState(true);
  const perPage = 20;

  const load = async () => {
    setLoading(true);
    try {
      const res = await getAllDietPlans(page, perPage);
      setDiets(res.data?.data || []);
      setTotal(res.data?.pagination?.total || 0);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => { load(); }, [page]);

  const filtered = useMemo(() => diets.filter((d) =>
    (d.name || '').toLowerCase().includes(search.toLowerCase()) ||
    (d.goal_name || '').toLowerCase().includes(search.toLowerCase())
  ), [diets, search]);

  return (
    <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ duration: 0.6 }}>
      <h2 className="text-3xl font-bold text-white flex items-center gap-2 mb-6"><Apple size={28} />Manage Diets</h2>
      <div className="mb-4 relative">
        <Search size={16} className="absolute left-3 top-3 text-gray-500" />
        <input value={search} onChange={(e) => setSearch(e.target.value)} placeholder="Search diet/goal" className="w-full pl-9 pr-3 py-2 rounded bg-gray-800 border border-gray-700 text-white" />
      </div>
      {loading ? <p className="text-gray-400">Loading...</p> : (
        <div className="grid md:grid-cols-2 gap-4">
          {filtered.map((diet) => (
            <motion.div key={diet.id} className="p-4 bg-gray-800 border border-purple-500 rounded-lg">
              <p className="font-bold text-white mb-2">{diet.name}</p>
              <div className="flex gap-2 flex-wrap">
                <span className="text-xs px-2 py-1 bg-purple-900 text-purple-300 rounded">{diet.goal_name || 'General'}</span>
                <span className="text-xs px-2 py-1 bg-blue-900 text-blue-300 rounded">{diet.calories} kcal</span>
                <span className="text-xs px-2 py-1 bg-green-900 text-green-300 rounded">{diet.protein}g protein</span>
              </div>
            </motion.div>
          ))}
        </div>
      )}
      <div className="mt-4 flex items-center justify-between text-sm text-gray-400">
        <span>Total: {total}</span>
        <div className="flex gap-2">
          <button disabled={page <= 1} onClick={() => setPage((p) => p - 1)} className="px-3 py-1 rounded bg-gray-800 disabled:opacity-40">Prev</button>
          <span>Page {page}</span>
          <button disabled={(page * perPage) >= total} onClick={() => setPage((p) => p + 1)} className="px-3 py-1 rounded bg-gray-800 disabled:opacity-40">Next</button>
        </div>
      </div>
    </motion.div>
  );
}
