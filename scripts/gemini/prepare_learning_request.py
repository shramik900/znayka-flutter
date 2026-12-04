#!/usr/bin/env python3
"""Prepare one resumable Gemini lesson batch from workflow inputs."""
import hashlib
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
if not 0 <= grade <= 11:
    raise SystemExit("grade must be 0 (preschool) or 1..11")
if not 1 <= batch_size <= 50:
    raise SystemExit("batch_size must be 1..50 per run; run as many batches as needed")
if len(subject) > 100 or len(topic) > 200 or len(batch_id) > 100:
    raise SystemExit("subject, topic or batch_id is too long")

slug = re.sub(r"[^a-z0-9]+", "-", subject.lower()).strip("-") or "subject"
subject_key = hashlib.sha256(subject.encode("utf-8")).hexdigest()[:10]
package_root = Path(os.environ.get("CURRICULUM_OUTPUT_DIR", "content/generated/curriculum"))
package = package_root / f"{slug}-{subject_key}-grade-{grade}.json"
existing = json.loads(package.read_text(encoding="utf-8")) if package.exists() else {"subject": subject, "grade": grade, "lessons": [], "batches": []}
if existing.get("subject") != subject or existing.get("grade") != grade:
    raise SystemExit("Existing package identity mismatch")

used_topics = [item.get("topic", "") for item in existing.get("lessons", [])]
used_titles = [item.get("title", "") for item in existing.get("lessons", [])]
stage = "дошкольники (примерно 3–6 лет, подготовка к школе)" if grade == 0 else f"{grade} класс"
instructions = f"""Ты — автор учебной программы приложения «Знайка».
Создай ровно {batch_size} НОВЫХ полноценных занятий для направления «{subject}», возрастная группа: {stage}.
Направление/тема запроса: «{topic or 'выбери следующие ещё не покрытые темы из учебной программы'}».
Не повторяй существующие темы и названия: {json.dumps(list(zip(used_topics, used_titles)), ensure_ascii=False)}.
Каждый урок должен иметь: id (уникальная строка), title, subject, schoolClass, topic,
learningObjective, explanation (для дошкольников — короткое простое объяснение с обращением к ребёнку), rule (ключевая идея),
examples (2–5 наглядных примеров), practice (3–8 коротких упражнений),
answerKey (ответы ко всем упражнениям), hints (подсказки),
masteryCheck (2–4 задания с ответами), estimatedMinutes (для дошкольников 3–10 минут, для школы 5–45),
sourceAlignment (укажи конкретную программу/источник только если уверен; иначе null),
requiresTeacherReview (boolean), reviewReason (строка или null).
Для grade=0 используй дошкольный формат без школьной терминологии, короткие игровые по форме (но не программные игровые механики) задания, крупные понятные шаги, задания на речь, счёт, цвета, формы, логику, память, внимание, моторику и окружающий мир. Не требуй чтения, письма или абстрактных вычислений, если это не соответствует возрасту. Учитывай возраст 3–6 лет.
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
Path(os.environ.get("GEMINI_REQUEST_PATH", "/tmp/gemini-request.json")).write_text(json.dumps(request,ensure_ascii=False),encoding="utf-8")
Path(os.environ.get("BATCH_CONTEXT_PATH", "/tmp/batch-context.json")).write_text(json.dumps({"subject":subject,"grade":grade,"topic":topic,"batch_size":batch_size,"batch_id":batch_id,"package":str(package)},ensure_ascii=False),encoding="utf-8")
print(f"Prepared {batch_size} lesson(s): {subject}, grade {grade}; existing lessons: {len(existing.get('lessons', []))}")
