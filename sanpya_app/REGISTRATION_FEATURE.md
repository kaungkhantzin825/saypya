# Registration Feature Documentation

## ✅ What Was Added

### Backend (LearningWeb - Laravel)

#### 1. Registration API Endpoint
**File:** `routes/api.php`
- Added: `POST /api/register`

#### 2. Registration Controller Method
**File:** `app/Http/Controllers/Api/AuthApiController.php`
- Added: `register()` method
- Creates new student users with "pending" status
- Requires admin approval before login
- Validates: name, email (unique), password (min 8 chars), password_confirmation
- Optional fields: phone, country

**Request Body:**
```json
{
  "name": "Student Name",
  "email": "student@example.com",
  "password": "password123",
  "password_confirmation": "password123",
  "phone": "+959123456789",
  "country": "Myanmar"
}
```

**Success Response (201):**
```json
{
  "success": true,
  "message": "Registration successful! Your account is pending admin approval. You will be notified via email once approved.",
  "user": {
    "id": 1,
    "name": "Student Name",
    "email": "student@example.com",
    "role": "student",
    "status": "pending",
    ...
  }
}
```

---

### Frontend (Flutter App)

#### 1. New Registration Screen
**File:** `lib/screens/register_screen.dart`

**Features:**
- ✅ Beautiful glassmorphism design matching app theme
- ✅ Logo display at top
- ✅ Form fields:
  - Full Name (required)
  - Email (required, validated)
  - Password (required, min 8 chars, hidden)
  - Confirm Password (required, must match)
  - Phone (optional)
  - Country (optional)
- ✅ Real-time validation
- ✅ Error display
- ✅ Success dialog with approval message
- ✅ Loading state during registration
- ✅ Back to login link
- ✅ Bilingual support (English/Myanmar)

#### 2. Updated AuthService
**File:** `lib/services/auth_service.dart`
- Added: `register()` method
- Handles API calls to `/api/register`
- Returns success/error messages

#### 3. Updated Login Screen
**File:** `lib/screens/login_screen.dart`
- Added: "Don't have an account? Sign Up" link
- Navigation to registration screen

#### 4. New Translations
**File:** `lib/core/language_service.dart`

**English:**
- create_account
- register_subtitle
- confirm_password
- passwords_not_match
- register_btn
- registering
- registration_success
- no_account
- sign_up
- already_have_account

**Myanmar:**
- Full Myanmar translations for all registration strings

---

## 🚀 How to Use

### For Students:

1. Open the app
2. On Login screen, tap "Sign Up" at the bottom
3. Fill in the registration form:
   - Enter your full name
   - Enter a valid email address
   - Create a password (minimum 8 characters)
   - Confirm your password
   - Optionally add phone number and country
4. Tap "Create Account"
5. You'll see a success message: "Your account is pending admin approval"
6. Wait for admin to approve your account
7. Once approved, you can login with your credentials

### For Admins:

**Approving New Students:**

1. Go to Laravel admin panel: `http://localhost:8000/admin/students`
2. Find students with "Pending" status
3. Change status from "pending" to "active"
4. Student can now login to the mobile app

**Or via Database (Quick Method):**
```sql
UPDATE users 
SET status = 'active' 
WHERE email = 'student@example.com' AND role = 'student';
```

---

## 🔐 Security Features

- ✅ Password hashing (bcrypt)
- ✅ Email uniqueness validation
- ✅ Password confirmation required
- ✅ Minimum password length (8 characters)
- ✅ Admin approval required (pending status)
- ✅ Role locked to "student" only
- ✅ Server-side validation

---

## 📱 User Flow

```
[Open App] 
    ↓
[Login Screen]
    ↓
[Tap "Sign Up"] 
    ↓
[Registration Screen]
    ↓
[Fill Form & Submit]
    ↓
[Success Dialog: "Pending Approval"]
    ↓
[Back to Login Screen]
    ↓
[Wait for Admin Approval]
    ↓
[Login with Credentials]
    ↓
[Access Full App]
```

---

## 🧪 Testing

### Test Registration API (Backend):

**Using curl:**
```bash
curl -X POST http://localhost:8000/api/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Student",
    "email": "test@student.com",
    "password": "password123",
    "password_confirmation": "password123",
    "phone": "+959123456789",
    "country": "Myanmar"
  }'
```

**Using Postman:**
- Method: POST
- URL: `http://localhost:8000/api/register`
- Body (JSON):
```json
{
  "name": "Test Student",
  "email": "test@student.com",
  "password": "password123",
  "password_confirmation": "password123",
  "phone": "+959123456789",
  "country": "Myanmar"
}
```

### Test Registration (Flutter App):

1. Run app: `flutter run`
2. On login screen, tap "Sign Up"
3. Fill form with test data
4. Submit and verify success dialog
5. Check database for new user with "pending" status

---

## 📝 Database Schema

New users created via registration will have:

```
users table:
- id: auto-increment
- name: from form
- email: from form (unique)
- password: hashed
- role: "student" (auto-set)
- status: "pending" (auto-set, requires admin approval)
- phone: from form (optional)
- country: from form (optional)
- is_active: true
- created_at: auto
- updated_at: auto
```

---

## 🎨 UI Screenshots Expected

1. **Login Screen**: Shows "Don't have an account? Sign Up" link
2. **Registration Screen**: 
   - Logo at top
   - "Create Account" title
   - Subtitle with welcome message
   - Form fields with icons
   - Gradient "Create Account" button
   - "Already have account? Sign In" link
3. **Success Dialog**:
   - Green check icon
   - "Success!" title
   - Approval pending message
   - OK button to dismiss

---

## ⚠️ Important Notes

1. **Admin Approval Required**: New registrations create users with "pending" status. They CANNOT login until an admin changes status to "active".

2. **Password Security**: Passwords must be at least 8 characters. They are hashed using bcrypt before storing.

3. **Email Validation**: The system checks for:
   - Valid email format
   - Email uniqueness (no duplicates)

4. **Role Restriction**: Registration API only creates "student" role users. Admins and instructors must be created via admin panel.

---

## 🐛 Troubleshooting

**Problem**: "Email already exists" error
**Solution**: The email is already registered. Use a different email or login with existing credentials.

**Problem**: "Passwords do not match" error
**Solution**: Make sure both password fields contain exactly the same text.

**Problem**: Registered but can't login
**Solution**: Your account is pending admin approval. Contact admin or wait for approval email.

**Problem**: Registration API returns 500 error
**Solution**: Check Laravel logs at `storage/logs/laravel.log` for details.

---

## 🔄 Future Enhancements

Potential improvements for later:

1. **Email Verification**: Send confirmation email with verification link
2. **Auto-Approval Option**: Config setting to auto-approve new students
3. **Social Login**: Google/Facebook registration
4. **OTP Verification**: Phone number verification via SMS
5. **Terms & Conditions**: Checkbox for terms acceptance
6. **Profile Picture**: Upload avatar during registration
7. **Welcome Email**: Send automated welcome email after approval

---

## ✅ Files Modified/Created

### Backend:
1. ✅ `routes/api.php` - Added registration route
2. ✅ `app/Http/Controllers/Api/AuthApiController.php` - Added register method

### Frontend:
1. ✅ `lib/screens/register_screen.dart` - New registration screen
2. ✅ `lib/screens/login_screen.dart` - Added sign up link
3. ✅ `lib/services/auth_service.dart` - Added register method
4. ✅ `lib/core/language_service.dart` - Added registration translations

---

**Registration Feature is Complete! ✅**
