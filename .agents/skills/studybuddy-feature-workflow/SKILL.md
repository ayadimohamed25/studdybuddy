
---
name: StudyBuddy Feature Workflow
description: A beginner-friendly procedure for implementing and testing features in the StudyBuddy Flutter app.
---

# StudyBuddy Feature Workflow

Use this procedure whenever implementing or fixing a StudyBuddy feature.

## Step 1: Understand the request
- Restate the requested feature in simple language.
- Read `docs/product/overview.md` and `docs/specs/` and inspect relevant existing files.
- Identify which files may need to change.

## Step 2: Make a small plan
- Explain the planned changes before editing.
- Keep the implementation simple and consistent with the existing project.
- Ask for clarification if an important requirement is unclear.

## Step 3: Implement incrementally
- Change only the files needed for the feature.
- Reuse existing widgets and functions when appropriate.
- Do not add dependencies unless they are necessary.
- Follow the project's rules in `.agents/rules/`.

## Step 4: Test the feature
- Explain the commands or manual steps needed to test it.
- Run suitable tests when possible.
- If a test fails, explain the error and suggest the next fix.
- Never claim a test passed unless it actually passed.

## Step 5: Report the result
- Summarize the files changed.
- Explain how the feature works in beginner-friendly language.
- List the tests performed and any remaining limitations.
- Never include passwords, API keys, or other secrets.
