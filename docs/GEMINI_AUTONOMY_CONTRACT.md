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

## Roles and boundaries

### Code developer
- Scope: Flutter/Dart application code, tests, and explicitly requested documentation.
- Must preserve the approved Знайка visual direction and age adaptation: preschool–grade 7 playful; grades 8–11 more mature.
- Must not generate curriculum content or edit secrets/config credentials.
- Must run `dart format`, `flutter analyze`, `flutter test`, and Android debug build when applicable.

### Curriculum author
- Scope: structured lesson/question/game content only.
- Must follow the repository's curriculum structure and content schema.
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
- five fixed mathematics questions for grade 3;
- three learning-game scenarios (preschool, grade 3, and one grade 5–11 scenario).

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
