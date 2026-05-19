import React, { useEffect, useState, useRef, useCallback } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import {
  Dumbbell, Plus, Edit2, Trash2, Search, Video, Upload,
  X, Save, Play, Loader2, CheckCircle2, AlertCircle,
  Link2, Eye, Filter, ChevronDown, Image as ImageIcon, RefreshCw
} from 'lucide-react';
import {
  getAllExercises, createExercise, updateExercise,
  deleteExercise, uploadExerciseVideo
} from '../../../services/api/adminAPI';

// ── Constants ─────────────────────────────────────────────────────────────────
const MUSCLES = [
  'All','Chest','Back','Shoulders','Biceps','Triceps','Forearms',
  'Core','Quads','Hamstrings','Glutes','Calves','Full Body','Cardio'
];
const DIFFICULTIES = ['Beginner','Intermediate','Advanced'];
const CATEGORIES    = ['Strength','Hypertrophy','Cardio','HIIT','Mobility','Endurance','Olympic'];
const EQUIPMENT     = ['Barbell','Dumbbell','Cable','Machine','Bodyweight','Kettlebell','Resistance Band','Smith Machine','None'];

const EMPTY_FORM = {
  name: '', muscle_group: '', secondary_muscles: '', difficulty: 'Intermediate',
  category: 'Strength', equipment_needed: 'Barbell', description: '',
  instructions: '', sets_default: 3, reps_default: 10,
  duration_seconds: '', rest_seconds: 60, calories_burned: '',
  video_url: '', thumbnail_url: '', is_active: 1,
};

// ── Helpers ───────────────────────────────────────────────────────────────────
const badge = (text, color) => {
  const map = {
    purple: 'bg-purple-900/40 text-purple-300 border-purple-700/50',
    blue:   'bg-blue-900/40   text-blue-300   border-blue-700/50',
    green:  'bg-green-900/40  text-green-300  border-green-700/50',
    amber:  'bg-amber-900/40  text-amber-300  border-amber-700/50',
    red:    'bg-red-900/40    text-red-300    border-red-700/50',
    gray:   'bg-gray-800/40   text-gray-400   border-gray-700/50',
  };
  return `inline-flex items-center px-2 py-0.5 rounded border text-xs font-medium ${map[color] || map.gray}`;
};

const diffColor = (d) => ({ Beginner: 'green', Intermediate: 'amber', Advanced: 'red' }[d] || 'gray');

// ── Video Preview Modal ───────────────────────────────────────────────────────
const VideoModal = ({ url, name, onClose }) => {
  const isCloudinary = url && url.includes('cloudinary');
  const isYoutube    = url && (url.includes('youtube') || url.includes('youtu.be'));

  let embedUrl = url;
  if (isYoutube) {
    const id = url.match(/(?:v=|youtu\.be\/)([^&?/]+)/)?.[1];
    embedUrl  = id ? `https://www.youtube.com/embed/${id}?autoplay=1` : url;
  }

  return (
    <motion.div className="fixed inset-0 bg-black/80 z-50 flex items-center justify-center p-4"
      initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }}
      onClick={onClose}>
      <motion.div className="relative bg-dark-800 rounded-xl overflow-hidden max-w-3xl w-full"
        initial={{ scale: 0.9 }} animate={{ scale: 1 }} exit={{ scale: 0.9 }}
        onClick={e => e.stopPropagation()}>
        <div className="flex items-center justify-between p-4 border-b border-dark-700">
          <h3 className="font-bold text-white truncate">{name}</h3>
          <button onClick={onClose} className="text-gray-400 hover:text-white p-1"><X size={20} /></button>
        </div>
        <div className="aspect-video bg-black">
          {isYoutube ? (
            <iframe src={embedUrl} className="w-full h-full" allowFullScreen
              title={name} allow="autoplay; encrypted-media" />
          ) : isCloudinary || url?.match(/\.(mp4|webm|ogg)$/i) ? (
            <video src={url} controls autoPlay className="w-full h-full" />
          ) : (
            <div className="flex items-center justify-center h-full text-gray-400 flex-col gap-3">
              <Video size={48} className="opacity-30" />
              <p className="text-sm">Cannot preview this URL</p>
              <a href={url} target="_blank" rel="noreferrer"
                className="text-primary underline text-sm">Open in browser</a>
            </div>
          )}
        </div>
      </motion.div>
    </motion.div>
  );
};

// ── Upload Panel ──────────────────────────────────────────────────────────────
const UploadPanel = ({ exerciseId, exerciseName, currentUrl, onSuccess, onClose }) => {
  const fileRef   = useRef();
  const [file,     setFile]     = useState(null);
  const [progress, setProgress] = useState(0);
  const [uploading, setUploading]= useState(false);
  const [error,    setError]    = useState('');
  const [done,     setDone]     = useState(false);

  const handleFile = (e) => {
    const f = e.target.files[0];
    if (!f) return;
    if (f.size > 200 * 1024 * 1024) { setError('File must be under 200 MB'); return; }
    setFile(f);
    setError('');
  };

  const handleDrop = (e) => {
    e.preventDefault();
    const f = e.dataTransfer.files[0];
    if (f) { handleFile({ target: { files: [f] } }); }
  };

  const doUpload = async () => {
    if (!file) { setError('Please select a video file'); return; }
    setUploading(true);
    setProgress(0);
    try {
      // Simulate progress ticks while waiting for upload
      const ticker = setInterval(() => setProgress(p => Math.min(p + 8, 85)), 400);
      const res = await uploadExerciseVideo(exerciseId, file);
      clearInterval(ticker);
      setProgress(100);
      setDone(true);
      setTimeout(() => { onSuccess(res.data?.video_url || res.data?.data?.video_url || res.data?.url); }, 800);
    } catch (e) {
      setError(e.response?.data?.message || 'Upload failed. Check Cloudinary config.');
    } finally {
      setUploading(false);
    }
  };

  return (
    <div className="bg-dark-800 border border-dark-600 rounded-xl p-6 space-y-4">
      <div className="flex items-center justify-between">
        <h4 className="font-bold text-white flex items-center gap-2">
          <Upload size={16} className="text-primary" /> Upload Video — {exerciseName}
        </h4>
        <button onClick={onClose} className="text-gray-500 hover:text-white"><X size={16} /></button>
      </div>

      {currentUrl && (
        <div className="p-3 bg-dark-700 rounded-lg">
          <p className="text-xs text-gray-400 mb-1">Current video:</p>
          <p className="text-xs text-primary truncate">{currentUrl}</p>
        </div>
      )}

      {/* Drop zone */}
      <div
        onDrop={handleDrop}
        onDragOver={e => e.preventDefault()}
        onClick={() => fileRef.current?.click()}
        className={`border-2 border-dashed rounded-xl p-8 text-center cursor-pointer transition-colors
          ${file ? 'border-primary/60 bg-primary/5' : 'border-dark-600 hover:border-primary/40'}`}>
        <input ref={fileRef} type="file" accept="video/*" onChange={handleFile} className="hidden" />
        <Video size={36} className="mx-auto mb-3 text-gray-500" />
        {file ? (
          <div>
            <p className="text-white font-medium text-sm">{file.name}</p>
            <p className="text-gray-400 text-xs mt-1">{(file.size / 1024 / 1024).toFixed(1)} MB</p>
          </div>
        ) : (
          <div>
            <p className="text-gray-300 text-sm font-medium">Drop video here or click to browse</p>
            <p className="text-gray-500 text-xs mt-1">MP4, WebM, MOV · Max 200 MB · Uploaded to Cloudinary</p>
          </div>
        )}
      </div>

      {/* Progress */}
      {uploading && (
        <div>
          <div className="flex justify-between text-xs text-gray-400 mb-1">
            <span>Uploading to Cloudinary…</span>
            <span>{progress}%</span>
          </div>
          <div className="w-full h-2 bg-dark-700 rounded-full overflow-hidden">
            <motion.div className="h-full bg-gradient-to-r from-primary to-secondary"
              animate={{ width: `${progress}%` }} transition={{ duration: 0.4 }} />
          </div>
        </div>
      )}

      {done && (
        <div className="flex items-center gap-2 text-green-400 text-sm">
          <CheckCircle2 size={16} /> Upload complete! Saving URL…
        </div>
      )}

      {error && (
        <div className="flex items-center gap-2 text-red-400 text-sm">
          <AlertCircle size={16} /> {error}
        </div>
      )}

      <button onClick={doUpload} disabled={uploading || done || !file}
        className="w-full flex items-center justify-center gap-2 px-4 py-2 bg-primary text-white rounded-lg font-bold hover:bg-secondary transition-colors disabled:opacity-50">
        {uploading ? <Loader2 size={16} className="animate-spin" /> : <Upload size={16} />}
        {uploading ? 'Uploading…' : 'Upload to Cloudinary'}
      </button>
    </div>
  );
};

// ── Exercise Form Modal ───────────────────────────────────────────────────────
const ExerciseModal = ({ exercise, onSave, onClose, saving }) => {
  const [form, setForm] = useState(exercise ? { ...EMPTY_FORM, ...exercise } : { ...EMPTY_FORM });
  const [tab,  setTab]  = useState('basic'); // 'basic' | 'media' | 'defaults'

  const set = (k, v) => setForm(p => ({ ...p, [k]: v }));
  const inp = (name, type = 'text', extra = {}) => (
    <input type={type} value={form[name] ?? ''}
      onChange={e => set(name, type === 'number' ? +e.target.value : e.target.value)}
      className="w-full px-3 py-2 bg-dark-700 border border-dark-600 rounded-lg text-white text-sm focus:outline-none focus:border-primary transition-colors"
      {...extra} />
  );
  const sel = (name, opts) => (
    <select value={form[name] ?? ''} onChange={e => set(name, e.target.value)}
      className="w-full px-3 py-2 bg-dark-700 border border-dark-600 rounded-lg text-white text-sm focus:outline-none focus:border-primary transition-colors">
      {opts.map(o => <option key={o} value={o} className="bg-dark-900">{o}</option>)}
    </select>
  );
  const lbl = (text) => <label className="block text-xs font-bold text-gray-300 mb-1">{text}</label>;

  return (
    <motion.div className="fixed inset-0 bg-black/70 z-50 flex items-center justify-center p-4 overflow-y-auto"
      initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }}>
      <motion.div className="bg-dark-800 border border-dark-700 rounded-2xl w-full max-w-2xl my-4"
        initial={{ scale: 0.95, y: 20 }} animate={{ scale: 1, y: 0 }} exit={{ scale: 0.95, y: 20 }}>

        {/* Header */}
        <div className="flex items-center justify-between px-6 py-4 border-b border-dark-700">
          <h3 className="font-bold text-white flex items-center gap-2">
            <Dumbbell size={18} className="text-primary" />
            {exercise ? `Edit: ${exercise.name}` : 'Add New Exercise'}
          </h3>
          <button onClick={onClose} className="text-gray-400 hover:text-white"><X size={20} /></button>
        </div>

        {/* Tab bar */}
        <div className="flex border-b border-dark-700">
          {[['basic','Basic Info'],['media','Video & Media'],['defaults','Set Defaults']].map(([k,label]) => (
            <button key={k} onClick={() => setTab(k)}
              className={`px-5 py-3 text-sm font-medium transition-colors ${tab === k ? 'text-primary border-b-2 border-primary' : 'text-gray-400 hover:text-white'}`}>
              {label}
            </button>
          ))}
        </div>

        <div className="p-6 space-y-4">

          {/* ── Basic Info ──────────────────────────────────────── */}
          {tab === 'basic' && (
            <>
              <div>
                {lbl('Exercise Name *')}
                {inp('name', 'text', { placeholder: 'e.g. Barbell Back Squat', required: true })}
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div>
                  {lbl('Primary Muscle *')}
                  {sel('muscle_group', MUSCLES.filter(m => m !== 'All'))}
                </div>
                <div>
                  {lbl('Secondary Muscles')}
                  {inp('secondary_muscles', 'text', { placeholder: 'e.g. Hamstrings, Core' })}
                </div>
              </div>
              <div className="grid grid-cols-3 gap-4">
                <div>
                  {lbl('Difficulty')}
                  {sel('difficulty', DIFFICULTIES)}
                </div>
                <div>
                  {lbl('Category')}
                  {sel('category', CATEGORIES)}
                </div>
                <div>
                  {lbl('Equipment')}
                  {sel('equipment_needed', EQUIPMENT)}
                </div>
              </div>
              <div>
                {lbl('Description')}
                <textarea value={form.description} onChange={e => set('description', e.target.value)} rows={2}
                  placeholder="Brief description of the exercise…"
                  className="w-full px-3 py-2 bg-dark-700 border border-dark-600 rounded-lg text-white text-sm focus:outline-none focus:border-primary resize-none" />
              </div>
              <div>
                {lbl('Instructions')}
                <textarea value={form.instructions} onChange={e => set('instructions', e.target.value)} rows={4}
                  placeholder="Step-by-step instructions. Use numbered lines for clarity."
                  className="w-full px-3 py-2 bg-dark-700 border border-dark-600 rounded-lg text-white text-sm focus:outline-none focus:border-primary resize-none" />
              </div>
              <div className="flex items-center gap-3">
                <input type="checkbox" id="active" checked={!!form.is_active}
                  onChange={e => set('is_active', e.target.checked ? 1 : 0)}
                  className="w-4 h-4 rounded accent-primary" />
                <label htmlFor="active" className="text-sm text-gray-300">Active (visible to users)</label>
              </div>
            </>
          )}

          {/* ── Media ───────────────────────────────────────────── */}
          {tab === 'media' && (
            <>
              <div className="p-4 bg-primary/5 border border-primary/20 rounded-xl">
                <p className="text-sm text-primary font-medium mb-1 flex items-center gap-2">
                  <Link2 size={14} /> Cloudinary Workflow
                </p>
                <p className="text-xs text-gray-400">
                  After saving this exercise you can upload a video directly from the exercise card.
                  Paste a URL here if you already have a Cloudinary or YouTube link.
                </p>
              </div>

              <div>
                {lbl('Video URL (Cloudinary / YouTube)')}
                {inp('video_url', 'url', { placeholder: 'https://res.cloudinary.com/… or https://youtube.com/…' })}
              </div>

              {form.video_url && (
                <div className="flex items-center gap-2 p-3 bg-dark-700 rounded-lg">
                  <Video size={16} className="text-green-400 flex-shrink-0" />
                  <span className="text-xs text-gray-300 truncate flex-1">{form.video_url}</span>
                  <span className="text-xs text-green-400 font-medium">Saved</span>
                </div>
              )}

              <div>
                {lbl('Thumbnail URL (Cloudinary Image)')}
                {inp('thumbnail_url', 'url', { placeholder: 'https://res.cloudinary.com/…/thumbnail.jpg' })}
              </div>

              {form.thumbnail_url && (
                <div className="aspect-video max-w-xs rounded-lg overflow-hidden bg-dark-700">
                  <img src={form.thumbnail_url} alt="Thumbnail preview"
                    className="w-full h-full object-cover"
                    onError={e => { e.target.style.display = 'none'; }} />
                </div>
              )}
            </>
          )}

          {/* ── Set Defaults ─────────────────────────────────────── */}
          {tab === 'defaults' && (
            <>
              <p className="text-xs text-gray-400">These defaults appear in workout plans when this exercise is added.</p>
              <div className="grid grid-cols-2 gap-4">
                <div>
                  {lbl('Default Sets')}
                  {inp('sets_default', 'number', { min: 1, max: 20 })}
                </div>
                <div>
                  {lbl('Default Reps')}
                  {inp('reps_default', 'number', { min: 1, max: 100 })}
                </div>
                <div>
                  {lbl('Duration (sec) — for timed exercises')}
                  {inp('duration_seconds', 'number', { min: 0, placeholder: 'Leave blank for rep-based' })}
                </div>
                <div>
                  {lbl('Rest Between Sets (sec)')}
                  {inp('rest_seconds', 'number', { min: 0, max: 300 })}
                </div>
                <div className="col-span-2">
                  {lbl('Estimated Calories Burned')}
                  {inp('calories_burned', 'number', { min: 0, placeholder: 'kcal per session (optional)' })}
                </div>
              </div>
            </>
          )}
        </div>

        {/* Footer */}
        <div className="flex justify-end gap-3 px-6 py-4 border-t border-dark-700">
          <button onClick={onClose} className="px-4 py-2 bg-dark-700 text-gray-300 rounded-lg text-sm hover:bg-dark-600 transition-colors">
            Cancel
          </button>
          <button onClick={() => onSave(form)} disabled={saving}
            className="flex items-center gap-2 px-5 py-2 bg-primary text-white rounded-lg text-sm font-bold hover:bg-secondary transition-colors disabled:opacity-50">
            {saving ? <Loader2 size={16} className="animate-spin" /> : <Save size={16} />}
            {saving ? 'Saving…' : (exercise ? 'Update Exercise' : 'Create Exercise')}
          </button>
        </div>
      </motion.div>
    </motion.div>
  );
};

// ── Main ExerciseManager ──────────────────────────────────────────────────────
export default function ExerciseManager() {
  const [exercises,   setExercises]   = useState([]);
  const [total,       setTotal]       = useState(0);
  const [page,        setPage]        = useState(1);
  const [loading,     setLoading]     = useState(true);
  const [saving,      setSaving]      = useState(false);
  const [search,      setSearch]      = useState('');
  const [muscleFilter,setMuscleFilter]= useState('All');
  const [diffFilter,  setDiffFilter]  = useState('');
  const [modalExercise,setModalExercise] = useState(undefined); // undefined=closed, null=new, obj=edit
  const [uploadFor,   setUploadFor]   = useState(null);         // { id, name, url }
  const [previewUrl,  setPreviewUrl]  = useState(null);         // { url, name }
  const [deleteId,    setDeleteId]    = useState(null);
  const [toast,       setToast]       = useState(null);

  const PER_PAGE = 12;

  const showToast = (msg, type = 'success') => {
    setToast({ msg, type });
    setTimeout(() => setToast(null), 3500);
  };

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const res = await getAllExercises(page, PER_PAGE);
      const data = res.data;
      // Handle both { exercises: [], total: N } and plain array responses
      if (Array.isArray(data)) {
        setExercises(data);
        setTotal(data.length);
      } else {
        setExercises(data.exercises || data.data || []);
        setTotal(data.total || data.pagination?.total || 0);
      }
    } catch (e) {
      showToast('Failed to load exercises: ' + (e.response?.data?.message || e.message), 'error');
    } finally {
      setLoading(false);
    }
  }, [page]);

  useEffect(() => { load(); }, [load]);

  // ── Filter (client-side since we paginate from server) ──────────────────────
  const filtered = exercises.filter(ex => {
    const matchSearch = !search || ex.name?.toLowerCase().includes(search.toLowerCase()) ||
      ex.muscle_group?.toLowerCase().includes(search.toLowerCase());
    const matchMuscle = muscleFilter === 'All' || ex.muscle_group === muscleFilter;
    const matchDiff   = !diffFilter || ex.difficulty === diffFilter;
    return matchSearch && matchMuscle && matchDiff;
  });

  // ── CRUD ────────────────────────────────────────────────────────────────────
  const handleSave = async (form) => {
    setSaving(true);
    try {
      if (modalExercise?.id) {
        await updateExercise(modalExercise.id, form);
        showToast('Exercise updated!');
      } else {
        await createExercise(form);
        showToast('Exercise created!');
      }
      setModalExercise(undefined);
      load();
    } catch (e) {
      showToast('Save failed: ' + (e.response?.data?.message || e.message), 'error');
    } finally {
      setSaving(false);
    }
  };

  const handleDelete = async (id) => {
    try {
      await deleteExercise(id);
      showToast('Exercise deleted');
      setDeleteId(null);
      load();
    } catch (e) {
      showToast('Delete failed: ' + (e.response?.data?.message || e.message), 'error');
    }
  };

  const handleUploadSuccess = async (videoUrl) => {
    // Update the exercise in local state immediately
    setExercises(prev =>
      prev.map(ex => ex.id === uploadFor?.id ? { ...ex, video_url: videoUrl } : ex)
    );
    setUploadFor(null);
    showToast('Video uploaded & saved to Cloudinary!');
  };

  // ── Render ──────────────────────────────────────────────────────────────────
  return (
    <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ duration: 0.5 }}>

      {/* Toast */}
      <AnimatePresence>
        {toast && (
          <motion.div
            key="toast"
            initial={{ opacity: 0, y: -20 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: -20 }}
            className={`fixed top-6 right-6 z-50 flex items-center gap-3 px-5 py-3 rounded-xl shadow-xl font-medium text-sm
              ${toast.type === 'error' ? 'bg-red-900 text-red-200 border border-red-700' : 'bg-green-900 text-green-200 border border-green-700'}`}>
            {toast.type === 'error' ? <AlertCircle size={16} /> : <CheckCircle2 size={16} />}
            {toast.msg}
          </motion.div>
        )}
      </AnimatePresence>

      {/* Modals */}
      <AnimatePresence>
        {modalExercise !== undefined && (
          <ExerciseModal
            exercise={modalExercise}
            onSave={handleSave}
            onClose={() => setModalExercise(undefined)}
            saving={saving}
          />
        )}
        {previewUrl && (
          <VideoModal url={previewUrl.url} name={previewUrl.name} onClose={() => setPreviewUrl(null)} />
        )}
      </AnimatePresence>

      {/* Delete confirm */}
      <AnimatePresence>
        {deleteId && (
          <motion.div className="fixed inset-0 bg-black/70 z-50 flex items-center justify-center p-4"
            initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }}>
            <motion.div className="bg-dark-800 border border-red-700/50 rounded-2xl p-6 max-w-sm w-full"
              initial={{ scale: 0.9 }} animate={{ scale: 1 }}>
              <h3 className="font-bold text-white mb-2">Delete Exercise?</h3>
              <p className="text-gray-400 text-sm mb-6">This action cannot be undone. The exercise will be removed from all workout plans.</p>
              <div className="flex gap-3">
                <button onClick={() => setDeleteId(null)}
                  className="flex-1 px-4 py-2 bg-dark-700 text-gray-300 rounded-lg text-sm hover:bg-dark-600">
                  Cancel
                </button>
                <button onClick={() => handleDelete(deleteId)}
                  className="flex-1 px-4 py-2 bg-red-600 text-white rounded-lg text-sm font-bold hover:bg-red-700">
                  Delete
                </button>
              </div>
            </motion.div>
          </motion.div>
        )}
      </AnimatePresence>

      {/* ── Page Header ──────────────────────────────────────────────── */}
      <div className="flex items-center justify-between mb-6 flex-wrap gap-4">
        <div>
          <h2 className="text-3xl font-bold text-white flex items-center gap-3">
            <Dumbbell size={28} className="text-primary" />
            Exercise Library
          </h2>
          <p className="text-gray-400 text-sm mt-1">{total} exercises · Cloudinary video management</p>
        </div>
        <div className="flex gap-3">
          <button onClick={load} className="flex items-center gap-2 px-3 py-2 bg-dark-700 text-gray-300 rounded-lg text-sm hover:text-white transition-colors">
            <RefreshCw size={14} className={loading ? 'animate-spin' : ''} /> Refresh
          </button>
          <button onClick={() => setModalExercise(null)}
            className="flex items-center gap-2 px-4 py-2 bg-primary hover:bg-secondary text-white rounded-lg font-bold transition-colors">
            <Plus size={18} /> Add Exercise
          </button>
        </div>
      </div>

      {/* ── Filters ──────────────────────────────────────────────────── */}
      <div className="flex flex-wrap gap-3 mb-6">
        {/* Search */}
        <div className="relative flex-1 min-w-[200px]">
          <Search size={16} className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" />
          <input value={search} onChange={e => setSearch(e.target.value)}
            placeholder="Search exercises…"
            className="w-full pl-9 pr-4 py-2 bg-dark-800 border border-dark-700 rounded-lg text-white text-sm focus:outline-none focus:border-primary" />
        </div>

        {/* Muscle filter */}
        <div className="relative">
          <Filter size={14} className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" />
          <select value={muscleFilter} onChange={e => setMuscleFilter(e.target.value)}
            className="pl-8 pr-8 py-2 bg-dark-800 border border-dark-700 rounded-lg text-white text-sm focus:outline-none focus:border-primary appearance-none">
            {MUSCLES.map(m => <option key={m} value={m} className="bg-dark-900">{m}</option>)}
          </select>
          <ChevronDown size={14} className="absolute right-2 top-1/2 -translate-y-1/2 text-gray-400 pointer-events-none" />
        </div>

        {/* Difficulty filter */}
        <div className="relative">
          <select value={diffFilter} onChange={e => setDiffFilter(e.target.value)}
            className="px-4 py-2 bg-dark-800 border border-dark-700 rounded-lg text-white text-sm focus:outline-none focus:border-primary appearance-none pr-8">
            <option value="" className="bg-dark-900">All Levels</option>
            {DIFFICULTIES.map(d => <option key={d} value={d} className="bg-dark-900">{d}</option>)}
          </select>
          <ChevronDown size={14} className="absolute right-2 top-1/2 -translate-y-1/2 text-gray-400 pointer-events-none" />
        </div>
      </div>

      {/* ── Upload Panel (inline) ─────────────────────────────────────── */}
      <AnimatePresence>
        {uploadFor && (
          <motion.div className="mb-6"
            initial={{ opacity: 0, height: 0 }} animate={{ opacity: 1, height: 'auto' }} exit={{ opacity: 0, height: 0 }}>
            <UploadPanel
              exerciseId={uploadFor.id}
              exerciseName={uploadFor.name}
              currentUrl={uploadFor.url}
              onSuccess={handleUploadSuccess}
              onClose={() => setUploadFor(null)}
            />
          </motion.div>
        )}
      </AnimatePresence>

      {/* ── Exercise Grid ─────────────────────────────────────────────── */}
      {loading ? (
        <div className="grid md:grid-cols-2 lg:grid-cols-3 gap-4">
          {Array.from({ length: 6 }).map((_, i) => (
            <div key={i} className="h-48 bg-dark-800 rounded-xl animate-pulse" />
          ))}
        </div>
      ) : filtered.length === 0 ? (
        <div className="flex flex-col items-center justify-center py-20 text-gray-500">
          <Dumbbell size={48} className="mb-4 opacity-20" />
          <p className="text-lg font-medium">No exercises found</p>
          <p className="text-sm mt-1">Try adjusting your filters or add a new exercise</p>
          <button onClick={() => setModalExercise(null)}
            className="mt-4 flex items-center gap-2 px-4 py-2 bg-primary text-white rounded-lg text-sm font-bold">
            <Plus size={16} /> Add Exercise
          </button>
        </div>
      ) : (
        <div className="grid md:grid-cols-2 lg:grid-cols-3 gap-4">
          {filtered.map((ex) => (
            <motion.div key={ex.id}
              layout
              initial={{ opacity: 0, scale: 0.95 }}
              animate={{ opacity: 1, scale: 1 }}
              className="bg-dark-800 border border-dark-700 rounded-xl overflow-hidden hover:border-primary/40 transition-colors group">

              {/* Thumbnail / Video indicator */}
              <div className="relative h-32 bg-dark-700 overflow-hidden">
                {ex.thumbnail_url ? (
                  <img src={ex.thumbnail_url} alt={ex.name}
                    className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300"
                    onError={e => { e.target.style.display = 'none'; }} />
                ) : (
                  <div className="flex items-center justify-center h-full">
                    <Dumbbell size={32} className="text-dark-600" />
                  </div>
                )}

                {/* Video badge */}
                {ex.video_url && (
                  <button
                    onClick={() => setPreviewUrl({ url: ex.video_url, name: ex.name })}
                    className="absolute bottom-2 left-2 flex items-center gap-1 px-2 py-1 bg-black/70 hover:bg-black rounded-lg text-xs text-white transition-colors">
                    <Play size={10} className="fill-white" /> Preview
                  </button>
                )}

                {/* Active badge */}
                {!ex.is_active && (
                  <div className="absolute top-2 right-2 px-2 py-0.5 bg-red-900/80 rounded text-xs text-red-300">
                    Inactive
                  </div>
                )}
              </div>

              {/* Body */}
              <div className="p-4">
                <h3 className="font-bold text-white text-sm mb-2 line-clamp-1">{ex.name}</h3>

                <div className="flex flex-wrap gap-1.5 mb-3">
                  <span className={badge(ex.muscle_group, 'purple')}>{ex.muscle_group}</span>
                  <span className={badge(ex.difficulty, diffColor(ex.difficulty))}>{ex.difficulty}</span>
                  {ex.category && <span className={badge(ex.category, 'blue')}>{ex.category}</span>}
                </div>

                {ex.equipment_needed && (
                  <p className="text-xs text-gray-500 mb-3">🏋️ {ex.equipment_needed}</p>
                )}

                {/* Video status */}
                <div className="flex items-center gap-1.5 mb-4">
                  {ex.video_url ? (
                    <span className="flex items-center gap-1 text-xs text-green-400">
                      <Video size={12} /> Video linked
                    </span>
                  ) : (
                    <span className="flex items-center gap-1 text-xs text-gray-500">
                      <Video size={12} /> No video
                    </span>
                  )}
                </div>

                {/* Action buttons */}
                <div className="flex gap-2">
                  <button
                    onClick={() => setUploadFor({ id: ex.id, name: ex.name, url: ex.video_url })}
                    title="Upload video to Cloudinary"
                    className={`flex items-center gap-1 px-2 py-1.5 rounded-lg text-xs font-medium transition-colors
                      ${ex.video_url ? 'bg-green-900/30 text-green-400 hover:bg-green-900/50' : 'bg-primary/20 text-primary hover:bg-primary/30'}`}>
                    <Upload size={12} /> {ex.video_url ? 'Re-upload' : 'Upload Video'}
                  </button>
                  {ex.video_url && (
                    <button onClick={() => setPreviewUrl({ url: ex.video_url, name: ex.name })}
                      className="flex items-center gap-1 px-2 py-1.5 bg-dark-700 text-gray-300 rounded-lg text-xs hover:bg-dark-600 transition-colors">
                      <Eye size={12} /> Preview
                    </button>
                  )}
                  <div className="flex gap-1 ml-auto">
                    <button onClick={() => setModalExercise(ex)}
                      className="p-1.5 text-gray-400 hover:text-primary hover:bg-primary/10 rounded-lg transition-colors">
                      <Edit2 size={14} />
                    </button>
                    <button onClick={() => setDeleteId(ex.id)}
                      className="p-1.5 text-gray-400 hover:text-red-400 hover:bg-red-400/10 rounded-lg transition-colors">
                      <Trash2 size={14} />
                    </button>
                  </div>
                </div>
              </div>
            </motion.div>
          ))}
        </div>
      )}

      {/* ── Pagination ───────────────────────────────────────────────── */}
      {total > PER_PAGE && (
        <div className="flex items-center justify-center gap-3 mt-8">
          <button onClick={() => setPage(p => Math.max(1, p - 1))} disabled={page === 1}
            className="px-4 py-2 bg-dark-800 text-gray-300 rounded-lg text-sm disabled:opacity-40 hover:bg-dark-700 transition-colors">
            ← Previous
          </button>
          <span className="text-gray-400 text-sm">Page {page} of {Math.ceil(total / PER_PAGE)}</span>
          <button onClick={() => setPage(p => p + 1)} disabled={page >= Math.ceil(total / PER_PAGE)}
            className="px-4 py-2 bg-dark-800 text-gray-300 rounded-lg text-sm disabled:opacity-40 hover:bg-dark-700 transition-colors">
            Next →
          </button>
        </div>
      )}
    </motion.div>
  );
}
