# Quick Testing Guide - Role-Based Authentication

## 🚀 How to Test the Authentication System

### Prerequisites
- Backend running on `http://localhost:5000`
- Frontend running on `http://localhost:3000`

---

## Test Case 1: Student Registration & Login

### Step 1: Register as Student
1. Go to `http://localhost:3000/register`
2. Fill the registration form:
   - **Full Name**: `John Student`
   - **Email**: `student@example.com`
   - **Role**: Select `Student` from dropdown
   - **Password**: `password123`
   - **Confirm Password**: `password123`
3. Click **"Sign Up"** button
4. ✅ **Expected Result**: 
   - User automatically redirected to **`/student`** (Student Dashboard)
   - Login successful message displayed
   - Student Portal content visible

### Step 2: Logout & Login Again
1. Click **Logout** button (usually in navbar)
2. Go to `http://localhost:3000/login`
3. Enter credentials:
   - **Email**: `student@example.com`
   - **Password**: `password123`
4. Click **"Sign In"** button
5. ✅ **Expected Result**: Redirected to `/student` (Student Dashboard)

### Step 3: Test Access Control
1. From student dashboard, try manually visiting:
   - `http://localhost:3000/teacher` 
   - `http://localhost:3000/parent`
2. ✅ **Expected Result**: Redirected back to `/` (home) - access denied

---

## Test Case 2: Faculty Registration & Login

### Step 1: Register as Faculty
1. Go to `http://localhost:3000/register`
2. Fill the registration form:
   - **Full Name**: `Dr. Jane Faculty`
   - **Email**: `faculty@example.com`
   - **Role**: Select `Faculty` from dropdown
   - **Password**: `password123`
   - **Confirm Password**: `password123`
3. Click **"Sign Up"** button
4. ✅ **Expected Result**: 
   - User automatically redirected to **`/teacher`** (Faculty Dashboard)
   - Faculty Portal content visible

### Step 2: Test Faculty Route
1. From faculty dashboard, try visiting:
   - `http://localhost:3000/student` - Should redirect to home
   - `http://localhost:3000/parent` - Should redirect to home
2. ✅ **Expected Result**: Access denied, redirected to home

---

## Test Case 3: Parent Registration & Login

### Step 1: Register as Parent
1. Go to `http://localhost:3000/register`
2. Fill the registration form:
   - **Full Name**: `Robert Parent`
   - **Email**: `parent@example.com`
   - **Role**: Select `Parent` from dropdown
   - **Password**: `password123`
   - **Confirm Password**: `password123`
3. Click **"Sign Up"** button
4. ✅ **Expected Result**: 
   - User automatically redirected to **`/parent`** (Parent Dashboard)
   - Parent Portal content visible

### Step 2: Test Parent Route
1. From parent dashboard, try visiting:
   - `http://localhost:3000/student` - Should redirect to home
   - `http://localhost:3000/teacher` - Should redirect to home
2. ✅ **Expected Result**: Access denied, redirected to home

---

## Test Case 4: Invalid Login

### Step 1: Test Wrong Credentials
1. Go to `http://localhost:3000/login`
2. Enter:
   - **Email**: `student@example.com`
   - **Password**: `wrongpassword`
3. Click **"Sign In"**
4. ✅ **Expected Result**: 
   - Red error message: "Failed to sign in. Please check your credentials."
   - User remains on login page

### Step 2: Test Non-existent Email
1. Go to `http://localhost:3000/login`
2. Enter:
   - **Email**: `nonexistent@example.com`
   - **Password**: `password123`
3. Click **"Sign In"**
4. ✅ **Expected Result**: 
   - Red error message: "Failed to sign in. Please check your credentials."
   - User remains on login page

---

## Test Case 5: Password Mismatch on Registration

### Step 1: Mismatched Passwords
1. Go to `http://localhost:3000/register`
2. Fill form with:
   - **Password**: `password123`
   - **Confirm Password**: `password456`
3. Click **"Sign Up"**
4. ✅ **Expected Result**: 
   - Red error message: "Passwords do not match"
   - User remains on register page

---

## Test Case 6: Backend API Route Protection

### Test Student API Endpoint
```bash
# Get JWT token after login
TOKEN="<your_jwt_token_from_login>"

# Test student route (requires student role)
curl -H "Authorization: Bearer $TOKEN" http://localhost:5000/api/students

# Expected: {"message": "Student route", "userId": "...", "userName": "..."}
```

### Test Faculty API Endpoint
```bash
TOKEN="<faculty_jwt_token>"

# Test faculty route (requires faculty role)
curl -H "Authorization: Bearer $TOKEN" http://localhost:5000/api/faculty

# Expected: {"message": "Faculty route", "userId": "...", "userName": "..."}
```

### Test Parent API Endpoint (NEW)
```bash
TOKEN="<parent_jwt_token>"

# Test parent route (requires parent role)
curl -H "Authorization: Bearer $TOKEN" http://localhost:5000/api/parents

# Expected: {"message": "Parent route", "userId": "...", "userName": "..."}
```

### Test Cross-Role Access (Should Fail)
```bash
STUDENT_TOKEN="<student_jwt_token>"

# Student trying to access faculty route
curl -H "Authorization: Bearer $STUDENT_TOKEN" http://localhost:5000/api/faculty

# Expected Error: 403 Forbidden - "User role is not authorized to access this route"
```

---

## Expected Portal Features

### 📚 Student Dashboard (`/student`)
- View enrolled courses
- Check grades and assignments
- Track academic progress
- View attendance

### 👨‍🏫 Faculty Dashboard (`/teacher`)
- Manage courses
- Create and grade assignments
- View student submissions
- Generate reports

### 👨‍👩‍👧 Parent Dashboard (`/parent`)
- Track child's progress
- View grades and attendance
- See announcements
- Communication with teachers

---

## Troubleshooting

### Issue: Password doesn't match error when passwords are the same
- **Solution**: Ensure you typed exactly the same in both fields (check for spaces)

### Issue: Can't access dashboard after login
- **Solution**: Check browser console for errors, verify JWT token is saved in localStorage
- Run: `console.log(localStorage.getItem('token'))`

### Issue: Backend API returns 401 Unauthorized
- **Solution**: Ensure token is passed in Authorization header
- Format: `Authorization: Bearer <token>`

### Issue: Backend API returns 403 Forbidden
- **Solution**: Your user role doesn't match the required role for that endpoint
- Example: Student trying to access `/api/faculty` will get 403

### Issue: Redirected to login page unexpectedly
- **Solution**: Token may have expired. Clear localStorage and login again
- Run: `localStorage.clear()` then refresh

---

## Demo Credentials (After Registration)

| Role | Email | Password |
|------|-------|----------|
| Student | student@example.com | password123 |
| Faculty | faculty@example.com | password123 |
| Parent | parent@example.com | password123 |

---

## Architecture Overview

```
┌─────────────────────────────────────┐
│         Frontend (React)             │
│  ┌──────────┬──────────┬──────────┐  │
│  │  Login   │ Register │ Dashboard│  │
│  └──────────┴──────────┴──────────┘  │
└────────────────┬────────────────────┘
                 │ JWT Token
                 │
┌────────────────▼────────────────────┐
│      Backend (Node.js/Express)       │
│  ┌──────────────────────────────┐   │
│  │   Authentication Routes       │   │
│  │   /api/auth/login             │   │
│  │   /api/auth/register          │   │
│  └──────────────────────────────┘   │
│  ┌────────┬────────┬─────────────┐  │
│  │ Student│ Faculty│ Parent Routes│  │
│  │/api/   │/api/   │ /api/parents │  │
│  │students│faculty │             │  │
│  └────────┴────────┴─────────────┘  │
└────────────────┬────────────────────┘
                 │
┌────────────────▼────────────────────┐
│      MongoDB Database               │
│      (User Collection)              │
│      with Role Information          │
└─────────────────────────────────────┘
```

