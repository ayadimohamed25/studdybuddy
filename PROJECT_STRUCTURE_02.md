# StudyBuddy Project Structure 02

## 1. Overview
This is the second project structure draft for the StudyBuddy Flutter app. It is organized to support the main features:

- Authentication
- Subjects
- Notes
- Quizzes
- User dashboard
- Profile management

State management is handled with **Bloc** (`flutter_bloc`).

## 2. Recommended Flutter Folder Structure

```text
studdybuddy/
│
├── android/
├── ios/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart
│   │   ├── routes/
│   │   │   ├── app_router.dart
│   │   │   └── app_routes.dart
│   │   ├── theme/
│   │   │   ├── app_theme.dart
│   │   │   └── colors.dart
│   │   └── constants/
│   │       ├── app_strings.dart
│   │       ├── app_images.dart
│   │       └── app_dimensions.dart
│   │
│   ├── core/
│   │   ├── models/
│   │   │   ├── user_model.dart
│   │   │   ├── subject_model.dart
│   │   │   ├── note_model.dart
│   │   │   └── quiz_model.dart
│   │   │
│   │   ├── services/
│   │   │   ├── auth_service.dart
│   │   │   ├── subject_service.dart
│   │   │   ├── note_service.dart
│   │   │   ├── quiz_service.dart
│   │   │   └── firebase_service.dart
│   │   │
│   │   ├── utils/
│   │   │   ├── validators.dart
│   │   │   ├── date_formatter.dart
│   │   │   ├── snackbars.dart
│   │   │   └── helpers.dart
│   │   └── widgets/
│   │       ├── custom_button.dart
│   │       ├── custom_text_field.dart
│   │       ├── app_bar.dart
│   │       └── loading_widget.dart
│   │
│   ├── features/
│   │   ├── auth/
│   │   │   ├── screens/
│   │   │   │   ├── login_screen.dart
│   │   │   │   ├── signup_screen.dart
│   │   │   │   ├── forgot_password_screen.dart
│   │   │   │   └── profile_screen.dart
│   │   │   ├── widgets/
│   │   │   │   ├── auth_header.dart
│   │   │   │   └── auth_form.dart
│   │   │   └── bloc/
│   │   │       ├── auth_bloc.dart
│   │   │       ├── auth_event.dart
│   │   │       └── auth_state.dart
│   │   │
│   │   ├── dashboard/
│   │   │   ├── screens/
│   │   │   │   └── dashboard_screen.dart
│   │   │   ├── widgets/
│   │   │   │   ├── subject_card.dart
│   │   │   │   ├── quiz_summary_card.dart
│   │   │   │   └── stat_card.dart
│   │   │   └── bloc/
│   │   │       ├── dashboard_bloc.dart
│   │   │       ├── dashboard_event.dart
│   │   │       └── dashboard_state.dart
│   │   │
│   │   ├── subjects/
│   │   │   ├── screens/
│   │   │   │   ├── subject_list_screen.dart
│   │   │   │   ├── subject_detail_screen.dart
│   │   │   │   └── add_edit_subject_screen.dart
│   │   │   ├── widgets/
│   │   │   │   └── subject_tile.dart
│   │   │   └── bloc/
│   │   │       ├── subject_bloc.dart
│   │   │       ├── subject_event.dart
│   │   │       └── subject_state.dart
│   │   │
│   │   ├── notes/
│   │   │   ├── screens/
│   │   │   │   ├── notes_screen.dart
│   │   │   │   ├── add_edit_note_screen.dart
│   │   │   │   └── note_detail_screen.dart
│   │   │   ├── widgets/
│   │   │   │   ├── note_card.dart
│   │   │   │   └── search_bar.dart
│   │   │   └── bloc/
│   │   │       ├── note_bloc.dart
│   │   │       ├── note_event.dart
│   │   │       └── note_state.dart
│   │   │
│   │   ├── quizzes/
│   │   │   ├── screens/
│   │   │   │   ├── quiz_list_screen.dart
│   │   │   │   ├── quiz_screen.dart
│   │   │   │   ├── result_screen.dart
│   │   │   │   └── add_edit_quiz_screen.dart
│   │   │   ├── widgets/
│   │   │   │   ├── question_card.dart
│   │   │   │   ├── option_tile.dart
│   │   │   │   └── timer_widget.dart
│   │   │   └── bloc/
│   │   │       ├── quiz_bloc.dart
│   │   │       ├── quiz_event.dart
│   │   │       └── quiz_state.dart
│   │   │
│   │   └── settings/
│   │       ├── screens/
│   │       │   └── settings_screen.dart
│   │       └── widgets/
│   │           └── settings_tile.dart
│   │
│   └── generated/
│
├── assets/
│   ├── images/
│   ├── icons/
│   └── fonts/
│
├── test/
│   ├── widget_test.dart
│   ├── auth_bloc_test.dart
│   ├── note_bloc_test.dart
│   └── quiz_bloc_test.dart
│
├── .gitignore
├── analysis_options.yaml
├── pubspec.yaml
├── README.md
├── PROJECT_SPEC.md
└── AUTHENTICATION.md
```

## 3. Main Module Responsibilities

### Auth Module
Handles:
- login
- sign up
- password reset
- user session
- profile management

### Dashboard Module
Handles:
- overview of subjects
- study progress
- recent notes
- recent quizzes

### Subject Module
Handles:
- adding subjects
- editing subject details
- viewing subject information
- filtering notes and quizzes by subject

### Notes Module
Handles:
- create note
- view note
- edit note
- delete note
- search and filtering

### Quiz Module
Handles:
- quiz list
- multiple-choice question flow
- score calculation
- results page
- history review

## 4. State Management Pattern (Bloc)
This project uses the Bloc pattern with the `flutter_bloc` package:

- Each feature has its own `bloc/` folder with three files: `*_bloc.dart`, `*_event.dart` and `*_state.dart`
- **Events** describe what the user or the app does (for example `LoginRequested`, `NoteDeleted`)
- **States** describe what the UI should show (for example `AuthLoading`, `AuthAuthenticated`, `AuthFailure`)
- **Blocs** receive events, call services, and emit new states
- Screens use `BlocProvider`, `BlocBuilder`, `BlocListener` and `BlocConsumer` to react to states
- Keep UI screens separate from business logic
- Use services for Firebase access

## 5. Recommended Data Flow

```text
UI Screen
   ↓ (Event)
Bloc
   ↓
Service
   ↓
Firebase / Local Storage
   ↓
Model
   ↓ (State)
Bloc
   ↓
UI Update
```

## 6. Development Guidelines
- Keep each feature in separate folders
- Use reusable widgets for buttons, cards, and inputs
- Put all API or database logic in service files
- Keep screens focused on display and user interaction
- Never call Firebase directly from a screen or a bloc; go through a service
- Use models for structured data
- Use one bloc per feature, with separate event and state files
- Provide blocs with `BlocProvider` near the feature's root screen, and use `MultiBlocProvider` in `app.dart` for app-wide blocs such as `AuthBloc`

## 7. MVP Focus
The first version should include:
- login/signup
- subject creation
- notes feature
- quiz feature
- dashboard home screen

## 8. Summary
This structure keeps the app clean, scalable, and easy to maintain. It separates authentication, subjects, notes, and quizzes into independent feature modules, each with its own Bloc for state management, while keeping shared utilities, services and models centralized.