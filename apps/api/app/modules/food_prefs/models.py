import uuid
from datetime import datetime

from sqlalchemy import ARRAY, Boolean, CheckConstraint, DateTime, ForeignKey, String, Text
from sqlalchemy.orm import Mapped, mapped_column

from app.db.base import Base, TimestampMixin


class UserFoodPreferences(TimestampMixin, Base):
    """What one person doesn't eat. Private: only they read or change it.

    Kept apart from `users` because it can be health data (allergies), so it can be read,
    exported and deleted on its own. No row = nothing chosen = no filtering or marks.
    """

    __tablename__ = "user_food_preferences"
    __table_args__ = (
        CheckConstraint(
            "diet IN ('omnivore', 'pescatarian', 'vegetarian', 'vegan')", name="diet_values"
        ),
        CheckConstraint("kosher IN ('none', 'kosher', 'kosher_separate')", name="kosher_values"),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"), primary_key=True
    )
    diet: Mapped[str] = mapped_column(String(16), default="omnivore", server_default="omnivore")
    kosher: Mapped[str] = mapped_column(String(16), default="none", server_default="none")
    allergens: Mapped[list[str]] = mapped_column(ARRAY(Text), default=list, server_default="{}")
    hide_unsuitable: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false")
    # When the person answered or skipped the question (sign-up step or the home card).
    asked_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
