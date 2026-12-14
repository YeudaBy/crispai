"""Tests for log_summary.py. Standard library only: python3 -m unittest discover infra/monitoring"""

import unittest
from datetime import datetime
from pathlib import Path
from tempfile import TemporaryDirectory
from typing import Any

from log_summary import ISRAEL, is_shabbat, message_of, read_env, render, summarize, window_hours


class FakeSource:
    loki = "loki"

    def get(self, base: str, path: str, params: dict[str, str]) -> Any:
        assert path == "/loki/api/v1/query"
        assert "[24h]" in params["query"]
        return {
            "result": [
                {"metric": {"service": "api", "level": "error"}, "value": [0, "3"]},
                {"metric": {"service": "api", "level": "warning"}, "value": [0, "1"]},
                {"metric": {"service": "caddy", "level": "warning"}, "value": [0, "7"]},
            ]
        }

    def logs(self, expr: str, hours: float, limit: int) -> list[tuple[str, dict[str, str], str]]:
        api = {"service": "api", "level": "error"}
        line = '{"level": "error", "event": "job failed", "job_id": 41, "id": "%s"}'
        return [
            ("3", api, line % "0b9f6f8e-1c2d-4e5f-8a9b-0c1d2e3f4a5b"),
            ("2", api, line % "1b9f6f8e-1c2d-4e5f-8a9b-0c1d2e3f4a5b"),
            ("1", {"service": "caddy", "level": "warning"}, "tls handshake error from 1.2.3.4"),
        ]


class SummaryTests(unittest.TestCase):
    def test_groups_by_service_and_message(self) -> None:
        summary = summarize(FakeSource(), 24)  # type: ignore[arg-type]  # duck-typed Source
        self.assertEqual(summary["counts"]["api"]["error"], 3)
        self.assertEqual(summary["top"]["api"][0][0], 2)  # the two job failures are one message
        subject, body = render(summary, datetime(2026, 12, 14, 8, 45, tzinfo=ISRAEL))
        self.assertTrue(subject.startswith("[Crispi] Daily log summary Mon 14 Dec"))
        self.assertIn("3 errors, 8 warnings", subject)
        self.assertIn("api: 3 / 1", body)
        self.assertIn("2x [error]", body)

    def test_quiet_day(self) -> None:
        summary = {"hours": 24, "counts": {}, "top": {}, "sampled": 0}
        subject, body = render(summary, datetime(2026, 12, 14, 8, 45, tzinfo=ISRAEL))
        self.assertTrue(subject.endswith("all clear"))
        self.assertIn("No errors or warnings", body)

    def test_message_blanks_ids_numbers_and_times(self) -> None:
        self.assertEqual(
            message_of('2026-12-14T06:00:01Z {"event": "slow", "ms": 912}'),
            '"event": "slow", "ms": <n>}',
        )


class CalendarTests(unittest.TestCase):
    def test_shabbat_and_window(self) -> None:
        self.assertTrue(is_shabbat(datetime(2026, 12, 19, 8, 45, tzinfo=ISRAEL)))
        self.assertTrue(is_shabbat(datetime(2026, 12, 18, 18, 0, tzinfo=ISRAEL)))
        self.assertFalse(is_shabbat(datetime(2026, 12, 18, 8, 45, tzinfo=ISRAEL)))
        self.assertEqual(window_hours(datetime(2026, 12, 20, 8, 45, tzinfo=ISRAEL)), 48)
        self.assertEqual(window_hours(datetime(2026, 12, 15, 8, 45, tzinfo=ISRAEL)), 24)


class EnvTests(unittest.TestCase):
    def test_reads_values_and_strips_quotes(self) -> None:
        with TemporaryDirectory() as tmp:
            path = Path(tmp) / ".env"
            path.write_text('# c\nEMAIL_FROM="Crispi <crispai@yeudaby.com>"\nSMTP_PORT=587\n')
            self.assertEqual(
                read_env(path), {"EMAIL_FROM": "Crispi <crispai@yeudaby.com>", "SMTP_PORT": "587"}
            )
            self.assertEqual(read_env(Path(tmp) / "missing"), {})


if __name__ == "__main__":
    unittest.main()
