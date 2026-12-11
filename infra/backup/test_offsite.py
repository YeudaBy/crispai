"""Retention tests for offsite.py. Standard library only: python3 -m unittest discover infra/backup"""

import unittest
from datetime import UTC, datetime, timedelta

from offsite import Policy, stamp_of, to_delete


def db_key(when: datetime) -> str:
    return f"db/{when:%Y/%m}/crispai-db-{when:%Y%m%dT%H%M%SZ}.dump.gpg"


def media_key(when: datetime) -> str:
    return f"media/{when:%Y/%m}/crispai-media-{when:%Y%m%dT%H%M%SZ}.tar.gpg"


NOW = datetime(2026, 12, 11, 3, 0, tzinfo=UTC)


class StampTests(unittest.TestCase):
    def test_reads_the_stamp_from_the_file_name(self) -> None:
        self.assertEqual(
            stamp_of("db/2026/12/crispai-db-20261211T020000Z.dump.gpg"),
            datetime(2026, 12, 11, 2, 0, tzinfo=UTC),
        )

    def test_no_stamp(self) -> None:
        self.assertIsNone(stamp_of("db/README.txt"))


class RetentionTests(unittest.TestCase):
    def test_keeps_every_backup_from_the_daily_window(self) -> None:
        keys = [db_key(NOW - timedelta(days=d)) for d in range(14)]
        self.assertEqual(to_delete(keys, NOW, Policy()), [])

    def test_a_year_of_dailies_thins_to_weeks_and_months(self) -> None:
        keys = [db_key(NOW - timedelta(days=d)) for d in range(400)]
        kept = set(keys) - set(to_delete(keys, NOW, Policy()))
        # 14 dailies, plus older weekly and monthly picks; far fewer than 400.
        self.assertGreaterEqual(len(kept), 14)
        self.assertLess(len(kept), 14 + 8 + 12)
        self.assertIn(keys[0], kept)
        self.assertTrue(all(k in kept for k in keys[:14]))
        oldest_kept = min(s for k in kept if (s := stamp_of(k)))
        self.assertGreater(oldest_kept, NOW - timedelta(days=12 * 31 + 1))

    def test_never_deletes_the_newest_even_when_it_is_old(self) -> None:
        old = db_key(NOW - timedelta(days=900))
        policy = Policy(daily_days=0, weekly=0, monthly=0)
        self.assertEqual(to_delete([old], NOW, policy), [])

    def test_media_keeps_the_newest_n(self) -> None:
        keys = [media_key(NOW - timedelta(weeks=w)) for w in range(6)]
        doomed = to_delete(keys, NOW, Policy(media=4))
        self.assertEqual(sorted(doomed), sorted(keys[4:]))

    def test_ignores_keys_without_a_stamp(self) -> None:
        self.assertEqual(to_delete(["db/notes.txt"], NOW, Policy(daily_days=0)), [])


if __name__ == "__main__":
    unittest.main()
