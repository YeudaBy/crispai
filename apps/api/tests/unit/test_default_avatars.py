import json
import uuid
from collections import Counter
from pathlib import Path

import pytest

from app.modules.users.default_avatars import (
    DefaultAvatar,
    assigned_avatar,
    resolve_avatar,
)

MANIFEST = Path(__file__).resolve().parents[4] / "packages/default-avatars/avatars.json"


def test_assignment_is_stable() -> None:
    # Pinned values: clients and saved screenshots rely on the rule never changing.
    assert assigned_avatar(uuid.UUID("00000000-0000-0000-0000-000000000000")).value == "rolling_pin"
    assert assigned_avatar(uuid.UUID("0193b2c4-8f3a-7d21-9c4e-2f6a1b8d5e70")) is assigned_avatar(
        uuid.UUID("0193B2C4-8F3A-7D21-9C4E-2F6A1B8D5E70")
    )


def test_assignment_spreads_over_every_drawing() -> None:
    counts = Counter(assigned_avatar(uuid.uuid4()) for _ in range(5000))
    assert set(counts) == set(DefaultAvatar)
    assert min(counts.values()) > 5000 / len(DefaultAvatar) * 0.7


def test_pick_wins_and_unknown_keys_fall_back() -> None:
    user_id = uuid.uuid4()
    assert resolve_avatar(user_id, "egg") is DefaultAvatar.EGG
    assert resolve_avatar(user_id, None) is assigned_avatar(user_id)
    assert resolve_avatar(user_id, "retired") is assigned_avatar(user_id)


@pytest.mark.skipif(not MANIFEST.exists(), reason="runs inside the monorepo only")
def test_matches_the_drawings_package() -> None:
    manifest = json.loads(MANIFEST.read_text())
    assert manifest["keys"] == [a.value for a in DefaultAvatar]
