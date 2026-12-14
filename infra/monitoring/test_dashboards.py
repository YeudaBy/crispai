"""Checks on the provisioned Grafana dashboards: they load, link to each other and do not overlap."""

import json
import unittest
from pathlib import Path

DASHBOARDS = Path(__file__).parent / "grafana" / "dashboards"
DATASOURCES = {"prometheus", "loki", "-- Grafana --"}


def _load() -> dict[str, dict]:
    return {path.name: json.loads(path.read_text()) for path in sorted(DASHBOARDS.glob("*.json"))}


class DashboardTest(unittest.TestCase):
    def test_uids_and_titles_are_unique(self) -> None:
        boards = _load().values()
        self.assertEqual(len({b["uid"] for b in boards}), len(boards))
        self.assertEqual(len({b["title"] for b in boards}), len(boards))

    def test_file_names_match_uids(self) -> None:
        for name, board in _load().items():
            self.assertEqual(name, f"{board['uid']}.json")

    def test_every_dashboard_is_tagged_and_links_the_others(self) -> None:
        for name, board in _load().items():
            self.assertIn("crispai", board["tags"], name)
            links = [link for link in board["links"] if link["type"] == "dashboards"]
            self.assertEqual([link["tags"] for link in links], [["crispai"]], name)

    def test_panels_have_unique_ids_and_do_not_overlap(self) -> None:
        for name, board in _load().items():
            ids = [panel["id"] for panel in board["panels"]]
            self.assertEqual(len(ids), len(set(ids)), name)
            cells: dict[tuple[int, int], str] = {}
            for panel in board["panels"]:
                pos = panel["gridPos"]
                self.assertLessEqual(pos["x"] + pos["w"], 24, f"{name}: {panel['title']}")
                for x in range(pos["x"], pos["x"] + pos["w"]):
                    for y in range(pos["y"], pos["y"] + pos["h"]):
                        self.assertNotIn((x, y), cells, f"{name}: {panel['title']}")
                        cells[(x, y)] = panel["title"]

    def test_queries_use_provisioned_datasources(self) -> None:
        for name, board in _load().items():
            for panel in board["panels"]:
                for item in [panel, *panel.get("targets", [])]:
                    source = item.get("datasource")
                    if source:
                        self.assertIn(source["uid"], DATASOURCES, f"{name}: {panel['title']}")


if __name__ == "__main__":
    unittest.main()
