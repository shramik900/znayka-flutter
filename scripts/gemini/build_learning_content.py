#!/usr/bin/env python3
"""Validate Gemini's structured learning content and append safe Dart entries."""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / "znayka_flutter" / "lib" / "data"
RESPONSE = Path("/tmp/gemini-response.json")
CURRICULUM = DATA / "curriculum.dart"
QUESTIONS = DATA / "generated_practice.dart"
GAMES = DATA / "generated_learning_games.dart"

def fail(message):
    raise SystemExit(f"Content validation failed: {message}")

def dart_string(value):
    return json.dumps(value, ensure_ascii=False)

def required_text(obj, key, limit=500):
    value = obj.get(key)
    if not isinstance(value, str) or not value.strip() or len(value) > limit:
        fail(f"{key} must be a non-empty string of at most {limit} characters")
    return value.strip()

def string_list(obj, key, minimum=1, maximum=12, limit=300):
    value = obj.get(key)
    if not isinstance(value, list) or not minimum <= len(value) <= maximum:
        fail(f"{key} must contain {minimum}..{maximum} items")
    result = []
    for item in value:
        if not isinstance(item, str) or not item.strip() or len(item) > limit:
            fail(f"{key} contains an invalid item")
        result.append(item.strip())
    return result

raw = json.loads(RESPONSE.read_text(encoding="utf-8"))
if raw.get("error"):
    fail("Gemini API returned an error")
candidates = raw.get("candidates") or []
if not candidates:
    fail("Gemini returned no candidates")
candidate = candidates[0]
if candidate.get("finishReason") == "MAX_TOKENS":
    fail("Gemini response was truncated; increase output budget or reduce prompt")
parts = candidate.get("content", {}).get("parts", [])
answer = "\n".join(p.get("text", "") for p in parts if isinstance(p, dict)).strip()
if not answer:
    fail("Gemini returned empty content")
try:
    payload = json.loads(answer)
except json.JSONDecodeError:
    cleaned = re.sub(r"^\s*```(?:json)?\s*|\s*```\s*$", "", answer, flags=re.I)
    try:
        payload = json.loads(cleaned)
    except json.JSONDecodeError as exc:
        fail(f"Gemini output is not valid JSON ({exc})")

curriculum = CURRICULUM.read_text(encoding="utf-8")
question_items = payload.get("questions")
game_items = payload.get("games")
if not isinstance(question_items, list) or len(question_items) != 5:
    fail("expected exactly five questions")
if not isinstance(game_items, list) or len(game_items) != 3:
    fail("expected exactly three games")

question_entries = []
seen_question_topics = set()
for index, item in enumerate(question_items, 1):
    if not isinstance(item, dict):
        fail(f"question {index} must be an object")
    subject = required_text(item, "subject", 80)
    topic = required_text(item, "topic", 160)
    expected_topics = {
        "Числа до 1000",
        "Письменное сложение и вычитание",
        "Умножение и деление",
        "Доли и простые дроби",
        "Площадь прямоугольника",
    }
    if subject != "Математика" or topic not in expected_topics or topic not in curriculum:
        fail(f"question {index} must use one of the five exact grade-3 math topics")
    if item.get("schoolClass") != 3:
        fail(f"question {index} must target grade 3")
    if topic in seen_question_topics:
        fail("question topics must be distinct")
    seen_question_topics.add(topic)
    prompt = required_text(item, "prompt", 500)
    options = string_list(item, "options", 4, 4, 250)
    correct = item.get("correctIndex")
    if isinstance(correct, bool) or not isinstance(correct, int) or not 0 <= correct <= 3:
        fail(f"question {index} has invalid correctIndex")
    explanation = required_text(item, "explanation", 700)
    question_entries.append(
        "  GeneratedPracticeQuestion(\n"
        f"    subject: {dart_string(subject)}, schoolClass: 3,\n"
        f"    topicContains: {dart_string(topic)},\n"
        f"    prompt: {dart_string(prompt)},\n"
        f"    options: <String>[{', '.join(dart_string(x) for x in options)}],\n"
        f"    correctIndex: {correct}, explanation: {dart_string(explanation)},\n"
        "  ),"
    )

game_entries = []
seen_topics, seen_mechanics = set(), set()
expected = [(0, "preschool"), (3, "primary")]
for index, item in enumerate(game_items, 1):
    if not isinstance(item, dict):
        fail(f"game {index} must be an object")
    title = required_text(item, "title", 100)
    subject = required_text(item, "subject", 80)
    school_class = item.get("schoolClass")
    age_group = required_text(item, "ageGroup", 30)
    if index <= 2:
        if (school_class, age_group) != expected[index - 1]:
            fail(f"game {index} has incorrect age group")
    elif isinstance(school_class, bool) or not isinstance(school_class, int) or not 5 <= school_class <= 11 or age_group != "secondary":
        fail("secondary game must target one grade from 5 to 11")
    topic = required_text(item, "topic", 160)
    mechanic = required_text(item, "mechanic", 100)
    if topic.lower() in seen_topics or mechanic.lower() in seen_mechanics:
        fail("all three games must use distinct topics and mechanics")
    seen_topics.add(topic.lower())
    seen_mechanics.add(mechanic.lower())
    duration = item.get("durationMinutes")
    if isinstance(duration, bool) or not isinstance(duration, int) or not 5 <= duration <= 15:
        fail(f"game {index} duration must be 5..15 minutes")
    if index <= 2 and duration != 10:
        fail("preschool and primary games must last exactly 10 minutes")
    goal = required_text(item, "learningGoal", 500)
    materials = string_list(item, "materials", 1, 8)
    rules = string_list(item, "rules", 2, 8)
    steps = string_list(item, "steps", 3, 10)
    success = required_text(item, "successCriteria", 500)
    access = required_text(item, "accessibilityNotes", 500)
    game_entries.append(
        "  GeneratedLearningGame(\n"
        f"    title: {dart_string(title)}, subject: {dart_string(subject)},\n"
        f"    schoolClass: {school_class}, ageGroup: {dart_string(age_group)},\n"
        f"    topic: {dart_string(topic)}, durationMinutes: {duration},\n"
        f"    learningGoal: {dart_string(goal)},\n"
        f"    materials: <String>[{', '.join(dart_string(x) for x in materials)}],\n"
        f"    rules: <String>[{', '.join(dart_string(x) for x in rules)}],\n"
        f"    steps: <String>[{', '.join(dart_string(x) for x in steps)}],\n"
        f"    successCriteria: {dart_string(success)},\n"
        f"    accessibilityNotes: {dart_string(access)},\n"
        "  ),"
    )

def append_to_empty_registry(path, variable, entries):
    source = path.read_text(encoding="utf-8")
    marker = f"const List<"
    if variable not in source or not re.search(rf"{re.escape(variable)}\s*=\s*\[\s*\]\s*;", source):
        fail(f"{path.name} is no longer an empty generated registry; refusing overwrite")
    source = re.sub(
        rf"({re.escape(variable)}\s*=\s*\[)\s*(\]\s*;)",
        lambda match: match.group(1) + "\n" + "\n".join(entries) + "\n" + match.group(2),
        source,
        count=1,
    )
    path.write_text(source, encoding="utf-8")

append_to_empty_registry(QUESTIONS, "generatedPracticeQuestions", question_entries)
append_to_empty_registry(GAMES, "generatedLearningGames", game_entries)
Path("/tmp/task-title.txt").write_text("Математика, 3 класс и три развивающие игры", encoding="utf-8")
print("Validated and generated exactly 5 curriculum questions and 3 age-banded games.")
