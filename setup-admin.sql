-- ============================================================
-- CLUTCH Admin Setup Script
-- ============================================================

-- Step 1: Add is_admin column to users table (if it doesn't exist)
ALTER TABLE users ADD COLUMN is_admin TINYINT(1) DEFAULT 0;

-- Step 2: Make the current user an admin
UPDATE users SET is_admin = 1 WHERE email = 'vishwanath05122006@gmail.com';

-- Step 3: Verify the change
SELECT user_id, email, is_admin FROM users WHERE email = 'vishwanath05122006@gmail.com';

-- Done! Your user is now admin.
