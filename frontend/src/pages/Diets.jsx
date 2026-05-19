import { useEffect, useState, useMemo } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import {
  Flame, Droplets, Beef, Wheat, Clock,
  ChevronDown, ChevronUp, Star, Info, Zap,
  Coffee, Sun, Moon, Dumbbell, RefreshCw,
  Target, UtensilsCrossed, Apple,
} from 'lucide-react';
import Navbar from '../components/Navbar';
import LoadingSpinner from '../components/LoadingSpinner';
import { getAllDiets, getRecommendedDiets } from '../services/api/dietAPI';

// ── Meal icons map ────────────────────────────────────────────────
const MEAL_ICONS = {
  breakfast:    { icon: Coffee,          label: 'Breakfast',    color: '#f59e0b' },
  mid_morning:  { icon: Apple,           label: 'Mid-Morning',  color: '#22c55e' },
  lunch:        { icon: Sun,             label: 'Lunch',        color: '#4f46e5' },
  pre_workout:  { icon: Zap,             label: 'Pre-Workout',  color: '#f59e0b' },
  post_workout: { icon: Dumbbell,        label: 'Post-Workout', color: '#4f46e5' },
  dinner:       { icon: Moon,            label: 'Dinner',       color: '#8b5cf6' },
  snack:        { icon: Apple,           label: 'Snack',        color: '#22c55e' },
};

// ── Normalize raw API diet object ─────────────────────────────────
function normalize(d) {
  let mealPlan = d.meal_plan_parsed || null;
  if (!mealPlan && d.meal_plan) {
    try { mealPlan = typeof d.meal_plan === 'object' ? d.meal_plan : JSON.parse(d.meal_plan); } catch (_) {}
  }
  return {
    ...d,
    id:          d.id          || d.diet_id,
    name:        d.name        || d.diet_name        || '',
    description: d.description || '',
    goal_type:   d.goal_type   || d.goal_name        || '',
    calories:    d.calories    || d.daily_calories   || 0,
    protein:     d.protein     || d.protein_grams    || 0,
    carbs:       d.carbs       || d.carbs_grams      || 0,
    fats:        d.fats        || d.fats_grams       || 0,
    hydration:   d.hydration   || d.hydration_liters || 0,
    meal_plan:   mealPlan,
  };
}

function getPlanKey(diet) {
  return [
    (diet?.id ?? '').toString().trim(),
    (diet?.name ?? '').toString().trim().toLowerCase(),
    Math.round(Number(diet?.calories ?? 0)),
    Math.round(Number(diet?.protein ?? 0)),
    Math.round(Number(diet?.carbs ?? 0)),
    Math.round(Number(diet?.fats ?? 0)),
  ].join('|');
}

// ── Macro progress bar ────────────────────────────────────────────
function MacroBar({ label, grams, pct, color }) {
  return (
    <div>
      <div className="flex justify-between mb-1">
        <span className="text-xs text-gray-400">{label}</span>
        <span className="text-xs font-bold" style={{ color }}>{Math.round(grams)}g</span>
      </div>
      <div className="w-full bg-dark-700 rounded-full h-1.5">
        <motion.div
          initial={{ width: 0 }}
          animate={{ width: `${Math.min(pct, 100)}%` }}
          transition={{ duration: 0.7, ease: 'easeOut' }}
          className="h-1.5 rounded-full"
          style={{ backgroundColor: color }}
        />
      </div>
    </div>
  );
}

// ── Diet Grid Card ────────────────────────────────────────────────
function DietCard({ diet, index, onSelect, isPrimary }) {
  const cal        = diet.calories || 1;
  const proteinPct = Math.round((diet.protein * 4 / cal) * 100);
  const carbsPct   = Math.round((diet.carbs   * 4 / cal) * 100);
  const fatsPct    = Math.round((diet.fats    * 9 / cal) * 100);

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ delay: index * 0.06 }}
      whileHover={{ y: -4, transition: { duration: 0.2 } }}
      onClick={() => onSelect(diet)}
      className={`relative cursor-pointer rounded-2xl p-5 border transition-all duration-200 ${
        isPrimary
          ? 'bg-gradient-to-br from-primary/20 via-dark-800 to-dark-800 border-primary/50'
          : 'bg-dark-800 border-dark-700 hover:border-primary/40'
      }`}
    >
      {isPrimary && (
        <div className="flex items-center gap-1.5 mb-3">
          <Star size={12} className="text-warning fill-warning" />
          <span className="text-xs font-bold text-warning uppercase tracking-wider">Your Plan</span>
        </div>
      )}

      {/* Header */}
      <div className="flex items-start justify-between mb-4">
        <div className="flex-1 min-w-0 pr-2">
          <h3 className="font-bold text-white mb-1 leading-tight">{diet.name}</h3>
          <p className="text-xs text-gray-400 line-clamp-2">{diet.description}</p>
        </div>
        {diet.goal_type && (
          <span className="flex-shrink-0 px-2 py-0.5 bg-primary/20 rounded-lg text-xs font-bold text-primary whitespace-nowrap">
            {diet.goal_type.split(' ').slice(0, 2).join(' ')}
          </span>
        )}
      </div>

      {/* Calorie + macros row */}
      <div className="grid grid-cols-4 gap-2 mb-4">
        <div className="flex flex-col items-center bg-dark-900 rounded-xl py-2">
          <Flame size={14} className="text-warning mb-0.5" />
          <p className="text-xs font-black text-white">{Math.round(diet.calories)}</p>
          <p className="text-[10px] text-gray-500">kcal</p>
        </div>
        {[
          { label: 'P', val: diet.protein, color: '#4f46e5' },
          { label: 'C', val: diet.carbs,   color: '#22c55e' },
          { label: 'F', val: diet.fats,    color: '#f59e0b' },
        ].map(({ label, val, color }) => (
          <div key={label} className="flex flex-col items-center bg-dark-900 rounded-xl py-2">
            <p className="text-xs font-black" style={{ color }}>{Math.round(val)}g</p>
            <p className="text-[10px] text-gray-500">{label}</p>
          </div>
        ))}
      </div>

      {/* Macro bars */}
      <div className="space-y-2 mb-4">
        <MacroBar label="Protein" grams={diet.protein} pct={proteinPct} color="#4f46e5" />
        <MacroBar label="Carbs"   grams={diet.carbs}   pct={carbsPct}   color="#22c55e" />
        <MacroBar label="Fats"    grams={diet.fats}    pct={fatsPct}    color="#f59e0b" />
      </div>

      {/* Footer */}
      <div className="flex items-center justify-between pt-3 border-t border-dark-700">
        {diet.hydration ? (
          <div className="flex items-center gap-1 text-cyan-400">
            <Droplets size={11} />
            <span className="text-[11px]">{diet.hydration}L water</span>
          </div>
        ) : <div />}
        {diet.meal_count && (
          <div className="flex items-center gap-1 text-gray-500">
            <UtensilsCrossed size={11} />
            <span className="text-[11px]">{diet.meal_count} meals</span>
          </div>
        )}
      </div>
    </motion.div>
  );
}

// ── Detail Modal ──────────────────────────────────────────────────
function DietModal({ diet, onClose }) {
  const [tab, setTab] = useState('overview');
  const [expandedMeal, setExpandedMeal] = useState(null);

  const cal        = diet.calories || 1;
  const proteinPct = Math.round((diet.protein * 4 / cal) * 100);
  const carbsPct   = Math.round((diet.carbs   * 4 / cal) * 100);
  const fatsPct    = Math.round((diet.fats    * 9 / cal) * 100);
  const meals      = diet.meal_plan ? Object.entries(diet.meal_plan).filter(([, v]) => v?.name) : [];
  const suggestionGoal = getBodyGoalSuggestion(diet);
  const suggestionNotes = GOAL_SUGGESTION_NOTES[suggestionGoal];
  const suggestionMeals = GOAL_SUGGESTION_MEALS[suggestionGoal] || [];

  return (
    <motion.div
      initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }}
      className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/70 backdrop-blur-sm"
      onClick={onClose}
    >
      <motion.div
        initial={{ scale: 0.94, opacity: 0 }} animate={{ scale: 1, opacity: 1 }}
        exit={{ scale: 0.94, opacity: 0 }}
        onClick={e => e.stopPropagation()}
        className="bg-dark-900 border border-dark-700 rounded-2xl w-full max-w-2xl max-h-[88vh] overflow-hidden flex flex-col"
      >
        {/* Header */}
        <div className="flex items-start justify-between p-6 border-b border-dark-700">
          <div>
            <h2 className="text-xl font-black text-white mb-1">{diet.name}</h2>
            <p className="text-sm text-gray-400">{diet.description}</p>
            {diet.goal_type && (
              <span className="inline-block mt-2 px-3 py-0.5 bg-primary/20 rounded-full text-xs font-bold text-primary">
                {diet.goal_type}
              </span>
            )}
          </div>
          <button onClick={onClose} className="ml-4 text-gray-500 hover:text-white text-xl leading-none">×</button>
        </div>

        {/* Tabs */}
        <div className="flex border-b border-dark-700 px-6">
          {['overview', 'meals', 'notes'].map(t => (
            <button
              key={t}
              onClick={() => setTab(t)}
              className={`py-3 px-4 text-sm font-bold capitalize border-b-2 -mb-px transition-colors ${
                tab === t ? 'border-primary text-primary' : 'border-transparent text-gray-400 hover:text-white'
              }`}
            >
              {t}
            </button>
          ))}
        </div>

        {/* Body */}
        <div className="flex-1 overflow-y-auto p-6">

          {/* ── Overview ── */}
          {tab === 'overview' && (
            <div className="space-y-5">
              <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
                {[
                  { label: 'Calories', value: `${Math.round(diet.calories)} kcal`, icon: Flame,    color: '#f59e0b' },
                  { label: 'Protein',  value: `${Math.round(diet.protein)}g`,      icon: Beef,     color: '#4f46e5' },
                  { label: 'Carbs',    value: `${Math.round(diet.carbs)}g`,        icon: Wheat,    color: '#22c55e' },
                  { label: 'Fats',     value: `${Math.round(diet.fats)}g`,         icon: Droplets, color: '#f59e0b' },
                ].map(({ label, value, icon: Icon, color }) => (
                  <div key={label} className="bg-dark-800 rounded-xl p-4 text-center">
                    <Icon size={20} style={{ color }} className="mx-auto mb-2" />
                    <p className="text-xs text-gray-400 mb-1">{label}</p>
                    <p className="font-bold text-white text-sm">{value}</p>
                  </div>
                ))}
              </div>

              <div className="space-y-3">
                <p className="text-xs font-bold text-gray-400 uppercase tracking-wide">Macro Split</p>
                <MacroBar label="Protein" grams={diet.protein} pct={proteinPct} color="#4f46e5" />
                <MacroBar label="Carbs"   grams={diet.carbs}   pct={carbsPct}   color="#22c55e" />
                <MacroBar label="Fats"    grams={diet.fats}    pct={fatsPct}    color="#f59e0b" />
              </div>

              <div className="grid grid-cols-2 gap-3">
                {diet.hydration > 0 && (
                  <div className="bg-dark-800 rounded-xl p-3 flex items-center gap-3">
                    <Droplets size={16} className="text-cyan-400" />
                    <div><p className="text-xs text-gray-400">Daily Water</p><p className="text-sm font-bold text-white">{diet.hydration}L</p></div>
                  </div>
                )}
                {diet.meal_count && (
                  <div className="bg-dark-800 rounded-xl p-3 flex items-center gap-3">
                    <UtensilsCrossed size={16} className="text-primary" />
                    <div><p className="text-xs text-gray-400">Meals/Day</p><p className="text-sm font-bold text-white">{diet.meal_count}</p></div>
                  </div>
                )}
              </div>

              {diet.meal_timing && (
                <div className="bg-dark-800 rounded-xl p-4 flex items-start gap-3">
                  <Clock size={15} className="text-primary mt-0.5" />
                  <div><p className="text-xs font-bold text-white mb-1">Meal Timing</p><p className="text-sm text-gray-400">{diet.meal_timing}</p></div>
                </div>
              )}
            </div>
          )}

          {/* ── Meals ── */}
          {tab === 'meals' && (
            <div className="space-y-3">
              {meals.length > 0 ? meals.map(([key, meal]) => {
                const meta = MEAL_ICONS[key] || { icon: UtensilsCrossed, label: key, color: '#9ca3af' };
                const Icon = meta.icon;
                const open = expandedMeal === key;
                return (
                  <div key={key} className="bg-dark-800 rounded-xl overflow-hidden border border-dark-700">
                    <button
                      className="w-full flex items-center justify-between p-4"
                      onClick={() => setExpandedMeal(open ? null : key)}
                    >
                      <div className="flex items-center gap-3">
                        <div className="w-9 h-9 rounded-xl bg-dark-700 flex items-center justify-center">
                          <Icon size={16} style={{ color: meta.color }} />
                        </div>
                        <div className="text-left">
                          <p className="text-sm font-bold text-white">{meta.label}</p>
                          <p className="text-xs text-gray-500">{meal.time}</p>
                        </div>
                      </div>
                      <div className="flex items-center gap-3">
                        <span className="text-sm font-bold text-warning">{meal.calories} kcal</span>
                        {open ? <ChevronUp size={14} className="text-gray-500" /> : <ChevronDown size={14} className="text-gray-500" />}
                      </div>
                    </button>
                    <AnimatePresence>
                      {open && (
                        <motion.div
                          initial={{ height: 0 }} animate={{ height: 'auto' }} exit={{ height: 0 }}
                          transition={{ duration: 0.22 }}
                          className="overflow-hidden border-t border-dark-700"
                        >
                          <div className="p-4">
                            <p className="font-bold text-white mb-1">{meal.name}</p>
                            <p className="text-sm text-gray-400 mb-3">{meal.meal}</p>
                            <div className="grid grid-cols-3 gap-2 text-center">
                              {[
                                { label: 'Protein', val: meal.protein, color: '#4f46e5' },
                                { label: 'Carbs',   val: meal.carbs,   color: '#22c55e' },
                                { label: 'Fats',    val: meal.fats,    color: '#f59e0b' },
                              ].map(({ label, val, color }) => (
                                <div key={label} className="bg-dark-700 rounded-lg py-2">
                                  <p className="text-xs text-gray-400">{label}</p>
                                  <p className="text-sm font-bold" style={{ color }}>{val}g</p>
                                </div>
                              ))}
                            </div>
                          </div>
                        </motion.div>
                      )}
                    </AnimatePresence>
                  </div>
                );
              }) : (
                <div className="text-center py-12">
                  <UtensilsCrossed size={36} className="mx-auto mb-3 text-gray-600" />
                  <p className="text-sm text-gray-500">No meal plan data for this plan.</p>
                  <p className="text-xs text-primary mt-3 font-bold">{suggestionGoal} meal suggestions</p>
                  <div className="mt-3 space-y-1">
                    {suggestionMeals.map(item => (
                      <p key={item} className="text-xs text-gray-400">{item}</p>
                    ))}
                  </div>
                </div>
              )}
            </div>
          )}

          {/* ── Notes ── */}
          {tab === 'notes' && (
            <div className="space-y-4">
              {diet.nutrition_notes && (
                <div className="bg-primary/10 border border-primary/20 rounded-xl p-4">
                  <p className="text-xs font-bold text-primary uppercase mb-2">Nutrition Notes</p>
                  <p className="text-sm text-gray-300 leading-relaxed">{diet.nutrition_notes}</p>
                </div>
              )}
              {diet.recommended_schedule && (
                <div className="bg-dark-800 rounded-xl p-4">
                  <p className="text-xs font-bold text-warning uppercase mb-2">Recommended Schedule</p>
                  <p className="text-sm text-gray-300 leading-relaxed">{diet.recommended_schedule}</p>
                </div>
              )}
              {!diet.nutrition_notes && !diet.recommended_schedule && (
                <div className="text-center py-12">
                  <Info size={36} className="mx-auto mb-3 text-gray-600" />
                  <p className="text-sm text-gray-500">No additional notes for this plan.</p>
                </div>
              )}
              <div className="bg-dark-800 rounded-xl p-4 border border-dark-700">
                <p className="text-xs font-bold text-primary uppercase mb-2">{suggestionGoal} suggestion</p>
                <p className="text-sm text-gray-300 leading-relaxed">{suggestionNotes}</p>
              </div>
            </div>
          )}
        </div>
      </motion.div>
    </motion.div>
  );
}

// ── Goal section header ───────────────────────────────────────────
function getBodyGoalSuggestion(diet) {
  const text = `${diet?.name || ''} ${diet?.description || ''} ${diet?.goal_type || ''}`.toLowerCase();
  if (text.includes('bulk') || text.includes('surplus')) return 'Bulk Muscle';
  if (text.includes('cut') || text.includes('loss') || text.includes('deficit') || text.includes('slim')) return 'Slim & Toned';
  if (text.includes('aesthetic') || text.includes('athletic') || text.includes('recomp')) return 'Aesthetic Build';
  return 'Lean Muscle';
}

const GOAL_SUGGESTION_NOTES = {
  'Lean Muscle': 'Focus on clean protein at each meal, progressive carb timing around workouts, and steady weekly weight gain.',
  'Bulk Muscle': 'Use a calorie surplus with high protein and dense carbs; keep fats moderate and monitor body-fat changes weekly.',
  'Slim & Toned': 'Maintain a controlled calorie deficit, prioritize satiety foods, and keep protein high to preserve lean mass.',
  'Aesthetic Build': 'Balance muscle-building and fat-control with nutrient timing, consistent hydration, and recovery-focused sleep.',
};

const GOAL_SUGGESTION_MEALS = {
  'Lean Muscle': ['Egg whites + oats', 'Chicken rice bowl', 'Greek yogurt + berries', 'Salmon + quinoa'],
  'Bulk Muscle': ['Peanut-butter banana shake', 'Chicken pasta + olive oil', 'Trail mix + yogurt', 'Steak + potatoes'],
  'Slim & Toned': ['Veggie omelet + fruit', 'Grilled fish + salad', 'Cottage cheese + nuts', 'Lean chicken + greens'],
  'Aesthetic Build': ['Protein oats + berries', 'Turkey rice + veggies', 'Whey + fruit + nuts', 'Lean beef + sweet potato'],
};

// ── Main Page ─────────────────────────────────────────────────────
const Diets = () => {
  const [diets,       setDiets]       = useState([]);
  const [primaryId,   setPrimaryId]   = useState(null);
  const [macros,      setMacros]      = useState(null);
  const [loading,     setLoading]     = useState(true);
  const [refreshing,  setRefreshing]  = useState(false);
  const [selected,    setSelected]    = useState(null);
  const [error,       setError]       = useState(null);

  const load = async (isRefresh = false) => {
    isRefresh ? setRefreshing(true) : setLoading(true);
    setError(null);
    try {
      const [recRes, allRes] = await Promise.allSettled([
        getRecommendedDiets(),
        getAllDiets(1, 100),
      ]);

      const seen = new Set();
      const merged = [];

      // Recommended first (to preserve primary)
      if (recRes.status === 'fulfilled') {
        const raw  = recRes.value?.data;
        const data = raw?.data || raw || [];
        setMacros(raw?.macro_targets || null);
        (Array.isArray(data) ? data : []).forEach(d => {
          const n = normalize(d);
          const key = getPlanKey(n);
          if (!seen.has(key)) { seen.add(key); merged.push(n); }
          if (d.is_primary) setPrimaryId(n.id);
        });
      }

      // All diets
      if (allRes.status === 'fulfilled') {
        const raw  = allRes.value?.data;
        const data = raw?.data || raw || [];
        (Array.isArray(data) ? data : []).forEach(d => {
          const n = normalize(d);
          const key = getPlanKey(n);
          if (!seen.has(key)) { seen.add(key); merged.push(n); }
        });
      }

      setDiets(merged);
    } catch (e) {
      setError('Could not load diet plans.');
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  };

  useEffect(() => { load(); }, []);

  const topThreePlans = useMemo(() => {
    const unique = [];
    const seen = new Set();
    for (const diet of diets) {
      const key = getPlanKey(diet);
      if (!seen.has(key)) {
        seen.add(key);
        unique.push(diet);
      }
      if (unique.length === 3) break;
    }
    return unique;
  }, [diets]);

  if (loading) {
    return (
      <div className="min-h-screen bg-dark-900">
        <Navbar />
        <div className="flex items-center justify-center min-h-[60vh]">
          <div className="text-center">
            <LoadingSpinner />
            <p className="text-gray-400 mt-4 text-sm">Loading nutrition plans…</p>
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-dark-900">
      <Navbar />

      <div className="max-w-7xl mx-auto px-4 py-8">

        {/* Header */}
        <div className="flex items-center justify-between mb-8">
          <div>
            <h1 className="text-3xl font-black text-white mb-1">
              Nutrition <span className="text-primary">Plans</span>
            </h1>
            <p className="text-gray-400 text-sm">Personalized diet plans for every goal.</p>
          </div>
          <button
            onClick={() => load(true)}
            disabled={refreshing}
            className="flex items-center gap-2 px-4 py-2 bg-dark-800 border border-dark-700 rounded-xl text-sm text-gray-300 hover:border-primary/40 transition-all disabled:opacity-50"
          >
            <RefreshCw size={14} className={refreshing ? 'animate-spin' : ''} />
            Refresh
          </button>
        </div>

        {error && (
          <div className="mb-6 p-4 bg-red-500/10 border border-red-500/20 rounded-xl text-sm text-red-400">{error}</div>
        )}

        {/* Macro targets banner */}
        {macros && (
          <motion.div
            initial={{ opacity: 0, y: -8 }} animate={{ opacity: 1, y: 0 }}
            className="bg-gradient-to-r from-primary/20 to-success/10 border border-primary/20 rounded-2xl p-5 mb-8"
          >
            <div className="flex items-center gap-2 mb-3">
              <Target size={15} className="text-primary" />
              <span className="text-sm font-bold text-white">Your Personalized Macro Targets</span>
            </div>
            <div className="grid grid-cols-2 md:grid-cols-5 gap-3">
              {[
                { label: 'Calories',  value: `${macros.daily_calories} kcal`,              color: '#f59e0b' },
                { label: 'Protein',   value: `${Math.round(macros.protein_grams)}g`,        color: '#4f46e5' },
                { label: 'Carbs',     value: `${Math.round(macros.carbs_grams)}g`,          color: '#22c55e' },
                { label: 'Fats',      value: `${Math.round(macros.fats_grams)}g`,           color: '#f59e0b' },
                { label: 'Water',     value: `${macros.hydration_liters}L`,                 color: '#06b6d4' },
              ].map(({ label, value, color }) => (
                <div key={label} className="bg-dark-900/60 rounded-xl p-3 text-center">
                  <p className="text-[10px] text-gray-400 mb-1">{label}</p>
                  <p className="text-sm font-black" style={{ color }}>{value}</p>
                </div>
              ))}
            </div>
          </motion.div>
        )}

        {topThreePlans.length > 0 ? (
          <>
            <p className="text-sm text-gray-400 mb-4">
              Showing <span className="text-white font-bold">{topThreePlans.length}</span> plans
            </p>
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
              {topThreePlans.map((diet, index) => (
                <DietCard
                  key={diet.id || `${diet.name}-${index}`}
                  diet={diet}
                  index={index}
                  onSelect={setSelected}
                  isPrimary={diet.id === primaryId}
                />
              ))}
            </div>
          </>
        ) : (
          <div className="text-center py-20">
            <UtensilsCrossed size={48} className="mx-auto mb-4 text-gray-600" />
            <h3 className="text-xl font-bold text-gray-400 mb-2">No diet plans found</h3>
            <p className="text-gray-500 text-sm">Run CLUTCH_DIET_DATABASE.sql to populate plans.</p>
          </div>
        )}
      </div>

      <AnimatePresence>
        {selected && <DietModal diet={selected} onClose={() => setSelected(null)} />}
      </AnimatePresence>
    </div>
  );
};

export default Diets;
