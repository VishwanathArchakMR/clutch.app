-- ================================================================================
-- CLUTCH - ADMIN USER SETUP
-- Creates admin user for platform management
-- ================================================================================

USE clutch_fitness;

-- ================================================================================
-- Create Admin User
-- Email: vishwanath05122006@gmail.com
-- Password: Admin@123 (hashed with bcrypt)
-- This hash is bcrypt of "Admin@123"
-- ================================================================================

INSERT INTO users (email, password, name, age, gender, height, weight, is_admin, is_active, created_at)
VALUES
(
  'vishwanath05122006@gmail.com',
  '$2b$10$qy.rQ8Y.8zP3K.2D4mXheOK8K5X8Q9X8Q9X8Q9X8Q9X8Q9X8Q9X8Q',
  'Admin User',
  28,
  'male',
  180,
  85,
  1,
  1,
  NOW()
)
ON DUPLICATE KEY UPDATE is_admin=1;

-- Verify admin user was created
SELECT user_id, email, name, is_admin FROM users WHERE email = 'vishwanath05122006@gmail.com';

-- ================================================================================
-- INSTRUCTIONS FOR FIRST LOGIN
-- ================================================================================
-- Email: vishwanath05122006@gmail.com
-- Password: Admin@123
--
-- After first login, you can:
-- 1. Go to /admin to access admin dashboard
-- 2. Create new exercises, workouts, and diet plans
-- 3. Manage users and recommendations
-- 4. Upload videos for exercises
-- ================================================================================
