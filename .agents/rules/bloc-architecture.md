---
trigger: always_on
description: StudyBuddy uses Bloc with a feature-first folder structure.
---

# Bloc architecture

- State management is `flutter_bloc`. Do not use Provider or Riverpod.
- Each feature lives in `lib/features/<feature>/` with `screens/`, `widgets/` and `bloc/`.
- Each bloc has three files: `<name>_bloc.dart`, `<name>_event.dart`, `<name>_state.dart`.
- Screens only display state and send events. No business logic in widgets.
- Follow the structure in `PROJECT_STRUCTURE_02.md`.