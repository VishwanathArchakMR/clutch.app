# CLUTCH Admin API Documentation

**Complete reference for all admin management endpoints**

---

## 📋 Table of Contents

1. [Authentication & Authorization](#authentication--authorization)
2. [Exercise Management](#exercise-management)
3. [Workout Management](#workout-management)
4. [Diet Plan Management](#diet-plan-management)
5. [Recommendation Mapping](#recommendation-mapping)
6. [User Management](#user-management)
7. [Admin Analytics](#admin-analytics)
8. [Error Handling](#error-handling)

---

## Authentication & Authorization

### ✅ Requirements

All admin endpoints require:

1. **Valid JWT Token** in Authorization header
2. **Admin Role** - User must have `role: 'admin'`

### Headers

```
Authorization: Bearer <jwt_token>
Content-Type: application/json
```

### Example JWT Token Request
```bash
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "vishwanath05122006@gmail.com",
    "password": "Vishwa@2006"
  }'
```

---

## Exercise Management

### 1️⃣ Get All Exercises

**Endpoint:** `GET /api/admin/exercises`

**Description:** Retrieve all exercises with pagination, search, and filtering

**Query Parameters:**

| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| page | number | false | 1 | Page number for pagination |
| limit | number | false | 20 | Results per page |
| search | string | false | '' | Search by exercise name |
| category | string | false | '' | Filter by exercise category |
| muscle | string | false | '' | Filter by muscle group |
| difficulty | string | false | '' | Filter by difficulty level |

**Example Request:**
```bash
curl -X GET "http://localhost:5000/api/admin/exercises?page=1&limit=20&search=bench&difficulty=Intermediate" \
  -H "Authorization: Bearer <token>"
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "exercise_id": 1,
      "name": "Bench Press",
      "description": "Push weight up from chest",
      "difficulty_level": "Intermediate",
      "calorie_burn_per_set": 10,
      "reps_range": "8-10",
      "sets_recommended": 4,
      "muscle_name": "Chest",
      "is_active": true,
      "popularity_score": 95,
      "media_count": 2
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 20,
    "total": 145,
    "pages": 8
  }
}
```

---

### 2️⃣ Get Exercise by ID

**Endpoint:** `GET /api/admin/exercises/:exerciseId`

**Description:** Retrieve detailed information for a specific exercise including media

**Example Request:**
```bash
curl -X GET http://localhost:5000/api/admin/exercises/1 \
  -H "Authorization: Bearer <token>"
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "exercise_id": 1,
    "name": "Bench Press",
    "description": "Push weight up from chest",
    "muscle_id": 2,
    "muscle_name": "Chest",
    "difficulty_level": "Intermediate",
    "calorie_burn_per_set": 10,
    "reps_range": "8-10",
    "sets_recommended": 4,
    "rest_seconds": 90,
    "form_tips": "Keep shoulders back, lower to chest",
    "common_mistakes": "Flaring elbows too wide",
    "primary_equipment_id": 3,
    "equipment_name": "Barbell",
    "is_active": true,
    "popularity_score": 95,
    "media": [
      {
        "media_id": 5,
        "exercise_id": 1,
        "media_type": "video",
        "media_url": "https://res.cloudinary.com/...",
        "cloudinary_id": "clutch-fitness/exercises/1/1234567890",
        "title": "Correct Form - Bench Press",
        "duration_seconds": 120,
        "is_primary": true
      }
    ]
  }
}
```

---

### 3️⃣ Create Exercise

**Endpoint:** `POST /api/admin/exercises`

**Description:** Create a new exercise

**Request Body:**
```json
{
  "name": "Dumbbell Curl",
  "description": "Bicep isolation exercise with dumbbells",
  "muscle_id": 5,
  "difficulty_level": "Beginner",
  "calorie_burn_per_set": 5,
  "reps_range": "12-15",
  "sets_recommended": 3,
  "rest_seconds": 60,
  "form_tips": "Keep elbow at side, slow and controlled",
  "common_mistakes": "Using body momentum, shoulders shrugging"
}
```

**Example Request:**
```bash
curl -X POST http://localhost:5000/api/admin/exercises \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Dumbbell Curl",
    "description": "Bicep isolation exercise",
    "muscle_id": 5,
    "difficulty_level": "Beginner"
  }'
```

**Response (201 Created):**
```json
{
  "success": true,
  "message": "Exercise created successfully",
  "data": {
    "exercise_id": 156
  }
}
```

---

### 4️⃣ Update Exercise

**Endpoint:** `PUT /api/admin/exercises/:exerciseId`

**Description:** Update exercise details

**Request Body:** (Any fields to update)
```json
{
  "name": "Updated Dumbbell Curl",
  "difficulty_level": "Intermediate",
  "reps_range": "10-12"
}
```

**Example Request:**
```bash
curl -X PUT http://localhost:5000/api/admin/exercises/156 \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{"difficulty_level": "Intermediate"}'
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Exercise updated successfully"
}
```

---

### 5️⃣ Delete Exercise

**Endpoint:** `DELETE /api/admin/exercises/:exerciseId`

**Description:** Soft delete an exercise (marks as inactive)

**Example Request:**
```bash
curl -X DELETE http://localhost:5000/api/admin/exercises/156 \
  -H "Authorization: Bearer <token>"
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Exercise deleted successfully"
}
```

---

### 6️⃣ Upload Exercise Video

**Endpoint:** `POST /api/admin/exercises/:exerciseId/upload-video`

**Description:** Upload exercise demonstration video to Cloudinary

**Request:** Form-data multipart

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| video | file | ✅ | Video file (mp4, mov, etc.) |
| title | string | false | Video title |
| description | string | false | Video description |

**Example Request:**
```bash
curl -X POST http://localhost:5000/api/admin/exercises/1/upload-video \
  -H "Authorization: Bearer <token>" \
  -F "video=@bench_press_demo.mp4" \
  -F "title=Correct Form - Bench Press" \
  -F "description=Professional demonstration of proper bench press technique"
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Video uploaded successfully",
  "data": {
    "media_id": 42,
    "url": "https://res.cloudinary.com/clutch/video/upload/...",
    "cloudinary_id": "clutch-fitness/exercises/1/1234567890"
  }
}
```

---

### 7️⃣ Delete Exercise Media

**Endpoint:** `DELETE /api/admin/exercises/:exerciseId/media/:mediaId`

**Description:** Delete exercise media from Cloudinary and database

**Example Request:**
```bash
curl -X DELETE http://localhost:5000/api/admin/exercises/1/media/42 \
  -H "Authorization: Bearer <token>"
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Media deleted successfully"
}
```

---

## Workout Management

### 1️⃣ Get All Workouts

**Endpoint:** `GET /api/admin/workouts`

**Query Parameters:**

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| page | number | 1 | Page number |
| limit | number | 20 | Results per page |
| search | string | '' | Search by name |
| category | string | '' | Filter by category |
| difficulty | string | '' | Filter by difficulty |

**Example Request:**
```bash
curl -X GET "http://localhost:5000/api/admin/workouts?page=1&limit=10&difficulty=Beginner" \
  -H "Authorization: Bearer <token>"
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "workout_id": 1,
      "name": "Full Body Strength",
      "description": "Complete full body workout",
      "difficulty": "Intermediate",
      "duration": 60,
      "calories_burn": 400,
      "workout_type": "Strength",
      "category_name": "Full Body",
      "is_active": true,
      "popularity_score": 85,
      "exercise_count": 6
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 10,
    "total": 32,
    "pages": 4
  }
}
```

---

### 2️⃣ Create Workout

**Endpoint:** `POST /api/admin/workouts`

**Request Body:**
```json
{
  "name": "Upper Body Push",
  "description": "Focus on chest, shoulders, triceps",
  "duration": 45,
  "difficulty": "Intermediate",
  "workout_category_id": 3,
  "intensity_level": "High",
  "workout_type": "Strength",
  "experience_level": "Intermediate",
  "estimated_calories_burned": 350,
  "exercises": [
    {
      "exercise_id": 1,
      "sets": 4,
      "reps": 8,
      "weight": 225
    },
    {
      "exercise_id": 12,
      "sets": 3,
      "reps": 10,
      "weight": 185
    },
    {
      "exercise_id": 23,
      "sets": 3,
      "reps": 12,
      "weight": null
    }
  ]
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "message": "Workout created successfully",
  "data": {
    "workout_id": 45
  }
}
```

---

### 3️⃣ Update Workout

**Endpoint:** `PUT /api/admin/workouts/:workoutId`

**Example Request:**
```bash
curl -X PUT http://localhost:5000/api/admin/workouts/45 \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Updated Upper Body Push",
    "difficulty": "Advanced",
    "exercises": [
      {"exercise_id": 1, "sets": 5, "reps": 5, "weight": 275}
    ]
  }'
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Workout updated successfully"
}
```

---

### 4️⃣ Delete Workout

**Endpoint:** `DELETE /api/admin/workouts/:workoutId`

**Example Request:**
```bash
curl -X DELETE http://localhost:5000/api/admin/workouts/45 \
  -H "Authorization: Bearer <token>"
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Workout deleted successfully"
}
```

---

## Diet Plan Management

### 1️⃣ Get All Diet Plans

**Endpoint:** `GET /api/admin/diet-plans`

**Query Parameters:**

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| page | number | 1 | Page number |
| limit | number | 20 | Results per page |
| search | string | '' | Search by name |
| goal | string | '' | Filter by goal |
| fitness_level | string | '' | Filter by fitness level |

**Example Request:**
```bash
curl -X GET "http://localhost:5000/api/admin/diet-plans?goal=Weight%20Loss&page=1" \
  -H "Authorization: Bearer <token>"
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "diet_id": 1,
      "plan_name": "Low Calorie Weight Loss",
      "goal_type": "Weight Loss",
      "fitness_level": "Beginner",
      "calories": 1800,
      "protein": 120,
      "carbs": 180,
      "fat": 60,
      "difficulty_level": "Easy",
      "is_active": true,
      "views": 542,
      "category_name": "Low Calorie"
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 20,
    "total": 13,
    "pages": 1
  }
}
```

---

### 2️⃣ Create Diet Plan

**Endpoint:** `POST /api/admin/diet-plans`

**Request Body:**
```json
{
  "plan_name": "Ketogenic Diet - Advanced",
  "goal_type": "Weight Loss",
  "fitness_level": "Advanced",
  "calories": 2000,
  "protein": 200,
  "carbs": 50,
  "fat": 150,
  "description": "High fat, low carb diet for rapid fat loss",
  "difficulty_level": "Hard",
  "diet_category_id": 4
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "message": "Diet plan created successfully",
  "data": {
    "diet_id": 14
  }
}
```

---

### 3️⃣ Update Diet Plan

**Endpoint:** `PUT /api/admin/diet-plans/:dietPlanId`

**Example Request:**
```bash
curl -X PUT http://localhost:5000/api/admin/diet-plans/14 \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{"calories": 2100, "protein": 210}'
```

---

### 4️⃣ Delete Diet Plan

**Endpoint:** `DELETE /api/admin/diet-plans/:dietPlanId`

---

## Recommendation Mapping

### 1️⃣ Get Recommendation Mappings

**Endpoint:** `GET /api/admin/recommendations/mappings`

**Query Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| goal_type | string | Filter by goal type |
| fitness_level | string | Filter by fitness level |
| recommendation_type | string | 'workout', 'exercise', or 'diet' |

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "mapping_id": 1,
      "goal_type": "Weight Loss",
      "fitness_level": "Beginner",
      "bmi_min": 25,
      "bmi_max": 30,
      "recommendation_type": "diet",
      "priority_score": 80,
      "confidence_level": 0.85,
      "entity_name": "Low Calorie Weight Loss",
      "is_active": true,
      "created_at": "2024-05-12T10:30:00Z"
    }
  ]
}
```

---

### 2️⃣ Create Recommendation Mapping

**Endpoint:** `POST /api/admin/recommendations/mappings`

**Request Body:**
```json
{
  "goal_type": "Muscle Gain",
  "fitness_level": "Intermediate",
  "bmi_min": 18,
  "bmi_max": 25,
  "exercise_id": 45,
  "recommendation_type": "exercise",
  "priority_score": 75,
  "confidence_level": 0.90,
  "rationale": "Compound movement for overall muscle development"
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "message": "Recommendation mapping created",
  "data": {
    "mapping_id": 28
  }
}
```

---

### 3️⃣ Update Recommendation Mapping

**Endpoint:** `PUT /api/admin/recommendations/mappings/:mappingId`

---

### 4️⃣ Delete Recommendation Mapping

**Endpoint:** `DELETE /api/admin/recommendations/mappings/:mappingId`

---

## User Management

### 1️⃣ Get All Users

**Endpoint:** `GET /api/admin/users`

**Query Parameters:**

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| page | number | 1 | Page number |
| limit | number | 20 | Results per page |
| search | string | '' | Search by name or email |
| status | string | '' | 'active' or 'inactive' |

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "user_id": 5,
      "name": "John Doe",
      "email": "john@example.com",
      "role": "user",
      "is_active": true,
      "age": 28,
      "gender": "M",
      "created_at": "2024-04-15T14:22:00Z",
      "workouts_logged": 42,
      "total_calories": 18500
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 20,
    "total": 156,
    "pages": 8
  }
}
```

---

### 2️⃣ Update User Role

**Endpoint:** `PUT /api/admin/users/:userId/role`

**Request Body:**
```json
{
  "role": "admin"
}
```

**Valid Roles:** `user`, `admin`, `moderator`

---

### 3️⃣ Deactivate User

**Endpoint:** `PUT /api/admin/users/:userId/deactivate`

---

## Admin Analytics

### 1️⃣ Dashboard Statistics

**Endpoint:** `GET /api/admin/dashboard/stats`

**Description:** Get high-level dashboard statistics

**Response:**
```json
{
  "success": true,
  "data": {
    "total_users": 1456,
    "total_exercises": 125,
    "total_workouts": 38,
    "total_diets": 13,
    "total_workouts_logged": 8934,
    "total_calories_burned": 4267500,
    "pending_recommendations": 342,
    "today_admin_actions": 47
  }
}
```

---

### 2️⃣ Audit Logs

**Endpoint:** `GET /api/admin/audit-logs`

**Query Parameters:**

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| page | number | 1 | Page number |
| limit | number | 50 | Results per page |
| action | string | '' | Filter by action type |
| entity_type | string | '' | Filter by entity type |

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "log_id": 1542,
      "action_type": "CREATE",
      "entity_type": "Exercise",
      "entity_id": 145,
      "entity_name": "New Dumbbell Exercise",
      "admin_name": "Admin User",
      "status": "Success",
      "created_at": "2024-05-12T15:45:30Z"
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 50,
    "total": 8234,
    "pages": 165
  }
}
```

---

## Error Handling

### Error Response Format

```json
{
  "success": false,
  "message": "Error description",
  "code": "ERROR_CODE"
}
```

### Common Error Codes

| HTTP Status | Code | Message |
|------------|------|---------|
| 400 | BAD_REQUEST | Invalid request parameters |
| 401 | UNAUTHORIZED | Missing or invalid token |
| 403 | FORBIDDEN | Admin access required |
| 404 | NOT_FOUND | Resource not found |
| 409 | CONFLICT | Resource already exists |
| 500 | SERVER_ERROR | Internal server error |

### Example Error Response

```json
{
  "success": false,
  "message": "Exercise not found",
  "code": "NOT_FOUND"
}
```

---

## Setup & Configuration

### 1. Environment Variables

Add to `.env`:
```
CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_API_KEY=your_api_key
CLOUDINARY_API_SECRET=your_api_secret
```

### 2. Admin User Setup

Default admin credentials (change in production):
```
Email: vishwanath05122006@gmail.com
Password: Vishwa@2006
```

### 3. Running the Server

```bash
npm install
npm run dev
```

Server starts on `http://localhost:5000`

---

## Example Workflow: Creating a Complete Workout

```bash
# 1. Create Exercise
curl -X POST http://localhost:5000/api/admin/exercises \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Barbell Squat",
    "muscle_id": 8,
    "difficulty_level": "Intermediate"
  }'
# Returns: {"exercise_id": 150}

# 2. Upload Exercise Video
curl -X POST http://localhost:5000/api/admin/exercises/150/upload-video \
  -H "Authorization: Bearer <token>" \
  -F "video=@squat_form.mp4" \
  -F "title=Proper Squat Form"

# 3. Create Workout with Exercise
curl -X POST http://localhost:5000/api/admin/workouts \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Lower Body Strength",
    "difficulty": "Intermediate",
    "exercises": [
      {"exercise_id": 150, "sets": 4, "reps": 6, "weight": 315}
    ]
  }'
# Returns: {"workout_id": 42}

# 4. Create Recommendation Mapping
curl -X POST http://localhost:5000/api/admin/recommendations/mappings \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "workout_id": 42,
    "goal_type": "Strength",
    "fitness_level": "Intermediate",
    "recommendation_type": "workout",
    "priority_score": 85
  }'
```

---

## Next Steps

1. **Frontend Admin Dashboard** - Build React components for admin interface
2. **Real-time Updates** - Implement Socket.io for live data updates
3. **Advanced Filtering** - Add more granular search and filter options
4. **Batch Operations** - Support bulk CRUD operations
5. **Export/Import** - Allow admins to export and import data

---

**Version:** 1.0.0  
**Last Updated:** May 13, 2026  
**API Status:** ✅ Production Ready
