"""
Item business logic service.
"""

from datetime import datetime
from typing import List, Optional

from sqlmodel import Session, select

from .models import Item
from .schemas import ItemCreate, ItemUpdate


class ItemService:
    """Service for item operations."""

    @staticmethod
    def create_item(db: Session, item_data: ItemCreate) -> Item:
        """Create a new item."""
        item = Item(**item_data.model_dump())
        db.add(item)
        db.commit()
        db.refresh(item)
        return item

    @staticmethod
    def get_item(db: Session, item_id: int) -> Optional[Item]:
        """Get item by ID."""
        return db.get(Item, item_id)

    @staticmethod
    def get_items(
        db: Session,
        skip: int = 0,
        limit: int = 100,
        is_active: Optional[bool] = None,
    ) -> List[Item]:
        """Get list of items with optional filtering."""
        query = select(Item)
        if is_active is not None:
            query = query.where(Item.is_active == is_active)
        query = query.offset(skip).limit(limit)
        return list(db.exec(query).all())

    @staticmethod
    def update_item(
        db: Session, item_id: int, item_data: ItemUpdate
    ) -> Optional[Item]:
        """Update an item."""
        item = db.get(Item, item_id)
        if not item:
            return None

        update_data = item_data.model_dump(exclude_unset=True)
        for key, value in update_data.items():
            setattr(item, key, value)

        item.updated_at = datetime.utcnow()
        db.add(item)
        db.commit()
        db.refresh(item)
        return item

    @staticmethod
    def delete_item(db: Session, item_id: int) -> bool:
        """Delete an item."""
        item = db.get(Item, item_id)
        if not item:
            return False
        db.delete(item)
        db.commit()
        return True
