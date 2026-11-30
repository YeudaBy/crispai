"""Every route must declare exactly one auth marker (see app/core/auth_deps.py)."""

from app.core.auth_deps import is_auth_marker
from app.main import create_app
from tests.conftest import make_settings
from tests.routes import iter_api_routes


def test_every_route_declares_exactly_one_auth_marker() -> None:
    app = create_app(make_settings())
    offenders: list[str] = []
    routes = list(iter_api_routes(app))
    assert len(routes) > 10
    for route in routes:
        markers = [d.call for d in route.dependant.dependencies if is_auth_marker(d.call)]
        if len(markers) != 1:
            offenders.append(f"{sorted(route.methods or ())} {route.path}: {len(markers)} markers")
    assert not offenders, "Routes without exactly one auth marker:\n" + "\n".join(offenders)
