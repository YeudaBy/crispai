"""Shopping list: ingredients a user still needs to buy."""

import uuid
from datetime import datetime

from sqlalchemy import Boolean, CheckConstraint, DateTime, ForeignKey, Index, Text, func
from sqlalchemy.orm import Mapped, mapped_column

from app.core.clock import now
from app.db.base import Base, UUIDPrimaryKeyMixin


class ShoppingItem(UUIDPrimaryKeyMixin, Base):
    __tablename__ = "shopping_items"
    __table_args__ = (
        CheckConstraint("char_length(text) BETWEEN 1 AND 300", name="text_length"),
        Index(None, "user_id", "created_at"),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"))
    text: Mapped[str] = mapped_column(Text)
    recipe_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("recipes.id", ondelete="SET NULL")
    )
    recipe_title: Mapped[str | None] = mapped_column(Text)
    checked: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false")
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), default=now
    )
