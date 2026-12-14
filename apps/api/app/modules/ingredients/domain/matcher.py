"""Find the catalog item an ingredient line talks about, and search the catalog by name.

Pure code with no database: the service builds an `IngredientIndex` from catalog rows
and asks it questions. The rules, in order:

1. Normalize: Unicode NFKC, case-fold, drop niqqud and punctuation (geresh and
   gershayim stay, so "צ'ילי" and "תפו\"א" still match), and collapse the doubled
   letters of Hebrew full spelling ("עגבנייה" and "עגבניה" become one key).
2. Look for every run of up to `MAX_WORDS` words of the line in the index, also with
   one or two Hebrew prefix letters (ו ה ב ל מ ש כ) taken off its first word. The
   longest run wins, so "שמן זית" beats "שמן". If two different items tie, the line
   names both ("מלח ופלפל") and nothing is linked, unless they share a parent
   ("שמן זית או שמן קנולה" links to oil).
3. With no exact run, compare letter trigrams. A close spelling only links when it is
   clearly better than the next item.
"""

import re
import unicodedata
from collections import defaultdict
from collections.abc import Hashable, Iterable
from dataclasses import dataclass

MAX_WORDS = 4
HEBREW_PREFIXES = "והבלמשכ"
FUZZY_MIN = 0.62
FUZZY_MARGIN = 0.1

_GERESH = str.maketrans({"׳": "'", "’": "'", "`": "'", "״": '"', "”": '"', "“": '"'})
_NOT_WORD = re.compile(r"[^\w'\"]+")
_HEBREW = re.compile(r"[֐-׿]")
_DOUBLED = re.compile(r"([יו])\1+")


def normalize(text: str) -> str:
    text = unicodedata.normalize("NFKC", text).casefold().translate(_GERESH)
    text = "".join(c for c in unicodedata.normalize("NFD", text) if not unicodedata.combining(c))
    text = _NOT_WORD.sub(" ", text.replace("_", " "))
    # Quote marks only belong inside a word: "תפו\"א" keeps its gershayim, a quoted word doesn't.
    words = [w.strip("'\"") for w in text.split()]
    text = " ".join(w for w in words if w)
    return _DOUBLED.sub(r"\1", text)


def _prefix_variants(word: str) -> list[tuple[str, int]]:
    """The word with up to two Hebrew prefix letters removed, with how many were removed."""
    out: list[tuple[str, int]] = []
    current = word
    for stripped in (1, 2):
        if len(current) <= 3 or current[0] not in HEBREW_PREFIXES or not _HEBREW.match(current):
            break
        current = current[1:]
        out.append((current, stripped))
    return out


def _trigrams(text: str) -> frozenset[str]:
    grams: set[str] = set()
    for word in text.split():
        padded = f"  {word} "
        grams.update(padded[i : i + 3] for i in range(len(padded) - 2))
    return frozenset(grams)


def _similarity(a: frozenset[str], b: frozenset[str]) -> float:
    if not a or not b:
        return 0.0
    shared = len(a & b)
    return shared / (len(a) + len(b) - shared)


@dataclass(frozen=True, slots=True)
class IndexItem[K: Hashable]:
    key: K
    texts: tuple[str, ...]
    parent: K | None = None
    name: str = ""  # tie-break for search: shorter names first
    primary: tuple[str, ...] = ()  # the item's own names, ranked above aliases in search


@dataclass(frozen=True, slots=True)
class Match[K: Hashable]:
    key: K
    confidence: float
    text: str  # the words of the line that matched, normalized


class IngredientIndex[K: Hashable]:
    def __init__(self, items: Iterable[IndexItem[K]]) -> None:
        self._exact: dict[str, set[K]] = defaultdict(set)
        self._parent: dict[K, K | None] = {}
        self._name: dict[K, str] = {}
        self._primary: dict[K, set[str]] = {}
        self._grams: dict[str, frozenset[str]] = {}
        self._by_gram: dict[str, set[str]] = defaultdict(set)
        for item in items:
            self._parent[item.key] = item.parent
            self._name[item.key] = item.name
            self._primary[item.key] = {normalize(t) for t in item.primary}
            for raw in item.texts:
                text = normalize(raw)
                if not text:
                    continue
                self._exact[text].add(item.key)
                if text not in self._grams:
                    grams = _trigrams(text)
                    self._grams[text] = grams
                    for gram in grams:
                        self._by_gram[gram].add(text)

    def __len__(self) -> int:
        return len(self._parent)

    # ── Matching a line ───────────────────────────────────────────────────

    def match(self, name: str) -> Match[K] | None:
        words = normalize(name).split()
        if not words:
            return None
        return self._match_exact(words) or self._match_fuzzy(words)

    def _match_exact(self, words: list[str]) -> Match[K] | None:
        # The longest run of words wins. For each item: (prefix letters removed, text).
        best_size = 0
        best: dict[K, tuple[int, str]] = {}
        for start in range(len(words)):
            for size in range(min(MAX_WORDS, len(words) - start), 0, -1):
                if size < best_size:
                    break
                rest = words[start + 1 : start + size]
                first = words[start]
                for variant, stripped in [(first, 0), *_prefix_variants(first)]:
                    text = " ".join([variant, *rest])
                    keys = self._exact.get(text)
                    if not keys:
                        continue
                    if size > best_size:
                        best_size, best = size, {}
                    for key in keys:
                        if key not in best or stripped < best[key][0]:
                            best[key] = (stripped, text)
        if not best:
            return None
        single = self._single(set(best))
        if single is None:
            parent = self._shared_parent(set(best))
            if parent is None:
                return None
            return Match(key=parent, confidence=0.7, text=next(iter(best.values()))[1])
        stripped, text = best[single]
        confidence = (1.0 if best_size == len(words) else 0.9) - (0.05 if stripped else 0.0)
        return Match(key=single, confidence=confidence, text=text)

    def _match_fuzzy(self, words: list[str]) -> Match[K] | None:
        scores: dict[K, tuple[float, str]] = {}
        for start in range(len(words)):
            for size in range(1, min(MAX_WORDS, len(words) - start) + 1):
                phrase = " ".join(words[start : start + size])
                if len(phrase) < 4:
                    continue
                for text, score in self._similar(phrase):
                    for key in self._exact[text]:
                        if score > scores.get(key, (0.0, ""))[0]:
                            scores[key] = (score, text)
        if not scores:
            return None
        ranked = sorted(scores.items(), key=lambda kv: kv[1][0], reverse=True)
        key, (score, text) = ranked[0]
        if score < FUZZY_MIN:
            return None
        close = [k for k, (s, _) in ranked if score - s < FUZZY_MARGIN]
        if not all(self._related(k, key) for k in close):
            return None
        # A near spelling of a family ("עגבנית") links to the family, not to one of its kinds.
        for other in close:
            if self._is_ancestor(other, key):
                key, text = other, scores[other][1]
        return Match(key=key, confidence=round(min(score, 0.85), 3), text=text)

    def _similar(self, phrase: str) -> list[tuple[str, float]]:
        grams = _trigrams(phrase)
        candidates: set[str] = set()
        for gram in grams:
            candidates |= self._by_gram.get(gram, set())
        return [(t, _similarity(grams, self._grams[t])) for t in candidates]

    def _single(self, keys: set[K]) -> K | None:
        if len(keys) == 1:
            return next(iter(keys))
        # One item and its own parent tie (an alias written on both): take the more specific.
        for key in keys:
            if all(other == key or self._is_ancestor(other, key) for other in keys):
                return key
        return None

    def _shared_parent(self, keys: set[K]) -> K | None:
        parents = {self._parent.get(k) or k for k in keys}
        if len(parents) == 1:
            parent = next(iter(parents))
            return parent if parent in self._parent else None
        return None

    def _is_ancestor(self, maybe: K, key: K) -> bool:
        seen: set[K] = set()
        current = self._parent.get(key)
        while current is not None and current not in seen:
            if current == maybe:
                return True
            seen.add(current)
            current = self._parent.get(current)
        return False

    def _related(self, a: K, b: K) -> bool:
        return a == b or self._is_ancestor(a, b) or self._is_ancestor(b, a)

    # ── Search for a picker ───────────────────────────────────────────────

    def search(self, query: str, limit: int = 20) -> list[K]:
        q = normalize(query)
        if not q:
            return []
        scores: dict[K, float] = {}

        def score(key: K, value: float, text: str) -> None:
            if text in self._primary[key]:
                value += 0.05
            if value > scores.get(key, 0.0):
                scores[key] = value

        for text, keys in self._exact.items():
            if text == q:
                value = 1.0
            elif text.startswith(q):
                value = 0.9
            elif any(w.startswith(q) for w in text.split()):
                value = 0.8
            elif q in text:
                value = 0.6
            else:
                continue
            for key in keys:
                score(key, value, text)
        if len(q) >= 3:
            for text, sim in self._similar(q):
                if sim >= 0.3:
                    for key in self._exact[text]:
                        score(key, sim * 0.55, text)
        ranked = sorted(
            scores.items(), key=lambda kv: (-kv[1], len(self._name[kv[0]]), self._name[kv[0]])
        )
        return [key for key, _ in ranked[:limit]]
