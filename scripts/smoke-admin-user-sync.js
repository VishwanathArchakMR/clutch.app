/* eslint-disable no-console */
const axios = require('axios');

const API = process.env.API_BASE || 'http://localhost:5000/api';
const ADMIN_EMAIL = process.env.ADMIN_EMAIL;
const ADMIN_PASSWORD = process.env.ADMIN_PASSWORD;
const USER_EMAIL = process.env.USER_EMAIL;
const USER_PASSWORD = process.env.USER_PASSWORD;

const pretty = (obj) => JSON.stringify(obj, null, 2);

async function login(email, password) {
  const res = await axios.post(`${API}/auth/login`, { email, password });
  return {
    token: res.data?.tokens?.accessToken,
    user: res.data?.data
  };
}

async function getWithToken(path, token) {
  const res = await axios.get(`${API}${path}`, {
    headers: { Authorization: `Bearer ${token}` }
  });
  return res.data;
}

async function run() {
  console.log(`Using API: ${API}`);

  if (!ADMIN_EMAIL || !ADMIN_PASSWORD) {
    console.error('Missing ADMIN_EMAIL / ADMIN_PASSWORD env vars');
    process.exit(1);
  }

  const report = {
    startedAt: new Date().toISOString(),
    checks: []
  };

  try {
    const admin = await login(ADMIN_EMAIL, ADMIN_PASSWORD);
    report.checks.push({ name: 'admin_login', ok: !!admin.token, user: admin.user?.email, role: admin.user?.role });

    const adminPaths = [
      '/admin/dashboard/stats',
      '/admin/exercises?page=1&limit=5',
      '/admin/workouts?page=1&limit=5',
      '/admin/diet-plans?page=1&limit=5',
      '/admin/recommendations/mappings?page=1&limit=5',
      '/admin/users?page=1&limit=5'
    ];

    for (const p of adminPaths) {
      try {
        const data = await getWithToken(p, admin.token);
        report.checks.push({ name: `admin_${p}`, ok: !!data?.success, count: Array.isArray(data?.data) ? data.data.length : undefined });
      } catch (e) {
        report.checks.push({ name: `admin_${p}`, ok: false, error: e.response?.data?.message || e.message });
      }
    }

    if (USER_EMAIL && USER_PASSWORD) {
      const user = await login(USER_EMAIL, USER_PASSWORD);
      report.checks.push({ name: 'user_login', ok: !!user.token, user: user.user?.email, role: user.user?.role });

      const userPaths = [
        '/workouts?page=1&limit=5',
        '/diets?page=1&limit=5',
        '/recommendations/workouts?limit=5',
        '/recommendations/diets',
        '/analytics/dashboard?days=30',
        '/progress/summary?days=30'
      ];

      for (const p of userPaths) {
        try {
          const data = await getWithToken(p, user.token);
          report.checks.push({ name: `user_${p}`, ok: !!data?.success, count: Array.isArray(data?.data) ? data.data.length : undefined });
        } catch (e) {
          report.checks.push({ name: `user_${p}`, ok: false, error: e.response?.data?.message || e.message });
        }
      }
    } else {
      report.checks.push({ name: 'user_checks_skipped', ok: true, note: 'Set USER_EMAIL and USER_PASSWORD to run user flow checks.' });
    }

    report.finishedAt = new Date().toISOString();
    report.passed = report.checks.every((c) => c.ok);

    console.log(pretty(report));
    if (!report.passed) process.exit(2);
  } catch (err) {
    console.error('Smoke test failed hard:', err.response?.data || err.message);
    process.exit(3);
  }
}

run();
