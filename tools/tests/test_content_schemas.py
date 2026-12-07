"""Every exercise JSON in content/exercises validates against the exported JSON Schema."""

import json
from pathlib import Path

import jsonschema

ROOT = Path(__file__).resolve().parents[2]


def test_exercises_match_exported_schema():
    schema = json.loads((ROOT / "content/schema/exercise-definition.schema.json").read_text())
    exercise_files = sorted((ROOT / "content/exercises").glob("*.json"))
    for path in exercise_files:
        jsonschema.validate(json.loads(path.read_text()), schema)
