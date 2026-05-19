// ============================================================
// Auto-Seeder – runs after migrations at server startup
// Seeds workout programs if the table is empty.
// Diet plan data lives in CLUTCH_DIET_DATABASE.sql (MySQL).
// All inserts are idempotent (INSERT IGNORE).
// ============================================================

const db = require('./database');

// ── Helpers ──────────────────────────────────────────────────────
async function getGoalMap() {
  // Returns { weight_loss: id, muscle_gain: id, strength: id, ... }
  const map = {};
  try {
    const rows = await db.query('SELECT goal_id, goal_name, category FROM goals');
    for (const g of rows) {
      const key  = (g.category  || g.goal_name || '').toLowerCase().replace(/\s+/g, '_');
      const key2 = (g.goal_name || '').toLowerCase().replace(/\s+/g, '_');
      map[key]  = g.goal_id;
      map[key2] = g.goal_id;
    }
  } catch (_) {
    try {
      const rows = await db.query('SELECT goal_id, goal_name FROM goals');
      for (const g of rows) {
        const key = (g.goal_name || '').toLowerCase().replace(/\s+/g, '_');
        map[key] = g.goal_id;
      }
    } catch (_2) {}
  }
  return map;
}

async function countTable(table) {
  try {
    const r = await db.query(`SELECT COUNT(*) AS n FROM \`${table}\``);
    return r[0].n;
  } catch (_) { return -1; }
}

// ── Workout Programs Seed ─────────────────────────────────────────
async function seedWorkoutPrograms(goalMap) {
  const existing = await countTable('workouts');
  if (existing > 5) { console.log('  [seed] workouts already populated, skipping'); return; }

  console.log('  [seed] Seeding workout programs…');

  const programs = [
    // WEIGHT LOSS
    { goal_cat:'weight_loss', name:'HIIT Fat Blast',           cat:'HIIT',           diff:'Intermediate', dur:30, cal:420, fl:'Intermediate', tg:'Weight Loss', desc:'High-intensity interval training to maximise calorie burn in minimal time.',            freq:'4x per week' },
    { goal_cat:'weight_loss', name:'Cardio Shred',             cat:'Cardio',         diff:'Beginner',     dur:45, cal:360, fl:'Beginner',     tg:'Weight Loss', desc:'Steady-state and mixed cardio sessions to build aerobic base and burn fat.',           freq:'3–4x per week' },
    { goal_cat:'weight_loss', name:'Fat Burn Circuit',         cat:'Circuit',        diff:'Intermediate', dur:35, cal:450, fl:'Intermediate', tg:'Weight Loss', desc:'Full-body circuit training with minimal rest for maximum metabolic effect.',            freq:'3x per week' },
    { goal_cat:'weight_loss', name:'Tabata Blast',             cat:'HIIT',           diff:'Advanced',     dur:25, cal:500, fl:'Advanced',     tg:'Weight Loss', desc:'4-minute Tabata intervals targeting full-body fat loss at maximum intensity.',          freq:'4x per week' },
    // MUSCLE GAIN
    { goal_cat:'muscle_gain', name:'Push Pull Legs (PPL)',     cat:'Push/Pull/Legs', diff:'Intermediate', dur:60, cal:380, fl:'Intermediate', tg:'Muscle Gain', desc:'Classic PPL split targeting all major muscle groups across 6 weekly sessions.',       freq:'6x per week' },
    { goal_cat:'muscle_gain', name:'Upper Lower Split',        cat:'Upper/Lower',    diff:'Intermediate', dur:55, cal:350, fl:'Intermediate', tg:'Muscle Gain', desc:'Alternating upper and lower body sessions for balanced hypertrophy.',                  freq:'4x per week' },
    { goal_cat:'muscle_gain', name:'Hypertrophy Program',     cat:'Hypertrophy',    diff:'Advanced',     dur:70, cal:420, fl:'Advanced',     tg:'Muscle Gain', desc:'Advanced hypertrophy-focused program using progressive overload techniques.',           freq:'5x per week' },
    { goal_cat:'muscle_gain', name:'Beginner Muscle Builder',  cat:'Full Body',      diff:'Beginner',     dur:45, cal:280, fl:'Beginner',     tg:'Muscle Gain', desc:'Full-body workouts building the first muscular foundation for beginners.',             freq:'3x per week' },
    // STRENGTH
    { goal_cat:'strength',    name:'Starting Strength',        cat:'Powerlifting',   diff:'Beginner',     dur:50, cal:300, fl:'Beginner',     tg:'Strength',    desc:'Barbell-based compound movements: squat, deadlift, bench press, overhead press.',     freq:'3x per week' },
    { goal_cat:'strength',    name:'Power Strength Program',   cat:'Powerlifting',   diff:'Advanced',     dur:75, cal:400, fl:'Advanced',     tg:'Strength',    desc:'Advanced powerlifting program with periodisation for maximum strength gains.',         freq:'4x per week' },
    { goal_cat:'strength',    name:'5×5 Strength',             cat:'Strength',       diff:'Intermediate', dur:60, cal:350, fl:'Intermediate', tg:'Strength',    desc:'Classic 5×5 protocol for consistent, measurable strength progressions.',              freq:'3x per week' },
    // ENDURANCE
    { goal_cat:'endurance',   name:'Cardio Endurance Program', cat:'Cardio',         diff:'Intermediate', dur:50, cal:400, fl:'Intermediate', tg:'Endurance',   desc:'Progressive cardio program building aerobic capacity over 8 weeks.',                  freq:'4x per week' },
    { goal_cat:'endurance',   name:'Athletic Conditioning',    cat:'Athletic',       diff:'Advanced',     dur:60, cal:480, fl:'Advanced',     tg:'Endurance',   desc:'Sports-specific conditioning combining strength, speed, and endurance.',              freq:'5x per week' },
    { goal_cat:'endurance',   name:'Stamina Builder',          cat:'Circuit',        diff:'Beginner',     dur:40, cal:320, fl:'Beginner',     tg:'Endurance',   desc:'Beginner-friendly endurance program building stamina from the ground up.',            freq:'3x per week' },
    // FLEXIBILITY
    { goal_cat:'flexibility', name:'Mobility & Recovery',      cat:'Mobility',       diff:'Beginner',     dur:35, cal:150, fl:'Beginner',     tg:'Flexibility', desc:'Comprehensive mobility and flexibility work for injury prevention and recovery.',      freq:'5x per week' },
    { goal_cat:'flexibility', name:'Yoga Flow',                cat:'Yoga',           diff:'Beginner',     dur:45, cal:180, fl:'Beginner',     tg:'Flexibility', desc:'Dynamic yoga sequences improving flexibility, balance, and mind-body connection.',     freq:'4x per week' },
    { goal_cat:'flexibility', name:'Advanced Mobility',        cat:'Mobility',       diff:'Intermediate', dur:40, cal:200, fl:'Intermediate', tg:'Flexibility', desc:'Advanced mobility targeting joint health, movement quality, and active recovery.',      freq:'4x per week' },
    // STAY FIT
    { goal_cat:'stay_fit',    name:'Full Body Workout',        cat:'Full Body',      diff:'Intermediate', dur:50, cal:320, fl:'Intermediate', tg:'Stay Fit',    desc:'Balanced full-body sessions hitting all major muscle groups twice per week.',          freq:'3x per week' },
    { goal_cat:'stay_fit',    name:'Lean Body Program',        cat:'Circuit',        diff:'Intermediate', dur:45, cal:350, fl:'Intermediate', tg:'Stay Fit',    desc:'Combination of resistance and cardio to maintain and improve body composition.',       freq:'4x per week' },
    { goal_cat:'stay_fit',    name:'Functional Fitness',       cat:'Functional',     diff:'Beginner',     dur:40, cal:280, fl:'Beginner',     tg:'Stay Fit',    desc:'Movement-based training for real-world functional strength and fitness.',              freq:'3x per week' },
    { goal_cat:'stay_fit',    name:'Home Bodyweight Training', cat:'Bodyweight',     diff:'Beginner',     dur:30, cal:250, fl:'Beginner',     tg:'Stay Fit',    desc:'Equipment-free bodyweight workouts you can do anywhere at home.',                     freq:'4x per week' },
    { goal_cat:'stay_fit',    name:'Core Strength Program',    cat:'Core',           diff:'Intermediate', dur:25, cal:200, fl:'Intermediate', tg:'Stay Fit',    desc:'Dedicated core strengthening for stability, posture, and athletic performance.',       freq:'5x per week' },
  ];

  for (const p of programs) {
    const goalId = goalMap[p.goal_cat] || null;
    try {
      await db.query(`
        INSERT IGNORE INTO workouts
          (workout_name, description, duration_minutes, difficulty, estimated_calories,
           goal_id, category, target_goal, fitness_level, recommended_frequency, is_active)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)
      `, [p.name, p.desc, p.dur, p.diff, p.cal, goalId, p.cat, p.tg, p.fl, p.freq]);
    } catch (_) {
      try {
        await db.query(
          `INSERT IGNORE INTO workouts (workout_name, description, duration_minutes, difficulty, estimated_calories, goal_id, is_active) VALUES (?, ?, ?, ?, ?, ?, 1)`,
          [p.name, p.desc, p.dur, p.diff, p.cal, goalId]
        );
      } catch (_2) {}
    }
  }
  console.log(`  [seed] Seeded ${programs.length} workout programs ✓`);
}

// ── Main entry ────────────────────────────────────────────────────
async function runSeed() {
  console.log('[seed] Running auto-seed…');
  try {
    const goalMap = await getGoalMap();
    if (Object.keys(goalMap).length === 0) {
      console.warn('[seed] No goals found in DB – skipping seed (goals table may be empty)');
      return;
    }
    await seedWorkoutPrograms(goalMap);
    console.log('[seed] Auto-seed complete ✓');
  } catch (e) {
    console.error('[seed] Seed error (server will continue):', e.message);
  }
}

module.exports = { runSeed };
