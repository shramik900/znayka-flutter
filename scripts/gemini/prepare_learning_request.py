#!/usr/bin/env python3
"""Prepare one resumable Gemini lesson batch from workflow inputs."""
import json
import os
import re
from pathlib import Path

subject = os.environ.get("SUBJECT", "").strip()
grade_raw = os.environ.get("SCHOOL_CLASS", "").strip()
topic = os.environ.get("TOPIC", "").strip()
size_raw = os.environ.get("BATCH_SIZE", "10").strip()
batch_id = os.environ.get("BATCH_ID", "").strip()

if not subject:
    raise SystemExit("SUBJECT is required")
try:
    grade = int(grade_raw)
    batch_size = int(size_raw)
except ValueError as exc:
    raise SystemExit("grade and batch_size must be integers") from exc
if not 1 <= grade <= 11:
    raise SystemExit("grade must be 1..11")
if not 1 <= batch_size <= 50:
    raise SystemExit("batch_size must be 1..50 per run; run as many batches as needed")
if len(subject) > 100 or len(topic) > 200 or len(batch_id) > 100:
    raise SystemExit("subject, topic or batch_id is too long")

slug = re.sub(r"[^a-z0-9]+", "-", subject.lower()).strip("-") or "subject"
package = Path("content/generated/curriculum") / f"{slug}-grade-{grade}.json"
existing = json.loads(package.read_text(encoding="utf-8")) if package.exists() else {"subject": subject, "grade": grade, "lessons": [], "batches": []}
if existing.get("subject") != subject or existing.get("grade") != grade:
    raise SystemExit("Existing package identity mismatch")

used_topics = [item.get("topic", "") for item in existing.get("lessons", [])]
used_titles = [item.get("title", "") for item in existing.get("lessons", [])]
instructions = f"""Ты — автор школьной учебной программы приложения «Знайка».
Создай ровно {batch_size} НОВЫХ полноценных уроков для предмета «{subject}», {grade} класс.
Направление/тема запроса: «{topic or 'выбери следующие ещё не покрытые темы из учебной программы'}».
Не повторяй существующие темы и названия: {json.dumps(list(zip(used_topics, used_titles)), ensure_ascii=False)}.
Каждый урок должен иметь: id (уникальная строка), title, subject, schoolClass, topic,
learningObjective, explanation (связный учебный текст), rule (правило/ключевая идея),
examples (2–5 примеров с разбором), practice (3–8 упражнений),
answerKey (ответы ко всем упражнениям), hints (подсказки),
masteryCheck (2–4 контрольных задания с ответами), estimatedMinutes (5–45),
sourceAlignment (укажи конкретную программу/источник только если уверен; иначе null),
requiresTeacherReview (boolean), reviewReason (строка или null).
Уроки должны соответствовать возрасту и предмету. Не выдумывай официальное соответствие ФГОС.
Для татарского языка и татарской литературы всегда requiresTeacherReview=true и reviewReason
объясняет необходимость проверки учителем-носителем. Не создавай игры и игровые механики.
Проверь каждое вычисление и согласованность answerKey. Только JSON по схеме.
"""
lesson = {
 "type":"OBJECT",
 "properties":{
  "id":{"type":"STRING"},"title":{"type":"STRING"},"subject":{"type":"STRING"},
  "schoolClass":{"type":"INTEGER"},"topic":{"type":"STRING"},"learningObjective":{"type":"STRING"},
  "explanation":{"type":"STRING"},"rule":{"type":"STRING"},
  "examples":{"type":"ARRAY","items":{"type":"OBJECT","properties":{"task":{"type":"STRING"},"solution":{"type":"STRING"}},"required":["task","solution"]}},
  "practice":{"type":"ARRAY","items":{"type":"STRING"}},
  "answerKey":{"type":"ARRAY","items":{"type":"STRING"}},
  "hints":{"type":"ARRAY","items":{"type":"STRING"}},
  "masteryCheck":{"type":"ARRAY","items":{"type":"OBJECT","properties":{"question":{"type":"STRING"},"answer":{"type":"STRING"}},"required":["question","answer"]}},
  "estimatedMinutes":{"type":"INTEGER"},"sourceAlignment":{"type":"STRING","nullable":True},
  "requiresTeacherReview":{"type":"BOOLEAN"},"reviewReason":{"type":"STRING","nullable":True}
 },
 "required":["id","title","subject","schoolClass","topic","learningObjective","explanation","rule","examples","practice","answerKey","hints","masteryCheck","estimatedMinutes","requiresTeacherReview"]
}
request = {
 "contents":[{"role":"user","parts":[{"text":instructions}]}],
 "generationConfig":{"temperature":0.2,"maxOutputTokens":30000,"responseMimeType":"application/json",
  "responseSchema":{"type":"OBJECT","properties":{"lessons":{"type":"ARRAY","items":lesson}},"required":["lessons"]}}
}
Path("/tmp/gemini-request.json").write_text(json.dumps(request,ensure_ascii=False),encoding="utf-8")
Path("/tmp/batch-context.json").write_text(json.dumps({"subject":subject,"grade":grade,"topic":topic,"batch_size":batch_size,"batch_id":batch_id,"package":str(package)},ensure_ascii=False),encoding="utf-8")
print(f"Prepared {batch_size} lesson(s): {subject}, grade {grade}; existing lessons: {len(existing.get('lessons', []))}")
