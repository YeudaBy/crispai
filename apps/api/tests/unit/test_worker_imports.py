"""The worker runs in its own process, which imports far less than the API or the tests do."""

import subprocess
import sys
from pathlib import Path

API_ROOT = Path(__file__).resolve().parents[2]


def test_worker_process_can_configure_every_mapper() -> None:
    # Housekeeping queries Recipe, whose relationships name models from other modules. If the
    # worker never imports them, the first query fails and takes every later job down with it.
    script = "import app.worker\nfrom sqlalchemy.orm import configure_mappers\nconfigure_mappers()"
    result = subprocess.run(  # noqa: S603 - fixed arguments, our own interpreter
        [sys.executable, "-c", script], cwd=API_ROOT, capture_output=True, text=True, check=False
    )
    assert result.returncode == 0, result.stderr
