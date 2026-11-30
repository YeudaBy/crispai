"""Route-level auth markers.

Every route must declare exactly one of these (enforced by `tests/api/test_route_auth.py`).
Only `public` exists in the scaffold; `optional_user`, `current_user`, `verified_user` and
`require_staff(...)` are added with the auth module (PLAN step 1.2).
"""

from fastapi import Depends


async def _public() -> None:
    """Marker: the route is intentionally reachable without authentication."""


public = Depends(_public)

AUTH_MARKERS = frozenset({_public})
