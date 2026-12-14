"""Tests for play_stats.py's parsing and output. Run: python3 -m unittest infra/monitoring/test_play_stats.py"""

import importlib.util
import pathlib
import unittest
from datetime import UTC, datetime

_spec = importlib.util.spec_from_file_location(
    "play_stats", pathlib.Path(__file__).with_name("play_stats.py")
)
assert _spec and _spec.loader
play_stats = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(play_stats)


def _day(day: int) -> float:
    return datetime(2026, 12, day, tzinfo=UTC).timestamp()


class VitalsTest(unittest.TestCase):
    names = play_stats.VITALS["crashRateMetricSet"]

    def row(self, day: int, **metrics: str) -> dict:
        return {
            "aggregationPeriod": "DAILY",
            "startTime": {"year": 2026, "month": 12, "day": day,
                          "timeZone": {"id": "America/Los_Angeles"}},
            "metrics": [{"metric": k, "decimalValue": {"value": v}} for k, v in metrics.items()],
        }

    def test_takes_the_newest_day(self) -> None:
        rows = [self.row(12, crashRate="0.02", distinctUsers="40"),
                self.row(13, crashRate="0.01", distinctUsers="50"),
                self.row(11, crashRate="0.5")]
        got = play_stats.latest_vitals_row(rows, self.names)
        self.assertEqual(got, {"crash_rate": 0.01, "daily_users": 50.0, "day_seconds": _day(13)})

    def test_skips_rows_without_known_metrics_or_dates(self) -> None:
        rows = [self.row(14, somethingElse="1"), {"metrics": []}, self.row(13, crashRate="0.03")]
        self.assertEqual(play_stats.latest_vitals_row(rows, self.names),
                         {"crash_rate": 0.03, "day_seconds": _day(13)})

    def test_empty(self) -> None:
        self.assertEqual(play_stats.latest_vitals_row([], self.names), {})


class ReportTest(unittest.TestCase):
    csv_text = (
        "Date,Package Name,Daily Device Installs,Daily Device Uninstalls,Daily Device Upgrades,"
        "Total User Installs,Daily User Installs,Daily User Uninstalls,Active Device Installs\n"
        "2026-12-12,com.yeudaby.crispai,3,0,1,10,3,0,9\n"
        "2026-12-13,com.yeudaby.crispai,2,1,4,12,2,1,10\n"
    )

    def test_reads_the_last_day_of_utf16_installs(self) -> None:
        text = play_stats.decode_report(self.csv_text.encode("utf-16"))
        got = play_stats.latest_report_row(text, play_stats.INSTALL_COLUMNS)
        self.assertEqual(got["active_device_installs"], 10)
        self.assertEqual(got["daily_device_installs"], 2)
        self.assertEqual(got["daily_device_uninstalls"], 1)
        self.assertEqual(got["total_user_installs"], 12)
        self.assertEqual(got["day_seconds"], _day(13))

    def test_ratings_with_an_empty_daily_value(self) -> None:
        text = ("Date,Package Name,Daily Average Rating,Total Average Rating\n"
                "2026-12-13,com.yeudaby.crispai,,4.75\n")
        got = play_stats.latest_report_row(play_stats.decode_report(text.encode()),
                                           play_stats.RATING_COLUMNS)
        self.assertEqual(got, {"rating_average": 4.75, "day_seconds": _day(13)})

    def test_no_date_column(self) -> None:
        self.assertEqual(play_stats.latest_report_row("a,b\n1,2\n", play_stats.RATING_COLUMNS), {})

    def test_newest_object(self) -> None:
        prefix = "stats/installs/installs_com.yeudaby.crispai_"
        names = [prefix + "202611_overview.csv", prefix + "202612_overview.csv",
                 prefix + "202612_country.csv", "stats/installs/installs_other_202701_overview.csv"]
        self.assertEqual(play_stats.newest_object(names, prefix), prefix + "202612_overview.csv")
        self.assertIsNone(play_stats.newest_object([], prefix))


class RenderTest(unittest.TestCase):
    def test_not_configured(self) -> None:
        text = play_stats.render({"configured": False})
        self.assertIn("crispai_play_stats_configured 0", text)
        self.assertNotIn("crash_rate", text)

    def test_values_and_sources(self) -> None:
        text = play_stats.render({
            "configured": True,
            "sources": {"vitals": {"ok": True, "last_success": 1765700000.0}},
            "values": {"crash_rate": 0.0125, "vitals_day_seconds": _day(13)},
        })
        self.assertIn("crispai_play_stats_configured 1", text)
        self.assertIn('crispai_play_stats_source_up{source="vitals"} 1', text)
        self.assertIn("crispai_play_crash_rate 0.0125", text)
        self.assertIn("# TYPE crispai_play_vitals_day_seconds gauge", text)

    def test_missing_key_file_means_not_configured(self) -> None:
        state: dict = {}
        play_stats.KEY_FILE = "/nonexistent/play-stats.json"
        play_stats.refresh(state, lambda _m: None)
        self.assertFalse(state["configured"])


if __name__ == "__main__":
    unittest.main()
