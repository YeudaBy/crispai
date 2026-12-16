"""Imports every ORM model so `Base.metadata` is complete (used by Alembic and tests).

Add each new module's `models` import here.
"""

from app.db.base import Base
from app.modules.auth import models as auth_models
from app.modules.food_prefs import models as food_prefs_models
from app.modules.jobs import models as jobs_models
from app.modules.media import models as media_models
from app.modules.moderation import models as moderation_models
from app.modules.notifications import models as notifications_models
from app.modules.recipes import models as recipes_models
from app.modules.shopping import models as shopping_models
from app.modules.social import models as social_models
from app.modules.taxonomy import models as taxonomy_models
from app.modules.users import models as users_models

__all__ = [
    "Base",
    "auth_models",
    "food_prefs_models",
    "jobs_models",
    "media_models",
    "moderation_models",
    "notifications_models",
    "recipes_models",
    "shopping_models",
    "social_models",
    "taxonomy_models",
    "users_models",
]
