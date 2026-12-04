---
name: add-feature-module
description: Use when asked to add a new feature module to StudyBuddy (screens, widgets and a Bloc). Creates the folder structure and files following the project conventions.
---

# Add a feature module

1. Ask for the feature name (example: `notes`).
2. Create `lib/features/<feature>/screens/`, `widgets/` and `bloc/`.
3. In `bloc/`, create `<feature>_bloc.dart`, `<feature>_event.dart` and `<feature>_state.dart`, with an initial, loading, loaded and failure state.
4. Create one screen file per screen listed in `PROJECT_STRUCTURE_02.md` for that feature.
5. If data is needed, create `lib/core/services/<feature>_service.dart` and call it from the bloc.
6. Register the bloc with `BlocProvider` in the feature's root screen.
7. Run `flutter analyze` and fix every issue before finishing.