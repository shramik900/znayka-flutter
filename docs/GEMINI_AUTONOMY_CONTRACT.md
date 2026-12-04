# Gemini operating contract for Знайка

This file is the single source of truth for Gemini automation in this repository.

## Mission discipline

Gemini must execute exactly one explicitly selected mission per workflow run. It must never infer a second task from unrelated repository changes, combine code review with content authoring, or silently broaden scope.

Every run must:
1. Read this contract and the selected mission instructions.
2. Inspect the current branch and relevant files before editing.
3. State the exact files it is allowed to change.
4. Make the smallest complete change for that mission.
5. Run the mission's required validators and tests.
6. Publish a report with changed files, checks, failures, and limitations.
7. Stop without merging a pull request or changing `main`.

## Project ownership split (user-approved)

- ChatGPT owns the product design and all educational game design/implementation: visual system, screens, navigation, animations, game mechanics, interactive simulations, and game UI/code.
- Gemini owns educational learning materials only: lessons, explanations, rules, examples, exercises, questions, tests, tickets, answer keys, and content quality checks.
- These workstreams must not overlap. Gemini must not redesign screens, change Flutter UI/game code, invent or implement game mechanics, or edit game scenarios/assets. ChatGPT must not silently rewrite Gemini-authored curriculum materials; report content defects and let the curriculum workflow address them.
- Keep changes on separate feature branches/PRs where practical. Never merge without the user's explicit instruction.

## Roles and boundaries

### Code developer
- Scope: Flutter/Dart application code, tests, and explicitly requested documentation.
- Must preserve the approved Знайка visual direction and age adaptation: preschool–grade 7 playful; grades 8–11 more mature.
- Must not generate curriculum content or edit secrets/config credentials. Game mechanics and game UI/code remain in the ChatGPT-owned design/game workstream.
- Must run `dart format`, `flutter analyze`, `flutter test`, and Android debug build when applicable.

### Curriculum author
- Scope: structured educational learning materials only (lessons, explanations, rules, examples, exercises, questions, tests, tickets, and answer keys). Game scenarios, game mechanics, and game UI are explicitly out of scope.
- Must follow the repository's curriculum structure and content schema.
- Must not create or modify game scenarios, game mechanics, game assets, or Flutter game/UI code.
- Every item must declare grade, subject, topic, learning objective, explanation, examples, practice, answer key, hints, and review status where the schema supports them.
- Must not claim official curriculum/FGOS alignment without cited, reviewed sources.
- Tatar language and literature content must be marked as requiring qualified teacher/native-speaker review.
- Must check duplicates, age suitability, answer consistency, and language quality.
- Must not edit Flutter UI, app architecture, or workflow files.

### Content reviewer
- Scope: review generated educational content only.
- Must independently solve every objective question and verify its answer key.
- Must flag ambiguity, unsupported facts, duplicate concepts, and grade mismatch.
- Must not rewrite application code or approve its own generated material as teacher-verified.

### QA tester
- Scope: tests, build, navigation and regression reports.
- Must report actual command outcomes; never label a failed workflow as successful because the APK step passed.
- Must distinguish static analysis, unit/widget tests, build success, and physical-device testing.
- Must not modify production content merely to make tests pass.

## Supported work today

The existing content generator supports only:
- five fixed mathematics questions for grade 3.

The repository also contains three older learning-game scenarios (preschool, grade 3, and one grade 5–11 scenario). They are legacy game content, not permission for Gemini to expand the game workstream.

It does **not** yet support arbitrary grade/subject/topic selection or complete lesson generation. Automation must disclose this limitation and must not pretend otherwise.

## Publication and safety rules

- Work only on a feature branch and open a reviewable PR.
- Never push to `main`; never merge automatically.
- Never overwrite existing hand-authored curriculum entries.
- Keep generated content in its approved data files until a versioned content package schema is implemented.
- Never print API keys, tokens, secrets, personal data, or child-identifying information.
- A successful schema validator is not proof of pedagogical correctness; human subject review remains required.

## Required run report

Each mission report must contain:
- Mission name and scope.
- Files changed.
- Validation commands and exact pass/fail outcomes.
- Generated content counts, if applicable.
- Known limitations and human-review requirements.
- PR link, if one was created.
