"""Imports every ORM model so `Base.metadata` is complete (used by Alembic).

Add each new module's `models` import here.
"""

from app.db.base import Base

__all__ = ["Base"]
