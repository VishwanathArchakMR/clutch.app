# Login Debugging Guide

## Problem: "Signing in" but stuck, not entering dashboard

The login is stuck on the loading state. Let's debug this step by step.

---

## Step 1: Open Browser DevTools

Press `F12` to open Developer Tools

---

## Step 2: Check Console Tab

Go to **Console** tab and look for these log messages:

### ✅ Expected Successful Flow:

```
Login Page: Starting login with: {email: "your@email.com"}
Auth Service: Logging in with email: your@email.com
Auth Service: Full response: {data: {...}}
Auth Service: User data: {user_id: 1, name: "Your Name", ...}
Auth Service: Tokens: {accessToken: "...", refreshToken: "..."}
Auth Service: Saving tokens
Auth Service: Saving user data
AuthContext: Starting login for: your@email.com
AuthContext: Login response received: {user: {...}, tokens: {...}}
AuthContext: Setting user: {user_id: 1, name: "Your Name", ...}
Login Page: Login successful, response: {...}
Login Page: Navigating to dashboard
ProtectedRoute: checking auth {isAuthenticated: true, user: {...}, loading: false}
ProtectedRoute: Access granted
```

---

## Step 3: Check Network Tab

1. Click **Network** tab
2. Try logging in
3. Find `/auth/login` request
4. Check the response

### ✅ Expected Response:
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "user_id": 1,
    "name": "Your Name",
    "email": "your@email.com",
    "fitness_level": "Beginner",
    "bmi": 23.1,
    "active_goals": 2,
    "total_workouts": 5
  },
  "tokens": {
    "accessToken": "eyJhbGc...",
    "refreshToken": "eyJhbGc..."
  }
}
```

---

## Common Issues & Fixes

### ❌ Issue 1: "Invalid email or password"

**Solution:**
- Double-check your email and password
- Make sure CAPS LOCK is OFF
- Use exact email you registered with

### ❌ Issue 2: "Account has been deactivated"

**Solution:**
- Account was marked inactive in database
- Register a new account
- Or contact admin to reactivate

### ❌ Issue 3: Console shows error about tokens

**Console Error:**
```
Auth Service: Missing tokens in response
Auth Service: Saving registration tokens
```

**Solution:**
- Backend might not be returning tokens
- Check backend logs
- Restart backend server

### ❌ Issue 4: "Not authenticated, redirecting to login"

**Console shows:**
```
ProtectedRoute: checking auth {isAuthenticated: false, user: null, loading: false}
ProtectedRoute: Not authenticated, redirecting to login
```

**Solution:**
- User data not saved to localStorage
- Check if tokens are in localStorage (see Step 4 below)
- Clear localStorage and try again

---

## Step 4: Check localStorage

1. In DevTools, go to **Application** tab
2. Find **Local Storage** in left sidebar
3. Click on `http://localhost:3000`

### ✅ Should have these keys:

```
✅ accessToken: "eyJhbGc..."
✅ refreshToken: "eyJhbGc..."
✅ user: '{"user_id":1,"name":"Your Name","email":"your@email.com",...}'
```

If these are missing:
- Tokens not being saved properly
- Check console for "Saving tokens" message

---

## Step 5: Manually Test Login Flow

### Test Credentials:
```
Email:    test@example.com
Password: SecurePass123
```

Or use your newly registered account:
```
Email:    your@email.com
Password: Your password
```

---

## Full Debugging Checklist

- [ ] Backend running on `http://localhost:5000` (check health endpoint)
- [ ] Frontend running on `http://localhost:3000`
- [ ] Email is correct and lowercase
- [ ] Password is correct (case-sensitive!)
- [ ] Console shows "Auth Service: Saving tokens"
- [ ] localStorage has accessToken, refreshToken, and user
- [ ] No error messages in console
- [ ] Network tab shows 200 response from /auth/login

---

## Complete Fresh Start

If still stuck, try a complete reset:

### 1. Clear Browser Data
```
Press: Ctrl+Shift+Delete
Select: All time
Check: Cookies, Cached images/files
Click: Clear data
```

### 2. Close and Reopen Browser
- Completely close the browser
- Reopen it
- Go to http://localhost:3000

### 3. Try Test Account
```
Email:    test@example.com
Password: SecurePass123
```

### 4. If Still Failing
- Close frontend: `Ctrl+C` in terminal
- Close backend: `Ctrl+C` in terminal
- Restart backend: `npm run dev`
- Restart frontend: `npm run dev`
- Try again

---

## What Each Console Log Means

| Log | Meaning |
|-----|---------|
| "Starting login with" | Login form submitted |
| "Logging in with email" | Sending request to backend |
| "Full response" | Backend returned a response |
| "User data" | User information extracted |
| "Tokens" | Auth tokens extracted |
| "Saving tokens" | Storing tokens in browser |
| "Saving user data" | Storing user in browser |
| "Setting user" | React state updated |
| "Navigating to dashboard" | Navigation triggered |
| "Access granted" | You're authorized |

---

## Expected Time:

With proper tokens and user data saved:
- Page should refresh within 1-2 seconds
- Dashboard should load immediately
- No "Signing in" spinner

---

## Still Stuck?

Check these:

1. **Backend Running?**
   ```bash
   Open: http://localhost:5000/health
   Should show: Response
   ```

2. **Database Connected?**
   Check backend console:
   ```
   Server running on http://localhost:5000
   Database connected ✓
   ```

3. **Credentials Correct?**
   Try: `test@example.com` / `SecurePass123`

4. **Try Demo Account First**
   Before testing new accounts, login with demo account to verify flow

---

## Advanced: Check localStorage Directly

In browser console:
```javascript
// Check tokens
console.log('Access:', localStorage.getItem('accessToken') ? 'Saved ✓' : 'Missing ✗');
console.log('Refresh:', localStorage.getItem('refreshToken') ? 'Saved ✓' : 'Missing ✗');

// Check user
const user = JSON.parse(localStorage.getItem('user'));
console.log('User:', user);

// Clear all
localStorage.clear();
```

---

**The key is checking the console logs to see where the flow breaks!** 🔍
