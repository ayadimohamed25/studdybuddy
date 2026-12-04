# StudyBuddy Flutter Project Specification

## 1. Project Overview
StudyBuddy is a student productivity application designed to help learners manage their academic work efficiently. The app combines authentication, subject organization, note-taking, and quiz practice into one platform.

## 2. Main Features

### Authentication
- User sign up and login
- Email/password authentication
- Social sign-in options (optional for future expansion)
- Password reset functionality
- User session persistence
- Profile setup after registration

### Subject Management
- Create and manage academic subjects
- Add subject name, color, and description
- View all subjects in a dashboard
- Track progress per subject
- Filter notes and quizzes by subject

### Notes Feature
- Create, edit, and delete notes
- Organize notes by subject
- Add titles, descriptions, and tags
- Search notes quickly
- Pin important notes
- Optional note categories like class summaries, formulas, or revision points

### Quiz Feature
- Create quizzes for each subject
- Multiple-choice questions
- Question timer option
- Quiz score tracking
- Review incorrect answers
- History of previous quiz attempts
- Difficulty levels (easy, medium, hard)

## 3. User Flow

### Sign Up / Login
1. User opens the app
2. Signs up or logs in
3. Creates profile
4. Redirected to dashboard

### Dashboard
- Shows subjects overview
- Quick access to notes
- Recent quizzes
- Progress summary

### Subject Page
- Displays topics under that subject
- Shows recent notes
- Shows related quiz list

### Notes Page
- Add new note
- Search and filter notes
- Open note for editing

### Quiz Page
- Select subject
- Start quiz
- Answer questions
- View score and review answers

## 4. Functional Requirements

### Authentication
- Secure login and registration
- Validation for email and password
- Error handling for invalid credentials
- Protected routes for authenticated users

### Subjects
- User can add, edit, and delete subjects
- Subject cards on the dashboard
- Data stored per user

### Notes
- User can create notes tied to a subject
- Notes can be searched and sorted
- User can edit or delete a note

### Quizzes
- User can add quiz questions
- User can answer questions in a quiz session
- Result is calculated and displayed
- Quiz history is saved

## 5. Suggested App Architecture

### Frontend
- Flutter
- Dart

### State Management
- Bloc

### Backend / Database
- Firebase Authentication
- Firestore or Supabase
- Local storage for offline support (optional)

### Suggested Core Packages
- firebase_core
- firebase_auth
- cloud_firestore
- flutter_bloc
- shared_preferences
- intl
- flutter_launcher_icons




## 6. MVP Scope
For the first version, focus on:
- User authentication
- Subject creation
- Note creation and management
- Quiz creation and attempt flow
- Basic dashboard and profile


