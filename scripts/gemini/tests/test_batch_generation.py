import json
import os
import subprocess
import tempfile
import unittest
import importlib.util
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
PREPARE = ROOT / "scripts/gemini/prepare_learning_request.py"
BUILDER = ROOT / "scripts/gemini/build_learning_content.py"
SPEC = importlib.util.spec_from_file_location("build_learning_content", BUILDER)
builder = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(builder)


class BatchPreparationTests(unittest.TestCase):
    def test_cyrillic_subject_uses_isolated_package_and_context(self):
        with tempfile.TemporaryDirectory() as tmp:
            work = Path(tmp)
            env = dict(os.environ, SUBJECT="Физика", SCHOOL_CLASS="10",
                       TOPIC="Кинематика", BATCH_SIZE="17",
                       CURRICULUM_OUTPUT_DIR=str(work / "curriculum"),
                       GEMINI_REQUEST_PATH=str(work / "request.json"),
                       BATCH_CONTEXT_PATH=str(work / "context.json"))
            result = subprocess.run(["python3", str(PREPARE)], cwd=ROOT,
                                    env=env, capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            ctx = json.loads((work / "context.json").read_text(encoding="utf-8"))
            self.assertEqual((ctx["subject"], ctx["grade"], ctx["batch_size"]),
                             ("Физика", 10, 17))
            self.assertTrue((work / "request.json").is_file())
            self.assertFalse(Path(ctx["package"]).exists())

    def test_different_cyrillic_subjects_get_different_package_names(self):
        with tempfile.TemporaryDirectory() as tmp:
            work = Path(tmp)
            names = []
            for subject in ("Физика", "Химия"):
                env = dict(os.environ, SUBJECT=subject, SCHOOL_CLASS="8",
                           BATCH_SIZE="1",
                           CURRICULUM_OUTPUT_DIR=str(work / "curriculum"),
                           GEMINI_REQUEST_PATH=str(work / f"{subject}.json"),
                           BATCH_CONTEXT_PATH=str(work / f"{subject}-context.json"))
                result = subprocess.run(["python3", str(PREPARE)], cwd=ROOT,
                                        env=env, capture_output=True, text=True)
                self.assertEqual(result.returncode, 0, result.stderr)
                names.append(json.loads((work / f"{subject}-context.json").read_text())["package"])
            self.assertNotEqual(names[0], names[1])

    def test_rejects_invalid_batch_size(self):
        env = dict(os.environ, SUBJECT="Математика", SCHOOL_CLASS="3", BATCH_SIZE="0")
        result = subprocess.run(["python3", str(PREPARE)], cwd=ROOT,
                                env=env, capture_output=True, text=True)
        self.assertNotEqual(result.returncode, 0)

    def valid_lesson(self, lesson_id="lesson-1", title="Сложение чисел"):
        return {
            "id": lesson_id, "title": title, "subject": "Математика", "schoolClass": 3,
            "topic": "Сложение", "learningObjective": "Научиться складывать числа.",
            "explanation": "Сложение помогает узнать, сколько предметов стало вместе. Сначала посчитай первую группу, затем добавь вторую. Например, если к двум яблокам добавить три яблока, получится пять яблок.",
            "rule": "Чтобы сложить числа, объедини их количества.",
            "examples": [{"task": "2 + 3", "solution": "2 + 3 = 5"},
                         {"task": "4 + 1", "solution": "4 + 1 = 5"}],
            "practice": ["2 + 2 = ?", "5 + 3 = ?", "9 - 4 = ?"],
            "answerKey": ["4", "8", "5"],
            "hints": ["Посчитай предметы вместе."],
            "masteryCheck": [{"question": "3 + 2 = ?", "answer": "5"},
                             {"question": "6 - 1 = ?", "answer": "5"}],
            "estimatedMinutes": 10, "requiresTeacherReview": False,
            "sourceAlignment": None, "reviewReason": None
        }

    def context(self, path, batch_id="batch-001"):
        return {"subject": "Математика", "grade": 3, "batch_size": 1,
                "batch_id": batch_id, "package": str(path)}

    def response(self, lesson):
        return {"candidates": [{"finishReason": "STOP", "content": {
            "parts": [{"text": json.dumps({"lessons": [lesson]}, ensure_ascii=False)}]}}]}

    def test_real_smoke_generated_lesson_passes_current_validator(self):
        package_path = ROOT / "content/generated/curriculum/subject-a5cd0f3dd5-grade-3.json"
        self.assertTrue(package_path.is_file(), "real Gemini smoke-test package must be committed")
        package = json.loads(package_path.read_text(encoding="utf-8"))
        self.assertEqual(package["subject"], "Математика")
        self.assertEqual(package["grade"], 3)
        self.assertEqual(len(package["lessons"]), 1)
        lesson = json.loads(json.dumps(package["lessons"][0], ensure_ascii=False))
        builder.validate_lesson(lesson, {"subject": "Математика", "grade": 3}, set(), set(), 1)

    def test_valid_batch_is_saved_and_reloaded(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "curriculum.json"
            batch, total = builder.build(self.context(path), self.response(self.valid_lesson()))
            saved = json.loads(path.read_text(encoding="utf-8"))
            self.assertEqual((batch, total), ("batch-001", 1))
            self.assertEqual(len(saved["lessons"]), 1)
            self.assertEqual(saved["batches"][0]["batchId"], "batch-001")

    def test_arithmetic_is_extracted_from_russian_prompts(self):
        self.assertEqual(builder.safe_arithmetic("Вычисли: 31 + 25"), 56)
        self.assertEqual(builder.safe_arithmetic("Найди сумму чисел 34 и 23"), 57)

    def test_wrong_example_solution_is_rejected(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "curriculum.json"
            lesson = self.valid_lesson()
            lesson["examples"][0]["solution"] = "2 + 3 = 6"
            with self.assertRaisesRegex(ValueError, "example solution mismatch"):
                builder.build(self.context(path), self.response(lesson))
            self.assertFalse(path.exists())

    def test_wrong_arithmetic_answer_is_rejected_without_writing(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "curriculum.json"
            lesson = self.valid_lesson()
            lesson["answerKey"][0] = "5"
            with self.assertRaisesRegex(ValueError, "arithmetic answer mismatch"):
                builder.build(self.context(path), self.response(lesson))
            self.assertFalse(path.exists())

    def test_duplicate_batch_id_is_rejected_without_changing_existing_file(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "curriculum.json"
            ctx = self.context(path)
            builder.build(ctx, self.response(self.valid_lesson()))
            before = path.read_bytes()
            with self.assertRaisesRegex(ValueError, "already exists"):
                builder.build(ctx, self.response(self.valid_lesson("lesson-2", "Вычитание чисел")))
            self.assertEqual(path.read_bytes(), before)

    def test_duplicate_normalized_title_and_topic_is_rejected(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "curriculum.json"
            builder.build(self.context(path), self.response(self.valid_lesson()))
            lesson = self.valid_lesson("lesson-2", "СЛОЖЕНИЕ   ЧИСЕЛ")
            with self.assertRaisesRegex(ValueError, "duplicate normalized topic/title"):
                builder.build(self.context(path, "batch-002"), self.response(lesson))

    def test_invalid_example_shape_is_rejected(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "curriculum.json"
            lesson = self.valid_lesson()
            lesson["examples"][0] = {"task": "2 + 2"}
            with self.assertRaisesRegex(ValueError, "expected task and solution"):
                builder.build(self.context(path), self.response(lesson))
            self.assertFalse(path.exists())

    def test_tatar_content_requires_teacher_review(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "tatar.json"
            ctx = self.context(path)
            ctx["subject"] = "Татарский язык"
            lesson = self.valid_lesson()
            lesson["subject"] = "Татарский язык"
            with self.assertRaisesRegex(ValueError, "qualified teacher review"):
                builder.build(ctx, self.response(lesson))
            self.assertFalse(path.exists())


if __name__ == "__main__":
    unittest.main()
