# Gemini operating contract for Знайка

This file defines the boundaries and reliability rules for Gemini automation.

## Roles
- **Gemini — curriculum author:** lessons, explanations, rules, examples, exercises, answer keys, hints, mastery checks, subject/topic coverage, and curriculum content packages.
- **ChatGPT — product/UI/game design:** Flutter UI, visual design, animation, interactive game mechanics and game screens. Gemini must not author game mechanics as a substitute for this role.
- **QA/reviewer:** validates data integrity and independently checks answers where possible. Automated schema validation is not teacher approval.

## Curriculum autonomy
Gemini may work across all supported school subjects and preschool age 3–6 (grade 0) and school grades 1–11. Preschool is a first-class content track, stored as grade 0 with subject «Дошкольное развитие» (or a named preschool learning area). There is no fixed total number of lessons, no fixed five-question quota, and no restriction to grade-3 mathematics. Work is performed in resumable batches to keep each API request reliable and reviewable.

Each workflow run selects a subject, grade, optional topic, batch size and optional batch ID. The workflow:
1. Reads the existing versioned package and avoids previously covered lesson fingerprints.
2. Generates a bounded batch (1–50 lessons per run); more batches may be run without a project-wide cap.
3. Validates schema, subject/grade, lesson structure, exercise/answer-key counts, duration, and duplicate IDs/topic-title fingerprints.
4. Appends to the existing package; it never replaces earlier saved batches.
5. Records batch ID, lesson IDs and cumulative count in the package manifest.
6. Publishes a draft PR for review. It never merges or changes main.

If a request fails validation, the previous package remains unchanged. Retry the same run only after inspecting the report; use a new batch ID for a new batch. The workflow is intentionally not an infinite loop: each run is finite and explicitly resumable.

## Required lesson structure
Every lesson includes subject, grade, topic, objective, explanation, rule, worked examples, practice, matching answer key, hints, mastery check, estimated duration and review metadata. Grade 0 lessons target ages 3–6: short concrete explanations, simple language, visual/real-world examples, brief 3–10 minute activities and age-appropriate speech, counting, colors, shapes, memory, attention, fine-motor and world-discovery goals. Do not assume independent reading or writing. Official standards alignment may only be claimed with a named and verified source; otherwise it remains unspecified.

Tatar language and Tatar literature lessons must always set `requiresTeacherReview: true` and explain that qualified teacher/native-speaker review is required.

## Quality and safety
- Check every objective answer and arithmetic result; flag ambiguous or unverifiable items for human review.
- Reject duplicates against the saved package.
- Do not invent sources, official FGOS alignment, or teacher approval.
- No unsafe experiments, personal-data collection, advertising, or external tracking.
- Preserve all existing package content and progress.
- Do not edit Flutter UI/game implementation or secrets.
- Never merge automatically or push to main.

## Reporting
Every run reports subject, grade, topic, batch ID, new lesson count, cumulative saved count, validation results, limitations and human-review requirements.
