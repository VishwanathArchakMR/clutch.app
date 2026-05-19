# CLUTCH - API Testing Guide & Postman Collection

**Complete Testing Reference for CLUTCH REST API**

---

## Table of Contents

1. [Testing Overview](#testing-overview)
2. [Setup Instructions](#setup-instructions)
3. [Authentication Tests](#authentication-tests)
4. [User Endpoints Tests](#user-endpoints-tests)
5. [Workout Endpoints Tests](#workout-endpoints-tests)
6. [Goal Endpoints Tests](#goal-endpoints-tests)
7. [Analytics Endpoints Tests](#analytics-endpoints-tests)
8. [Admin Endpoints Tests](#admin-endpoints-tests)
9. [Error Scenario Tests](#error-scenario-tests)
10. [Performance Tests](#performance-tests)
11. [Postman Collection JSON](#postman-collection-json)

---

## Testing Overview

### Prerequisites

- Postman (or Insomnia/Thunder Client)
- Backend running on `http://localhost:5000`
- Database populated with test data
- Test user account created

### Test Data

**Demo Account:**
```
Email: test@example.com
Password: SecurePass123
User ID: 1
```

**Admin Account:**
```
Email: admin@example.com
Password: AdminPass123
User ID: 0
```

---

## Setup Instructions

### 1. Import Postman Collection

1. Open Postman
2. Click "Import" (top-left)
3. Choose "Raw text" tab
4. Paste the collection JSON from this guide
5. Click "Import"

### 2. Create Postman Environment

1. Click "Environments" (left sidebar)
2. Click "Create New"
3. Add variables:

```
ENVIRONMENT VARIABLES:
|Variable          |Value                        |
|------------------|-----------------------------|
|base_url          |http://localhost:5000/api   |
|accessToken       |                            |
|refreshToken      |                            |
|userId            |1                           |
|workoutId         |1                           |
|goalId            |1                           |
```

### 3. Set Up Pre-request Scripts

For token persistence, add to Postman environment by clicking "Tests" tab in requests:

```javascript
// Save tokens from login response
if (pm.response.code === 200) {
  const jsonData = pm.response.json();
  if (jsonData.tokens) {
    pm.environment.set('accessToken', jsonData.tokens.accessToken);
    pm.environment.set('refreshToken', jsonData.tokens.refreshToken);
  }
  if (jsonData.data && jsonData.data.user_id) {
    pm.environment.set('userId', jsonData.data.user_id);
  }
}
```

---

## Authentication Tests

### Test 1: Register New User

**Request:**
```
POST http://localhost:5000/api/auth/register
Content-Type: application/json

{
  "name": "Test User",
  "email": "testuser@example.com",
  "password": "TestPass123",
  "age": 28,
  "gender": "Male",
  "height": 180,
  "weight": 75
}
```

**Expected Response (201):**
```json
{
  "success": true,
  "message": "User registered successfully",
  "data": {
    "user_id": 15,
    "name": "Test User",
    "email": "testuser@example.com",
    "fitness_level": "Beginner",
    "bmi": 23.15
  },
  "tokens": {
    "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

**Test Assertions:**
```javascript
pm.test("Registration successful", function () {
  pm.response.to.have.status(201);
});

pm.test("Tokens generated", function () {
  const jsonData = pm.response.json();
  pm.expect(jsonData.tokens.accessToken).to.exist;
  pm.expect(jsonData.tokens.refreshToken).to.exist;
});

pm.test("User data returned", function () {
  const jsonData = pm.response.json();
  pm.expect(jsonData.data.user_id).to.exist;
  pm.expect(jsonData.data.name).to.eql("Test User");
});
```

### Test 2: Login User

**Request:**
```
POST http://localhost:5000/api/auth/login
Content-Type: application/json

{
  "email": "test@example.com",
  "password": "SecurePass123"
}
```

**Expected Response (200):**
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "user_id": 1,
    "name": "Demo User",
    "email": "test@example.com",
    "fitness_level": "Beginner",
    "bmi": 23.1
  },
  "tokens": {
    "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

**Test Assertions:**
```javascript
pm.test("Login successful", function () {
  pm.response.to.have.status(200);
});

pm.test("Tokens valid format", function () {
  const jsonData = pm.response.json();
  const token = jsonData.tokens.accessToken;
  pm.expect(token.split('.').length).to.eql(3); // JWT format
});

// Save tokens for subsequent requests
if (pm.response.code === 200) {
  const jsonData = pm.response.json();
  pm.environment.set('accessToken', jsonData.tokens.accessToken);
  pm.environment.set('refreshToken', jsonData.tokens.refreshToken);
  pm.environment.set('userId', jsonData.data.user_id);
}
```

### Test 3: Refresh Token

**Request:**
```
POST http://localhost:5000/api/auth/refresh
Content-Type: application/json

{
  "refreshToken": "{{refreshToken}}"
}
```

**Expected Response (200):**
```json
{
  "tokens": {
    "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

**Test Assertions:**
```javascript
pm.test("Token refresh successful", function () {
  pm.response.to.have.status(200);
});

pm.test("New tokens generated", function () {
  const jsonData = pm.response.json();
  const newToken = jsonData.tokens.accessToken;
  const oldToken = pm.environment.get('accessToken');
  pm.expect(newToken).to.not.eql(oldToken);
});

// Update stored token
if (pm.response.code === 200) {
  const jsonData = pm.response.json();
  pm.environment.set('accessToken', jsonData.tokens.accessToken);
}
```

### Test 4: Invalid Login

**Request:**
```
POST http://localhost:5000/api/auth/login
Content-Type: application/json

{
  "email": "test@example.com",
  "password": "WrongPassword"
}
```

**Expected Response (401):**
```json
{
  "success": false,
  "message": "Invalid credentials"
}
```

**Test Assertions:**
```javascript
pm.test("Invalid credentials rejected", function () {
  pm.response.to.have.status(401);
});

pm.test("Error message present", function () {
  const jsonData = pm.response.json();
  pm.expect(jsonData.message).to.eql("Invalid credentials");
});
```

### Test 5: Change Password

**Request:**
```
POST http://localhost:5000/api/auth/change-password
Authorization: Bearer {{accessToken}}
Content-Type: application/json

{
  "oldPassword": "SecurePass123",
  "newPassword": "NewPass456"
}
```

**Expected Response (200):**
```json
{
  "success": true,
  "message": "Password changed successfully"
}
```

---

## User Endpoints Tests

### Test 6: Get User Profile

**Request:**
```
GET http://localhost:5000/api/users/profile
Authorization: Bearer {{accessToken}}
```

**Expected Response (200):**
```json
{
  "success": true,
  "data": {
    "user_id": 1,
    "name": "Demo User",
    "email": "test@example.com",
    "age": 25,
    "gender": "Male",
    "height": 180,
    "weight": 75,
    "fitness_level": "Beginner",
    "bmi": 23.15,
    "created_at": "2024-01-15T10:30:00Z"
  }
}
```

**Test Assertions:**
```javascript
pm.test("Profile retrieved successfully", function () {
  pm.response.to.have.status(200);
});

pm.test("User data contains expected fields", function () {
  const jsonData = pm.response.json();
  pm.expect(jsonData.data).to.have.all.keys(
    'user_id', 'name', 'email', 'age', 'gender', 'height', 'weight', 'fitness_level', 'bmi', 'created_at'
  );
});

pm.test("BMI calculated correctly", function () {
  const data = pm.response.json().data;
  const expectedBMI = (data.weight / (data.height / 100) ** 2).toFixed(2);
  pm.expect(parseFloat(data.bmi)).to.be.closeTo(parseFloat(expectedBMI), 0.1);
});
```

### Test 7: Update User Profile

**Request:**
```
PUT http://localhost:5000/api/users/profile
Authorization: Bearer {{accessToken}}
Content-Type: application/json

{
  "name": "Updated Name",
  "age": 26,
  "weight": 72
}
```

**Expected Response (200):**
```json
{
  "success": true,
  "message": "Profile updated successfully",
  "data": {
    "user_id": 1,
    "name": "Updated Name",
    "age": 26,
    "weight": 72,
    "fitness_level": "Beginner",
    "bmi": 22.17
  }
}
```

**Test Assertions:**
```javascript
pm.test("Profile updated successfully", function () {
  pm.response.to.have.status(200);
});

pm.test("Data updated correctly", function () {
  const jsonData = pm.response.json();
  pm.expect(jsonData.data.name).to.eql("Updated Name");
  pm.expect(jsonData.data.age).to.eql(26);
  pm.expect(jsonData.data.weight).to.eql(72);
});
```

### Test 8: Get All Users (Admin)

**Request:**
```
GET http://localhost:5000/api/users?page=1&limit=10
Authorization: Bearer {{adminToken}}
```

**Expected Response (200):**
```json
{
  "success": true,
  "data": [
    {
      "user_id": 1,
      "name": "Demo User",
      "email": "test@example.com",
      "fitness_level": "Beginner",
      "created_at": "2024-01-15T10:30:00Z"
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 10,
    "total": 50,
    "pages": 5
  }
}
```

---

## Workout Endpoints Tests

### Test 9: Get Workouts

**Request:**
```
GET http://localhost:5000/api/workouts?page=1&limit=10&difficulty=beginner
Authorization: Bearer {{accessToken}}
```

**Expected Response (200):**
```json
{
  "success": true,
  "data": [
    {
      "workout_id": 1,
      "name": "Push Ups",
      "description": "Bodyweight chest exercise",
      "duration": 20,
      "difficulty": "Beginner",
      "calories_burn": 100,
      "equipment": ["None"],
      "muscle_groups": ["Chest", "Triceps"]
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 10,
    "total": 8
  }
}
```

**Test Assertions:**
```javascript
pm.test("Workouts retrieved", function () {
  pm.response.to.have.status(200);
});

pm.test("All workouts are beginner level", function () {
  const data = pm.response.json().data;
  data.forEach(workout => {
    pm.expect(workout.difficulty).to.eql("Beginner");
  });
});
```

### Test 10: Get Workout Recommendations

**Request:**
```
GET http://localhost:5000/api/recommendations/workouts?userId={{userId}}&limit=5
Authorization: Bearer {{accessToken}}
```

**Expected Response (200):**
```json
{
  "success": true,
  "data": [
    {
      "workout_id": 3,
      "name": "Leg Press",
      "recommendation_score": 92,
      "reason": "Matches fitness level and untouched muscle group",
      "confidence": 0.95
    }
  ]
}
```

**Test Assertions:**
```javascript
pm.test("Recommendations retrieved", function () {
  pm.response.to.have.status(200);
});

pm.test("Recommendations scored", function () {
  const data = pm.response.json().data;
  data.forEach(rec => {
    pm.expect(rec.recommendation_score).to.be.within(0, 100);
    pm.expect(rec.confidence).to.be.within(0, 1);
  });
});
```

### Test 11: Log Workout

**Request:**
```
POST http://localhost:5000/api/workouts
Authorization: Bearer {{accessToken}}
Content-Type: application/json

{
  "workout_id": 1,
  "date": "2024-01-20",
  "duration": 35,
  "calories_burned": 150,
  "sets": 3,
  "reps": 12,
  "weight": 50,
  "notes": "Great session"
}
```

**Expected Response (201):**
```json
{
  "success": true,
  "message": "Workout logged successfully",
  "data": {
    "history_id": 45,
    "user_id": 1,
    "workout_id": 1,
    "date": "2024-01-20",
    "duration": 35,
    "calories_burned": 150
  }
}
```

**Test Assertions:**
```javascript
pm.test("Workout logged successfully", function () {
  pm.response.to.have.status(201);
});

pm.test("History record created", function () {
  const jsonData = pm.response.json();
  pm.expect(jsonData.data.history_id).to.exist;
  pm.expect(jsonData.data.calories_burned).to.eql(150);
});
```

---

## Goal Endpoints Tests

### Test 12: Create Goal

**Request:**
```
POST http://localhost:5000/api/goals
Authorization: Bearer {{accessToken}}
Content-Type: application/json

{
  "goal_type": "weight_loss",
  "target_weight": 70,
  "deadline": "2024-06-30"
}
```

**Expected Response (201):**
```json
{
  "success": true,
  "message": "Goal created successfully",
  "data": {
    "goal_id": 15,
    "user_id": 1,
    "goal_type": "weight_loss",
    "target_weight": 70,
    "current_weight": 75,
    "deadline": "2024-06-30",
    "status": "active",
    "progress": 0
  }
}
```

### Test 13: Get User Goals

**Request:**
```
GET http://localhost:5000/api/goals?status=active
Authorization: Bearer {{accessToken}}
```

**Expected Response (200):**
```json
{
  "success": true,
  "data": [
    {
      "goal_id": 1,
      "goal_type": "weight_loss",
      "target_weight": 70,
      "current_weight": 75,
      "progress": 20,
      "deadline": "2024-06-30",
      "status": "active"
    }
  ]
}
```

---

## Analytics Endpoints Tests

### Test 14: Get User Analytics

**Request:**
```
GET http://localhost:5000/api/analytics/user-activity?userId={{userId}}&timeRange=month
Authorization: Bearer {{accessToken}}
```

**Expected Response (200):**
```json
{
  "success": true,
  "data": {
    "total_workouts": 24,
    "total_calories": 4800,
    "weight_change": -2.5,
    "active_goals": 2,
    "goal_completion_rate": 85,
    "workouts_this_month": 6,
    "engagement_level": "High",
    "user_rank": 12,
    "streak": {
      "current": 5,
      "best": 12,
      "status": "On Fire!"
    }
  }
}
```

**Test Assertions:**
```javascript
pm.test("Analytics retrieved", function () {
  pm.response.to.have.status(200);
});

pm.test("Metrics are numeric", function () {
  const data = pm.response.json().data;
  pm.expect(data.total_workouts).to.be.a('number');
  pm.expect(data.total_calories).to.be.a('number');
  pm.expect(data.goal_completion_rate).to.be.within(0, 100);
});

pm.test("Engagement level valid", function () {
  const data = pm.response.json().data;
  const validLevels = ['Low', 'Medium', 'High'];
  pm.expect(validLevels).to.include(data.engagement_level);
});
```

### Test 15: Get Leaderboard

**Request:**
```
GET http://localhost:5000/api/analytics/leaderboard?limit=10
Authorization: Bearer {{accessToken}}
```

**Expected Response (200):**
```json
{
  "success": true,
  "data": [
    {
      "user_id": 5,
      "name": "John Doe",
      "points": 1250,
      "workouts": 45,
      "goals_completed": 5,
      "badge": "Gold",
      "rank": 1
    }
  ]
}
```

---

## Admin Endpoints Tests

### Test 16: Get System Statistics (Admin)

**Request:**
```
GET http://localhost:5000/api/admin/stats
Authorization: Bearer {{adminToken}}
```

**Expected Response (200):**
```json
{
  "success": true,
  "data": {
    "total_users": 50,
    "active_users": 42,
    "total_workouts": 1250,
    "total_calories": 125000,
    "average_user_workouts": 25,
    "user_growth_rate": 8.5
  }
}
```

### Test 17: Manage Users (Admin)

**Request:**
```
PUT http://localhost:5000/api/admin/users/1/role
Authorization: Bearer {{adminToken}}
Content-Type: application/json

{
  "role": "moderator"
}
```

**Expected Response (200):**
```json
{
  "success": true,
  "message": "User role updated successfully",
  "data": {
    "user_id": 1,
    "role": "moderator"
  }
}
```

---

## Error Scenario Tests

### Test 18: Missing Authentication Token

**Request:**
```
GET http://localhost:5000/api/users/profile
```

**Expected Response (401):**
```json
{
  "success": false,
  "message": "No token provided"
}
```

### Test 19: Expired Token

**Request:**
```
GET http://localhost:5000/api/users/profile
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJleHAiOjE2MDAwMDAwMDB9...
```

**Expected Response (401):**
```json
{
  "success": false,
  "message": "Token expired"
}
```

### Test 20: Invalid Token Signature

**Request:**
```
GET http://localhost:5000/api/users/profile
Authorization: Bearer invalidtoken123
```

**Expected Response (401):**
```json
{
  "success": false,
  "message": "Invalid token"
}
```

### Test 21: Validation Error - Missing Required Field

**Request:**
```
POST http://localhost:5000/api/auth/register
Content-Type: application/json

{
  "name": "Test User",
  "email": "test@example.com"
}
```

**Expected Response (422):**
```json
{
  "success": false,
  "message": "Validation failed",
  "errors": [
    {
      "field": "password",
      "message": "Password is required"
    },
    {
      "field": "age",
      "message": "Age is required"
    }
  ]
}
```

### Test 22: Validation Error - Invalid Email

**Request:**
```
POST http://localhost:5000/api/auth/register
Content-Type: application/json

{
  "name": "Test User",
  "email": "invalid-email",
  "password": "TestPass123",
  "age": 25,
  "gender": "Male",
  "height": 180,
  "weight": 75
}
```

**Expected Response (422):**
```json
{
  "success": false,
  "message": "Validation failed",
  "errors": [
    {
      "field": "email",
      "message": "Email must be valid"
    }
  ]
}
```

### Test 23: Validation Error - Weak Password

**Request:**
```
POST http://localhost:5000/api/auth/register
Content-Type: application/json

{
  "name": "Test User",
  "email": "test@example.com",
  "password": "weak",
  "age": 25,
  "gender": "Male",
  "height": 180,
  "weight": 75
}
```

**Expected Response (422):**
```json
{
  "success": false,
  "message": "Validation failed",
  "errors": [
    {
      "field": "password",
      "message": "Password must be at least 8 characters and contain uppercase, lowercase, and number"
    }
  ]
}
```

### Test 24: Duplicate Email Registration

**Request:**
```
POST http://localhost:5000/api/auth/register
Content-Type: application/json

{
  "name": "Another User",
  "email": "test@example.com",
  "password": "TestPass123",
  "age": 25,
  "gender": "Female",
  "height": 170,
  "weight": 60
}
```

**Expected Response (400):**
```json
{
  "success": false,
  "message": "Email already in use"
}
```

### Test 25: Insufficient Permissions

**Request:**
```
PUT http://localhost:5000/api/admin/users/1/role
Authorization: Bearer {{regularUserToken}}
Content-Type: application/json

{
  "role": "admin"
}
```

**Expected Response (403):**
```json
{
  "success": false,
  "message": "Insufficient permissions"
}
```

---

## Performance Tests

### Test 26: Bulk Workout Query

**Request:**
```
GET http://localhost:5000/api/workouts?page=1&limit=100
Authorization: Bearer {{accessToken}}
```

**Test Assertions:**
```javascript
pm.test("Response time under 500ms", function () {
  pm.expect(pm.response.responseTime).to.be.below(500);
});

pm.test("100 workouts loaded", function () {
  const data = pm.response.json().data;
  pm.expect(data.length).to.equal(100);
});
```

### Test 27: Analytics Query Performance

**Request:**
```
GET http://localhost:5000/api/analytics/user-activity?userId=1&timeRange=year
Authorization: Bearer {{accessToken}}
```

**Test Assertions:**
```javascript
pm.test("Complex query under 1000ms", function () {
  pm.expect(pm.response.responseTime).to.be.below(1000);
});

pm.test("Full analytics dataset returned", function () {
  const data = pm.response.json().data;
  pm.expect(Object.keys(data).length).to.be.above(10);
});
```

---

## Postman Collection JSON

```json
{
  "info": {
    "name": "CLUTCH Fitness API",
    "description": "Complete test collection for CLUTCH fitness management system",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "variable": [
    {
      "key": "base_url",
      "value": "http://localhost:5000/api",
      "type": "string"
    },
    {
      "key": "accessToken",
      "value": "",
      "type": "string"
    },
    {
      "key": "refreshToken",
      "value": "",
      "type": "string"
    },
    {
      "key": "userId",
      "value": "1",
      "type": "string"
    }
  ],
  "item": [
    {
      "name": "Authentication",
      "item": [
        {
          "name": "Register",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"name\": \"Test User\",\n  \"email\": \"testuser@example.com\",\n  \"password\": \"TestPass123\",\n  \"age\": 28,\n  \"gender\": \"Male\",\n  \"height\": 180,\n  \"weight\": 75\n}"
            },
            "url": {
              "raw": "{{base_url}}/auth/register",
              "host": [
                "{{base_url}}"
              ],
              "path": [
                "auth",
                "register"
              ]
            }
          },
          "response": []
        },
        {
          "name": "Login",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"email\": \"test@example.com\",\n  \"password\": \"SecurePass123\"\n}"
            },
            "url": {
              "raw": "{{base_url}}/auth/login",
              "host": [
                "{{base_url}}"
              ],
              "path": [
                "auth",
                "login"
              ]
            }
          },
          "response": []
        },
        {
          "name": "Refresh Token",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"refreshToken\": \"{{refreshToken}}\"\n}"
            },
            "url": {
              "raw": "{{base_url}}/auth/refresh",
              "host": [
                "{{base_url}}"
              ],
              "path": [
                "auth",
                "refresh"
              ]
            }
          },
          "response": []
        },
        {
          "name": "Change Password",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Authorization",
                "value": "Bearer {{accessToken}}"
              },
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"oldPassword\": \"SecurePass123\",\n  \"newPassword\": \"NewPass456\"\n}"
            },
            "url": {
              "raw": "{{base_url}}/auth/change-password",
              "host": [
                "{{base_url}}"
              ],
              "path": [
                "auth",
                "change-password"
              ]
            }
          },
          "response": []
        },
        {
          "name": "Logout",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Authorization",
                "value": "Bearer {{accessToken}}"
              }
            ],
            "url": {
              "raw": "{{base_url}}/auth/logout",
              "host": [
                "{{base_url}}"
              ],
              "path": [
                "auth",
                "logout"
              ]
            }
          },
          "response": []
        }
      ]
    },
    {
      "name": "Users",
      "item": [
        {
          "name": "Get Profile",
          "request": {
            "method": "GET",
            "header": [
              {
                "key": "Authorization",
                "value": "Bearer {{accessToken}}"
              }
            ],
            "url": {
              "raw": "{{base_url}}/users/profile",
              "host": [
                "{{base_url}}"
              ],
              "path": [
                "users",
                "profile"
              ]
            }
          },
          "response": []
        },
        {
          "name": "Update Profile",
          "request": {
            "method": "PUT",
            "header": [
              {
                "key": "Authorization",
                "value": "Bearer {{accessToken}}"
              },
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"name\": \"Updated Name\",\n  \"age\": 26,\n  \"weight\": 72\n}"
            },
            "url": {
              "raw": "{{base_url}}/users/profile",
              "host": [
                "{{base_url}}"
              ],
              "path": [
                "users",
                "profile"
              ]
            }
          },
          "response": []
        }
      ]
    },
    {
      "name": "Workouts",
      "item": [
        {
          "name": "Get Workouts",
          "request": {
            "method": "GET",
            "header": [
              {
                "key": "Authorization",
                "value": "Bearer {{accessToken}}"
              }
            ],
            "url": {
              "raw": "{{base_url}}/workouts?page=1&limit=10",
              "host": [
                "{{base_url}}"
              ],
              "path": [
                "workouts"
              ],
              "query": [
                {
                  "key": "page",
                  "value": "1"
                },
                {
                  "key": "limit",
                  "value": "10"
                }
              ]
            }
          },
          "response": []
        },
        {
          "name": "Log Workout",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Authorization",
                "value": "Bearer {{accessToken}}"
              },
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"workout_id\": 1,\n  \"date\": \"2024-01-20\",\n  \"duration\": 35,\n  \"calories_burned\": 150,\n  \"sets\": 3,\n  \"reps\": 12,\n  \"weight\": 50,\n  \"notes\": \"Great session\"\n}"
            },
            "url": {
              "raw": "{{base_url}}/workouts",
              "host": [
                "{{base_url}}"
              ],
              "path": [
                "workouts"
              ]
            }
          },
          "response": []
        }
      ]
    },
    {
      "name": "Analytics",
      "item": [
        {
          "name": "User Activity",
          "request": {
            "method": "GET",
            "header": [
              {
                "key": "Authorization",
                "value": "Bearer {{accessToken}}"
              }
            ],
            "url": {
              "raw": "{{base_url}}/analytics/user-activity?userId={{userId}}&timeRange=month",
              "host": [
                "{{base_url}}"
              ],
              "path": [
                "analytics",
                "user-activity"
              ],
              "query": [
                {
                  "key": "userId",
                  "value": "{{userId}}"
                },
                {
                  "key": "timeRange",
                  "value": "month"
                }
              ]
            }
          },
          "response": []
        },
        {
          "name": "Workout Recommendations",
          "request": {
            "method": "GET",
            "header": [
              {
                "key": "Authorization",
                "value": "Bearer {{accessToken}}"
              }
            ],
            "url": {
              "raw": "{{base_url}}/recommendations/workouts?userId={{userId}}&limit=5",
              "host": [
                "{{base_url}}"
              ],
              "path": [
                "recommendations",
                "workouts"
              ],
              "query": [
                {
                  "key": "userId",
                  "value": "{{userId}}"
                },
                {
                  "key": "limit",
                  "value": "5"
                }
              ]
            }
          },
          "response": []
        }
      ]
    }
  ]
}
```

---

**Last Updated:** May 2024
**Status:** Complete
**Version:** 1.0.0
