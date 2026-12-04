#!/usr/bin/env python3
"""Validate a Gemini batch completely before an atomic, duplicate-safe append."""
import ast
import fcntl
import hashlib
import json
import os
import re
import tempfile
import unicodedata
from pathlib import Path

CONTEXT = Path(os.environ.get("BATCH_CONTEXT_PATH", "/tmp/batch-context.json"))
RESPONSE = Path(os.environ.get("GEMINI_RESPONSE_PATH", "/tmp/gemini-response.json"))
PLACEHOLDERS = {"тут", "ответ", "ответ здесь", "пример", "todo", "tbd", "n/a", "неизвестно"}


def fail(message):
    raise ValueError(message)


def norm(value):
    value = unicodedata.normalize("NFKC", value).casefold().replace("ё", "е")
    value = re.sub(r"[^\w]+", " ", value, flags=re.UNICODE)
    return " ".join(value.split())


def text_field(value, name, minimum=1, maximum=5000):
    if not isinstance(value, str):
        fail(f"{name} must be text")
    value = value.strip()
    if len(value) < minimum or len(value) > maximum:
        fail(f"{name} length must be {minimum}..{maximum} characters")
    if norm(value) in PLACEHOLDERS:
        fail(f"{name} contains a placeholder instead of learning content")
    return value


def extract_arithmetic_expression(text):
    """Extract a simple arithmetic expression from a Russian exercise prompt."""
    normalized = text.replace(",", ".").replace("×", "*").replace("÷", "/")
    match = re.search(
        r"(?<!\d)\d+(?:\.\d+)?(?:\s*[+\-*/%]\s*\d+(?:\.\d+)?)+(?!\d)",
        normalized,
    )
    if match:
        return match.group(0)
    numbers = re.findall(r"(?<!\w)\d+(?:\.\d+)?", normalized)
    lowered = normalized.casefold()
    if len(numbers) >= 2 and any(word in lowered for word in ("сумм", "сложи", "прибав", "плюс")):
        return f"{numbers[0]}+{numbers[1]}"
    if len(numbers) >= 2 and any(word in lowered for word in ("разност", "вычти", "отним", "минус")):
        return f"{numbers[0]}-{numbers[1]}"
    return None


def safe_arithmetic(expression):
    """Evaluate only a plain arithmetic expression; never eval model-provided code."""
    expression = expression.strip().replace("×", "*").replace("÷", "/").replace(",", ".")
    expression = re.sub(r"=\s*\?$", "", expression).strip()
    if not re.fullmatch(r"[\d\s()+\-*/%.]+", expression):
        expression = extract_arithmetic_expression(expression)
        if expression is None:
            return None
    try:
        tree = ast.parse(expression, mode="eval")
    except SyntaxError:
        return None

    def visit(node):
        if isinstance(node, ast.Expression):
            return visit(node.body)
        if isinstance(node, ast.Constant) and type(node.value) in (int, float):
            return node.value
        if isinstance(node, ast.UnaryOp) and isinstance(node.op, (ast.UAdd, ast.USub)):
            value = visit(node.operand)
            return value if isinstance(node.op, ast.UAdd) else -value
        if isinstance(node, ast.BinOp) and isinstance(node.op, (ast.Add, ast.Sub, ast.Mult, ast.Div, ast.Mod)):
            left, right = visit(node.left), visit(node.right)
            if isinstance(node.op, ast.Add): return left + right
            if isinstance(node.op, ast.Sub): return left - right
            if isinstance(node.op, ast.Mult): return left * right
            if isinstance(node.op, ast.Div): return left / right
            return left % right
        raise ValueError("unsupported arithmetic expression")

    try:
        result = visit(tree)
        return result if abs(result) < 10**15 else None
    except (ValueError, ZeroDivisionError, OverflowError):
        return None


def check_arithmetic_answer(question, answer, where):
    expected = safe_arithmetic(question)
    if expected is None:
        return
    actual_text = answer.strip().replace(",", ".")
    match = re.fullmatch(r"[-+]?\d+(?:\.\d+)?", actual_text)
    if match:
        actual = float(actual_text)
        if abs(float(expected) - actual) > 1e-9:
            fail(f"{where}: arithmetic answer mismatch; expected {expected}, got {answer}")


def check_example_solution(task, solution, where):
    expected = safe_arithmetic(task)
    if expected is None:
        return
    values = re.findall(r"(?<!\w)[-+]?\d+(?:[.,]\d+)?", solution)
    if not values:
        fail(f"{where}: solution does not show a numeric result")
    actual = float(values[-1].replace(",", "."))
    if abs(float(expected) - actual) > 1e-9:
        fail(f"{where}: example solution mismatch; expected {expected}, got {values[-1]}")


def lesson_fingerprint(item):
    fingerprint_source = "|".join((norm(item.get("subject", "")), str(item.get("schoolClass", "")),
                                   norm(item.get("topic", "")), norm(item.get("title", ""))))
    return hashlib.sha256(fingerprint_source.encode("utf-8")).hexdigest()


def validate_lesson(item, ctx, seen_ids, seen_fingerprints, index):
    if not isinstance(item, dict):
        fail(f"lesson {index}: must be an object")
    required = ["id", "title", "subject", "schoolClass", "topic", "learningObjective",
                "explanation", "rule", "examples", "practice", "answerKey", "hints",
                "masteryCheck", "estimatedMinutes", "requiresTeacherReview"]
    missing = [key for key in required if key not in item]
    if missing:
        fail(f"lesson {index}: missing fields: {', '.join(missing)}")

    for key in ("id", "title", "subject", "topic", "learningObjective", "explanation", "rule"):
        item[key] = text_field(item[key], f"lesson {index}.{key}", 2 if key == "id" else 1)
    if item["subject"] != ctx["subject"] or type(item["schoolClass"]) is not int or item["schoolClass"] != ctx["grade"]:
        fail(f"lesson {index}: subject/class does not match requested package")
    if len(item["explanation"]) < (35 if ctx["grade"] == 0 else 120):
        fail(f"lesson {index}: explanation is too short for this age group")
    if len(item["rule"]) < 8:
        fail(f"lesson {index}: rule is too short")

    examples = item["examples"]
    if not isinstance(examples, list) or not 2 <= len(examples) <= 5:
        fail(f"lesson {index}: examples must contain 2..5 items")
    for n, example in enumerate(examples, 1):
        if not isinstance(example, dict) or not {"task", "solution"} <= example.keys():
            fail(f"lesson {index}.examples[{n}]: expected task and solution")
        example["task"] = text_field(example["task"], f"lesson {index}.examples[{n}].task", 3)
        example["solution"] = text_field(example["solution"], f"lesson {index}.examples[{n}].solution", 2)
        check_example_solution(example["task"], example["solution"], f"lesson {index}.examples[{n}]")

    practice = item["practice"]
    answers = item["answerKey"]
    if not isinstance(practice, list) or not 3 <= len(practice) <= 8:
        fail(f"lesson {index}: practice must contain 3..8 exercises")
    if not isinstance(answers, list) or len(answers) != len(practice):
        fail(f"lesson {index}: answerKey must contain exactly one answer per exercise")
    for n, (question, answer) in enumerate(zip(practice, answers), 1):
        question = text_field(question, f"lesson {index}.practice[{n}]", 3)
        answer = text_field(answer, f"lesson {index}.answerKey[{n}]", 1)
        answers[n - 1] = answer
        check_arithmetic_answer(question, answer, f"lesson {index}.answerKey[{n}]")

    hints = item["hints"]
    if not isinstance(hints, list) or not 1 <= len(hints) <= 8:
        fail(f"lesson {index}: hints must contain 1..8 items")
    for n, hint in enumerate(hints, 1):
        text_field(hint, f"lesson {index}.hints[{n}]", 3)

    checks = item["masteryCheck"]
    if not isinstance(checks, list) or not 2 <= len(checks) <= 4:
        fail(f"lesson {index}: masteryCheck must contain 2..4 items")
    for n, check in enumerate(checks, 1):
        if not isinstance(check, dict) or not {"question", "answer"} <= check.keys():
            fail(f"lesson {index}.masteryCheck[{n}]: expected question and answer")
        question = text_field(check["question"], f"lesson {index}.masteryCheck[{n}].question", 3)
        answer = text_field(check["answer"], f"lesson {index}.masteryCheck[{n}].answer", 1)
        check_arithmetic_answer(question, answer, f"lesson {index}.masteryCheck[{n}]")

    duration_min, duration_max = (3, 10) if ctx["grade"] == 0 else (5, 45)
    duration = item["estimatedMinutes"]
    if type(duration) is not int or not duration_min <= duration <= duration_max:
        fail(f"lesson {index}: estimatedMinutes must be {duration_min}..{duration_max}")
    if type(item["requiresTeacherReview"]) is not bool:
        fail(f"lesson {index}: requiresTeacherReview must be boolean")

    tatar = ctx["subject"].casefold() in ("татарский язык", "татарская литература")
    if tatar:
        if item["requiresTeacherReview"] is not True:
            fail(f"lesson {index}: Tatar content must require qualified teacher review")
        item["reviewReason"] = text_field(item.get("reviewReason", ""), f"lesson {index}.reviewReason", 8)
    elif item.get("reviewReason") is not None:
        item["reviewReason"] = text_field(item["reviewReason"], f"lesson {index}.reviewReason", 3)

    alignment = item.get("sourceAlignment")
    if alignment is not None:
        item["sourceAlignment"] = text_field(alignment, f"lesson {index}.sourceAlignment", 3, 1000)

    fingerprint = lesson_fingerprint(item)
    lesson_id = norm(item["id"])
    if lesson_id in seen_ids:
        fail(f"lesson {index}: duplicate lesson id")
    if fingerprint in seen_fingerprints:
        fail(f"lesson {index}: duplicate normalized topic/title")
    seen_ids.add(lesson_id)
    seen_fingerprints.add(fingerprint)
    item["fingerprint"] = fingerprint
    return item


def extract_lessons(response, expected_count):
    candidates = response.get("candidates") if isinstance(response, dict) else None
    if response.get("error") or not isinstance(candidates, list) or not candidates:
        fail("Gemini returned no candidate")
    candidate = candidates[0]
    if candidate.get("finishReason") == "MAX_TOKENS":
        fail("Gemini response was truncated; use a smaller batch")
    parts = candidate.get("content", {}).get("parts", [])
    raw = "\n".join(part.get("text", "") for part in parts if isinstance(part, dict)).strip()
    raw = re.sub(r"^\s*```(?:json)?\s*|\s*```\s*$", "", raw, flags=re.I)
    try:
        payload = json.loads(raw)
    except json.JSONDecodeError as exc:
        fail(f"invalid Gemini JSON: {exc}")
    lessons = payload.get("lessons") if isinstance(payload, dict) else None
    if not isinstance(lessons, list) or len(lessons) != expected_count:
        fail(f"expected {expected_count} lessons, received {len(lessons) if isinstance(lessons, list) else 'non-array'}")
    return lessons


def atomic_write(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, temporary = tempfile.mkstemp(prefix=path.name + ".", suffix=".tmp", dir=str(path.parent))
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as stream:
            json.dump(data, stream, ensure_ascii=False, indent=2)
            stream.write("\n")
            stream.flush()
            os.fsync(stream.fileno())
        os.replace(temporary, path)
        directory_fd = os.open(path.parent, os.O_RDONLY)
        try:
            os.fsync(directory_fd)
        finally:
            os.close(directory_fd)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)


def build(context, response):
    required_ctx = ("subject", "grade", "batch_size", "package", "batch_id")
    if not isinstance(context, dict) or any(key not in context for key in required_ctx):
        fail("batch context is incomplete")
    if not isinstance(context["subject"], str) or not context["subject"].strip():
        fail("invalid subject in batch context")
    if type(context["grade"]) is not int or not 0 <= context["grade"] <= 11:
        fail("invalid grade in batch context")
    if type(context["batch_size"]) is not int or not 1 <= context["batch_size"] <= 50:
        fail("invalid batch size in context")

    lessons = extract_lessons(response, context["batch_size"])
    package_path = Path(context["package"])
    lock_root = Path(tempfile.gettempdir()) / "znayka-curriculum-locks"
    lock_root.mkdir(parents=True, exist_ok=True)
    lock_name = hashlib.sha256(str(package_path.resolve()).encode("utf-8")).hexdigest() + ".lock"
    lock_path = lock_root / lock_name
    package_path.parent.mkdir(parents=True, exist_ok=True)
    with lock_path.open("a+", encoding="utf-8") as lock:
        fcntl.flock(lock.fileno(), fcntl.LOCK_EX)
        if package_path.exists():
            package = json.loads(package_path.read_text(encoding="utf-8"))
        else:
            package = {"schemaVersion": 1, "subject": context["subject"],
                       "grade": context["grade"], "lessons": [], "batches": []}
        if package.get("subject") != context["subject"] or package.get("grade") != context["grade"]:
            fail("package identity mismatch")
        if not isinstance(package.get("lessons"), list) or not isinstance(package.get("batches"), list):
            fail("existing package is corrupt; refusing to overwrite it")

        batch_key = context["batch_id"].strip() or f"auto-{len(package['batches']) + 1:06d}"
        if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]{0,99}", batch_key):
            fail("batch_id must use 1..100 safe ASCII letters, digits, dot, underscore or hyphen")
        if any(b.get("batchId") == batch_key for b in package["batches"] if isinstance(b, dict)):
            fail(f"batch {batch_key} already exists; refusing duplicate append")

        seen_ids = {norm(x.get("id", "")) for x in package["lessons"] if isinstance(x, dict)}
        seen_fingerprints = {x.get("fingerprint") or lesson_fingerprint(x) for x in package["lessons"]
                             if isinstance(x, dict)}
        for n, item in enumerate(lessons, 1):
            validate_lesson(item, context, seen_ids, seen_fingerprints, n)

        updated = dict(package)
        updated["lessons"] = package["lessons"] + lessons
        updated["batches"] = package["batches"] + [{
            "batchId": batch_key, "count": len(lessons),
            "lessonIds": [item["id"] for item in lessons],
        }]
        atomic_write(package_path, updated)
    return batch_key, len(updated["lessons"])


def main():
    context = json.loads(CONTEXT.read_text(encoding="utf-8"))
    response = json.loads(RESPONSE.read_text(encoding="utf-8"))
    batch_key, total = build(context, response)
    Path("/tmp/task-title.txt").write_text(
        f"{context['subject']}, {context['grade']} класс, партия {batch_key}", encoding="utf-8")
    Path("/tmp/batch-report.txt").write_text(
        f"- Batch ID: {batch_key}\n- Added lessons: {context['batch_size']}\n- Total saved lessons: {total}\n",
        encoding="utf-8")
    print(f"Validated and atomically appended {context['batch_size']} lessons. Total saved: {total}.")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, json.JSONDecodeError) as exc:
        raise SystemExit(f"Batch validation failed: {exc}") from exc
