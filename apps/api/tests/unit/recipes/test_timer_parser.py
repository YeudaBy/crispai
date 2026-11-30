import pytest

from app.modules.recipes.domain.timer_parser import detect_timers

# (text, [(seconds, max_seconds)])
CASES: list[tuple[str, list[tuple[int, int | None]]]] = [
    ("Bake for 25 minutes.", [(1500, None)]),
    ("Bake 25–30 minutes until golden.", [(1500, 1800)]),
    ("Simmer for 1 hour.", [(3600, None)]),
    ("Simmer for 1 hr 15 min.", [(4500, None)]),
    ("Cook 1 hour and 30 minutes", [(5400, None)]),
    ("Rest 1½ hours", [(5400, None)]),
    ("Whisk for 30 sec", [(30, None)]),
    ("Let it rise for about an hour", [(3600, None)]),
    ("Stir for a minute", [(60, None)]),
    ("Braise for hours", []),  # no amount
    ("Let it rise for half an hour", [(1800, None)]),
    ("Fry 2 minutes per side, then rest 5 minutes", [(120, None), (300, None)]),
    ("Chill for two hours", [(7200, None)]),
    ("Add 3 eggs and mix", []),
    ("Add the mint", []),
    ("Preheat oven to 180°C", []),
    ("Cook for 5 m", [(300, None)]),
    # ── Hebrew ──
    ("לאפות 25 דקות", [(1500, None)]),
    ("לבשל 10-12 דקות", [(600, 720)]),
    ("לאפות כ-40 דקות", [(2400, None)]),
    ("לאפות כשעה", [(3600, None)]),
    ("להתפיח שעתיים", [(7200, None)]),
    ("לבשל שעה וחצי", [(5400, None)]),
    ("לאפות חצי שעה", [(1800, None)]),
    ("לטגן רבע שעה", [(900, None)]),
    ("לבשל שעה ו-20 דקות", [(4800, None)]),
    ("לערבב דקה", [(60, None)]),
    ("להוסיף מלח", []),
]


@pytest.mark.parametrize(("text", "expected"), CASES)
def test_detect_timers(text: str, expected: list[tuple[int, int | None]]) -> None:
    found = [(t.duration_seconds, t.max_seconds) for t in detect_timers(text)]
    assert found == expected


def test_span_points_at_matched_text() -> None:
    text = "Bake for 25 minutes."
    (timer,) = detect_timers(text)
    assert text[timer.start : timer.end] == "25 minutes"
    assert timer.text == "25 minutes"


def test_ignores_absurd_durations() -> None:
    assert detect_timers("Ferment for 500 hours") == []
