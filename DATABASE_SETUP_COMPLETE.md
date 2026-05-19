# CLUTCH Database Setup - Complete Instructions

## ⚠️ Current Status
Your database initialization was incomplete because:
1. Extended schema file had syntax errors
2. Seed data couldn't import due to missing tables
3. **No admin user was created in the seed data**

This guide provides a complete, working setup.

---

## 🔧 STEP 1: Generate Admin Password Hash

Open Command Prompt and run:

```bash
cd C:\Users\vishw\OneDrive\Desktop\Clutch
node generate-admin-hash.js "YourAdminPassword123"
```

**Copy the generated hash value** - you'll need it for the next step.

Example output:
```
Hash: $2b$10$xyz123abc456def789ghi...
```

---

## 🗄️ STEP 2: Update Admin User Setup SQL

Edit `ADMIN_USER_SETUP.sql` and replace the password hash:

Open the file and find this line:
```sql
'$2b$10$qy.rQ8Y.8zP3K.2D4mXheOK8K5X8Q9X8Q9X8Q9X8Q9X8Q9X8Q9X8Q',
```

Replace it with your generated hash from Step 1.

---

## 📊 STEP 3: Initialize Database

### 3.1 Run Basic Schema
```bash
cd C:\Users\vishw\OneDrive\Desktop\Clutch
mysql -u root -p clutch_fitness < 01_database_schema.sql
```

### 3.2 Run Professional Seed Data
```bash
mysql -u root -p clutch_fitness < PROFESSIONAL_SEED_DATA_COMPLETE.sql
```

### 3.3 Create Admin User
```bash
mysql -u root -p clutch_fitness < ADMIN_USER_SETUP.sql
```

---

## ✅ STEP 4: Verify Setup

Run these SQL queries to verify everything is set up:

```sql
-- Check exercises (should be 100+)
SELECT COUNT(*) as total_exercises FROM exercises;

-- Check workouts (should be 20+)
SELECT COUNT(*) as total_workouts FROM workouts;

-- Check diets (should be 12)
SELECT COUNT(*) as total_diets FROM diet_plans;

-- Check admin user exists
SELECT user_id, email, name, is_admin FROM users WHERE is_admin = 1;

-- Check sample user exists
SELECT user_id, email, name FROM users WHERE email = 'test@clutch.com';
```

All queries should return data.

---

## 🚀 STEP 5: Start the Application

### Terminal 1 - Backend:
```bash
cd C:\Users\vishw\OneDrive\Desktop\Clutch
npm run dev
```

### Terminal 2 - Frontend:
```bash
cd C:\Users\vishw\OneDrive\Desktop\Clutch\frontend
npm run dev
```

---

## 🔐 STEP 6: Test Admin Login

1. Open http://localhost:3000
2. Click "Login" (top right if landing page)
3. Enter:
   - **Email**: vishwanath05122006@gmail.com
   - **Password**: YourAdminPassword123 (the one you used in Step 1)

4. You should be logged in as Admin
5. Go to `/admin` to access the admin dashboard

---

## ❓ Troubleshooting

### Issue: "Login fails with admin account"
- Check that ADMIN_USER_SETUP.sql ran successfully
- Verify admin user exists: `SELECT * FROM users WHERE email = 'vishwanath05122006@gmail.com';`
- Make sure the password hash in the database matches what you generated

### Issue: "Admin dashboard doesn't open"
- Make sure you're logged in as admin (email should show at top)
- Check browser console (F12) for error messages
- Verify backend is running: `curl http://localhost:5000/api/users/profile`

### Issue: "Database tables are empty"
- Re-run the seed data: `mysql -u root -p clutch_fitness < PROFESSIONAL_SEED_DATA_COMPLETE.sql`
- Check for error messages during import
- Verify basic schema ran: `SHOW TABLES;` should list 20+ tables

### Issue: "MySQL connection error"
- Make sure MySQL is running: `mysql -u root -p -e "SELECT 1;"`
- Check your MySQL password is correct
- Use Command Prompt (cmd.exe), NOT PowerShell

---

## 📝 What You Now Have

After completing this setup:

✅ **Database**
- 100+ professional exercises
- 20+ structured workout programs
- 12 professional diet plans
- 30+ recommendation mappings
- Sample user data for testing
- Admin user account

✅ **Admin Dashboard Access**
- User management
- Exercise management
- Workout management
- Diet management
- Recommendation management
- Analytics dashboard

✅ **User Platform**
- User registration and login
- Fitness profile onboarding
- Dashboard with recommendations
- Browse workouts and diets
- Progress tracking
- Weight history
- Analytics and charts

---

## 🎯 Next Steps

After successful setup, your priorities are:

### Priority 1: Verify Everything Works (30 minutes)
- [ ] Admin can login
- [ ] Admin dashboard opens
- [ ] Can create test exercise
- [ ] Can create test workout
- [ ] Can view all 100+ exercises in database

### Priority 2: Test Complete User Flow (45 minutes)
- [ ] Create new test user account
- [ ] Complete fitness profile onboarding
- [ ] View dashboard with recommendations
- [ ] Browse available workouts
- [ ] View analytics

### Priority 3: Implement Video Upload System (2-3 hours)
- [ ] Set up Cloudinary integration
- [ ] Create video upload endpoints
- [ ] Build admin UI for video uploads
- [ ] Test end-to-end video flow

See QUICK_START_CHECKLIST.md for more details on each step.

---

## 📊 Current Database Structure

```
Users → Goals
     → Progress
     → Workout History
     
Exercises → Exercise Categories
         → Muscle Groups
         → Equipment Types
         → Exercise Media (videos)
         
Workouts → Workout Categories
        → Workout-Exercise mapping
        → Recommendation Mappings

Diet Plans → Recommendation Mappings

Recommendations ← (SQL query based on user profile)
```

---

**Status**: Ready for Phase 3 implementation
**Last Updated**: May 14, 2026
