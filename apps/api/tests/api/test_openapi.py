import json

from fastapi.routing import APIRoute

from app.main import create_app
from tests.conftest import API_ROOT, make_settings


def test_committed_openapi_matches_app() -> None:
    """Mirror of the CI drift check: run `make gen-clients` if this fails."""
    committed = json.loads((API_ROOT / "openapi.json").read_text())
    assert committed == create_app(make_settings()).openapi()


def test_every_route_has_stable_operation_id_and_summary() -> None:
    app = create_app(make_settings())
    for route in app.routes:
        if isinstance(route, APIRoute):
            assert route.operation_id, f"{route.path} is missing operation_id"
            assert route.summary, f"{route.path} is missing summary"
