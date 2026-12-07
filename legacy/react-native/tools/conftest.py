import sys
from pathlib import Path

# Lets tests import the tool modules (mpm, pitch_tracker, ...) directly.
sys.path.insert(0, str(Path(__file__).resolve().parent))
