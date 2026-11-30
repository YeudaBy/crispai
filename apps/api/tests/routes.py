"""Enumerate every API route, including those in included routers (FastAPI ≥ 0.165 keeps
included routers lazy, so `app.routes` alone is not flat)."""

from collections.abc import Iterator
from typing import Any

from fastapi import FastAPI
from fastapi.routing import APIRoute, iter_route_contexts


def iter_api_routes(app: FastAPI) -> Iterator[Any]:
    for ctx in iter_route_contexts(app.routes):
        if isinstance(ctx.original_route, APIRoute):
            yield ctx
