"""
Base handler interface for biglinux sleep manager.
Each handler implements pre_suspend() and post_resume().
"""
import json
import logging
import os
import tempfile
from abc import ABC, abstractmethod
from pathlib import Path

log = logging.getLogger(__name__)


def save_state(path: Path, data: dict) -> None:
    """Store what resume needs, replacing the file whole so it is never half read."""
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, temporary = tempfile.mkstemp(dir=path.parent, prefix=path.name + ".")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as file:
            json.dump(data, file)
        os.replace(temporary, path)
    except BaseException:
        os.unlink(temporary)
        raise


def load_state(path: Path) -> dict | None:
    """What pre_suspend stored, or None when nothing readable is there."""
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeDecodeError, json.JSONDecodeError):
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
