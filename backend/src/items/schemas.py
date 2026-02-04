"""
Item API schemas (request/response models).
"""

from datetime import datetime
from typing import Optional

from pydantic import BaseModel


class ItemCreate(BaseModel):
    """Schema for creating a new item."""

    name: str
    description: Optional[str] = None


class ItemUpdate(BaseModel):
    """Schema for updating an item."""

    name: Optional[str] = None
    description: Optional[str] = None
    is_active: Optional[bool] = None


class ItemResponse(BaseModel):
    """Schema for item responses."""

    id: int
    name: str
    description: Optional[str]
    is_active: bool
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True
