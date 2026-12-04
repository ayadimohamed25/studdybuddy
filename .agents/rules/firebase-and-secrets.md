---
trigger: always_on
description: Keep Firebase access in services and never put secrets in code or files.
---

# Firebase and secrets

- Firebase calls (FirebaseAuth, Firestore) are allowed only in files under `lib/core/services/`.
- Screens and widgets must never import firebase packages directly.
- Blocs must call a service, never Firebase itself.
- Never write API keys, tokens or passwords in source files, markdown files, config files or commits.
- Never open, print or commit `mcp_config.json`.