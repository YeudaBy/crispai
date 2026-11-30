"""Detects durations in step text so the editor can suggest timers.

    "Bake for 25–30 minutes"   -> 25 min (max 30)
    "simmer 1 hr 15 min"       -> 75 min
    "לאפות כשעה וחצי"           -> 90 min
    "לבשל 10-12 דקות"           -> 10 min (max 12)

Ranges start the timer at the lower bound: it is safer to check early than to burn.
"""

import re
from dataclasses import dataclass
from fractions import Fraction

from app.modules.recipes.domain.quantities import NUMBER_WORDS, to_fraction

MAX_TIMER_SECONDS = 48 * 3600

_UNIT_SECONDS: dict[str, int] = {}
for _aliases, _seconds in (
    (("s", "sec", "secs", "second", "seconds", "שניה", "שנייה", "שניות"), 1),
    (("m", "min", "mins", "minute", "minutes", "דקה", "דקות", "דק'", "דק"), 60),
    (("h", "hr", "hrs", "hour", "hours", "שעה", "שעות", "ש'"), 3600),
):
    for _alias in _aliases:
        _UNIT_SECONDS[_alias] = _seconds

# Hebrew words that carry their own number.
_SELF_COUNTED: dict[str, int] = {
    "שעתיים": 2 * 3600,
    "דקותיים": 2 * 60,
    "יומיים": 2 * 86400,
}
# Units that mean "one" when written without a number ("an hour", "שעה", "דקה").
_BARE_SINGULAR = frozenset({"hour", "minute", "second", "שעה", "דקה", "שניה", "שנייה"})
_HE_ADDENDS: dict[str, Fraction] = {"וחצי": Fraction(1, 2), "ורבע": Fraction(1, 4)}

_NUM = r"\d+\s*/\s*\d+|\d+(?:[.,]\d+)?\s*[½¼¾⅓⅔]?|[½¼¾⅓⅔]"
_WORDS = "|".join(
    sorted((re.escape(w) for w in NUMBER_WORDS if w not in {"a", "an"}), key=len, reverse=True)
)
_UNITS = "|".join(sorted((re.escape(u) for u in _UNIT_SECONDS), key=len, reverse=True))
_SELF = "|".join(_SELF_COUNTED)
_ADD = "|".join(_HE_ADDENDS)

# One "amount unit" component, e.g. "1½ hours", "half an hour", "כ-20 דקות", "שעה וחצי".
_COMPONENT = rf"""
    (?<![\w])
    (?:(?:about|approx\.?|approximately|around|כ-?|כ־|בערך|עוד)\s*)?
    (?:
        (?P<self>{_SELF})
      | (?:
          (?:(?P<num>{_NUM})(?:\s*(?:-|–|—|to|עד)\s*(?P<max>{_NUM}))?|(?P<word>{_WORDS})(?:\s+an?)?)?
          \s*-?\s*
          (?P<unit>{_UNITS})(?![\w'])
        )
    )
    (?:\s+(?P<add>{_ADD}))?
"""
_COMPONENT_RE = re.compile(_COMPONENT, re.VERBOSE | re.IGNORECASE)
_JOINER_RE = re.compile(r"\s*(?:,|and|ו)?\s*-?\s*", re.IGNORECASE)


@dataclass(frozen=True, slots=True)
class DetectedTimer:
    duration_seconds: int
    max_seconds: int | None
    start: int  # character span in the source text
    end: int
    text: str


def _component_seconds(m: re.Match[str]) -> tuple[Fraction, Fraction | None] | None:
    if m["self"]:
        return Fraction(_SELF_COUNTED[m["self"]]), None
    unit_seconds = _UNIT_SECONDS.get(m["unit"]) or _UNIT_SECONDS.get(m["unit"].casefold())
    if unit_seconds is None:
        return None
    # Single-letter units need an explicit number ("5 m"), never a bare word.
    if len(m["unit"]) == 1 and not m["num"]:
        return None
    if m["num"]:
        low = to_fraction(m["num"].replace(" ", ""))
        high = to_fraction(m["max"].replace(" ", "")) if m["max"] else None
    elif m["word"]:
        low, high = NUMBER_WORDS[m["word"].casefold()], None
    elif m["unit"].casefold() in _BARE_SINGULAR:
        low, high = Fraction(1), None
    else:
        return None  # "for hours": no amount
    add = _HE_ADDENDS[m["add"]] if m["add"] else Fraction(0)
    low_s = (low + add) * unit_seconds
    high_s = (high + add) * unit_seconds if high is not None and high > low else None
    return low_s, high_s


def detect_timers(text: str) -> list[DetectedTimer]:
    timers: list[DetectedTimer] = []
    pos = 0
    while True:
        m = _COMPONENT_RE.search(text, pos)
        if not m:
            break
        parsed = _component_seconds(m)
        if parsed is None or m.group(0).strip() == "":
            pos = m.end() + 1 if m.end() == m.start() else m.end()
            continue
        low, high = parsed
        start, end = m.start(), m.end()

        # Merge compound durations: "1 hour 30 minutes", "1 hr and 15 min", "שעה ו-20 דקות".
        while True:
            joiner = _JOINER_RE.match(text, end)
            nxt = _COMPONENT_RE.match(text, joiner.end() if joiner else end)
            if not nxt or not nxt.group(0).strip():
                break
            extra = _component_seconds(nxt)
            if extra is None or high is not None or extra[1] is not None:
                break
            if extra[0] >= low:  # compound parts go from larger to smaller units
                break
            low += extra[0]
            end = nxt.end()

        seconds = int(low)
        if 0 < seconds <= MAX_TIMER_SECONDS:
            timers.append(
                DetectedTimer(
                    duration_seconds=seconds,
                    max_seconds=int(high) if high is not None else None,
                    start=start + (len(m.group(0)) - len(m.group(0).lstrip())),
                    end=end,
                    text=text[start:end].strip(),
                )
            )
        pos = end
    return timers
