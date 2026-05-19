const bcrypt = require('bcrypt');

/**
 * Generate bcrypt hash for admin password
 * Run this script to generate the hashed password for the admin user
 *
 * Usage: node generate-admin-hash.js [password]
 * Example: node generate-admin-hash.js "Admin@123"
 */

const password = process.argv[2] || 'Admin@123';

bcrypt.hash(password, 10, (err, hash) => {
  if (err) {
    console.error('Error generating hash:', err);
    process.exit(1);
  }

  console.log('\n' + '='.repeat(80));
  console.log('BCRYPT PASSWORD HASH GENERATED');
  console.log('='.repeat(80));
  console.log(`\nPassword: ${password}`);
  console.log(`Hash: ${hash}`);
  console.log('\nUse this hash in the SQL INSERT statement:');
  console.log(`INSERT INTO users (email, password, name, age, gender, height, weight, is_admin, is_active, created_at)`);
  console.log(`VALUES ('vishwanath05122006@gmail.com', '${hash}', 'Admin User', 28, 'male', 180, 85, 1, 1, NOW());`);
  console.log('\n' + '='.repeat(80) + '\n');
});
