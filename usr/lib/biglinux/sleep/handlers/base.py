"""
Base handler interface for biglinux sleep manager.
Each handler implements pre_suspend() and post_resume().
"""
import json
import logging
import os
from abc import ABC, abstractmethod
from pathlib import Path

log = logging.getLogger(__name__)


def save_state(path: Path, data: dict) -> None:
    """Store what resume needs, replacing the file whole so it is never half read."""
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_name(path.name + ".tmp")
    temporary.write_text(json.dumps(data))
    os.replace(temporary, path)


def load_state(path: Path) -> dict | None:
    """What pre_suspend stored, or None when nothing readable is there."""
    try:
        data = json.loads(path.read_text())
    except (OSError, json.JSONDecodeError):
        return None
    return data if isinstance(data, dict) else None


class SleepHandler(ABC):
    """Abstract base class for sleep/resume handlers."""

    name: str = "base"
    enabled: bool = True

    @abstractmethod
    def pre_suspend(self, sleep_type: str) -> None:
        """Called before system enters sleep. Must be fast and non-blocking."""

    @abstractmethod
    def post_resume(self, sleep_type: str) -> None:
        """Called after system resumes. May do async work via subprocess."""

    def is_available(self) -> bool:
        """Return True if this handler should run on this system."""
        return True
