# Cotufa CRM - Authentication Guide

## Email/Password Authentication

Cotufa CRM uses Firebase Email/Password authentication for secure user access.

## 🔐 User Features

### Sign Up (Registration)
- Create a new account with email and password
- Password must be at least 6 characters
- Email validation included
- Automatic sign-in after successful registration

### Sign In (Login)
- Enter registered email and password
- Session persists across app restarts
- Clear error messages for invalid credentials

### Forgot Password
- Password reset link sent via email
- Secure token-based reset process
- No need to contact support

### Sign Out
- Secure logout with confirmation
- Clears all session data

## 🔥 Firebase Authentication Setup

### Step 1: Enable Email/Password Authentication

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Navigate to **Build** → **Authentication**
4. Click **Get Started** (if not already enabled)
5. Go to **Sign-in method** tab
6. Find **Email/Password** in the list
7. Click on **Email/Password**
8. Toggle the **Enable** switch
9. Click **Save**

### Step 2: Configure Email Settings (Optional)

For password reset emails, you can customize:

1. In Firebase Console → **Authentication** → **Templates**
2. Select **Password reset**
3. Customize email template
4. Set your sender name and reply-to address

## 🎯 User Flow

### First Time Users

```
1. Open app → Login Screen
2. Tap "Create Account"
3. Enter email and password
4. Confirm password
5. Tap "Create Account"
6. Automatically signed in → Dashboard
```

### Returning Users

```
1. Open app → Login Screen
2. Enter email and password
3. Tap "Sign In"
4. Redirected to Dashboard
```

### Password Reset

```
1. Login Screen → Tap "Forgot Password?"
2. Enter email address
3. Tap "Send Reset Link"
4. Check email for reset link
5. Click link in email
6. Set new password
7. Return to app and sign in
```

## 🔒 Security Features

### Password Requirements
- Minimum 6 characters
- No maximum length (Firebase handles this)
- Can include any characters

### Account Security
- Passwords are hashed and encrypted by Firebase
- No plaintext password storage
- Secure token-based authentication
- Session tokens automatically refreshed

### Email Verification (Optional)
To enable email verification:

1. In Firebase Console → Authentication → Templates
2. Customize "Email verification" template
3. In your app, call:
```dart
await user.sendEmailVerification();
```

## 🛠️ Error Handling

### Common Errors & Solutions

**"No account found with this email"**
- Solution: User needs to create an account first

**"Incorrect password"**
- Solution: User should try forgot password flow

**"Please enter a valid email address"**
- Solution: Check email format (must include @)

**"An account already exists with this email"**
- Solution: User should sign in instead of registering

**"Password should be at least 6 characters"**
- Solution: Choose a longer password

**"Invalid email or password"**
- Solution: Double-check credentials or reset password

## 📱 User Experience Features

### Sign In Screen
- ✅ Email input field
- ✅ Password input with show/hide toggle
- ✅ Form validation
- ✅ Loading states
- ✅ Error messages
- ✅ Forgot password link
- ✅ Create account button

### Registration Screen
- ✅ Email input field
- ✅ Password input with show/hide toggle
- ✅ Confirm password field
- ✅ Password match validation
- ✅ Form validation
- ✅ Loading states
- ✅ Error messages
- ✅ Back to sign in link

## 🔄 Account Management

### Sign Out
1. Tap account icon in app bar
2. Tap "Sign Out" in dialog
3. Confirm sign out
4. Redirected to login screen

### Change Password
Currently implemented via Firebase:
1. Use "Forgot Password" on login screen
2. Reset password via email
3. Sign in with new password

### Delete Account
To implement account deletion:
1. Add delete account option in settings
2. Implement with:
```dart
await FirebaseAuth.instance.currentUser?.delete();
```

## 🎨 UI Components

### Login Screen
- Clean, professional design
- Company logo/icon
- Email and password fields
- Primary "Sign In" button
- Outlined "Create Account" button
- "Forgot Password?" link
- Terms of service disclaimer

### Register Screen
- Similar design to login
- Additional confirm password field
- Password strength indicator (optional)
- Account creation confirmation

## 🔧 Testing Authentication

### Test User Creation

1. **Open the app**
2. **Tap "Create Account"**
3. **Enter test credentials:**
   - Email: test@example.com
   - Password: test123
   - Confirm: test123
4. **Tap "Create Account"**
5. **Verify successful login to dashboard**

### Test Sign In

1. **Sign out if logged in**
2. **Enter test credentials**
3. **Tap "Sign In"**
4. **Verify successful login**

### Test Password Reset

1. **Tap "Forgot Password?"**
2. **Enter registered email**
3. **Tap "Send Reset Link"**
4. **Check email inbox**
5. **Click reset link**
6. **Set new password**
7. **Sign in with new password**

## 🚨 Troubleshooting

### "Firebase not configured" error
- Verify firebase_options.dart has correct credentials
- Ensure Firebase Authentication is enabled in console
- Check that Email/Password provider is enabled

### Password reset email not received
- Check spam/junk folder
- Verify email address is correct
- Wait a few minutes for delivery
- Check Firebase Console for delivery logs

### "Too many requests" error
- Firebase has rate limiting
- Wait a few minutes before trying again
- This protects against brute force attacks

### Session expires too quickly
- Default session is very long (Firebase handles this)
- If issues persist, check Firebase Console settings
- May need to re-authenticate periodically

## 📊 User Management

### View Users in Firebase Console

1. Go to Firebase Console
2. Select your project
3. Navigate to Authentication → Users
4. See all registered users
5. Can manually disable/delete users

### User Data

Each user has:
- **UID** - Unique identifier
- **Email** - User's email address
- **Created** - Account creation date
- **Last Sign In** - Last login timestamp

## 🎯 Best Practices

### For Users
- Use strong, unique passwords
- Don't share login credentials
- Sign out on shared devices
- Keep email address up to date

### For Administrators
- Monitor user activity in Firebase Console
- Set up email verification for production
- Implement account recovery procedures
- Regular security audits
- Monitor for suspicious login patterns

## 🔐 Production Deployment

Before going to production:

1. ✅ Enable email verification
2. ✅ Customize email templates
3. ✅ Set up proper error logging
4. ✅ Implement account security measures
5. ✅ Add privacy policy and terms of service
6. ✅ Test all authentication flows
7. ✅ Set up monitoring and alerts
8. ✅ Configure Firebase App Check
9. ✅ Review and test error handling
10. ✅ Implement proper session management

## 📚 Additional Resources

- [Firebase Authentication Documentation](https://firebase.google.com/docs/auth)
- [Email/Password Auth Guide](https://firebase.google.com/docs/auth/web/password-auth)
- [Firebase Security Rules](https://firebase.google.com/docs/rules)
- [Best Practices](https://firebase.google.com/docs/auth/web/best-practices)

---

**Authentication is now fully configured with email/password! Users can register, sign in, and manage their accounts securely.** 🔒
