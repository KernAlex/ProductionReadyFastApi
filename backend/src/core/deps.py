"""
FastAPI dependency injection utilities.
"""

from typing import Generator

from sqlmodel import Session

from .db import engine


def get_db() -> Generator[Session, None, None]:
    """Dependency to get database session."""
    with Session(engine) as session:
        yield session
