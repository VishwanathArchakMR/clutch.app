import { useEffect, useState } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import {
  User, Mail, Edit2, Save, X, Lock, Activity, Target,
  Clock, Dumbbell, Utensils, AlertCircle, CheckCircle2,
  ChevronRight, BarChart2, Zap, Heart
} from 'lucide-react';
import { Link } from 'react-router-dom';
import Navbar from '../components/Navbar';
import LoadingSpinner from '../components/LoadingSpinner';
import { useAuth } from '../hooks/useAuth';
import { formatBMI, getBMICategory, formatWeight } from '../utils/formatters';
import { GENDERS } from '../utils/constants';
import {
  getProfile, updateProfile, updateExtendedProfile,
  getPreferences, updatePreferences, getProfileScore
} from '../services/api/userAPI';

// ── Score Ring ────────────────────────────────────────────────────────────────
const ScoreRing = ({ score = 0 }) => {
  const r = 54;
  const circ = 2 * Math.PI * r;
  const pct = Math.min(100, Math.max(0, score));
  const dash = (pct / 100) * circ;
  const color = pct >= 80 ? '#10b981' : pct >= 50 ? '#f59e0b' : '#ef4444';

  return (
    <div className="relative inline-flex items-center justify-center">
      <svg width="128" height="128" viewBox="0 0 128 128">
        <circle cx="64" cy="64" r={r} fill="none" stroke="#1f2937" strokeWidth="10" />
        <circle
          cx="64" cy="64" r={r} fill="none"
          stroke={color} strokeWidth="10"
          strokeDasharray={`${dash} ${circ}`}
          strokeLinecap="round"
          transform="rotate(-90 64 64)"
          style={{ transition: 'stroke-dasharray 1s ease' }}
        />
      </svg>
      <div className="absolute flex flex-col items-center">
        <span className="text-2xl font-bold text-white">{pct}%</span>
        <span className="text-xs text-gray-400">Complete</span>
      </div>
    </div>
  );
};

// ── Missing Field Card ─────────────────────────────────────────────────────────
const MissingFieldCard = ({ label, section, icon: Icon, href }) => (
  <Link to={href || '/profile'}>
    <div className="flex items-center gap-3 p-3 bg-amber-500/10 border border-amber-500/30 rounded-lg hover:border-amber-500/60 transition-colors cursor-pointer">
      <div className="w-8 h-8 bg-amber-500/20 rounded-full flex items-center justify-center flex-shrink-0">
        <Icon size={16} className="text-amber-400" />
      </div>
      <div className="flex-1 min-w-0">
        <p className="text-xs font-bold text-amber-300 truncate">{label}</p>
        <p className="text-xs text-gray-400">{section}</p>
      </div>
      <ChevronRight size={14} className="text-amber-400 flex-shrink-0" />
    </div>
  </Link>
);

// ── Input helpers ─────────────────────────────────────────────────────────────
const Field = ({ label, children }) => (
  <div>
    <label className="block text-xs font-bold text-gray-300 mb-2">{label}</label>
    {children}
  </div>
);

const inputCls = (editing) =>
  `w-full px-4 py-2 bg-dark-800 border border-dark-700 rounded-lg text-white focus:outline-none focus:border-primary transition-colors ${editing ? '' : 'opacity-50 cursor-not-allowed'}`;

const selectCls = (editing) =>
  `w-full px-4 py-2 bg-dark-800 border border-dark-700 rounded-lg text-white focus:outline-none focus:border-primary transition-colors ${editing ? '' : 'opacity-50 cursor-not-allowed'}`;

// ── Profile Page ──────────────────────────────────────────────────────────────
const Profile = () => {
  const { user, changePassword } = useAuth();

  const [loading, setLoading]     = useState(true);
  const [saveLoading, setSave]    = useState(false);
  const [error, setError]         = useState(null);
  const [success, setSuccess]     = useState('');

  const [profileData,  setProfileData]  = useState(null);
  const [scoreData,    setScoreData]    = useState({ score: 0, missing_fields: [] });
  const [prefsData,    setPrefsData]    = useState(null);

  // Edit panel state
  const [editSection, setEditSection] = useState(null); // 'personal' | 'fitness' | 'prefs' | 'password'

  // Form state
  const [personal, setPersonal] = useState({
    name: '', email: '', age: '', gender: 'male', height: '', weight: '', fitness_level: 'Intermediate',
  });
  const [fitness, setFitness] = useState({
    fitness_goal: '', physical_condition: '', medical_limitations: '',
    workout_preference: '', workout_frequency: '', available_time_mins: '',
    target_transformation: '', timeline_weeks: '',
  });
  const [prefs, setPrefs] = useState({
    diet_type: '', intensity_pref: '', food_allergies: '',
  });
  const [pwData, setPwData] = useState({ oldPassword: '', newPassword: '', confirmPassword: '' });

  // ── Load all data ────────────────────────────────────────────────────────────
  useEffect(() => { loadAll(); }, []);

  const loadAll = async () => {
    setLoading(true);
    const [profRes, scoreRes, prefsRes] = await Promise.allSettled([
      getProfile(),
      getProfileScore(),
      getPreferences(),
    ]);

    const prof  = profRes.status  === 'fulfilled' ? profRes.value?.data  : null;
    const score = scoreRes.status === 'fulfilled' ? scoreRes.value?.data : { score: 0, missing_fields: [] };
    const pref  = prefsRes.status === 'fulfilled' ? prefsRes.value?.data : null;

    setProfileData(prof);
    setScoreData(score || { score: 0, missing_fields: [] });
    setPrefsData(pref);

    setPersonal({
      name:          prof?.name          || user?.name          || '',
      email:         prof?.email         || user?.email         || '',
      age:           prof?.age           || user?.age           || '',
      gender:        prof?.gender        || user?.gender        || 'male',
      height:        prof?.height        || user?.height        || '',
      weight:        prof?.weight        || user?.weight        || '',
      fitness_level: prof?.fitness_level || user?.fitness_level || 'Intermediate',
    });
    setFitness({
      fitness_goal:          prof?.fitness_goal          || '',
      physical_condition:    prof?.physical_condition    || '',
      medical_limitations:   prof?.medical_limitations   || '',
      workout_preference:    prof?.workout_preference    || '',
      workout_frequency:     prof?.workout_frequency     || '',
      available_time_mins:   prof?.available_time_mins   || '',
      target_transformation: prof?.target_transformation || '',
      timeline_weeks:        prof?.timeline_weeks        || '',
    });
    setPrefs({
      diet_type:     pref?.diet_type     || '',
      intensity_pref:pref?.intensity_pref|| '',
      food_allergies:pref?.food_allergies|| '',
    });

    setLoading(false);
  };

  // ── Save handlers ────────────────────────────────────────────────────────────
  const flash = (msg) => { setSuccess(msg); setTimeout(() => setSuccess(''), 3000); };

  const savePersonal = async () => {
    setSave(true);
    try {
      await updateProfile(personal);
      setEditSection(null);
      flash('Personal info saved!');
      await loadAll();
    } catch (e) { setError('Failed: ' + e.message); }
    finally { setSave(false); }
  };

  const saveFitness = async () => {
    setSave(true);
    try {
      await updateExtendedProfile(fitness);
      setEditSection(null);
      flash('Fitness profile saved!');
      await loadAll();
    } catch (e) { setError('Failed: ' + e.message); }
    finally { setSave(false); }
  };

  const savePrefs = async () => {
    setSave(true);
    try {
      await updatePreferences(prefs);
      setEditSection(null);
      flash('Preferences saved!');
      await loadAll();
    } catch (e) { setError('Failed: ' + e.message); }
    finally { setSave(false); }
  };

  const savePassword = async () => {
    if (pwData.newPassword !== pwData.confirmPassword) {
      setError('Passwords do not match'); return;
    }
    setSave(true);
    try {
      await changePassword(pwData.oldPassword, pwData.newPassword);
      setPwData({ oldPassword: '', newPassword: '', confirmPassword: '' });
      setEditSection(null);
      flash('Password changed successfully!');
    } catch (e) { setError('Failed to change password'); }
    finally { setSave(false); }
  };

  const bmi         = profileData?.bmi || 0;
  const bmiCategory = getBMICategory(bmi);
  const score       = scoreData?.score || 0;
  const missing     = scoreData?.missing_fields || [];

  // Map missing field keys to display info
  const fieldMeta = {
    physical_condition:    { label: 'Physical Condition',   section: 'Fitness Profile', icon: Heart },
    workout_preference:    { label: 'Workout Preference',   section: 'Fitness Profile', icon: Dumbbell },
    workout_frequency:     { label: 'Workout Frequency',    section: 'Fitness Profile', icon: BarChart2 },
    available_time_mins:   { label: 'Available Time',       section: 'Fitness Profile', icon: Clock },
    target_transformation: { label: 'Target Transformation',section: 'Fitness Profile', icon: Target },
    timeline_weeks:        { label: 'Timeline',             section: 'Fitness Profile', icon: Activity },
    fitness_goal:          { label: 'Fitness Goal',         section: 'Fitness Profile', icon: Target },
    diet_type:             { label: 'Diet Type',            section: 'Preferences',     icon: Utensils },
    intensity_pref:        { label: 'Intensity Preference', section: 'Preferences',     icon: Zap },
    age:                   { label: 'Age',                  section: 'Personal Info',   icon: User },
    weight:                { label: 'Weight',               section: 'Personal Info',   icon: User },
    height:                { label: 'Height',               section: 'Personal Info',   icon: User },
  };

  if (loading) return <LoadingSpinner />;

  return (
    <div className="min-h-screen bg-dark-900">
      <Navbar />

      <div className="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 py-8">

        {/* Notifications */}
        <AnimatePresence>
          {error && (
            <motion.div key="err" initial={{ opacity: 0, y: -10 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0 }}
              className="mb-4 p-4 bg-red-900/20 border border-red-500/50 rounded-lg text-red-400 flex items-center gap-2">
              <AlertCircle size={16} /> {error}
              <button onClick={() => setError(null)} className="ml-auto"><X size={16} /></button>
            </motion.div>
          )}
          {success && (
            <motion.div key="ok" initial={{ opacity: 0, y: -10 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0 }}
              className="mb-4 p-4 bg-green-900/20 border border-green-500/50 rounded-lg text-green-400 flex items-center gap-2">
              <CheckCircle2 size={16} /> {success}
            </motion.div>
          )}
        </AnimatePresence>

        {/* Page Header */}
        <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} className="mb-8">
          <h1 className="text-4xl font-display font-bold text-white mb-2">My Profile</h1>
          <p className="text-gray-400">Manage your account, fitness details, and preferences</p>
        </motion.div>

        <div className="grid lg:grid-cols-3 gap-8">

          {/* ── Left Sidebar ─────────────────────────────────────────────── */}
          <motion.div initial={{ opacity: 0, x: -20 }} animate={{ opacity: 1, x: 0 }} transition={{ delay: 0.1 }}
            className="space-y-6">

            {/* Avatar + name */}
            <div className="card flex flex-col items-center text-center">
              <div className="w-24 h-24 bg-gradient-to-r from-primary to-secondary rounded-full flex items-center justify-center mb-4">
                <User size={48} className="text-white" />
              </div>
              <h2 className="text-xl font-bold text-white mb-1">{profileData?.name || user?.name}</h2>
              <p className="text-gray-400 text-sm mb-3">{profileData?.email || user?.email}</p>
              <div className="px-3 py-1 bg-primary/20 rounded-full text-sm font-bold text-primary">
                {user?.role === 'admin' ? 'Admin' : 'Member'}
              </div>
              {profileData?.current_streak > 0 && (
                <div className="mt-3 px-3 py-1 bg-orange-500/20 rounded-full text-sm font-bold text-orange-400">
                  🔥 {profileData.current_streak}-day streak
                </div>
              )}
            </div>

            {/* Profile Completion Score */}
            <div className="card">
              <h3 className="font-bold text-white mb-4 text-center">Profile Completion</h3>
              <div className="flex justify-center mb-4">
                <ScoreRing score={score} />
              </div>
              {score < 100 && missing.length > 0 && (
                <div className="space-y-2">
                  <p className="text-xs text-gray-400 mb-2">Missing details:</p>
                  {missing.slice(0, 5).map((field) => {
                    const meta = fieldMeta[field] || { label: field, section: 'Profile', icon: AlertCircle };
                    return <MissingFieldCard key={field} {...meta} />;
                  })}
                  {missing.length > 5 && (
                    <p className="text-xs text-gray-500 text-center">+{missing.length - 5} more fields</p>
                  )}
                </div>
              )}
              {score === 100 && (
                <p className="text-center text-green-400 text-sm font-bold">✓ Profile complete!</p>
              )}
            </div>

            {/* Quick Stats */}
            <div className="card space-y-4">
              <h3 className="font-bold text-white">Quick Stats</h3>

              {[
                { label: 'BMI', value: bmi ? `${formatBMI(bmi)} (${bmiCategory.label})` : '—', color: bmiCategory.color },
                { label: 'Weight', value: profileData?.weight ? `${formatWeight(profileData.weight)} kg` : '—', color: 'text-white' },
                { label: 'Fitness Level', value: profileData?.fitness_level || '—', color: 'text-white' },
                { label: 'Goal', value: profileData?.active_goal_name || profileData?.fitness_goal || '—', color: 'text-primary' },
                { label: 'Member since', value: profileData?.created_at ? new Date(profileData.created_at).toLocaleDateString('en-US', { month: 'short', year: 'numeric' }) : '—', color: 'text-gray-300' },
              ].map(({ label, value, color }) => (
                <div key={label} className="border-t border-dark-700 pt-3 first:border-0 first:pt-0">
                  <p className="text-xs text-gray-400 mb-0.5">{label}</p>
                  <p className={`text-sm font-bold ${color}`}>{value}</p>
                </div>
              ))}
            </div>
          </motion.div>

          {/* ── Right Column ─────────────────────────────────────────────── */}
          <motion.div initial={{ opacity: 0, x: 20 }} animate={{ opacity: 1, x: 0 }} transition={{ delay: 0.2 }}
            className="lg:col-span-2 space-y-6">

            {/* ── Personal Information ────────────────────────────── */}
            <SectionCard
              title="Personal Information"
              icon={User}
              isEditing={editSection === 'personal'}
              onEdit={() => setEditSection(editSection === 'personal' ? null : 'personal')}
              onSave={savePersonal}
              onCancel={() => setEditSection(null)}
              saving={saveLoading}
            >
              <div className="grid grid-cols-1 gap-4">
                <Field label="Full Name">
                  <input type="text" name="name" value={personal.name}
                    onChange={e => setPersonal(p => ({ ...p, name: e.target.value }))}
                    disabled={editSection !== 'personal'}
                    className={inputCls(editSection === 'personal')} />
                </Field>

                <Field label="Email">
                  <input type="email" value={personal.email} disabled
                    className={`${inputCls(false)} opacity-40`} />
                  <p className="text-xs text-gray-500 mt-1">Email cannot be changed</p>
                </Field>

                <div className="grid grid-cols-2 gap-4">
                  <Field label="Age">
                    <input type="number" value={personal.age}
                      onChange={e => setPersonal(p => ({ ...p, age: e.target.value }))}
                      disabled={editSection !== 'personal'}
                      className={inputCls(editSection === 'personal')} />
                  </Field>
                  <Field label="Gender">
                    <select value={personal.gender}
                      onChange={e => setPersonal(p => ({ ...p, gender: e.target.value }))}
                      disabled={editSection !== 'personal'}
                      className={selectCls(editSection === 'personal')}>
                      {(GENDERS || ['male','female','other']).map(g => (
                        <option key={g} value={g} className="bg-dark-900">
                          {g.charAt(0).toUpperCase() + g.slice(1)}
                        </option>
                      ))}
                    </select>
                  </Field>
                </div>

                <div className="grid grid-cols-2 gap-4">
                  <Field label="Height (cm)">
                    <input type="number" value={personal.height}
                      onChange={e => setPersonal(p => ({ ...p, height: e.target.value }))}
                      disabled={editSection !== 'personal'}
                      className={inputCls(editSection === 'personal')} />
                  </Field>
                  <Field label="Weight (kg)">
                    <input type="number" step="0.1" value={personal.weight}
                      onChange={e => setPersonal(p => ({ ...p, weight: e.target.value }))}
                      disabled={editSection !== 'personal'}
                      className={inputCls(editSection === 'personal')} />
                  </Field>
                </div>

                <Field label="Fitness Level">
                  <select value={personal.fitness_level}
                    onChange={e => setPersonal(p => ({ ...p, fitness_level: e.target.value }))}
                    disabled={editSection !== 'personal'}
                    className={selectCls(editSection === 'personal')}>
                    {['Beginner','Intermediate','Advanced','Expert'].map(l => (
                      <option key={l} value={l} className="bg-dark-900">{l}</option>
                    ))}
                  </select>
                </Field>
              </div>
            </SectionCard>

            {/* ── Fitness Profile ─────────────────────────────────── */}
            <SectionCard
              title="Fitness Profile"
              icon={Dumbbell}
              isEditing={editSection === 'fitness'}
              onEdit={() => setEditSection(editSection === 'fitness' ? null : 'fitness')}
              onSave={saveFitness}
              onCancel={() => setEditSection(null)}
              saving={saveLoading}
              badge={!fitness.fitness_goal || !fitness.physical_condition ? 'Incomplete' : null}
            >
              <div className="grid grid-cols-1 gap-4">
                <div className="grid grid-cols-2 gap-4">
                  <Field label="Fitness Goal">
                    <select value={fitness.fitness_goal}
                      onChange={e => setFitness(p => ({ ...p, fitness_goal: e.target.value }))}
                      disabled={editSection !== 'fitness'}
                      className={selectCls(editSection === 'fitness')}>
                      <option value="" className="bg-dark-900">Select goal</option>
                      {['Weight Loss','Muscle Gain','Endurance','Strength','Flexibility','General Fitness'].map(g => (
                        <option key={g} value={g} className="bg-dark-900">{g}</option>
                      ))}
                    </select>
                  </Field>
                  <Field label="Physical Condition">
                    <select value={fitness.physical_condition}
                      onChange={e => setFitness(p => ({ ...p, physical_condition: e.target.value }))}
                      disabled={editSection !== 'fitness'}
                      className={selectCls(editSection === 'fitness')}>
                      <option value="" className="bg-dark-900">Select condition</option>
                      {['Healthy','Recovering','Limited Mobility','Chronic Condition','Post-Surgery'].map(c => (
                        <option key={c} value={c} className="bg-dark-900">{c}</option>
                      ))}
                    </select>
                  </Field>
                </div>

                <div className="grid grid-cols-2 gap-4">
                  <Field label="Workout Preference">
                    <select value={fitness.workout_preference}
                      onChange={e => setFitness(p => ({ ...p, workout_preference: e.target.value }))}
                      disabled={editSection !== 'fitness'}
                      className={selectCls(editSection === 'fitness')}>
                      <option value="" className="bg-dark-900">Select preference</option>
                      {['Gym','Home','Outdoor','Mixed','Online Classes'].map(w => (
                        <option key={w} value={w} className="bg-dark-900">{w}</option>
                      ))}
                    </select>
                  </Field>
                  <Field label="Sessions per Week">
                    <select value={fitness.workout_frequency}
                      onChange={e => setFitness(p => ({ ...p, workout_frequency: e.target.value }))}
                      disabled={editSection !== 'fitness'}
                      className={selectCls(editSection === 'fitness')}>
                      <option value="" className="bg-dark-900">Select frequency</option>
                      {[2,3,4,5,6,7].map(n => (
                        <option key={n} value={n} className="bg-dark-900">{n}x per week</option>
                      ))}
                    </select>
                  </Field>
                </div>

                <div className="grid grid-cols-2 gap-4">
                  <Field label="Available Time per Session">
                    <select value={fitness.available_time_mins}
                      onChange={e => setFitness(p => ({ ...p, available_time_mins: e.target.value }))}
                      disabled={editSection !== 'fitness'}
                      className={selectCls(editSection === 'fitness')}>
                      <option value="" className="bg-dark-900">Select duration</option>
                      {[
                        { label: '15–20 min', value: 20 },
                        { label: '30 min', value: 30 },
                        { label: '45 min', value: 45 },
                        { label: '60 min', value: 60 },
                        { label: '75 min', value: 75 },
                        { label: '90+ min', value: 90 },
                      ].map(({ label, value }) => (
                        <option key={value} value={value} className="bg-dark-900">{label}</option>
                      ))}
                    </select>
                  </Field>
                  <Field label="Timeline to Goal">
                    <select value={fitness.timeline_weeks}
                      onChange={e => setFitness(p => ({ ...p, timeline_weeks: e.target.value }))}
                      disabled={editSection !== 'fitness'}
                      className={selectCls(editSection === 'fitness')}>
                      <option value="" className="bg-dark-900">Select timeline</option>
                      {[
                        { label: '4 weeks', value: 4 },
                        { label: '8 weeks', value: 8 },
                        { label: '12 weeks', value: 12 },
                        { label: '16 weeks', value: 16 },
                        { label: '6 months', value: 24 },
                        { label: '1 year', value: 52 },
                      ].map(({ label, value }) => (
                        <option key={value} value={value} className="bg-dark-900">{label}</option>
                      ))}
                    </select>
                  </Field>
                </div>

                <Field label="Target Body Transformation">
                  <select value={fitness.target_transformation}
                    onChange={e => setFitness(p => ({ ...p, target_transformation: e.target.value }))}
                    disabled={editSection !== 'fitness'}
                    className={selectCls(editSection === 'fitness')}>
                    <option value="" className="bg-dark-900">Select target</option>
                    {['Slim & Toned','Lean Muscle','Bulk Up','Athletic Build','Improve Stamina','Stay Healthy'].map(t => (
                      <option key={t} value={t} className="bg-dark-900">{t}</option>
                    ))}
                  </select>
                </Field>

                <Field label="Medical Limitations / Injuries (optional)">
                  <textarea value={fitness.medical_limitations}
                    onChange={e => setFitness(p => ({ ...p, medical_limitations: e.target.value }))}
                    disabled={editSection !== 'fitness'}
                    placeholder="e.g., bad knees, lower back pain, shoulder injury…"
                    rows={3}
                    className={`${inputCls(editSection === 'fitness')} resize-none`} />
                </Field>
              </div>
            </SectionCard>

            {/* ── Preferences ─────────────────────────────────────── */}
            <SectionCard
              title="Nutrition & Preferences"
              icon={Utensils}
              isEditing={editSection === 'prefs'}
              onEdit={() => setEditSection(editSection === 'prefs' ? null : 'prefs')}
              onSave={savePrefs}
              onCancel={() => setEditSection(null)}
              saving={saveLoading}
              badge={!prefs.diet_type ? 'Incomplete' : null}
            >
              <div className="grid grid-cols-1 gap-4">
                <div className="grid grid-cols-2 gap-4">
                  <Field label="Diet Type">
                    <select value={prefs.diet_type}
                      onChange={e => setPrefs(p => ({ ...p, diet_type: e.target.value }))}
                      disabled={editSection !== 'prefs'}
                      className={selectCls(editSection === 'prefs')}>
                      <option value="" className="bg-dark-900">Select diet</option>
                      {['Standard','High Protein','Low Carb','Keto','Vegan','Vegetarian','Paleo','Mediterranean'].map(d => (
                        <option key={d} value={d} className="bg-dark-900">{d}</option>
                      ))}
                    </select>
                  </Field>
                  <Field label="Training Intensity">
                    <select value={prefs.intensity_pref}
                      onChange={e => setPrefs(p => ({ ...p, intensity_pref: e.target.value }))}
                      disabled={editSection !== 'prefs'}
                      className={selectCls(editSection === 'prefs')}>
                      <option value="" className="bg-dark-900">Select intensity</option>
                      {['Light','Moderate','Intense','Very Intense'].map(i => (
                        <option key={i} value={i} className="bg-dark-900">{i}</option>
                      ))}
                    </select>
                  </Field>
                </div>

                <Field label="Food Allergies / Restrictions (optional)">
                  <input type="text" value={prefs.food_allergies}
                    onChange={e => setPrefs(p => ({ ...p, food_allergies: e.target.value }))}
                    disabled={editSection !== 'prefs'}
                    placeholder="e.g., gluten, dairy, nuts, shellfish…"
                    className={inputCls(editSection === 'prefs')} />
                </Field>
              </div>
            </SectionCard>

            {/* ── Security ────────────────────────────────────────── */}
            <SectionCard
              title="Security"
              icon={Lock}
              isEditing={editSection === 'password'}
              onEdit={() => setEditSection(editSection === 'password' ? null : 'password')}
              onSave={savePassword}
              onCancel={() => { setEditSection(null); setPwData({ oldPassword:'', newPassword:'', confirmPassword:'' }); }}
              editLabel="Change Password"
              saving={saveLoading}
            >
              {editSection === 'password' ? (
                <div className="space-y-4">
                  {[
                    { name: 'oldPassword', label: 'Current Password',  ph: 'Enter current password' },
                    { name: 'newPassword', label: 'New Password',      ph: 'Min 8 characters' },
                    { name: 'confirmPassword', label: 'Confirm Password', ph: 'Repeat new password' },
                  ].map(({ name, label, ph }) => (
                    <Field key={name} label={label}>
                      <input type="password" value={pwData[name]} placeholder={ph}
                        onChange={e => setPwData(p => ({ ...p, [name]: e.target.value }))}
                        className={inputCls(true)} />
                    </Field>
                  ))}
                </div>
              ) : (
                <p className="text-gray-400 text-sm">
                  Use a strong password of at least 8 characters.
                </p>
              )}
            </SectionCard>

          </motion.div>
        </div>
      </div>
    </div>
  );
};

// ── Reusable Section Card ─────────────────────────────────────────────────────
const SectionCard = ({
  title, icon: Icon, isEditing, onEdit, onSave, onCancel,
  saving, editLabel = 'Edit', badge, children
}) => (
  <div className="card">
    <div className="flex items-center justify-between mb-6">
      <h3 className="font-bold text-white flex items-center gap-2">
        <Icon size={20} className="text-primary" />
        {title}
        {badge && (
          <span className="ml-2 px-2 py-0.5 bg-amber-500/20 text-amber-400 text-xs rounded-full">
            {badge}
          </span>
        )}
      </h3>

      {!isEditing ? (
        <button onClick={onEdit}
          className="flex items-center gap-2 px-3 py-1 bg-primary/20 text-primary rounded-lg text-sm hover:bg-primary/30 transition-colors">
          <Edit2 size={14} /> {editLabel}
        </button>
      ) : (
        <div className="flex gap-2">
          <button onClick={onCancel}
            className="flex items-center gap-1 px-3 py-1 bg-dark-700 text-gray-300 rounded-lg text-sm hover:bg-dark-600 transition-colors">
            <X size={14} /> Cancel
          </button>
          <button onClick={onSave} disabled={saving}
            className="flex items-center gap-1 px-3 py-1 bg-primary text-white rounded-lg text-sm hover:bg-secondary transition-colors disabled:opacity-50">
            <Save size={14} /> {saving ? 'Saving…' : 'Save'}
          </button>
        </div>
      )}
    </div>

    {children}
  </div>
);

export default Profile;
