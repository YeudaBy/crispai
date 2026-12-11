"""Default profile pictures: kitchen things wearing chef hats.

The drawings live in packages/default-avatars (SVG files and path data for the clients).
The API only names one: the user's own pick, or else one chosen from the user id, so the
same person always gets the same picture on every client.
"""

import hashlib
import uuid
from enum import StrEnum


class DefaultAvatar(StrEnum):
    # The order is part of the assignment rule: only append, never reorder or remove.
    POT = "pot"
    WHISK = "whisk"
    ROLLING_PIN = "rolling_pin"
    BREAD = "bread"
    COOKIE = "cookie"
    EGG = "egg"
    MUG = "mug"
    SPOON = "spoon"
    CUPCAKE = "cupcake"
    PAN = "pan"


_ORDER = list(DefaultAvatar)


def assigned_avatar(user_id: uuid.UUID) -> DefaultAvatar:
    """sha256 of the lowercase hyphenated id; first 4 bytes, big-endian, modulo the count."""
    digest = hashlib.sha256(str(user_id).encode()).digest()
    return _ORDER[int.from_bytes(digest[:4], "big") % len(_ORDER)]


def resolve_avatar(user_id: uuid.UUID, chosen: str | None) -> DefaultAvatar:
    if chosen:
        try:
            return DefaultAvatar(chosen)
        except ValueError:
            pass  # a key that was retired: fall back to the assigned one
    return assigned_avatar(user_id)
