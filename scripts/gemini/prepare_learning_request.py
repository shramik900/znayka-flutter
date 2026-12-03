#!/usr/bin/env python3
import json
from pathlib import Path

data = Path("znayka_flutter/lib/data")
curriculum = (data / "curriculum.dart").read_text(encoding="utf-8")
questions = (data / "generated_practice.dart").read_text(encoding="utf-8")
games = (data / "generated_learning_games.dart").read_text(encoding="utf-8")

prompt = """Ты — методист детского образовательного приложения «Знайка».
Верни только JSON, строго соответствующий схеме. Без Markdown и пояснений.

СОЗДАЙ 5 вопросов по математике для 3 класса, ровно по одному на каждую тему:
«Числа до 1000», «Письменное сложение и вычитание», «Умножение и деление»,
«Доли и простые дроби», «Площадь прямоугольника». Ровно 4 разных варианта,
один правильный, correctIndex 0..3, объяснение решения. Проверь вычисления.

СОЗДАЙ 3 полноценных сценария игр с разными темами и механиками:
1) дошкольники: schoolClass=0, ageGroup=preschool, ровно 10 минут, без чтения,
устные инструкции, развитие речи/памяти/внимания/логики/счёта/форм/цветов/моторики.
2) 3 класс: schoolClass=3, ageGroup=primary, ровно 10 минут, не викторина.
3) 5–11 класс: schoolClass от 5 до 11, ageGroup=secondary, 5–15 минут,
исследовательская, инженерная, проектная или стратегическая задача.
Для каждой игры заполни все поля: название, предмет, тема, механика, цель,
материалы, 2–8 правил, 3–10 шагов, критерии успеха, адаптация.
Игры выполнимы дома/в классе. Не предлагай опасные опыты, беготню, медицинские
советы, сбор персональных данных, рекламу, внешние ссылки или политику.
Татарский язык и литературу не генерируй без проверки учителем-носителем.
Избегай повторов по смыслу с текущими реестрами.

CURRICULUM:
""" + curriculum + """

EXISTING QUESTIONS:
""" + questions + """

EXISTING GAMES:
""" + games

def arr(item_type, minimum=None, maximum=None):
    result = {"type": "ARRAY", "items": item_type}
    if minimum is not None:
        result["minItems"] = minimum
    if maximum is not None:
        result["maxItems"] = maximum
    return result

def obj(properties, required):
    return {"type": "OBJECT", "properties": properties, "required": required}

string = {"type": "STRING"}
integer = {"type": "INTEGER"}
question = obj({
    "subject": string, "schoolClass": integer, "topic": string,
    "prompt": string, "options": arr(string, 4, 4),
    "correctIndex": integer, "explanation": string,
}, ["subject", "schoolClass", "topic", "prompt", "options", "correctIndex", "explanation"])
game = obj({
    "title": string, "subject": string, "schoolClass": integer,
    "ageGroup": string, "topic": string, "mechanic": string,
    "durationMinutes": integer, "learningGoal": string,
    "materials": arr(string, 1, 8), "rules": arr(string, 2, 8),
    "steps": arr(string, 3, 10), "successCriteria": string,
    "accessibilityNotes": string,
}, ["title", "subject", "schoolClass", "ageGroup", "topic", "mechanic",
    "durationMinutes", "learningGoal", "materials", "rules", "steps",
    "successCriteria", "accessibilityNotes"])
schema = obj({
    "questions": arr(question, 5, 5),
    "games": arr(game, 3, 3),
}, ["questions", "games"])

request = {
    "contents": [{"role": "user", "parts": [{"text": prompt}]}],
    "generationConfig": {
        "temperature": 0.2,
        "maxOutputTokens": 12000,
        "responseMimeType": "application/json",
        "responseSchema": schema,
    },
}
Path("/tmp/gemini-request.json").write_text(
    json.dumps(request, ensure_ascii=False), encoding="utf-8"
)
print("Prepared structured Gemini request.")
