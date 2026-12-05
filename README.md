# StudyBuddy

## Status

- **F1 Auth & profile, F2 Subjects & notes, F3 AI study tools: done.** All acceptance criteria are ticked in `docs/specs/`.
- `flutter analyze`: 0 issues. `flutter test`: all 250 tests passing.
- Built with the Stitch, Dart and Firebase MCP servers.
- `AUTHENTICATION.md`, `PROJECT_SPEC.md` and `PROJECT_STRUCTURE_02.md` are from earlier course sessions; the current documentation is in `docs/`.

A Flutter + Firebase app that lets students organize notes by subject and study them with AI: summaries, quizzes and flashcards.

This repository is also a **ready-to-use AI-assisted development kit**: the same files steer Antigravity, Claude Code, Cursor, Codex, Copilot, OpenCode, Kilo and Cline.

## Start here

| I want to… | Open |
|---|---|
| Understand the app | `docs/product/overview.md` → `docs/product/features.md` |
| Understand the code structure | `docs/architecture.md` |
| See what to build, feature by feature | `docs/specs/` |
| Understand spec vs rules vs skills vs MCP | `docs/ai/ecosystem.md` ← **read this first if you're lost** |
| Set up my AI tool | `docs/ai/tool-setup.md` |
| Connect MCP servers | `docs/ai/mcp.md` |
| Install skills | `docs/ai/skills-catalog.md` |
| Know what to type to the agent | `docs/prompts/` |

## Repository map (AI kit)

```
AGENTS.md                  ← always loaded by every agent: the project's instructions
CLAUDE.md                  ← one line: @AGENTS.md (bridge for Claude Code)
.agents/
  rules/                   ← constraints per topic (architecture, state, testing, firebase)
  skills/                  ← installed from skills.sh (not hand-written)
.claude/skills/            ← same skills, linked for Claude Code and Cline
docs/
  product/                 ← overview + features (the "why" and "what")
  architecture.md          ← Lite Clean + Cubit, folders, data model
  specs/                   ← one spec per feature + _template.md (the contract)
  prompts/                 ← 01 bootstrap · 02 write spec · 03 implement · 04 review
  ai/                      ← how the AI ecosystem works and how to set up each tool
```

## Quick start

```bash
git clone <repo-url> && cd studybuddy
flutter pub get
flutterfire configure            # connects your own Firebase project
# install the skills listed by your teacher (docs/ai/skills-catalog.md)
# configure MCP for your tool (docs/ai/mcp.md)
flutter analyze && flutter test
```

Then open your agent at the project root, run the check prompt from `docs/ai/tool-setup.md`, and follow the loop:

```
spec ─► prompt 03 (plan) ─► approve ─► tests + code ─► analyze/test ─► prompt 04 (review) ─► PR
```

## Firebase AI Logic: App Check

The AI study tools (F3) call Gemini through **Firebase AI Logic** with the **Gemini Developer API** backend (works on the free Spark plan). The model name lives only in `lib/core/ai/ai_config.dart`; check it against <https://firebase.google.com/docs/ai-logic/models> before changing it.

The AI features need **App Check**. `main.dart` activates it before any AI call: debug builds use the **debug provider**, release builds use Play Integrity (Android) or App Attest with DeviceCheck fallback (iOS). Without a registered debug token, every AI call fails and the app shows "AI couldn't generate this. Try again."

**Register your debug token (once per device or emulator install):**

1. Run a debug build: `flutter run`.
2. Copy the token from the logs:
   - **Android:** in the `flutter run` output or Logcat, find the line
     `DebugAppCheckProvider: Enter this debug secret into the allow list in the Firebase Console for your project: <TOKEN>`.
   - **iOS:** open `ios/Runner.xcworkspace` in Xcode, add `-FIRDebugEnabled` under *Product → Scheme → Edit Scheme → Run → Arguments Passed On Launch*, run, and find
     `[AppCheckCore][I-GAC004001] App Check debug token: '<TOKEN>'` in the Xcode console.
3. In the [Firebase console](https://console.firebase.google.com/), open your project, then **Security → App Check → Apps** tab.
4. Find your app (Android or iOS), click the **⋮** menu, choose **Manage debug tokens**, then **Add debug token**. Give it a name (for example `my-pixel-emulator`), paste the token, and save.
5. Restart the app and try *Generate summary* again.

Keep the token private: never commit it or ship it. If it leaks, delete it with *Manage debug tokens*. Reinstalling the app or wiping the emulator creates a new token that you must register again.

Make sure the **Firebase AI Logic** page of the console shows the Gemini Developer API as enabled. Turning on App Check *enforcement* for AI Logic is optional in development; once enforced, only registered debug tokens and real attested devices can call the model.

## Ground rules

1. No code without a spec. Your own idea? Use prompt 02 first.
2. The agent proposes, you approve. You are responsible for every line you push.
3. `flutter analyze` clean and `flutter test` green before every PR.
