"""
Item database models.

This is a simple CRUD example to demonstrate the full-stack pattern.
Replace this with your own feature modules.
"""

from datetime import datetime
from typing import Optional

from sqlmodel import Field, SQLModel


class ItemBase(SQLModel):
    """Base model for Item with shared fields."""

    name: str = Field(max_length=255, index=True)
    description: Optional[str] = None
    is_active: bool = Field(default=True)


class Item(ItemBase, table=True):
    """Database model for Item."""

    id: Optional[int] = Field(default=None, primary_key=True)
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
