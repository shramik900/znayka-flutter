#!/usr/bin/env python3
"""Validate and append a Gemini lesson batch without overwriting prior progress."""
import hashlib
import json
import re
from pathlib import Path

def fail(message):
    raise SystemExit(f"Batch validation failed: {message}")

ctx = json.loads(Path("/tmp/batch-context.json").read_text(encoding="utf-8"))
response = json.loads(Path("/tmp/gemini-response.json").read_text(encoding="utf-8"))
candidates = response.get("candidates") or []
if response.get("error") or not candidates:
    fail("Gemini returned no candidate")
candidate = candidates[0]
if candidate.get("finishReason") == "MAX_TOKENS":
    fail("response truncated; reduce batch_size and retry")
parts = candidate.get("content", {}).get("parts", [])
raw = "\n".join(part.get("text", "") for part in parts if isinstance(part, dict)).strip()
try:
    payload = json.loads(raw)
except json.JSONDecodeError:
    raw = re.sub(r"^\s*```(?:json)?\s*|\s*```\s*$", "", raw, flags=re.I)
    try:
        payload = json.loads(raw)
    except json.JSONDecodeError as exc:
        fail(f"invalid JSON: {exc}")
lessons = payload.get("lessons")
if not isinstance(lessons, list) or len(lessons) != ctx["batch_size"]:
    fail(f"expected {ctx['batch_size']} lessons, received {len(lessons) if isinstance(lessons,list) else 'non-array'}")

package_path = Path(ctx["package"])
package_path.parent.mkdir(parents=True, exist_ok=True)
package = json.loads(package_path.read_text(encoding="utf-8")) if package_path.exists() else {
 "schemaVersion":1,"subject":ctx["subject"],"grade":ctx["grade"],"lessons":[],"batches":[]}
if package.get("subject") != ctx["subject"] or package.get("grade") != ctx["grade"]:
    fail("package identity mismatch")
existing_ids = {x.get("id") for x in package["lessons"]}
existing_fingerprints = {x.get("fingerprint") for x in package["lessons"]}
batch_lessons = []
for n, item in enumerate(lessons, 1):
    required = ["id","title","subject","schoolClass","topic","learningObjective","explanation","rule","examples","practice","answerKey","hints","masteryCheck","estimatedMinutes","requiresTeacherReview"]
    if not isinstance(item, dict) or any(k not in item for k in required):
        fail(f"lesson {n}: missing required fields")
    for key in ["id","title","subject","topic","learningObjective","explanation","rule"]:
        if not isinstance(item[key], str) or not item[key].strip():
            fail(f"lesson {n}: {key} must be non-empty text")
    if item["subject"] != ctx["subject"] or item["schoolClass"] != ctx["grade"]:
        fail(f"lesson {n}: subject/grade mismatch")
    if len(item["explanation"]) < (35 if ctx["grade"] == 0 else 120) or len(item["rule"]) < 8:
        fail(f"lesson {n}: explanation/rule too short for age group")
    if not isinstance(item["examples"], list) or not 2 <= len(item["examples"]) <= 5:
        fail(f"lesson {n}: examples must contain 2..5 items")
    if not isinstance(item["practice"], list) or not 3 <= len(item["practice"]) <= 8:
        fail(f"lesson {n}: practice must contain 3..8 items")
    if not isinstance(item["answerKey"], list) or len(item["answerKey"]) != len(item["practice"]):
        fail(f"lesson {n}: answerKey must match practice count")
    if not isinstance(item["masteryCheck"], list) or not 2 <= len(item["masteryCheck"]) <= 4:
        fail(f"lesson {n}: masteryCheck must contain 2..4 items")
    duration_min, duration_max = (3, 10) if ctx["grade"] == 0 else (5, 45)
    if not isinstance(item["estimatedMinutes"], int) or not duration_min <= item["estimatedMinutes"] <= duration_max:
        fail(f"lesson {n}: estimatedMinutes must be {duration_min}..{duration_max}")
    if not isinstance(item["requiresTeacherReview"], bool):
        fail(f"lesson {n}: requiresTeacherReview must be boolean")
    if ctx["subject"] in ("Татарский язык","Татарская литература") and item["requiresTeacherReview"] is not True:
        fail(f"lesson {n}: Tatar content must require teacher review")
    fingerprint = hashlib.sha256((item["subject"].casefold()+"|"+str(item["schoolClass"])+"|"+item["topic"].casefold()+"|"+item["title"].casefold()).encode()).hexdigest()
    if item["id"] in existing_ids or fingerprint in existing_fingerprints:
        fail(f"lesson {n}: duplicate id/topic/title detected")
    item["fingerprint"] = fingerprint
    existing_ids.add(item["id"]); existing_fingerprints.add(fingerprint)
    batch_lessons.append(item)

batch_key = ctx["batch_id"] or f"auto-{len(package['batches'])+1:06d}"
if any(b.get("batchId") == batch_key for b in package["batches"]):
    fail(f"batch {batch_key} already exists; choose a new batch_id or inspect saved progress")
package["lessons"].extend(batch_lessons)
package["batches"].append({"batchId":batch_key,"count":len(batch_lessons),"lessonIds":[x["id"] for x in batch_lessons]})
package_path.write_text(json.dumps(package,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
Path("/tmp/task-title.txt").write_text(f"{ctx['subject']}, {ctx['grade']} класс, партия {batch_key}",encoding="utf-8")
Path("/tmp/batch-report.txt").write_text(f"- Batch ID: {batch_key}\n- Added lessons: {len(batch_lessons)}\n- Total saved lessons: {len(package['lessons'])}\n",encoding="utf-8")
print(f"Validated and appended {len(batch_lessons)} lessons. Total saved: {len(package['lessons'])}.")
