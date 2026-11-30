import json
from pathlib import Path

from typer.testing import CliRunner

from app.cli import cli


def test_export_openapi_writes_schema(tmp_path: Path) -> None:
    out = tmp_path / "openapi.json"
    result = CliRunner().invoke(cli, ["export-openapi", "--out", str(out)])
    assert result.exit_code == 0, result.output
    schema = json.loads(out.read_text())
    assert schema["info"]["title"] == "CrispAI API"
    assert "/healthz" in schema["paths"]
