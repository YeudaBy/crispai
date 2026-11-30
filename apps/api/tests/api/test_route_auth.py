"""Every route must declare exactly one auth marker (see app/core/auth_deps.py)."""

from fastapi.routing import APIRoute

from app.core.auth_deps import AUTH_MARKERS
from app.main import create_app
from tests.conftest import make_settings


def test_every_route_declares_exactly_one_auth_marker() -> None:
    app = create_app(make_settings())
    offenders: list[str] = []
    for route in app.routes:
        if not isinstance(route, APIRoute):
            continue  # docs / openapi routes
        markers = [d.call for d in route.dependant.dependencies if d.call in AUTH_MARKERS]
        if len(markers) != 1:
            offenders.append(f"{sorted(route.methods or ())} {route.path}: {len(markers)} markers")
    assert not offenders, "Routes without exactly one auth marker:\n" + "\n".join(offenders)
