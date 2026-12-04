import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
SCRIPT = ROOT / "scripts/gemini/prepare_learning_request.py"


class BatchPreparationTests(unittest.TestCase):
    def test_cyrillic_subject_uses_isolated_package_and_context(self):
        with tempfile.TemporaryDirectory() as tmp:
            work = Path(tmp)
            env = dict(os.environ, SUBJECT="Физика", SCHOOL_CLASS="10",
                       TOPIC="Кинематика", BATCH_SIZE="17",
                       CURRICULUM_OUTPUT_DIR=str(work / "curriculum"),
                       GEMINI_REQUEST_PATH=str(work / "request.json"),
                       BATCH_CONTEXT_PATH=str(work / "context.json"))
            result = subprocess.run(["python3", str(SCRIPT)], cwd=work,
                                    env=env, capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            ctx = json.loads((work / "context.json").read_text(encoding="utf-8"))
            self.assertEqual((ctx["subject"], ctx["grade"], ctx["batch_size"]),
                             ("Физика", 10, 17))
            self.assertTrue((work / "request.json").is_file())
            self.assertEqual(len(list((work / "curriculum").glob("*.json"))), 0)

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
                result = subprocess.run(["python3", str(SCRIPT)], cwd=work,
                                        env=env, capture_output=True, text=True)
                self.assertEqual(result.returncode, 0, result.stderr)
                names.append(json.loads((work / f"{subject}-context.json").read_text())["package"])
            self.assertNotEqual(names[0], names[1])

    def test_rejects_invalid_batch_size(self):
        env = dict(os.environ, SUBJECT="Математика", SCHOOL_CLASS="3", BATCH_SIZE="0")
        result = subprocess.run(["python3", str(SCRIPT)], cwd=ROOT,
                                env=env, capture_output=True, text=True)
        self.assertNotEqual(result.returncode, 0)


if __name__ == "__main__":
    unittest.main()
