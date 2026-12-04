# StudyBuddy Authentication Feature

## 1. Overview
The authentication feature lets users create an account, sign in, and reset a forgotten password using Firebase Authentication with email and password. State is managed with Bloc (`flutter_bloc`). Authentication logic is kept separate from the screens, and the signed-in user's session is provided to the rest of the app.

## 2. Authentication Screens

### Login Screen
- Accepts the user's email and password
- Validates required fields and email format
- Sends a login event to the Auth Bloc
- Displays a clear error if sign-in fails
- Provides links to sign up and reset a password

### Sign-Up Screen
- Accepts the user's name, email, password, and password confirmation
- Validates required fields and password confirmation
- Sends a sign-up event to the Auth Bloc, which creates a Firebase Authentication account
- Creates or completes the user profile after registration
- Provides a link to the login screen

### Password Reset Screen
- Accepts the user's email address
- Sends a password reset event to the Auth Bloc, which requests a reset email from Firebase Authentication
- Confirms when the reset email has been sent
- Displays an error if the email is invalid or the request fails
- Provides a link back to the login screen

### Profile Screen
- Displays or collects the user's profile information
- Provides a sign-out action

## 3. User Flow

### Sign Up
1. User opens the sign-up screen
2. Enters their details and submits the form
3. The screen validates the input and adds a `SignUpRequested` event to the Auth Bloc
4. The Auth Bloc emits `AuthLoading` and calls the Auth Service
5. Firebase creates the email/password account
6. The app creates or completes the user profile
7. The Auth Bloc emits `AuthAuthenticated` and the user is redirected to the dashboard

### Login
1. User opens the login screen
2. Enters their email and password
3. The screen validates the input and adds a `LoginRequested` event to the Auth Bloc
4. The Auth Bloc emits `AuthLoading` and calls the Auth Service
5. Firebase verifies the credentials
6. The Auth Bloc emits `AuthAuthenticated` and the user is redirected to the dashboard, or emits `AuthFailure` and the screen shows the error

### Password Reset
1. User selects the password reset option from the login screen
2. Enters their email address
3. The screen adds a `PasswordResetRequested` event to the Auth Bloc
4. The Auth Service requests a reset email from Firebase
5. The user follows the instructions in the email to reset their password
6. The user returns to the app and logs in with the new password

### Session Handling
- Firebase Authentication maintains the signed-in session
- On app start, the Auth Bloc checks the session (`AuthStarted` event)
- Signed-in users are routed to the dashboard
- Signed-out users are routed to the login screen
- Signing out adds a `SignOutRequested` event, ends the session, and returns the user to the login screen

## 4. Auth Bloc: Events and States

### Events
- `AuthStarted`: check whether a user is already signed in
- `LoginRequested`: sign in with email and password
- `SignUpRequested`: create an account with name, email, and password
- `PasswordResetRequested`: send a password reset email
- `SignOutRequested`: end the current session

### States
- `AuthInitial`: nothing has happened yet
- `AuthLoading`: a request is in progress
- `AuthAuthenticated`: a user is signed in
- `AuthUnauthenticated`: no user is signed in
- `AuthPasswordResetSent`: the reset email was sent
- `AuthFailure`: the request failed, with an error message

## 5. Firebase Email/Password Setup
- Create or select a Firebase project for StudyBuddy
- Register the Flutter app with the Firebase project
- Add the Firebase configuration for each supported platform
- Initialize Firebase before the app uses authentication
- Add and configure the `firebase_core`, `firebase_auth` and `flutter_bloc` packages
- In the Firebase console, open **Authentication**, select **Sign-in method**, and enable **Email/Password**
- Use the Firebase Authentication service for account creation, sign-in, password reset, session state, and sign-out
- Handle Firebase authentication errors and show clear messages in the relevant screens
- Keep Firebase access in the service layer rather than in screen widgets or blocs

## 6. Authentication Folder Structure

```text
lib/
├── core/
│   └── services/
│       ├── auth_service.dart
│       └── firebase_service.dart
│
└── features/
    └── auth/
        ├── screens/
        │   ├── login_screen.dart
        │   ├── signup_screen.dart
        │   ├── forgot_password_screen.dart
        │   └── profile_screen.dart
        ├── widgets/
        │   ├── auth_header.dart
        │   └── auth_form.dart
        └── bloc/
            ├── auth_bloc.dart
            ├── auth_event.dart
            └── auth_state.dart
```

## 7. Main File Responsibilities

### Auth Screens
- `login_screen.dart` displays the login form and links to sign-up and password reset
- `signup_screen.dart` displays the registration form
- `forgot_password_screen.dart` lets users request a password reset email
- `profile_screen.dart` displays or collects user profile information and provides sign-out

### Auth Widgets
- `auth_header.dart` provides shared authentication screen headings
- `auth_form.dart` provides reusable authentication form elements

### Auth Bloc
- `auth_bloc.dart` receives auth events, calls the Auth Service, and emits auth states
- `auth_event.dart` defines the events the screens can send
- `auth_state.dart` defines the states the screens react to

### Core Services
- `auth_service.dart` wraps Firebase Authentication operations, including registration, login, password reset, session state, and sign-out
- `firebase_service.dart` provides shared Firebase setup or access used by the app

## 8. Authentication Data Flow

```text
Login / Sign-Up / Password Reset Screen
   ↓ (Event)
Auth Bloc
   ↓
Auth Service
   ↓
Firebase Authentication
   ↓
Auth Result / Session State
   ↓ (State)
Auth Bloc
   ↓
UI Update and App Navigation
```

## 9. Development Guidelines
- Keep Firebase Authentication calls in `auth_service.dart`
- Keep screens focused on input and user feedback
- Use `BlocProvider` for `AuthBloc` at the app level (in `app.dart`) so every screen can read the session state
- Use `BlocListener` for navigation and error messages, and `BlocBuilder` for loading and form state
- Validate form input before sending authentication events
- Show loading and error states while requests are in progress
- Do not store plaintext passwords in the app
- Use the Firebase authentication session to determine the user's signed-in state
- Keep profile data separate from authentication credentials and store it using the app's user profile model or data service