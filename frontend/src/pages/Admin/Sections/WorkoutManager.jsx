import React, { useEffect, useMemo, useState, useRef } from 'react';
import {
  Activity, Upload, Save, X, Search, Plus, Trash2,
  ChevronDown, ChevronUp, Video, Image, Edit2, Eye,
  Dumbbell, Clock, Flame, Target, BarChart2, RefreshCw
} from 'lucide-react';
import { motion, AnimatePresence } from 'framer-motion';
import {
  getAllWorkouts,
  getAllExercises,
  getWorkoutById,
  createWorkout,
  updateWorkout,
  deleteWorkout,
  uploadWorkoutVideo
} from '../../../services/api/adminAPI';

// ─── Constants ──────────────────────────────────────────────────
const DIFFICULTIES = ['Beginner', 'Intermediate', 'Advanced', 'Expert'];
const CATEGORIES = [
  'Full Body', 'Push/Pull/Legs', 'Upper/Lower', 'HIIT', 'Strength',
  'Endurance', 'Mobility', 'Home Workout', 'Bodyweight', 'Functional',
  'Athletic', 'Beginner', 'Muscle Building', 'Weight Loss',
];
const GOALS = [
  { label: 'Weight Loss', value: 'weight_loss' },
  { label: 'Muscle Gain', value: 'muscle_gain' },
  { label: 'Strength',    value: 'strength'    },
  { label: 'Endurance',   value: 'endurance'   },
  { label: 'Flexibility', value: 'flexibility' },
  { label: 'Stay Fit',    value: 'stay_fit'    },
];
const FREQ_OPTIONS = ['3x/week','4x/week','5x/week','6x/week','2x/week','Daily','Every other day'];

const BLANK_FORM = {
  name: '', description: '', duration: 45, difficulty: 'Intermediate',
  estimated_calories: 350, goal_id: '', category: 'Full Body',
  target_goal: 'General Fitness', fitness_level: 'Beginner',
  workout_schedule: '', progression_structure: '', recommended_frequency: '3x/week',
  thumbnail_url: '', exercises: []
};

// ─── Pill badge ────────────────────────────────────────────────
const Badge = ({ color, children }) => (
  <span className={`text-xs px-2 py-0.5 rounded-full font-medium ${color}`}>{children}</span>
);

const diffColor = (d) => ({
  Beginner:     'bg-green-900/60 text-green-300',
  Intermediate: 'bg-blue-900/60 text-blue-300',
  Advanced:     'bg-orange-900/60 text-orange-300',
  Expert:       'bg-red-900/60 text-red-300',
}[d] || 'bg-gray-700 text-gray-300');

// ─── Field component ───────────────────────────────────────────
const Field = ({ label, children }) => (
  <div>
    <label className="block text-xs font-semibold text-gray-400 mb-1">{label}</label>
    {children}
  </div>
);

const Input = (props) => (
  <input {...props} className={`w-full px-3 py-2 rounded-lg bg-gray-800 border border-gray-700 text-white text-sm focus:border-purple-500 focus:outline-none ${props.className || ''}`} />
);

const Textarea = (props) => (
  <textarea {...props} className={`w-full px-3 py-2 rounded-lg bg-gray-800 border border-gray-700 text-white text-sm focus:border-purple-500 focus:outline-none resize-none ${props.className || ''}`} />
);

const Select = ({ value, onChange, options, placeholder }) => (
  <select
    value={value}
    onChange={onChange}
    className="w-full px-3 py-2 rounded-lg bg-gray-800 border border-gray-700 text-white text-sm focus:border-purple-500 focus:outline-none"
  >
    {placeholder && <option value="">{placeholder}</option>}
    {options.map((o) =>
      typeof o === 'string'
        ? <option key={o} value={o}>{o}</option>
        : <option key={o.value} value={o.value}>{o.label}</option>
    )}
  </select>
);

// ─── Video Preview ──────────────────────────────────────────────
const VideoPreview = ({ url }) => {
  if (!url) return null;
  const isYT = /youtube\.com|youtu\.be/.test(url);
  const isCloud = /cloudinary\.com/.test(url);
  if (isYT) {
    const id = url.match(/(?:v=|youtu\.be\/)([^&?/]+)/)?.[1];
    return <iframe src={`https://www.youtube.com/embed/${id}`} className="w-full h-36 rounded" allowFullScreen />;
  }
  if (isCloud || url.endsWith('.mp4') || url.endsWith('.webm')) {
    return <video src={url} controls className="w-full h-36 rounded object-cover" />;
  }
  return <img src={url} alt="thumbnail" className="w-full h-36 object-cover rounded" />;
};

// ─── Workout Card ───────────────────────────────────────────────
const WorkoutCard = ({ workout, onEdit, onDelete }) => (
  <motion.div
    layout
    initial={{ opacity: 0, y: 12 }}
    animate={{ opacity: 1, y: 0 }}
    exit={{ opacity: 0, scale: 0.96 }}
    className="bg-gray-800/80 border border-gray-700 hover:border-purple-500/50 rounded-xl p-4 transition-all"
  >
    <div className="flex items-start justify-between gap-2 mb-3">
      <div className="flex-1 min-w-0">
        <p className="font-bold text-white text-sm truncate">{workout.name}</p>
        <p className="text-xs text-gray-500 truncate mt-0.5">{workout.category || 'Uncategorized'}</p>
      </div>
      <div className="flex gap-1 shrink-0">
        <button
          onClick={() => onEdit(workout)}
          className="p-1.5 rounded-lg bg-indigo-900/50 text-indigo-300 hover:bg-indigo-800 transition"
          title="Edit"
        >
          <Edit2 size={13} />
        </button>
        <button
          onClick={() => onDelete(workout.id || workout.workout_id)}
          className="p-1.5 rounded-lg bg-red-900/50 text-red-300 hover:bg-red-800 transition"
          title="Delete"
        >
          <Trash2 size={13} />
        </button>
      </div>
    </div>

    <div className="flex flex-wrap gap-1.5 mb-3">
      <Badge color={diffColor(workout.difficulty)}>{workout.difficulty}</Badge>
      <Badge color="bg-blue-900/60 text-blue-300"><Clock size={10} className="inline mr-0.5" />{workout.duration} min</Badge>
      <Badge color="bg-amber-900/60 text-amber-300"><Flame size={10} className="inline mr-0.5" />{workout.estimated_calories} kcal</Badge>
      {(workout.exercises > 0) && (
        <Badge color="bg-green-900/60 text-green-300"><Dumbbell size={10} className="inline mr-0.5" />{workout.exercises} exercises</Badge>
      )}
    </div>

    {workout.target_goal && (
      <p className="text-xs text-gray-500"><Target size={10} className="inline mr-0.5" />{workout.target_goal}</p>
    )}
    {(workout.video_url) && (
      <p className="text-xs text-purple-400 mt-1"><Video size={10} className="inline mr-0.5" />Has video</p>
    )}
  </motion.div>
);

// ─── Exercise Row in form ────────────────────────────────────────
const ExerciseRow = ({ ex, idx, exerciseOptions, onChange, onRemove }) => (
  <div className="grid grid-cols-12 gap-2 items-center bg-gray-800/60 border border-gray-700 rounded-lg p-2">
    <div className="col-span-4">
      <select
        value={ex.exercise_id || ''}
        onChange={(e) => onChange(idx, 'exercise_id', Number(e.target.value) || null)}
        className="w-full px-2 py-1.5 rounded bg-gray-900 border border-gray-600 text-white text-xs focus:border-purple-500 focus:outline-none"
      >
        <option value="">Select exercise…</option>
        {exerciseOptions.map((o) => (
          <option key={o.id || o.exercise_id} value={o.id || o.exercise_id}>{o.name || o.exercise_name}</option>
        ))}
      </select>
    </div>
    <div className="col-span-2">
      <input
        type="number" min="1" max="20"
        value={ex.sets || 3}
        onChange={(e) => onChange(idx, 'sets', Number(e.target.value))}
        className="w-full px-2 py-1.5 rounded bg-gray-900 border border-gray-600 text-white text-xs text-center focus:border-purple-500 focus:outline-none"
        placeholder="Sets"
      />
    </div>
    <div className="col-span-2">
      <input
        type="number" min="1" max="100"
        value={ex.reps || 10}
        onChange={(e) => onChange(idx, 'reps', Number(e.target.value))}
        className="w-full px-2 py-1.5 rounded bg-gray-900 border border-gray-600 text-white text-xs text-center focus:border-purple-500 focus:outline-none"
        placeholder="Reps"
      />
    </div>
    <div className="col-span-2">
      <input
        type="number" min="0" max="600"
        value={ex.rest_time_seconds || 60}
        onChange={(e) => onChange(idx, 'rest_time_seconds', Number(e.target.value))}
        className="w-full px-2 py-1.5 rounded bg-gray-900 border border-gray-600 text-white text-xs text-center focus:border-purple-500 focus:outline-none"
        placeholder="Rest"
      />
    </div>
    <div className="col-span-2 flex justify-end">
      <button
        type="button"
        onClick={() => onRemove(idx)}
        className="p-1.5 rounded bg-red-900/40 text-red-400 hover:bg-red-800 transition"
      >
        <X size={12} />
      </button>
    </div>
  </div>
);

// ─── MODAL TABS ──────────────────────────────────────────────────
const TABS = ['Basic Info', 'Schedule & Progression', 'Exercises', 'Media'];

// ══════════════════════════════════════════════════════════════════
export default function WorkoutManager() {
  const [workouts,         setWorkouts]         = useState([]);
  const [exerciseOptions,  setExerciseOptions]  = useState([]);
  const [total,            setTotal]            = useState(0);
  const [loading,          setLoading]          = useState(true);
  const [saving,           setSaving]           = useState(false);
  const [videoUploading,   setVideoUploading]   = useState(false);
  const [videoProgress,    setVideoProgress]    = useState(0);
  const [formOpen,         setFormOpen]         = useState(false);
  const [editing,          setEditing]          = useState(null);   // full workout object
  const [videoFile,        setVideoFile]        = useState(null);
  const [form,             setForm]             = useState(BLANK_FORM);
  const [page,             setPage]             = useState(1);
  const [search,           setSearch]           = useState('');
  const [activeTab,        setActiveTab]        = useState(0);
  const [confirmDelete,    setConfirmDelete]    = useState(null);
  const [toast,            setToast]            = useState(null);
  const [loadingDetail,    setLoadingDetail]    = useState(false);
  const perPage = 20;

  const videoInputRef = useRef(null);

  // ── Loaders ──────────────────────────────────────────────────
  const showToast = (msg, type = 'success') => {
    setToast({ msg, type });
    setTimeout(() => setToast(null), 3000);
  };

  const load = async () => {
    setLoading(true);
    try {
      const [wRes, exRes] = await Promise.all([
        getAllWorkouts(page, perPage),
        getAllExercises(1, 500),
      ]);
      setWorkouts(wRes.data?.data || []);
      setTotal(wRes.data?.pagination?.total || 0);
      setExerciseOptions(exRes.data?.data || []);
    } catch (e) {
      showToast('Failed to load workouts', 'error');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => { load(); }, [page]);

  // ── Filtered ─────────────────────────────────────────────────
  const filtered = useMemo(() => workouts.filter((w) =>
    search === '' ||
    (w.name || '').toLowerCase().includes(search.toLowerCase()) ||
    (w.category || '').toLowerCase().includes(search.toLowerCase()) ||
    (w.target_goal || '').toLowerCase().includes(search.toLowerCase()) ||
    (w.difficulty || '').toLowerCase().includes(search.toLowerCase())
  ), [workouts, search]);

  // ── Open create ──────────────────────────────────────────────
  const openCreate = () => {
    setEditing(null);
    setForm(BLANK_FORM);
    setVideoFile(null);
    setActiveTab(0);
    setFormOpen(true);
  };

  // ── Open edit (fetch full exercises data) ────────────────────
  const openEdit = async (w) => {
    setActiveTab(0);
    setVideoFile(null);
    // Pre-populate with list data immediately so modal opens fast
    setEditing({ id: w.id || w.workout_id, ...w });
    setForm({
      name: w.name || '',
      description: w.description || '',
      duration: w.duration || 45,
      difficulty: w.difficulty || 'Intermediate',
      estimated_calories: w.estimated_calories || 350,
      goal_id: w.goal_id || '',
      category: w.category || 'Full Body',
      target_goal: w.target_goal || '',
      fitness_level: w.fitness_level || 'Beginner',
      workout_schedule: w.workout_schedule || '',
      progression_structure: w.progression_structure || '',
      recommended_frequency: w.recommended_frequency || '3x/week',
      thumbnail_url: w.thumbnail_url || '',
      exercises: [],
    });
    setFormOpen(true);
    // Fetch full detail with exercises asynchronously
    setLoadingDetail(true);
    try {
      const res = await getWorkoutById(w.id || w.workout_id);
      const detail = res.data?.data;
      if (detail) {
        setEditing(detail);
        setForm((prev) => ({
          ...prev,
          exercises: Array.isArray(detail.exercises_data) ? detail.exercises_data : [],
        }));
      }
    } catch (e) {
      console.warn('Could not load workout detail exercises:', e.message);
    } finally {
      setLoadingDetail(false);
    }
  };

  // ── Field updater ────────────────────────────────────────────
  const setField = (field, value) => setForm((f) => ({ ...f, [field]: value }));

  // ── Exercise row handlers ────────────────────────────────────
  const addExercise = () => setForm((f) => ({
    ...f,
    exercises: [...f.exercises, { exercise_id: null, sets: 3, reps: 10, rest_time_seconds: 60, notes: '' }]
  }));

  const updateExerciseRow = (idx, field, val) => {
    const exercises = [...form.exercises];
    exercises[idx] = { ...exercises[idx], [field]: val };
    setForm((f) => ({ ...f, exercises }));
  };

  const removeExercise = (idx) => {
    setForm((f) => ({ ...f, exercises: f.exercises.filter((_, i) => i !== idx) }));
  };

  // ── Save ─────────────────────────────────────────────────────
  const save = async () => {
    if (!form.name.trim()) { showToast('Workout name is required', 'error'); return; }
    setSaving(true);
    try {
      const payload = {
        ...form,
        duration: Number(form.duration),
        estimated_calories: Number(form.estimated_calories),
        goal_id: form.goal_id ? Number(form.goal_id) : null,
        exercises: form.exercises.filter((e) => e.exercise_id),
      };
      if (editing?.id) {
        await updateWorkout(editing.id, payload);
        showToast('Workout updated successfully');
      } else {
        await createWorkout(payload);
        showToast('Workout created successfully');
      }
      setFormOpen(false);
      await load();
    } catch (e) {
      showToast(e?.response?.data?.message || 'Failed to save workout', 'error');
    } finally {
      setSaving(false);
    }
  };

  // ── Delete ───────────────────────────────────────────────────
  const confirmAndDelete = async (id) => {
    try {
      await deleteWorkout(id);
      setConfirmDelete(null);
      showToast('Workout deleted');
      await load();
    } catch (e) {
      showToast('Failed to delete workout', 'error');
    }
  };

  // ── Video upload ─────────────────────────────────────────────
  const uploadVideo = async () => {
    if (!editing?.id || !videoFile) return;
    setVideoUploading(true);
    setVideoProgress(0);
    try {
      await uploadWorkoutVideo(editing.id, videoFile);
      setVideoFile(null);
      if (videoInputRef.current) videoInputRef.current.value = '';
      showToast('Video uploaded successfully');
      await load();
    } catch (e) {
      showToast('Video upload failed', 'error');
    } finally {
      setVideoUploading(false);
      setVideoProgress(0);
    }
  };

  // ─────────────────────────────────────────────────────────────
  return (
    <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ duration: 0.5 }}>

      {/* ── Toast ──────────────────────────────────────────── */}
      <AnimatePresence>
        {toast && (
          <motion.div
            initial={{ opacity: 0, y: -20 }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: -20 }}
            className={`fixed top-5 right-5 z-[100] px-5 py-3 rounded-xl shadow-lg text-sm font-semibold ${
              toast.type === 'error' ? 'bg-red-600 text-white' : 'bg-green-600 text-white'
            }`}
          >
            {toast.msg}
          </motion.div>
        )}
      </AnimatePresence>

      {/* ── Header ─────────────────────────────────────────── */}
      <div className="flex items-center justify-between mb-6 gap-3 flex-wrap">
        <h2 className="text-3xl font-bold text-white flex items-center gap-2">
          <Activity size={28} className="text-purple-400" />Manage Workouts
          <span className="text-base font-normal text-gray-500 ml-1">({total} total)</span>
        </h2>
        <div className="flex gap-2">
          <button
            onClick={() => load()}
            className="p-2 rounded-lg bg-gray-800 text-gray-400 hover:text-white hover:bg-gray-700 transition"
            title="Refresh"
          >
            <RefreshCw size={16} />
          </button>
          <button
            onClick={openCreate}
            className="flex items-center gap-2 px-4 py-2 rounded-lg bg-purple-600 hover:bg-purple-500 text-white font-semibold text-sm transition"
          >
            <Plus size={16} /> Add Workout
          </button>
        </div>
      </div>

      {/* ── Search ─────────────────────────────────────────── */}
      <div className="mb-5 relative">
        <Search size={15} className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-500" />
        <input
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          placeholder="Search by name, category, goal, difficulty…"
          className="w-full pl-9 pr-4 py-2.5 rounded-lg bg-gray-800 border border-gray-700 text-white text-sm focus:border-purple-500 focus:outline-none"
        />
        {search && (
          <button onClick={() => setSearch('')} className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-500 hover:text-white">
            <X size={14} />
          </button>
        )}
      </div>

      {/* ── Grid ───────────────────────────────────────────── */}
      {loading ? (
        <div className="grid md:grid-cols-2 lg:grid-cols-3 gap-4">
          {[...Array(6)].map((_, i) => (
            <div key={i} className="h-36 bg-gray-800/50 rounded-xl animate-pulse" />
          ))}
        </div>
      ) : filtered.length === 0 ? (
        <div className="text-center py-16 text-gray-500">
          <Activity size={40} className="mx-auto mb-3 opacity-30" />
          <p className="text-sm">No workouts found. {search ? 'Try a different search.' : 'Add your first workout!'}</p>
        </div>
      ) : (
        <AnimatePresence mode="popLayout">
          <div className="grid md:grid-cols-2 lg:grid-cols-3 gap-4">
            {filtered.map((w) => (
              <WorkoutCard
                key={w.id || w.workout_id}
                workout={w}
                onEdit={openEdit}
                onDelete={(id) => setConfirmDelete(id)}
              />
            ))}
          </div>
        </AnimatePresence>
      )}

      {/* ── Pagination ─────────────────────────────────────── */}
      <div className="mt-6 flex items-center justify-between text-sm text-gray-500">
        <span>{filtered.length} shown</span>
        <div className="flex items-center gap-2">
          <button
            disabled={page <= 1}
            onClick={() => setPage((p) => p - 1)}
            className="px-3 py-1 rounded bg-gray-800 disabled:opacity-30 hover:bg-gray-700 transition"
          >Prev</button>
          <span className="text-gray-400">Page {page}</span>
          <button
            disabled={(page * perPage) >= total}
            onClick={() => setPage((p) => p + 1)}
            className="px-3 py-1 rounded bg-gray-800 disabled:opacity-30 hover:bg-gray-700 transition"
          >Next</button>
        </div>
      </div>

      {/* ── Delete Confirm ──────────────────────────────────── */}
      <AnimatePresence>
        {confirmDelete && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            className="fixed inset-0 bg-black/70 z-50 flex items-center justify-center p-4"
            onClick={() => setConfirmDelete(null)}
          >
            <motion.div
              initial={{ scale: 0.92, opacity: 0 }}
              animate={{ scale: 1, opacity: 1 }}
              exit={{ scale: 0.92, opacity: 0 }}
              onClick={(e) => e.stopPropagation()}
              className="bg-gray-900 border border-red-800 rounded-xl p-6 max-w-sm w-full"
            >
              <h3 className="text-white font-bold text-lg mb-2">Delete Workout?</h3>
              <p className="text-gray-400 text-sm mb-5">This will soft-delete the workout. It can be restored from the database if needed.</p>
              <div className="flex gap-3 justify-end">
                <button onClick={() => setConfirmDelete(null)} className="px-4 py-2 rounded-lg bg-gray-800 text-gray-300 hover:bg-gray-700 text-sm">Cancel</button>
                <button onClick={() => confirmAndDelete(confirmDelete)} className="px-4 py-2 rounded-lg bg-red-600 hover:bg-red-500 text-white text-sm font-semibold">Delete</button>
              </div>
            </motion.div>
          </motion.div>
        )}
      </AnimatePresence>

      {/* ══════════════════════════════════════════════════════
          WORKOUT FORM MODAL
      ══════════════════════════════════════════════════════ */}
      <AnimatePresence>
        {formOpen && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            className="fixed inset-0 bg-black/75 z-50 flex items-start justify-center p-4 overflow-y-auto"
          >
            <motion.div
              initial={{ opacity: 0, y: 30 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: 30 }}
              className="bg-gray-900 border border-gray-700 rounded-2xl w-full max-w-3xl my-8 overflow-hidden"
            >
              {/* Modal Header */}
              <div className="flex items-center justify-between px-6 py-4 border-b border-gray-800">
                <div>
                  <h3 className="text-white font-bold text-lg">
                    {editing ? 'Edit Workout' : 'Create New Workout'}
                  </h3>
                  {editing && <p className="text-xs text-gray-500 mt-0.5">ID #{editing.id}</p>}
                </div>
                <button onClick={() => setFormOpen(false)} className="p-2 rounded-lg text-gray-400 hover:text-white hover:bg-gray-800 transition">
                  <X size={18} />
                </button>
              </div>

              {/* Tabs */}
              <div className="flex border-b border-gray-800 px-6 overflow-x-auto">
                {TABS.map((tab, i) => (
                  <button
                    key={tab}
                    onClick={() => setActiveTab(i)}
                    className={`px-4 py-3 text-sm font-medium whitespace-nowrap border-b-2 transition ${
                      activeTab === i
                        ? 'border-purple-500 text-purple-300'
                        : 'border-transparent text-gray-500 hover:text-gray-300'
                    }`}
                  >
                    {tab}
                    {tab === 'Exercises' && form.exercises.length > 0 && (
                      <span className="ml-1.5 text-xs bg-purple-900 text-purple-300 px-1.5 py-0.5 rounded-full">{form.exercises.length}</span>
                    )}
                  </button>
                ))}
              </div>

              {/* Tab Content */}
              <div className="p-6 max-h-[65vh] overflow-y-auto">

                {/* ── Tab 0: Basic Info ─────────────────────── */}
                {activeTab === 0 && (
                  <div className="grid grid-cols-2 gap-4">
                    <div className="col-span-2">
                      <Field label="Workout Name *">
                        <Input
                          value={form.name}
                          onChange={(e) => setField('name', e.target.value)}
                          placeholder="e.g. PPL Push Day – Chest & Shoulders"
                        />
                      </Field>
                    </div>
                    <Field label="Category">
                      <Select value={form.category} onChange={(e) => setField('category', e.target.value)} options={CATEGORIES} />
                    </Field>
                    <Field label="Difficulty">
                      <Select value={form.difficulty} onChange={(e) => setField('difficulty', e.target.value)} options={DIFFICULTIES} />
                    </Field>
                    <Field label="Target Goal (Goal ID)">
                      <Input
                        type="number"
                        value={form.goal_id}
                        onChange={(e) => setField('goal_id', e.target.value)}
                        placeholder="Goal ID (1=Weight Loss, 2=Muscle Gain…)"
                      />
                    </Field>
                    <Field label="Fitness Level">
                      <Select
                        value={form.fitness_level}
                        onChange={(e) => setField('fitness_level', e.target.value)}
                        options={DIFFICULTIES}
                      />
                    </Field>
                    <Field label="Duration (minutes)">
                      <Input
                        type="number" min="5" max="300"
                        value={form.duration}
                        onChange={(e) => setField('duration', e.target.value)}
                      />
                    </Field>
                    <Field label="Estimated Calories">
                      <Input
                        type="number" min="0"
                        value={form.estimated_calories}
                        onChange={(e) => setField('estimated_calories', e.target.value)}
                      />
                    </Field>
                    <Field label="Target Goal Label">
                      <Input
                        value={form.target_goal}
                        onChange={(e) => setField('target_goal', e.target.value)}
                        placeholder="e.g. Muscle Gain, Weight Loss"
                      />
                    </Field>
                    <Field label="Recommended Frequency">
                      <Select value={form.recommended_frequency} onChange={(e) => setField('recommended_frequency', e.target.value)} options={FREQ_OPTIONS} />
                    </Field>
                    <div className="col-span-2">
                      <Field label="Description">
                        <Textarea
                          rows={3}
                          value={form.description}
                          onChange={(e) => setField('description', e.target.value)}
                          placeholder="Describe the workout goals, focus areas, and who it's best for…"
                        />
                      </Field>
                    </div>
                  </div>
                )}

                {/* ── Tab 1: Schedule & Progression ─────────── */}
                {activeTab === 1 && (
                  <div className="space-y-4">
                    <Field label="Workout Schedule (weekly structure)">
                      <Textarea
                        rows={4}
                        value={form.workout_schedule}
                        onChange={(e) => setField('workout_schedule', e.target.value)}
                        placeholder="e.g. Day 1: Push | Day 2: Pull | Day 3: Legs | Day 4: Rest | Day 5: Push | Day 6: Pull | Day 7: Legs"
                      />
                    </Field>
                    <Field label="Progression Structure (how to advance over weeks)">
                      <Textarea
                        rows={5}
                        value={form.progression_structure}
                        onChange={(e) => setField('progression_structure', e.target.value)}
                        placeholder="e.g. Week 1-4: 3x10-12 @ 65% 1RM | Week 5-8: 4x8-10 @ 70% | Week 9-12: 5x5 @ 80%. Add 2.5kg when all reps achieved."
                      />
                    </Field>
                    <div className="p-4 bg-gray-800/50 border border-gray-700 rounded-lg">
                      <p className="text-xs font-semibold text-gray-400 mb-2">Pro Tips for Progression Structure</p>
                      <ul className="text-xs text-gray-500 space-y-1 list-disc list-inside">
                        <li>Include rep ranges and load percentages where possible</li>
                        <li>Specify deload weeks (every 4th week is common)</li>
                        <li>Note when to increase weight vs reps vs sets</li>
                        <li>Reference specific phases: accumulation, intensification, realization</li>
                      </ul>
                    </div>
                  </div>
                )}

                {/* ── Tab 2: Exercises ──────────────────────── */}
                {activeTab === 2 && (
                  <div>
                    {loadingDetail && (
                      <p className="text-xs text-gray-500 mb-3 flex items-center gap-1">
                        <RefreshCw size={12} className="animate-spin" /> Loading exercise data…
                      </p>
                    )}
                    {/* Column headers */}
                    <div className="grid grid-cols-12 gap-2 mb-2 px-2">
                      <p className="col-span-4 text-xs font-semibold text-gray-500">Exercise</p>
                      <p className="col-span-2 text-xs font-semibold text-gray-500 text-center">Sets</p>
                      <p className="col-span-2 text-xs font-semibold text-gray-500 text-center">Reps</p>
                      <p className="col-span-2 text-xs font-semibold text-gray-500 text-center">Rest (sec)</p>
                      <p className="col-span-2 text-xs font-semibold text-gray-500 text-right">Remove</p>
                    </div>

                    <div className="space-y-2 mb-4 max-h-80 overflow-y-auto pr-1">
                      {form.exercises.length === 0 ? (
                        <div className="text-center py-8 text-gray-600">
                          <Dumbbell size={28} className="mx-auto mb-2 opacity-30" />
                          <p className="text-xs">No exercises added yet. Click "Add Exercise" below.</p>
                        </div>
                      ) : (
                        form.exercises.map((ex, idx) => (
                          <ExerciseRow
                            key={idx}
                            ex={ex}
                            idx={idx}
                            exerciseOptions={exerciseOptions}
                            onChange={updateExerciseRow}
                            onRemove={removeExercise}
                          />
                        ))
                      )}
                    </div>

                    <button
                      type="button"
                      onClick={addExercise}
                      className="w-full py-2.5 rounded-lg border-2 border-dashed border-gray-700 text-gray-400 hover:border-purple-500 hover:text-purple-300 text-sm transition flex items-center justify-center gap-2"
                    >
                      <Plus size={15} /> Add Exercise
                    </button>

                    {form.exercises.length > 0 && (
                      <p className="text-xs text-gray-600 mt-2 text-center">
                        {form.exercises.filter(e => e.exercise_id).length}/{form.exercises.length} exercises assigned
                      </p>
                    )}
                  </div>
                )}

                {/* ── Tab 3: Media ──────────────────────────── */}
                {activeTab === 3 && (
                  <div className="space-y-5">
                    <Field label="Thumbnail URL">
                      <Input
                        value={form.thumbnail_url}
                        onChange={(e) => setField('thumbnail_url', e.target.value)}
                        placeholder="https://res.cloudinary.com/…/thumbnail.jpg"
                      />
                      {form.thumbnail_url && (
                        <div className="mt-2">
                          <img src={form.thumbnail_url} alt="Thumbnail" className="h-24 rounded-lg object-cover" onError={(e) => { e.target.style.display='none'; }} />
                        </div>
                      )}
                    </Field>

                    {editing?.id ? (
                      <div className="p-4 bg-gray-800/50 border border-gray-700 rounded-xl">
                        <p className="text-sm font-semibold text-white mb-1 flex items-center gap-2">
                          <Video size={14} className="text-purple-400" /> Upload Workout Video
                        </p>
                        <p className="text-xs text-gray-500 mb-3">MP4/WebM recommended. Videos are uploaded to Cloudinary CDN.</p>

                        <div className="flex items-center gap-3 mb-3">
                          <input
                            ref={videoInputRef}
                            type="file"
                            accept="video/*"
                            onChange={(e) => setVideoFile(e.target.files?.[0] || null)}
                            className="text-sm text-gray-400 file:mr-3 file:py-1.5 file:px-3 file:rounded-lg file:border-0 file:text-xs file:bg-purple-900 file:text-purple-200 hover:file:bg-purple-800"
                          />
                        </div>

                        {videoFile && (
                          <div className="mb-3 p-2 bg-gray-900 rounded-lg">
                            <p className="text-xs text-gray-400">
                              {videoFile.name} — {(videoFile.size / 1024 / 1024).toFixed(1)} MB
                            </p>
                          </div>
                        )}

                        {videoUploading && (
                          <div className="mb-3">
                            <div className="h-1.5 bg-gray-700 rounded-full overflow-hidden">
                              <div className="h-full bg-purple-500 rounded-full animate-pulse" style={{ width: '70%' }} />
                            </div>
                            <p className="text-xs text-gray-500 mt-1">Uploading to Cloudinary…</p>
                          </div>
                        )}

                        <button
                          onClick={uploadVideo}
                          disabled={!videoFile || videoUploading}
                          className="flex items-center gap-2 px-4 py-2 rounded-lg bg-blue-700 hover:bg-blue-600 disabled:opacity-40 text-white text-sm font-semibold transition"
                        >
                          <Upload size={14} />
                          {videoUploading ? 'Uploading…' : 'Upload Video'}
                        </button>

                        {editing?.video_url && (
                          <div className="mt-4">
                            <p className="text-xs font-semibold text-gray-400 mb-2">Current Video:</p>
                            <VideoPreview url={editing.video_url} />
                            <p className="text-xs text-gray-600 mt-1 truncate">{editing.video_url}</p>
                          </div>
                        )}
                      </div>
                    ) : (
                      <div className="p-4 bg-gray-800/30 border border-dashed border-gray-700 rounded-xl text-center text-gray-600">
                        <Video size={28} className="mx-auto mb-2 opacity-30" />
                        <p className="text-xs">Save the workout first, then you can upload a video.</p>
                      </div>
                    )}
                  </div>
                )}
              </div>

              {/* Modal Footer */}
              <div className="flex items-center justify-between px-6 py-4 border-t border-gray-800 bg-gray-900/50">
                <div className="flex gap-2">
                  {TABS.map((_, i) => (
                    <button
                      key={i}
                      onClick={() => setActiveTab(i)}
                      className={`w-2 h-2 rounded-full transition ${activeTab === i ? 'bg-purple-500' : 'bg-gray-700 hover:bg-gray-500'}`}
                    />
                  ))}
                </div>
                <div className="flex gap-3">
                  <button
                    onClick={() => setFormOpen(false)}
                    className="px-4 py-2 rounded-lg bg-gray-800 text-gray-300 hover:bg-gray-700 text-sm transition"
                  >
                    Cancel
                  </button>
                  <button
                    onClick={save}
                    disabled={saving}
                    className="flex items-center gap-2 px-5 py-2 rounded-lg bg-purple-600 hover:bg-purple-500 disabled:opacity-50 text-white font-semibold text-sm transition"
                  >
                    <Save size={14} />
                    {saving ? 'Saving…' : (editing ? 'Update Workout' : 'Create Workout')}
                  </button>
                </div>
              </div>
            </motion.div>
          </motion.div>
        )}
      </AnimatePresence>

    </motion.div>
  );
}
