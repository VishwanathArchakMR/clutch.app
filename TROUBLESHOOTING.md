# CLUTCH - Troubleshooting Guide

## 400 Bad Request on Registration

### Problem
Getting "Failed to load resource: the server responded with a status of 400 (Bad Request)" when trying to register.

### Causes & Solutions

#### 1. **Password Validation Error** (Most Common)

The password must meet these requirements:
- ✅ At least 8 characters
- ✅ At least 1 UPPERCASE letter (A-Z)
- ✅ At least 1 lowercase letter (a-z)
- ✅ At least 1 digit (0-9)
- ✅ No special characters required

**Valid Password Examples:**
- ✅ `SecurePass123`
- ✅ `MyPassword456`
- ✅ `FitnessGoal789`

**Invalid Password Examples:**
- ❌ `password123` (no uppercase)
- ❌ `PASSWORD123` (no lowercase)
- ❌ `Password` (no digit)
- ❌ `Pass1` (too short)

#### 2. **Email Format Invalid**

Email must be in proper format:
- ✅ `user@example.com`
- ✅ `john.doe@company.co.uk`
- ❌ `userexample.com` (missing @)
- ❌ `user@.com` (invalid domain)

#### 3. **Missing Required Fields**

All of these are required:
- [ ] Name (2-100 characters)
- [ ] Email (valid format)
- [ ] Password (see requirements above)
- [ ] Age (13-120)
- [ ] Gender (male/female/other)
- [ ] Height (50-300 cm)
- [ ] Weight (20-500 kg)

#### 4. **Age Validation**

Age must be between 13 and 120:
- ✅ `25`
- ✅ `18`
- ❌ `10` (too young)
- ❌ `150` (too old)

#### 5. **Height/Weight Validation**

- Height: 50-300 cm
  - ✅ `180` (for 180 cm / ~5'11")
  - ❌ `30` (too short)
  
- Weight: 20-500 kg
  - ✅ `75` (for 75 kg / ~165 lbs)
  - ❌ `10` (too light)

### How to Debug

#### Step 1: Open Browser DevTools
Press `F12` to open Developer Tools

#### Step 2: Go to Console Tab
Click on "Console" tab to see logged messages

#### Step 3: Fill Form and Submit
Watch the console for detailed error messages

#### Step 4: Check Network Tab
1. Click "Network" tab
2. Fill the signup form and submit
3. Look for the `/auth/register` request
4. Click on it to see the request/response details
5. Check "Response" to see exact error message

### Example Debug Output

**In Console:**
```
Submitting registration data: {
  name: "John Doe",
  email: "john@example.com",
  password: "MyPassword123",
  age: 25,
  gender: "male",
  height: 180,
  weight: 75
}
```

**In Network Response (if error):**
```json
{
  "success": false,
  "message": "Password must be at least 8 characters with uppercase, lowercase, and number"
}
```

### Common Error Messages

| Error Message | Solution |
|---------------|----------|
| Missing required fields | Fill in ALL fields (name, email, password, age, gender, height, weight) |
| Invalid email format | Check email has @ and domain (example@test.com) |
| Password must be at least 8 characters... | Use a stronger password with uppercase, lowercase, and numbers |
| Email already registered | Use a different email address |
| Invalid age, height, or weight | Check values are in valid ranges |

### Valid Test Registration

Use these values to successfully register:

```
Name:     John Doe
Email:    johndoe@example.com
Password: SecurePass123
Age:      25
Gender:   male
Height:   180
Weight:   75
```

Or with custom values (password must follow rules):

```
Name:     Your Name
Email:    yourname@example.com
Password: YourPass123        ← Must have Upper, lower, numbers
Age:      Your Age (13-120)
Gender:   male/female/other
Height:   Your Height (50-300 cm)
Weight:   Your Weight (20-500 kg)
```

## Login Issues

### 401 Unauthorized

**Problem:** "Invalid email or password"

**Solutions:**
1. Use correct demo email: `test@example.com`
2. Use correct demo password: `SecurePass123`
3. Check CAPS LOCK is OFF
4. Make sure database has sample data

### 403 Account Inactive

**Problem:** "Account has been deactivated"

**Solution:** Try a different account or register a new one

## Connection Issues

### Cannot Connect to Backend

**Error:** "Cannot reach API server" or no response

**Checklist:**
1. ✅ Backend is running? 
   ```bash
   cd src
   npm run dev
   ```
   Should show: `Server running on http://localhost:5000`

2. ✅ Check on port 5000?
   Open `http://localhost:5000/health` in browser
   Should show a response

3. ✅ Frontend .env correct?
   Check `frontend/.env`:
   ```
   VITE_API_URL=http://localhost:5000
   ```

4. ✅ CORS configured?
   Backend should have CORS enabled for localhost:3000

### Fix Backend Connection

```bash
# Stop frontend
# (Press Ctrl+C in frontend terminal)

# Go to backend directory
cd src

# Reinstall if needed
npm install

# Start backend with detailed logging
npm run dev

# You should see:
# Server running on http://localhost:5000
# Database connected ✓
```

Then restart frontend:
```bash
cd frontend
npm run dev
```

## Clear Data & Start Fresh

### Clear Browser Storage

1. Open DevTools (F12)
2. Go to "Application" tab
3. Find "Local Storage"
4. Select `http://localhost:3000`
5. Clear all items
6. Refresh page

### Reset Database (if needed)

```bash
# In backend directory (src/)
# Re-run the SQL files:
mysql -u root -p < ../01_database_schema.sql
mysql -u root -p < ../02_DROP_AND_RECREATE.sql
mysql -u root -p < ../03_analytics_queries.sql
```

## Performance Issues

### Slow Loading

1. Check Network tab in DevTools
2. Look for slow requests
3. Ensure backend is running locally (not remote)
4. Check internet connection

### Blank Screen

1. Open Console (F12)
2. Look for red errors
3. Clear cache: `Ctrl+Shift+Delete`
4. Hard refresh: `Ctrl+F5`
5. Close and reopen browser

## Need More Help?

Check these files:
- `frontend/SETUP_INSTRUCTIONS.md` - Setup guide
- `frontend/README.md` - Frontend docs
- `src/README.md` - Backend docs
- `COMPLETE_PROJECT_SUMMARY.md` - Full project info

### Enable Debug Logging

The frontend now includes console logs. Check browser console for:
- "Submitting registration data: ..."
- "Auth Service: Registration successful"
- "Login error: ..."

These help identify exactly what's being sent and where it fails.

---

**Try registering with the test values above and check the console for specific error messages!**
