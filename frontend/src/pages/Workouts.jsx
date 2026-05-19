import { useCallback, useEffect, useMemo, useState } from 'react';
import { motion } from 'framer-motion';
import { Activity, Calendar, Dumbbell, Flame, RefreshCw, Search, SlidersHorizontal, Target } from 'lucide-react';
import Navbar from '../components/Navbar';
import LoadingSpinner from '../components/LoadingSpinner';
import { getAllWorkouts, getExploreLibrary, getMyWorkoutPlan, regenerateMyWorkoutPlan } from '../services/api/workoutUserAPI';
import { getRecommendedWorkouts } from '../services/api/recommendationAPI';

const DAYS = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

const difficultyBadge = (level) => {
  const v = String(level || '').toLowerCase();
  if (v.includes('begin')) return 'bg-green-500/20 text-green-300';
  if (v.includes('advanced') || v.includes('expert')) return 'bg-red-500/20 text-red-300';
  return 'bg-blue-500/20 text-blue-300';
};

function ExerciseCard({ ex }) {
  return (
    <div className="rounded-xl border border-dark-700 bg-dark-800/70 p-4 hover:border-primary/40 transition-all">
      <div className="flex items-center justify-between gap-2 mb-2">
        <p className="text-white font-semibold text-sm">{ex.exercise_name}</p>
        <span className={`text-[11px] px-2 py-1 rounded-full ${difficultyBadge(ex.difficulty)}`}>
          {ex.difficulty || 'Intermediate'}
        </span>
      </div>
      <div className="grid grid-cols-2 gap-2 text-xs text-gray-300">
        <p>Sets: <span className="text-white font-semibold">{ex.sets_count}</span></p>
        <p>Reps: <span className="text-white font-semibold">{ex.reps_range}</span></p>
        <p>Muscle: <span className="text-white font-semibold capitalize">{ex.muscle || 'General'}</span></p>
        <p>Equipment: <span className="text-white font-semibold capitalize">{ex.equipment || 'Bodyweight'}</span></p>
      </div>
    </div>
  );
}

export default function Workouts() {
  const [activeTab, setActiveTab] = useState('plan');
  const [planLoading, setPlanLoading] = useState(true);
  const [libraryLoading, setLibraryLoading] = useState(true);
  const [plan, setPlan] = useState(null);
  const [selectedDay, setSelectedDay] = useState('Mon');
  const [search, setSearch] = useState('');
  const [showFilters, setShowFilters] = useState(false);
  const [difficulty, setDifficulty] = useState('');
  const [muscleFilter, setMuscleFilter] = useState('All');
  const [library, setLibrary] = useState([]);
  const [recommended, setRecommended] = useState([]);

  const loadPlan = useCallback(async () => {
    try {
      setPlanLoading(true);
      const res = await getMyWorkoutPlan();
      const data = res.data?.data || null;
      setPlan(data);
      if (data?.days?.length) setSelectedDay(data.days[0].day_name);
    } catch (_) {
      setPlan(null);
    } finally {
      setPlanLoading(false);
    }
  }, []);

  const loadLibrary = useCallback(async () => {
    try {
      setLibraryLoading(true);
      const res = await getExploreLibrary();
      const rows = res.data?.data || [];
      setLibrary(rows.map((w, idx) => ({
        id: w.id || `ex-${idx + 1}`,
        name: w.name || 'Exercise',
        category: w.category || 'Full Body',
        difficulty: w.difficulty || 'Intermediate',
        type: w.type || 'strength',
        muscle: w.muscle || 'general',
        equipment: w.equipment || 'bodyweight',
        duration: 30,
        estimated_calories: 120,
        exercises: 1,
        description: `${w.type || 'training'} • ${w.muscle || 'general'} • ${w.equipment || 'bodyweight'}`
      })));

      // final fallback: still try workouts table if explore endpoint returns empty
      if (!(rows || []).length) {
        const fallback = await getAllWorkouts(1, 200);
        const fw = fallback.data?.data || [];
        setLibrary(fw.map((w) => ({
          id: w.workout_id,
          name: w.workout_name,
          category: w.category || 'Full Body',
          difficulty: w.difficulty || 'Intermediate',
          type: 'strength',
          muscle: 'general',
          equipment: 'mixed',
          duration: w.duration_minutes || 45,
          estimated_calories: w.estimated_calories || 0,
          exercises: w.exercise_count || 0,
          description: w.description || ''
        })));
      }
    } catch (_) {
      setLibrary([]);
    } finally {
      setLibraryLoading(false);
    }
  }, []);

  useEffect(() => { loadPlan(); loadLibrary(); }, [loadPlan, loadLibrary]);
  useEffect(() => {
    (async () => {
      try {
        const res = await getRecommendedWorkouts(6);
        setRecommended(res.data?.data || []);
      } catch (_) {
        setRecommended([]);
      }
    })();
  }, []);

  const selectedDayPlan = useMemo(
    () => (plan?.days || []).find((d) => d.day_name === selectedDay) || null,
    [plan, selectedDay]
  );

  const filteredLibrary = useMemo(() => {
    return library.filter((w) => {
      const q = search.trim().toLowerCase();
      const hitSearch = !q || w.name.toLowerCase().includes(q) || w.description.toLowerCase().includes(q) || w.category.toLowerCase().includes(q) || w.muscle.toLowerCase().includes(q) || w.type.toLowerCase().includes(q);
      const hitDifficulty = !difficulty || w.difficulty === difficulty;
      const hitMuscle = muscleFilter === 'All' || w.muscle.toLowerCase() === muscleFilter.toLowerCase();
      return hitSearch && hitDifficulty && hitMuscle;
    });
  }, [library, search, difficulty, muscleFilter]);

  const muscleTabs = useMemo(() => {
    const muscles = [...new Set(library.map((w) => String(w.muscle || '').toLowerCase()).filter(Boolean))];
    const ordered = muscles.sort((a, b) => a.localeCompare(b));
    return ['All', ...ordered];
  }, [library]);

  const regeneratePlan = async () => {
    setPlanLoading(true);
    try {
      const res = await regenerateMyWorkoutPlan();
      const data = res.data?.data || null;
      setPlan(data);
      if (data?.days?.length) setSelectedDay(data.days[0].day_name);
    } finally {
      setPlanLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-dark-900">
      <Navbar />
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div className="mb-8">
          <h1 className="text-4xl font-display font-bold text-white mb-2">Workouts</h1>
          <p className="text-gray-400">My Plan is personalized from onboarding. Explore Library shows all workouts in database.</p>
        </div>

        <div className="flex gap-1 p-1 bg-dark-800 rounded-xl w-fit mb-8 border border-dark-700">
          <button onClick={() => setActiveTab('plan')} className={`px-5 py-2.5 rounded-lg text-sm font-semibold ${activeTab === 'plan' ? 'bg-primary text-white' : 'text-gray-400'}`}>My Plan</button>
          <button onClick={() => setActiveTab('library')} className={`px-5 py-2.5 rounded-lg text-sm font-semibold ${activeTab === 'library' ? 'bg-primary text-white' : 'text-gray-400'}`}>Explore Library</button>
        </div>

        {activeTab === 'plan' && (
          <>
            {planLoading ? (
              <LoadingSpinner />
            ) : (
              <div className="grid lg:grid-cols-3 gap-6">
                <div className="lg:col-span-2 space-y-4">
                  <div className="card p-5">
                    <h3 className="text-lg font-bold text-white mb-3">Workout Recommendations</h3>
                    {recommended.length > 0 ? (
                      <div className="grid sm:grid-cols-2 gap-3">
                        {recommended.slice(0, 4).map((w, idx) => (
                          <div key={w.id || w.workout_id || idx} className="rounded-xl border border-dark-700 bg-dark-800/70 p-3">
                            <p className="text-white font-semibold text-sm">{w.name || w.workout_name}</p>
                            <p className="text-xs text-gray-400 mt-1">{w.category || w.target_goal || 'General'} • {w.difficulty || 'Intermediate'}</p>
                          </div>
                        ))}
                      </div>
                    ) : (
                      <p className="text-sm text-gray-400">No recommendations yet. Regenerating plan will refresh this.</p>
                    )}
                  </div>

                  <div className="card p-5">
                    <div className="flex items-start justify-between">
                      <div>
                        <h2 className="text-2xl font-bold text-white">{plan?.plan_name || 'Personalized Routine'}</h2>
                        <p className="text-gray-400 text-sm mt-1">Generated from goal, experience, days, equipment, and intensity.</p>
                      </div>
                      <button onClick={regeneratePlan} className="px-3 py-2 rounded-lg bg-dark-800 hover:bg-dark-700 text-gray-200 text-xs flex items-center gap-1">
                        <RefreshCw size={13} /> Regenerate
                      </button>
                    </div>
                    <div className="grid grid-cols-3 gap-3 mt-5">
                      <div className="rounded-xl bg-dark-800 p-3 text-center">
                        <p className="text-primary text-2xl font-bold">{plan?.summary?.total_days || 0}</p>
                        <p className="text-xs text-gray-400">Days/Week</p>
                      </div>
                      <div className="rounded-xl bg-dark-800 p-3 text-center">
                        <p className="text-primary text-2xl font-bold">{plan?.summary?.total_exercises || 0}</p>
                        <p className="text-xs text-gray-400">Exercises</p>
                      </div>
                      <div className="rounded-xl bg-dark-800 p-3 text-center">
                        <p className="text-primary text-2xl font-bold">{plan?.summary?.muscle_group_coverage || 0}</p>
                        <p className="text-xs text-gray-400">Muscle Groups</p>
                      </div>
                    </div>
                  </div>

                  <div className="card p-0 overflow-hidden">
                    <div className="px-4 pt-4 flex flex-wrap gap-2 border-b border-dark-700">
                      {DAYS.map((d) => {
                        const exists = (plan?.days || []).some((x) => x.day_name === d);
                        return (
                          <button
                            key={d}
                            disabled={!exists}
                            onClick={() => setSelectedDay(d)}
                            className={`px-4 py-2 text-sm border-b-2 ${selectedDay === d ? 'border-primary text-primary' : 'border-transparent text-gray-400'} ${!exists ? 'opacity-40 cursor-not-allowed' : ''}`}
                          >
                            {d}
                          </button>
                        );
                      })}
                    </div>

                    {selectedDayPlan ? (
                      <div className="p-5">
                        <div className="flex items-center justify-between mb-4">
                          <div>
                            <h3 className="text-xl font-bold text-white">{selectedDayPlan.focus_area || selectedDay}</h3>
                            <p className="text-sm text-gray-400">{selectedDayPlan.total_exercises} exercises • {selectedDayPlan.duration_minutes} min • {selectedDayPlan.difficulty}</p>
                          </div>
                          <span className={`text-xs px-2 py-1 rounded-full ${difficultyBadge(selectedDayPlan.difficulty)}`}>{selectedDayPlan.difficulty}</span>
                        </div>
                        <div className="grid sm:grid-cols-2 gap-3">
                          {selectedDayPlan.exercises.map((ex, idx) => (
                            <ExerciseCard key={`${ex.exercise_name}-${idx}`} ex={ex} />
                          ))}
                        </div>
                      </div>
                    ) : (
                      <div className="p-8 text-center text-gray-400">No workout assigned for this day.</div>
                    )}
                  </div>
                </div>

                <div className="card p-5 h-fit">
                  <h3 className="text-xl font-bold text-white mb-4">Workout Dashboard</h3>
                  <div className="space-y-3 text-sm">
                    <p className="text-gray-400">Goal</p>
                    <p className="text-white font-semibold capitalize">{plan?.goal_key?.replace('_', ' ') || 'Stay fit'}</p>
                    <p className="text-gray-400 mt-2">Intensity</p>
                    <p className="text-white font-semibold">{plan?.training_intensity || 'Moderate'}</p>
                    <p className="text-gray-400 mt-2">Equipment Used</p>
                    <div className="flex flex-wrap gap-2">
                      {(plan?.summary?.equipment_used || []).map((eq) => (
                        <span key={eq} className="text-xs px-2 py-1 rounded-full bg-dark-800 border border-dark-700 text-gray-200">{eq}</span>
                      ))}
                    </div>
                    <p className="text-gray-400 mt-2">Weekly Schedule</p>
                    <div className="space-y-1">
                      {(plan?.days || []).map((d) => (
                        <div key={d.day_id} className="flex justify-between text-xs">
                          <span className="text-gray-300">{d.day_name}</span>
                          <span className="text-white">{d.focus_area}</span>
                        </div>
                      ))}
                    </div>
                  </div>
                </div>
              </div>
            )}
          </>
        )}

        {activeTab === 'library' && (
          <motion.div initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }}>
            <div className="flex flex-col gap-3 mb-5">
              <div className="flex gap-2">
                <div className="flex-1 relative">
                  <Search size={16} className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-500" />
                  <input value={search} onChange={(e) => setSearch(e.target.value)} placeholder="Search workouts..." className="w-full pl-10 pr-4 py-2.5 bg-dark-800 border border-dark-700 rounded-xl text-white text-sm" />
                </div>
                <button onClick={() => setShowFilters((v) => !v)} className={`px-4 py-2.5 rounded-xl text-sm ${showFilters ? 'bg-primary text-white' : 'bg-dark-800 text-gray-300 border border-dark-700'}`}>
                  <SlidersHorizontal size={14} className="inline mr-1" /> Filters
                </button>
              </div>
              {showFilters && (
                <div className="p-4 bg-dark-800 border border-dark-700 rounded-xl">
                  <p className="text-xs text-gray-400 mb-2">Difficulty</p>
                  <div className="flex gap-2 flex-wrap">
                    {['', 'Beginner', 'Intermediate', 'Advanced', 'Expert'].map((d) => (
                      <button key={d || 'all'} onClick={() => setDifficulty(d)} className={`px-3 py-1 rounded-lg text-xs ${difficulty === d ? 'bg-primary text-white' : 'bg-dark-900 text-gray-300'}`}>{d || 'All'}</button>
                    ))}
                  </div>
                </div>
              )}
            </div>

            {libraryLoading ? (
              <LoadingSpinner />
            ) : (
              <>
                <div className="flex gap-2 mb-5 overflow-x-auto pb-1">
                  {muscleTabs.map((m) => (
                    <button
                      key={m}
                      onClick={() => setMuscleFilter(m)}
                      className={`px-4 py-2 rounded-full text-xs whitespace-nowrap ${muscleFilter === m ? 'bg-primary text-white' : 'bg-dark-800 text-gray-400 border border-dark-700'}`}
                    >
                      {m === 'All' ? 'All Muscles' : m}
                    </button>
                  ))}
                </div>

                <div className="grid md:grid-cols-2 lg:grid-cols-3 gap-4">
                  {filteredLibrary.map((w) => (
                    <div key={w.id} className="card p-4 border border-dark-700 hover:border-primary/40 transition">
                      <div className="flex items-center justify-between mb-2">
                        <p className="text-white font-semibold">{w.name}</p>
                        <span className={`text-[11px] px-2 py-1 rounded-full ${difficultyBadge(w.difficulty)}`}>{w.difficulty}</span>
                      </div>
                      <p className="text-xs text-gray-400 mb-3">{w.category}</p>
                      <div className="grid grid-cols-2 gap-2 text-xs mb-2">
                        <div className="rounded-lg bg-dark-800 p-2 text-center"><Target size={12} className="mx-auto mb-1 text-primary" />{w.muscle}</div>
                        <div className="rounded-lg bg-dark-800 p-2 text-center"><Activity size={12} className="mx-auto mb-1 text-primary" />{w.type}</div>
                      </div>
                      <div className="grid grid-cols-3 gap-2 text-xs">
                        <div className="rounded-lg bg-dark-800 p-2 text-center"><Calendar size={12} className="mx-auto mb-1 text-primary" />{w.duration}m</div>
                        <div className="rounded-lg bg-dark-800 p-2 text-center"><Flame size={12} className="mx-auto mb-1 text-primary" />{w.estimated_calories}</div>
                        <div className="rounded-lg bg-dark-800 p-2 text-center"><Dumbbell size={12} className="mx-auto mb-1 text-primary" />{w.equipment}</div>
                      </div>
                    </div>
                  ))}
                </div>
                {filteredLibrary.length === 0 && (
                  <div className="card p-8 text-center mt-4">
                    <p className="text-gray-300 font-semibold">No exercise cards match current filters.</p>
                    <p className="text-gray-500 text-sm mt-1">Try clearing search/muscle/difficulty filters.</p>
                  </div>
                )}
              </>
            )}
          </motion.div>
        )}
      </div>
    </div>
  );
}
