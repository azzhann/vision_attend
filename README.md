# VisionAttend

Premium Flutter mobile app for an AI-based Face Recognition Attendance System.

The app reads attendance from Firebase Firestore in real time. Face recognition is handled by your Python system, not by the mobile app.

## Working Hours and Salary

The app calculates working hours and estimated salary from existing attendance data. It does not change the face recognition registration flow or rewrite the current Firestore attendance structure.

Default rates are used if rate fields are not available in `users`:

```txt
hourly_rate = 10.0
overtime_rate = 15.0
standard_hours = 8.0
```

Formula:

```txt
Working Hours = Punch Out - Punch In
Overtime = Working Hours - 8 hours
Daily Pay = Hourly Rate x Normal Hours
Overtime Pay = Overtime Hours x Overtime Rate
Total Salary = Daily Pay + Overtime Pay
```

Python should keep saving attendance with matching `employee_id`, `date`, `punch_in`, `punch_out`, and `status`. The Flutter app uses that data for display and calculation.

## Demo Mode

If Firebase config is still empty, the app runs in demo mode so you can preview the UI.

Demo employee:

- Email: `mir@visionattend.com`
- Password: `password123`

Demo admin:

- Email: `admin@visionattend.com`
- Password: `password123`

## Registration

The Register tab creates a Firebase Authentication account and writes the staff profile into the `users` collection. New registered accounts are saved with:

```txt
users/{Firebase UID}
employee_id
full_name
email
department
role = employee
```

Register input is normalized before saving:

```txt
employee_id = uppercase, no spaces
full_name = uppercase
department = uppercase
email = lowercase
role = employee
```

The Python attendance system must save the same `employee_id` format, for example `EMP001`, because the mobile app reads attendance by exact `employee_id`.

To make a user an admin, update their `role` field in Firestore to:

```txt
admin
```

## Forgot Password

On the Login tab, enter the account email and tap `Forgot password?`. Firebase Authentication sends a password reset link to that email.

If the email does not arrive:

- Confirm the email exists in Firebase Console > Authentication > Users.
- Confirm Email/Password is enabled in Authentication > Sign-in method.
- Check spam or junk mail.
- Make sure the app is connected to the same Firebase project as the user account.

## Firebase Setup

1. Create a Firebase project.
2. Enable Firebase Authentication with Email/Password.
3. Create Cloud Firestore.
4. Run FlutterFire configuration:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

5. Replace `lib/firebase_options.dart` with the generated file.
6. Add these Firestore collections.

### users

```txt
employee_id
full_name
email
department
role
```

Role must be either:

```txt
employee
admin
```

### attendance

```txt
employee_id
name
email
date
punch_in
punch_out
status
```

Status values:

```txt
Punched In
Completed
```

## Run

```bash
flutter pub get
flutter run
```

If Android/iOS folders are missing because this code was copied into a clean folder, run:

```bash
flutter create .
flutter pub get
flutter run
```
