import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]

class BatchPreparationTests(unittest.TestCase):
    def test_arbitrary_subject_grade_and_count(self):
        env = dict(os.environ, SUBJECT="Физика", SCHOOL_CLASS="10", TOPIC="Кинематика", BATCH_SIZE="17")
        with tempfile.TemporaryDirectory() as tmp:
            result = subprocess.run(["python3", str(ROOT/"scripts/gemini/prepare_learning_request.py")],
                cwd=ROOT, env=env, capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            ctx = json.loads(Path("/tmp/batch-context.json").read_text())
            self.assertEqual((ctx["subject"],ctx["grade"],ctx["batch_size"]),("Физика",10,17))

    def test_rejects_invalid_batch_size(self):
        env = dict(os.environ, SUBJECT="Математика", SCHOOL_CLASS="3", BATCH_SIZE="0")
        result = subprocess.run(["python3", str(ROOT/"scripts/gemini/prepare_learning_request.py")],
            cwd=ROOT, env=env, capture_output=True, text=True)
        self.assertNotEqual(result.returncode, 0)

if __name__ == "__main__":
    unittest.main()
