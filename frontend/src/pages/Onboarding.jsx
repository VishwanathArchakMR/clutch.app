import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { motion, AnimatePresence } from 'framer-motion';
import {
  Target, Activity, Dumbbell, TrendingUp, Heart,
  ChevronRight, ChevronLeft, CheckCircle, Clock, Calendar,
  AlertCircle, Utensils
} from 'lucide-react';
import { completeOnboarding } from '../services/api/userAPI';
import LoadingSpinner from '../components/LoadingSpinner';

const STEPS = [
  { id: 1, label: 'Goal',       icon: Target    },
  { id: 2, label: 'Health',     icon: Heart     },
  { id: 3, label: 'Schedule',   icon: Calendar  },
  { id: 4, label: 'Equipment',  icon: Dumbbell  },
  { id: 5, label: 'Diet',       icon: Utensils  },
];

const OptionCard = ({ selected, onClick, children, highlight }) => (
  <button
    type="button"
    onClick={onClick}
    className={`w-full text-left p-4 rounded-xl border-2 transition-all duration-200 ${
      selected
        ? 'border-primary bg-primary/10 shadow-lg shadow-primary/10'
        : 'border-dark-700 hover:border-dark-500 bg-dark-800/50'
    }`}
  >
    {children}
  </button>
);

export default function Onboarding() {
  const navigate = useNavigate();
  const [loading,      setLoading]      = useState(false);
  const [currentStep,  setCurrentStep]  = useState(1);
  const [error,        setError]        = useState('');

  const [formData, setFormData] = useState({
    // Step 1 – Goal
    fitness_goal:          '',
    target_transformation: '',
    timeline_weeks:        '12',
    // Step 2 – Health
    experience_level:      '',
    physical_condition:    '',
    medical_limitations:   '',
    // Step 3 – Schedule
    workouts_per_week:     '',
    available_time_mins:   '',
    // Step 4 – Equipment
    equipment_access:      '',
    // Step 5 – Diet
    diet_type:             '',
    intensity_pref:        '',
    food_allergies:        '',
  });

  const set = (field, value) => setFormData(prev => ({ ...prev, [field]: value }));

  // per-step required fields (empty string = not required)
  const stepRequired = {
    1: ['fitness_goal'],
    2: ['experience_level', 'physical_condition'],
    3: ['workouts_per_week', 'available_time_mins'],
    4: ['equipment_access'],
    5: ['diet_type'],
  };

  const stepValid = (step) =>
    stepRequired[step].every(f => formData[f] !== '');

  const handleNext = () => {
    if (!stepValid(currentStep)) {
      setError('Please complete the required selections before continuing.');
      return;
    }
    setError('');
    setCurrentStep(s => s + 1);
  };

  const handleBack = () => {
    setError('');
    setCurrentStep(s => s - 1);
  };

  const handleSubmit = async () => {
    if (!stepValid(currentStep)) {
      setError('Please complete all required selections.');
      return;
    }
    try {
      setLoading(true);
      setError('');
      await completeOnboarding(formData);
      navigate('/dashboard?setup=completed');
    } catch (err) {
      setError(err?.response?.data?.message || 'Something went wrong. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  if (loading) return <LoadingSpinner />;

  return (
    <div className="min-h-screen bg-gradient-to-br from-dark-900 via-purple-900/30 to-dark-900 flex items-center justify-center p-4">
      <div className="w-full max-w-2xl">

        {/* ── Step indicators ─────────────────────────────── */}
        <div className="mb-8">
          <div className="flex justify-between mb-4">
            {STEPS.map(({ id, label, icon: Icon }) => (
              <div key={id} className="flex flex-col items-center flex-1">
                <div className={`w-10 h-10 rounded-full flex items-center justify-center font-bold mb-2 transition-all duration-300 ${
                  id < currentStep  ? 'bg-success text-white'
                  : id === currentStep ? 'bg-primary text-white shadow-lg shadow-primary/40'
                  : 'bg-dark-800 text-gray-500'
                }`}>
                  {id < currentStep ? <CheckCircle size={20} /> : <Icon size={18} />}
                </div>
                <p className={`text-xs transition-colors ${id === currentStep ? 'text-primary font-bold' : 'text-gray-500'}`}>
                  {label}
                </p>
              </div>
            ))}
          </div>
          <div className="h-1.5 bg-dark-800 rounded-full overflow-hidden">
            <motion.div
              initial={false}
              animate={{ width: `${((currentStep - 1) / (STEPS.length - 1)) * 100}%` }}
              transition={{ duration: 0.4, ease: 'easeInOut' }}
              className="h-full bg-gradient-to-r from-primary to-secondary"
            />
          </div>
        </div>

        {/* ── Error banner ─────────────────────────────────── */}
        {error && (
          <motion.div
            initial={{ opacity: 0, y: -8 }}
            animate={{ opacity: 1, y: 0 }}
            className="mb-4 p-3 bg-red-900/30 border border-red-500/50 rounded-lg flex items-center gap-2 text-red-400 text-sm"
          >
            <AlertCircle size={16} /> {error}
          </motion.div>
        )}

        {/* ── Step card ────────────────────────────────────── */}
        <AnimatePresence mode="wait">
          <motion.div
            key={currentStep}
            initial={{ opacity: 0, x: 30 }}
            animate={{ opacity: 1, x: 0 }}
            exit={{ opacity: 0, x: -30 }}
            transition={{ duration: 0.25 }}
            className="card p-8 mb-6"
          >

            {/* ─── STEP 1: Fitness Goal ──────────────────── */}
            {currentStep === 1 && (
              <div>
                <h2 className="text-2xl font-bold text-white mb-1 flex items-center gap-3">
                  <Target className="text-primary" /> What's Your Primary Goal?
                </h2>
                <p className="text-gray-400 text-sm mb-6">This drives every workout and diet recommendation you'll receive.</p>

                <div className="space-y-3 mb-6">
                  {[
                    { value: 'weight_loss',  label: '🔥 Weight Loss',    desc: 'Burn fat, reduce BMI, calorie deficit' },
                    { value: 'muscle_gain',  label: '💪 Muscle Gain',    desc: 'Build lean mass, hypertrophy training' },
                    { value: 'strength',     label: '🏋️ Strength',        desc: 'Lift heavier, powerbuilding focus' },
                    { value: 'endurance',    label: '🏃 Endurance',       desc: 'Stamina, cardio, athletic performance' },
                    { value: 'flexibility',  label: '🧘 Flexibility',     desc: 'Mobility, yoga, injury prevention' },
                    { value: 'maintenance',  label: '⚖️ Stay Fit',         desc: 'Maintain weight, balanced lifestyle' },
                  ].map(g => (
                    <OptionCard key={g.value} selected={formData.fitness_goal === g.value} onClick={() => set('fitness_goal', g.value)}>
                      <p className="font-bold text-white text-sm">{g.label}</p>
                      <p className="text-xs text-gray-400 mt-0.5">{g.desc}</p>
                    </OptionCard>
                  ))}
                </div>

                <div className="grid grid-cols-2 gap-4 mb-4">
                  <div>
                    <label className="text-xs font-bold text-gray-300 mb-2 block">Target Transformation</label>
                    <select
                      value={formData.target_transformation}
                      onChange={e => set('target_transformation', e.target.value)}
                      className="w-full px-3 py-2 bg-dark-800 border border-dark-700 rounded-lg text-white text-sm"
                    >
                      <option value="">Select (optional)</option>
                      <option value="Lean & Toned">Lean & Toned</option>
                      <option value="Athletic Build">Athletic Build</option>
                      <option value="Muscular & Bulky">Muscular & Bulky</option>
                      <option value="Slim Down">Slim Down</option>
                      <option value="Overall Health">Overall Health</option>
                    </select>
                  </div>
                  <div>
                    <label className="text-xs font-bold text-gray-300 mb-2 block flex items-center gap-1">
                      <Clock size={12} /> Goal Timeline
                    </label>
                    <select
                      value={formData.timeline_weeks}
                      onChange={e => set('timeline_weeks', e.target.value)}
                      className="w-full px-3 py-2 bg-dark-800 border border-dark-700 rounded-lg text-white text-sm"
                    >
                      <option value="4">4 weeks (Quick start)</option>
                      <option value="8">8 weeks (Standard)</option>
                      <option value="12">12 weeks (Recommended)</option>
                      <option value="16">16 weeks (Intensive)</option>
                      <option value="24">24 weeks (Transformation)</option>
                    </select>
                  </div>
                </div>
              </div>
            )}

            {/* ─── STEP 2: Health & Experience ──────────── */}
            {currentStep === 2 && (
              <div>
                <h2 className="text-2xl font-bold text-white mb-1 flex items-center gap-3">
                  <Heart className="text-primary" /> Your Health Status
                </h2>
                <p className="text-gray-400 text-sm mb-6">Helps us select safe, appropriate workouts for your body.</p>

                <div className="mb-5">
                  <p className="text-sm font-bold text-gray-300 mb-3">Experience Level <span className="text-red-400">*</span></p>
                  <div className="space-y-2">
                    {[
                      { value: 'Beginner',     label: '🌱 Beginner',     desc: 'New to fitness, less than 6 months' },
                      { value: 'Intermediate', label: '⚡ Intermediate',  desc: '6 months – 2 years consistent training' },
                      { value: 'Advanced',     label: '🔥 Advanced',      desc: '2+ years, familiar with most exercises' },
                      { value: 'Expert',       label: '🏆 Expert',        desc: 'Competitive athlete or professional' },
                    ].map(l => (
                      <OptionCard key={l.value} selected={formData.experience_level === l.value} onClick={() => set('experience_level', l.value)}>
                        <p className="font-bold text-white text-sm">{l.label}</p>
                        <p className="text-xs text-gray-400 mt-0.5">{l.desc}</p>
                      </OptionCard>
                    ))}
                  </div>
                </div>

                <div className="mb-5">
                  <p className="text-sm font-bold text-gray-300 mb-3">Current Physical Condition <span className="text-red-400">*</span></p>
                  <div className="grid grid-cols-2 gap-2">
                    {[
                      { value: 'Excellent', label: '💪 Excellent', desc: 'No limitations' },
                      { value: 'Good',      label: '✅ Good',      desc: 'Minor aches' },
                      { value: 'Fair',      label: '⚠️ Fair',       desc: 'Some restrictions' },
                      { value: 'Poor',      label: '🩺 Poor',      desc: 'Significant limits' },
                      { value: 'Recovering',label: '🔄 Recovering', desc: 'Injury / surgery' },
                    ].map(c => (
                      <OptionCard key={c.value} selected={formData.physical_condition === c.value} onClick={() => set('physical_condition', c.value)}>
                        <p className="font-bold text-white text-xs">{c.label}</p>
                        <p className="text-xs text-gray-400">{c.desc}</p>
                      </OptionCard>
                    ))}
                  </div>
                </div>

                <div>
                  <label className="text-sm font-bold text-gray-300 mb-2 block">
                    Medical Limitations / Injuries <span className="text-gray-500 font-normal">(optional)</span>
                  </label>
                  <textarea
                    rows={2}
                    value={formData.medical_limitations}
                    onChange={e => set('medical_limitations', e.target.value)}
                    placeholder="e.g. Knee injury, lower back pain, avoid overhead pressing..."
                    className="w-full px-3 py-2 bg-dark-800 border border-dark-700 rounded-lg text-white text-sm resize-none placeholder-gray-600"
                  />
                </div>
              </div>
            )}

            {/* ─── STEP 3: Schedule ─────────────────────── */}
            {currentStep === 3 && (
              <div>
                <h2 className="text-2xl font-bold text-white mb-1 flex items-center gap-3">
                  <Calendar className="text-primary" /> Your Weekly Schedule
                </h2>
                <p className="text-gray-400 text-sm mb-6">We'll build a plan that fits your actual lifestyle.</p>

                <div className="mb-6">
                  <p className="text-sm font-bold text-gray-300 mb-3">Days Per Week <span className="text-red-400">*</span></p>
                  <div className="grid grid-cols-5 gap-2">
                    {[2,3,4,5,6].map(d => (
                      <button
                        key={d}
                        type="button"
                        onClick={() => set('workouts_per_week', String(d))}
                        className={`py-4 rounded-xl border-2 font-bold text-lg transition-all ${
                          formData.workouts_per_week === String(d)
                            ? 'border-primary bg-primary/10 text-primary'
                            : 'border-dark-700 text-white hover:border-dark-500'
                        }`}
                      >
                        {d}
                        <p className="text-xs font-normal text-gray-400 mt-0.5">days</p>
                      </button>
                    ))}
                  </div>
                </div>

                <div className="mb-6">
                  <p className="text-sm font-bold text-gray-300 mb-3">Session Length <span className="text-red-400">*</span></p>
                  <div className="grid grid-cols-2 gap-3">
                    {[
                      { value: '20', label: '20 min',  desc: 'Quick & efficient' },
                      { value: '30', label: '30 min',  desc: 'Short sessions' },
                      { value: '45', label: '45 min',  desc: 'Standard (Recommended)' },
                      { value: '60', label: '60 min',  desc: 'Full workout' },
                      { value: '75', label: '75 min',  desc: 'Extended session' },
                      { value: '90', label: '90 min',  desc: 'Serious training' },
                    ].map(t => (
                      <OptionCard key={t.value} selected={formData.available_time_mins === t.value} onClick={() => set('available_time_mins', t.value)}>
                        <p className="font-bold text-white text-sm">{t.label}</p>
                        <p className="text-xs text-gray-400">{t.desc}</p>
                      </OptionCard>
                    ))}
                  </div>
                </div>
              </div>
            )}

            {/* ─── STEP 4: Equipment ────────────────────── */}
            {currentStep === 4 && (
              <div>
                <h2 className="text-2xl font-bold text-white mb-1 flex items-center gap-3">
                  <Dumbbell className="text-primary" /> Equipment Access
                </h2>
                <p className="text-gray-400 text-sm mb-6">We only recommend exercises you can actually do.</p>

                <div className="space-y-3">
                  {[
                    { value: 'Full Gym',   label: '🏋️ Full Gym',         desc: 'Access to barbells, machines, cables, free weights' },
                    { value: 'Home Gym',   label: '🏠 Home Gym',          desc: 'Dumbbells, bench, pull-up bar, resistance bands' },
                    { value: 'Bodyweight', label: '🤸 Bodyweight Only',   desc: 'No equipment – parks, home floor, bodyweight only' },
                    { value: 'Mixed',      label: '🔀 Mixed Access',       desc: 'Combination – gym some days, home others' },
                    { value: 'Outdoor',    label: '🌿 Outdoor / Park',    desc: 'Running tracks, outdoor fitness stations' },
                  ].map(e => (
                    <OptionCard key={e.value} selected={formData.equipment_access === e.value} onClick={() => set('equipment_access', e.value)}>
                      <p className="font-bold text-white text-sm">{e.label}</p>
                      <p className="text-xs text-gray-400 mt-0.5">{e.desc}</p>
                    </OptionCard>
                  ))}
                </div>
              </div>
            )}

            {/* ─── STEP 5: Diet & Intensity ─────────────── */}
            {currentStep === 5 && (
              <div>
                <h2 className="text-2xl font-bold text-white mb-1 flex items-center gap-3">
                  <Utensils className="text-primary" /> Diet & Training Style
                </h2>
                <p className="text-gray-400 text-sm mb-6">Personalizes your nutrition plan and training intensity.</p>

                <div className="mb-5">
                  <p className="text-sm font-bold text-gray-300 mb-3">Diet Type <span className="text-red-400">*</span></p>
                  <div className="grid grid-cols-2 gap-2">
                    {[
                      { value: 'Omnivore',    label: '🍗 Omnivore',     desc: 'Eats everything' },
                      { value: 'Vegetarian',  label: '🥦 Vegetarian',   desc: 'No meat' },
                      { value: 'Vegan',       label: '🌱 Vegan',        desc: 'Plant-based only' },
                      { value: 'Pescatarian', label: '🐟 Pescatarian',  desc: 'Seafood + plants' },
                      { value: 'Keto',        label: '🥑 Keto',         desc: 'Low carb, high fat' },
                      { value: 'Paleo',       label: '🥩 Paleo',        desc: 'Whole foods only' },
                    ].map(d => (
                      <OptionCard key={d.value} selected={formData.diet_type === d.value} onClick={() => set('diet_type', d.value)}>
                        <p className="font-bold text-white text-xs">{d.label}</p>
                        <p className="text-xs text-gray-400">{d.desc}</p>
                      </OptionCard>
                    ))}
                  </div>
                </div>

                <div className="mb-5">
                  <p className="text-sm font-bold text-gray-300 mb-3">Training Intensity Preference</p>
                  <div className="grid grid-cols-2 gap-2">
                    {[
                      { value: 'Low',       label: '🌀 Low',        desc: 'Light, recovery-focused' },
                      { value: 'Moderate',  label: '⚡ Moderate',   desc: 'Balanced challenge' },
                      { value: 'High',      label: '🔥 High',       desc: 'Hard, push limits' },
                      { value: 'Very High', label: '💥 Very High',  desc: 'Elite, maximum effort' },
                    ].map(i => (
                      <OptionCard key={i.value} selected={formData.intensity_pref === i.value} onClick={() => set('intensity_pref', i.value)}>
                        <p className="font-bold text-white text-xs">{i.label}</p>
                        <p className="text-xs text-gray-400">{i.desc}</p>
                      </OptionCard>
                    ))}
                  </div>
                </div>

                <div>
                  <label className="text-sm font-bold text-gray-300 mb-2 block">
                    Food Allergies / Intolerances <span className="text-gray-500 font-normal">(optional)</span>
                  </label>
                  <input
                    type="text"
                    value={formData.food_allergies}
                    onChange={e => set('food_allergies', e.target.value)}
                    placeholder="e.g. Lactose, Gluten, Nuts..."
                    className="w-full px-3 py-2 bg-dark-800 border border-dark-700 rounded-lg text-white text-sm placeholder-gray-600"
                  />
                </div>
              </div>
            )}

          </motion.div>
        </AnimatePresence>

        {/* ── Navigation buttons ───────────────────────────── */}
        <div className="flex gap-3">
          <button
            onClick={handleBack}
            disabled={currentStep === 1}
            className="flex items-center gap-2 px-5 py-3 bg-dark-800 hover:bg-dark-700 disabled:opacity-30 disabled:cursor-not-allowed text-white font-bold rounded-xl transition-all"
          >
            <ChevronLeft size={18} /> Back
          </button>

          <div className="flex-1" />

          {currentStep < STEPS.length ? (
            <button
              onClick={handleNext}
              className="flex items-center gap-2 px-6 py-3 bg-primary hover:bg-primary/90 text-white font-bold rounded-xl transition-all shadow-lg shadow-primary/20"
            >
              Next <ChevronRight size={18} />
            </button>
          ) : (
            <button
              onClick={handleSubmit}
              className="flex items-center gap-2 px-8 py-3 bg-gradient-to-r from-primary to-secondary text-white font-bold rounded-xl transition-all shadow-lg shadow-primary/30"
            >
              <CheckCircle size={18} /> Complete Setup
            </button>
          )}
        </div>

        {/* ── Skip option ──────────────────────────────────── */}
        <p className="text-center mt-4 text-xs text-gray-500">
          You can always update these details from your{' '}
          <a href="/profile" className="text-primary hover:underline">profile</a> later.
        </p>

      </div>
    </div>
  );
}
