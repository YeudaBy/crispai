import json

from app.main import create_app
from tests.conftest import API_ROOT, make_settings
from tests.routes import iter_api_routes


def test_committed_openapi_matches_app() -> None:
    """Mirror of the CI drift check: run `make gen-clients` if this fails."""
    committed = json.loads((API_ROOT / "openapi.json").read_text())
    assert committed == create_app(make_settings()).openapi()


def test_every_route_has_stable_operation_id_and_summary() -> None:
    app = create_app(make_settings())
    seen: set[str] = set()
    for route in iter_api_routes(app):
        assert route.operation_id, f"{route.path} is missing operation_id"
        assert route.summary, f"{route.path} is missing summary"
        assert route.operation_id not in seen, f"duplicate operation_id {route.operation_id}"
        seen.add(route.operation_id)
