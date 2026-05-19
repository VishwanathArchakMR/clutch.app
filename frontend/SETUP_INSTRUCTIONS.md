# CLUTCH Frontend - Setup Instructions

Complete step-by-step guide to get the frontend running.

## Prerequisites

- **Node.js** 16.0.0 or higher
- **npm** 7.0.0 or higher
- **Backend running** on http://localhost:5000
- **Git** (optional, for version control)

## Installation Steps

### 1. Navigate to Frontend Directory

```bash
cd C:\Users\vishw\OneDrive\Desktop\Clutch\frontend
```

### 2. Install Dependencies

```bash
npm install
```

**What this does:**
- Downloads all required packages
- Creates node_modules folder
- Installs development dependencies
- Generates package-lock.json

**Expected output:**
```
added X packages, and audited X packages in Xs
```

### 3. Create Environment File

```bash
cp .env.example .env
```

Or manually create `.env` with:
```
VITE_API_URL=http://localhost:5000
VITE_APP_NAME=CLUTCH
VITE_APP_VERSION=1.0.0
```

### 4. Start Development Server

```bash
npm run dev
```

**Expected output:**
```
VITE v5.0.8  ready in XXX ms

➜  Local:   http://localhost:3000/
➜  press h to show help
```

### 5. Open in Browser

Navigate to: `http://localhost:3000`

You should see the CLUTCH landing page.

## First Time Setup

### 1. Verify Backend is Running

Before proceeding, ensure your Node.js backend is running:

```bash
# In backend directory
npm run dev
```

Should show:
```
Server running on http://localhost:5000
Database connected ✓
```

### 2. Test Authentication

1. Click "Sign Up" or "Login"
2. Try demo account:
   - Email: `test@example.com`
   - Password: `SecurePass123`

If login fails, check:
- Backend is running
- API URL in .env is correct
- Browser console for errors (F12)

### 3. Explore Features

**Dashboard:**
- View stats and recommendations
- See sample charts and metrics

**Workouts:**
- Browse exercise library
- Use filters to find exercises
- View video previews (placeholders)

**Diets:**
- See nutrition plans
- View macro distribution

**Analytics:**
- Check progress charts
- View workout completion stats

**Profile:**
- Edit user information
- Change password
- View BMI and stats

**Admin Panel:**
- Available only with admin account
- Manage users, exercises, diets

## Troubleshooting

### Port 3000 Already in Use

**Error:** `EADDRINUSE: address already in use :::3000`

**Solution:**

Windows:
```bash
netstat -ano | findstr :3000
# Note the PID, then:
taskkill /PID <PID> /F
```

macOS/Linux:
```bash
lsof -ti:3000 | xargs kill -9
```

### Dependencies Installation Error

**Error:** `npm ERR! code ERESOLVE`

**Solution:**
```bash
npm install --legacy-peer-deps
```

### Backend Connection Error

**Error:** `Cannot reach API server`

**Checklist:**
- Is backend running? (`npm run dev` in backend folder)
- Is backend on port 5000?
- Is VITE_API_URL correct in .env?
- Are there CORS errors in browser console?

### Blank Screen or Errors

**Solution:**
1. Open browser DevTools (F12)
2. Check Console tab for errors
3. Check Network tab for API calls
4. Clear browser cache (Ctrl+Shift+Delete)
5. Hard refresh (Ctrl+F5)

### Build Fails

**Error:** `ERR! code 127`

**Solution:**
```bash
# Clear cache and reinstall
rm -rf node_modules package-lock.json
npm install
npm run dev
```

## Common Development Tasks

### Code Organization

All source files are in `src/`:
- `components/` - Reusable React components
- `pages/` - Full page components
- `services/` - API and authentication services
- `hooks/` - Custom React hooks
- `context/` - Context API stores
- `utils/` - Utility functions

### Adding New Component

1. Create file in `src/components/YourComponent.jsx`
2. Create reusable, prop-based component
3. Export as default
4. Import in pages as needed

Example:
```jsx
// src/components/NewCard.jsx
const NewCard = ({ title, children }) => {
  return (
    <div className="card">
      <h3 className="font-bold text-white">{title}</h3>
      {children}
    </div>
  );
};

export default NewCard;
```

### Adding New Page

1. Create file in `src/pages/NewPage.jsx`
2. Add route in `src/App.jsx`
3. Link from navigation

Example in App.jsx:
```jsx
<Route path="/newpage" element={<NewPage />} />
```

### Using API

All API calls use the `api` service:

```javascript
import api from '../services/api';

// GET
const response = await api.get('/workouts');

// POST
const response = await api.post('/workouts', { data });

// PUT
const response = await api.put('/workouts/1', { data });

// DELETE
await api.delete('/workouts/1');
```

## Production Build

### Build for Deployment

```bash
npm run build
```

This creates a `dist/` folder with optimized files.

### Preview Production Build

```bash
npm run preview
```

Opens production build preview on `http://localhost:4173`

### Deploy to Vercel

```bash
npm install -g vercel
vercel
# Follow prompts to connect and deploy
```

## Performance Tips

### Development
- Use React DevTools extension (Chrome/Firefox)
- Monitor Console for warnings
- Keep components focused and reusable

### Production
- Build before deploying: `npm run build`
- Assets automatically minified
- Tree-shaking removes unused code
- Images served with placeholders

## File Size Reference

After building:
```
dist/
├── index.html           ~5 KB
├── assets/
│   ├── index-xxxxx.js   ~200 KB (minified + gzipped)
│   └── index-xxxxx.css  ~30 KB (minified + gzipped)
└── favicon.svg
```

## Next Steps

### Customize Branding

1. Update `index.html` title and meta
2. Add logo in `public/`
3. Update colors in `tailwind.config.js`

### Add Features

1. Create API endpoints in backend
2. Add service functions in `src/services/`
3. Create components and pages
4. Wire up authentication if needed

### Connect Real Data

1. Update mock data in components
2. Replace with `useFetch` hooks
3. Handle loading and error states
4. Update TypeScript types (if using TS)

## Useful Commands

```bash
# Start development server
npm run dev

# Build for production
npm run build

# Preview production build
npm run preview

# Install new package
npm install package-name

# Update all packages
npm update

# Check for security vulnerabilities
npm audit

# Clean cache
npm cache clean --force
```

## Support & Help

### Documentation
- React: https://react.dev
- Tailwind: https://tailwindcss.com
- Vite: https://vitejs.dev
- Framer Motion: https://www.framer.com/motion/
- Recharts: https://recharts.org

### Check Browser Console
Press `F12` in browser to open DevTools and check Console tab for errors.

### Backend Issues
If you see API errors, check that backend is running and accessible at `http://localhost:5000/health`

## Git Commands (Optional)

```bash
# Initialize repository
git init

# Add all files
git add .

# Commit changes
git commit -m "Initial commit"

# Add remote
git remote add origin <github-url>

# Push to GitHub
git push -u origin main
```

## Final Checklist

- [ ] Node.js and npm installed
- [ ] Dependencies installed (`npm install`)
- [ ] .env file created
- [ ] Backend running on port 5000
- [ ] Frontend running on port 3000
- [ ] Can access http://localhost:3000
- [ ] Can login with demo account
- [ ] Can navigate between pages
- [ ] Dashboard loads charts
- [ ] API calls working (check Network tab)

## Congratulations! 🎉

Your CLUTCH frontend is ready to use. Start exploring and building!

---

**Questions? Check the README.md or backend documentation.**
