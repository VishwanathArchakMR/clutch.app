# CLUTCH Frontend

Modern, responsive React frontend for the CLUTCH Fitness Management & Workout Recommendation System.

## Features

### Public Pages
- **Landing Page** - Hero section with features and CTAs
- **Login** - JWT authentication with validation
- **Signup** - User registration with health metrics
- **About** - Project information and tech stack

### Authenticated Pages
- **Dashboard** - Overview with stats, charts, and recommendations
- **Workouts** - Exercise library with filtering and search
- **Diets** - Nutrition plans with macro visualization
- **Analytics** - Progress tracking with detailed charts
- **Profile** - User information and settings
- **Admin Dashboard** - System management tools

### Components
- **StatCard** - Metric display with icons
- **WorkoutCard** - Exercise card with video preview
- **ExerciseCard** - Detailed exercise information
- **DietCard** - Nutrition plan visualization
- **ProgressChart** - Weight/calorie progress charts
- **BarChart** - Workout completion metrics
- **PieChart** - Macro distribution visualization

### Features
- ✅ JWT Authentication with token refresh
- ✅ Protected routes and role-based access
- ✅ Responsive design (mobile, tablet, desktop)
- ✅ Dark modern theme
- ✅ Smooth animations (Framer Motion)
- ✅ Advanced charts (Recharts)
- ✅ Form validation
- ✅ API integration layer
- ✅ Context API for state management
- ✅ Custom hooks

## Tech Stack

- **React** 18.2.0
- **React Router** 6.20.0
- **Tailwind CSS** 3.3.6
- **Framer Motion** 10.16.4
- **Recharts** 2.10.3
- **Axios** 1.6.2
- **Vite** 5.0.8

## Project Structure

```
frontend/
├── public/
│   └── index.html
├── src/
│   ├── components/
│   │   ├── Navbar.jsx
│   │   ├── StatCard.jsx
│   │   ├── WorkoutCard.jsx
│   │   ├── ExerciseCard.jsx
│   │   ├── DietCard.jsx
│   │   ├── ProgressChart.jsx
│   │   ├── BarChartComponent.jsx
│   │   └── PieChartComponent.jsx
│   ├── context/
│   │   └── AuthContext.jsx
│   ├── hooks/
│   │   ├── useAuth.js
│   │   └── useFetch.js
│   ├── pages/
│   │   ├── Landing.jsx
│   │   ├── Login.jsx
│   │   ├── Signup.jsx
│   │   ├── About.jsx
│   │   ├── Dashboard.jsx
│   │   ├── Workouts.jsx
│   │   ├── Diets.jsx
│   │   ├── Analytics.jsx
│   │   ├── Profile.jsx
│   │   ├── NotFound.jsx
│   │   └── Admin/
│   │       └── AdminDashboard.jsx
│   ├── services/
│   │   ├── api.js
│   │   └── authService.js
│   ├── utils/
│   │   ├── constants.js
│   │   ├── formatters.js
│   │   └── validators.js
│   ├── App.jsx
│   ├── index.css
│   └── index.jsx
├── package.json
├── vite.config.js
├── tailwind.config.js
├── postcss.config.js
└── .env.example
```

## Installation

### Prerequisites
- Node.js 16+ and npm

### Setup

1. **Install dependencies:**
```bash
cd frontend
npm install
```

2. **Create environment file:**
```bash
cp .env.example .env
```

3. **Update .env with your API URL:**
```
VITE_API_URL=http://localhost:5000
```

4. **Start development server:**
```bash
npm run dev
```

Server will run at `http://localhost:3000`

## Development

### Available Scripts

```bash
# Start development server
npm run dev

# Build for production
npm run build

# Preview production build
npm run preview
```

### Styling

- **Tailwind CSS** for utility classes
- **Dark theme** with CSS variables
- **Responsive** breakpoints: sm (640px), md (768px), lg (1024px)
- **Custom colors**: primary (#3b82f6), secondary (#1e40af), success (#10b981)

### API Integration

All API calls go through the `api.js` service with automatic:
- Authorization header injection
- Token refresh on 401
- Error handling
- Request/response interceptors

### Authentication Flow

1. User signs up/logs in
2. JWT tokens stored in localStorage
3. Access token sent with each request
4. Refresh token used to get new access token
5. Protected routes redirect to login if unauthorized

### Form Validation

Custom validators in `utils/validators.js`:
- Email validation
- Password strength checking
- Age/height/weight validation
- Form-level validation

## Demo Account

Test the system with:
- **Email:** test@example.com
- **Password:** SecurePass123

## Responsive Design

### Mobile First Approach
- Mobile optimized by default
- Tablet and desktop enhancements
- Touch-friendly buttons (min 44px)
- Mobile navigation with burger menu

### Breakpoints
- **sm:** 640px
- **md:** 768px
- **lg:** 1024px
- **xl:** 1280px

## Performance

- Code splitting with React Router
- Image optimization with placeholders
- Lazy loading for components
- Efficient re-renders with React hooks
- CSS minification with Tailwind

## Browser Support

- Chrome (latest)
- Firefox (latest)
- Safari (latest)
- Edge (latest)

## Deployment

### Build for Production

```bash
npm run build
```

Creates optimized build in `dist/` folder.

### Deploy to Vercel (Recommended)

```bash
npm i -g vercel
vercel
```

### Deploy to Netlify

1. Connect GitHub repository
2. Set build command: `npm run build`
3. Set publish directory: `dist`

## Environment Variables

```
VITE_API_URL          # Backend API URL (default: http://localhost:5000)
VITE_APP_NAME         # App name for branding
VITE_APP_VERSION      # Current version
```

## Troubleshooting

### Port 3000 Already in Use
```bash
# Windows
netstat -ano | findstr :3000
taskkill /PID <PID> /F

# macOS/Linux
lsof -ti:3000 | xargs kill -9
```

### CORS Errors
Ensure backend has CORS configured for `http://localhost:3000`

### API Connection Issues
Check that backend is running on `http://localhost:5000`

## File Upload (Future)

Video uploads for exercises will use:
- Drag-and-drop interface
- Progress indicators
- Error handling
- File validation

## Future Enhancements

- [ ] Social features (follow, share)
- [ ] Workout history tracking
- [ ] Advanced filters and search
- [ ] Video streaming integration
- [ ] Payment integration
- [ ] Mobile app (React Native)
- [ ] Push notifications
- [ ] Real-time updates (WebSocket)
- [ ] Dark/Light mode toggle
- [ ] Multi-language support

## Contributing

1. Create feature branch
2. Make changes
3. Test thoroughly
4. Submit pull request

## License

Proprietary - CLUTCH 2026

## Support

For issues or questions, contact the development team.

---

**Built with precision. Designed for performance. Made in 2026.**
