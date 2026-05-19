-- ================================================================================
-- CLUTCH - Add is_admin column to users table
-- This adds the missing column needed for admin functionality
-- ================================================================================

USE clutch_fitness;

-- Add is_admin column if it doesn't exist
ALTER TABLE users ADD COLUMN IF NOT EXISTS is_admin BOOLEAN DEFAULT 0;

-- Verify the column was added
DESCRIBE users;

-- Now create the admin user
INSERT INTO users (email, password, name, age, gender, height, weight, is_admin, is_active, created_at)
VALUES ('vishwanath05122006@gmail.com', '$2b$10$qy.rQ8Y.8zP3K.2D4mXheOK8K5X8Q9X8Q9X8Q9X8Q9X8Q9X8Q9X8Q', 'Admin User', 28, 'male', 180, 85, 1, 1, NOW())
ON DUPLICATE KEY UPDATE is_admin=1;

-- Verify admin user was created
SELECT user_id, email, name, is_admin FROM users WHERE email = 'vishwanath05122006@gmail.com';
