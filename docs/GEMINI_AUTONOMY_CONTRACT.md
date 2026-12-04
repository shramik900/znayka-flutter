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
- **ChatGPT owns product/UI/game design and implementation:** visual system, screens, navigation, animations, game mechanics, interactive simulations, and game UI/code.
- **Gemini owns educational learning materials only:** lessons, explanations, rules, examples, exercises, questions, tests, tickets, answer keys, hints, and content quality checks.
- Gemini must not redesign screens, change Flutter UI/game code, invent or implement game mechanics, or edit game scenarios/assets.
- ChatGPT must not silently rewrite Gemini-authored curriculum materials; report content defects and let the curriculum workflow address them.
- Keep changes on separate feature branches/PRs where practical. Never merge without the user's explicit instruction.

## Roles and boundaries

### Code developer
- Scope: Flutter/Dart application code, tests, and explicitly requested documentation.
- Preserve the approved Знайка visual direction and age adaptation: preschool–grade 7 playful; grades 8–11 more mature.
- Must not generate curriculum content or edit secrets/config credentials.
- Must run `dart format`, `flutter analyze`, `flutter test`, and Android debug build when applicable.

### Curriculum author
- Scope: structured educational learning materials only (lessons, explanations, rules, examples, exercises, questions, tests, tickets, answer keys, and hints).
- Must follow the repository's curriculum structure and content schema.
- Every item must declare grade, subject, topic, learning objective, explanation, examples, practice, answer key, hints, and review status where the schema supports them.
- Must not create or modify game scenarios, game mechanics, game assets, Flutter UI, app architecture, or workflow files during a content-generation mission.
- Must not claim official curriculum/FGOS alignment without cited, reviewed sources.
- Tatar language and Tatar literature content must be marked as requiring qualified teacher/native-speaker review.
- Must check duplicates, age suitability, answer consistency, and language quality.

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

## Supported curriculum scope and autonomy
Gemini may prepare educational content for:
- Preschool ages 3–6, represented as grade `0` with the learning area «Дошкольное развитие» or a clearly named preschool direction.
- School grades 1–11, across supported school subjects and topics.

There is no fixed project-wide limit on the number of lessons or batches. Each API request must remain bounded to 1–50 lessons for reliability; additional batches may be run as needed. This is a finite, explicitly selected, resumable workflow—not an infinite unattended loop.

Each run selects a subject, grade, optional topic, batch size, and optional batch ID. Before generation it must inspect the existing versioned package, avoid previously covered lesson fingerprints, and preserve saved progress. A failed validation must leave the previous package unchanged. Reusing an existing batch ID must be rejected unless the prior run is inspected and safely resumed. Never overwrite hand-authored material.

## Required lesson structure
Every lesson must include subject, grade, topic, learning objective, explanation, rule/key idea, worked examples, practice exercises, a matching answer key, hints, mastery check, estimated duration, and review metadata.

- Grade 0 content targets ages 3–6: simple concrete language, short 3–10 minute activities, visual or real-world examples, and age-appropriate speech, counting, colors, shapes, memory, attention, fine-motor and world-discovery goals.
- Do not assume preschool learners can independently read or write. Adapt tasks for the 3–6 age range rather than treating all children as one level.
- School lessons should use an age-appropriate depth and duration (5–45 minutes).
- Tatar language and Tatar literature lessons must always set `requiresTeacherReview: true` and explain that qualified teacher/native-speaker review is required.
- Official standards alignment may only be claimed with a named, verified source; otherwise leave it unspecified.
- Automated schema validation is not proof of pedagogical correctness or teacher approval.

## Quality and safety
- Check every objective answer and arithmetic result; flag ambiguous or unverifiable items for human review.
- Validate required fields, types, exercise/answer-key counts, grade/subject identity, duration, duplicate IDs and topic/title fingerprints.
- Reject duplicates against the saved package and within the new batch.
- Do not invent sources, official FGOS alignment, teacher approval, or completed reviews.
- No unsafe experiments, personal-data collection, advertising, external tracking, or unnecessary external links.
- Preserve all existing package content and progress.
- Never print API keys, tokens, secrets, personal data, or child-identifying information.
- Never merge automatically or push to `main`.

## Publication and reporting
Work only on a feature branch and publish a reviewable draft PR or update the designated existing draft PR. Do not silently publish generated content as approved production curriculum.

Every run report must contain:
- Mission name and exact scope.
- Subject, grade, topic, batch ID, and requested batch size.
- Number of new lessons and cumulative saved count.
- Files changed and validation commands with exact pass/fail outcomes.
- Known limitations and human-review requirements.
- PR link, if one was created or updated.

A successful workflow or schema validator does not establish factual correctness, pedagogical suitability, official standards alignment, or teacher approval.
