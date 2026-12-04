#!/usr/bin/env python3
"""Create a small, deterministic, no-API-key mathematics seed for grades 1–4.

This is deliberately a narrow starter pack, not a substitute for the full curriculum
or an LLM. Every generated item is arithmetic and is checked by the shared validator.
"""
import argparse
import hashlib
import json
import random
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts" / "gemini"))
from build_learning_content import build  # noqa: E402

SUBJECT = "Математика"
SUBJECT_FILE_ID = "a5cd0f3dd5"
OUT = ROOT / "content" / "generated" / "curriculum"


def make_lesson(grade: int) -> dict:
    rng = random.Random(20261204 + grade)
    if grade == 1:
        title, topic = "Сложение в пределах 20 без перехода через десяток", "Сложение однозначных чисел"
        pairs = [(a, b) for a in range(2, 10) for b in range(1, 11-a)]
        op, objective = "+", "Научиться складывать числа в пределах 20, не переходя через десяток."
        explanation = ("Чтобы сложить числа без перехода через десяток, сначала посмотри на первое число. "
                       "Прибавь к нему единицы второго числа и посчитай, сколько получилось. "
                       "Можно пользоваться счётными палочками, кубиками или числовой прямой.")
        rule = "При сложении можно прибавлять единицы по одной и считать дальше от первого числа."
    elif grade == 2:
        title, topic = "Сложение двузначных чисел без перехода через разряд", "Десятки и единицы"
        pairs = [(10*a+b, 10*c+d) for a in range(1, 9) for c in range(1, 9)
                 for b in range(10) for d in range(10) if b+d < 10 and a+c < 10]
        op, objective = "+", "Научиться отдельно складывать десятки и единицы."
        explanation = ("Двузначное число состоит из десятков и единиц. Разложи каждое число на разрядные слагаемые. "
                       "Сложи десятки с десятками, затем единицы с единицами. Соедини полученные результаты.")
        rule = "Складывай десятки с десятками, а единицы с единицами; сумма единиц должна быть меньше 10."
    elif grade == 3:
        title, topic = "Умножение на 2, 3, 4 и 5", "Табличное умножение"
        pairs = [(a, b) for a in range(2, 6) for b in range(2, 10)]
        op, objective = "*", "Понять умножение как сложение одинаковых слагаемых."
        explanation = ("Умножение помогает быстро складывать одинаковые числа. Например, 3 × 4 означает "
                       "взять число 4 три раза: 4 + 4 + 4. Запоминай таблицу и проверяй результат сложением.")
        rule = "Первый множитель показывает, сколько раз нужно взять второй множитель."
    else:
        title, topic = "Деление без остатка", "Связь умножения и деления"
        pairs = [(a*b, a) for a in range(2, 10) for b in range(2, 10)]
        op, objective = "/", "Научиться делить числа без остатка и проверять деление умножением."
        explanation = ("Деление показывает, на сколько равных групп можно разделить число или сколько предметов "
                       "будет в каждой группе. Чтобы найти частное, вспомни таблицу умножения. Проверь ответ "
                       "умножением делителя на частное.")
        rule = "Деление можно проверить умножением: делитель × частное = делимое."

    chosen = rng.sample(pairs, 7)
    def calc(a, b):
        return a+b if op == "+" else a*b if op == "*" else a//b
    def expr(a, b):
        return f"{a} {op} {b}"
    examples = []
    for a, b in chosen[:2]:
        answer = calc(a, b)
        if op == "*":
            solution = f"{a} группы по {b}: {b} + " + " + ".join([str(b)] * (a-1)) + f" = {answer}. Значит, {a} × {b} = {answer}."
        elif op == "/":
            solution = f"Подбираем число: {b} × {answer} = {a}. Значит, {a} : {b} = {answer}."
        else:
            solution = f"Вычисляем по разрядам или считаем дальше: {expr(a,b)} = {answer}."
        examples.append({"task": expr(a,b), "solution": solution})
    practice = [f"Вычисли: {expr(a,b)}" for a,b in chosen[2:]]
    answers = [str(calc(a,b)) for a,b in chosen[2:]]
    mastery = [{"question": f"Вычисли {expr(a,b)}", "answer": str(calc(a,b))}
               for a,b in (chosen[0], chosen[1])]
    return {
        "id": f"offline_math_grade_{grade}_seed_01",
        "title": title, "subject": SUBJECT, "schoolClass": grade, "topic": topic,
        "learningObjective": objective, "explanation": explanation, "rule": rule,
        "examples": examples, "practice": practice, "answerKey": answers,
        "hints": ["Запиши действие аккуратно и проверь каждый шаг.",
                  "Для проверки используй обратное действие или повторное сложение."],
        "masteryCheck": mastery, "estimatedMinutes": 15,
        "requiresTeacherReview": True,
        "reviewReason": "Стартовый автоматически составленный материал: требуется методическая проверка учителем.",
        "sourceAlignment": None,
    }


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--grades", default="1,2,3,4", help="Comma-separated grades 1–4")
    parser.add_argument("--check-only", action="store_true", help="Generate and validate without writing")
    args = parser.parse_args()
    grades = [int(x.strip()) for x in args.grades.split(",") if x.strip()]
    if not grades or any(g not in (1,2,3,4) for g in grades) or len(set(grades)) != len(grades):
        raise SystemExit("Укажите уникальные классы от 1 до 4, например --grades 1,2,3,4")
    for grade in grades:
        lesson = make_lesson(grade)
        response = {"candidates": [{"content": {"parts": [{"text": json.dumps(
            {"lessons": [lesson]}, ensure_ascii=False)}]}}]}
        package = OUT / f"subject-{SUBJECT_FILE_ID}-grade-{grade}.json"
        context = {"subject": SUBJECT, "grade": grade, "batch_size": 1,
                   "package": str(package), "batch_id": f"offline-seed-math-grade-{grade}-v1"}
        if args.check_only:
            # Validate against an in-memory empty package using the same production validator.
            import tempfile
            with tempfile.TemporaryDirectory() as tmp:
                context["package"] = str(Path(tmp) / "package.json")
                build(context, response)
        else:
            build(context, response)
        print(f"Класс {grade}: {'проверено' if args.check_only else 'добавлено'} — {lesson['title']}")


if __name__ == "__main__":
    main()
