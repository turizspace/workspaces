import os
import json
import fcntl
from typing import Dict, Any, Optional
from pathlib import Path

class StateService:
    def __init__(self, state_dir: str = "/var/lib/workspace-state"):
        self.state_dir = Path(state_dir)
        self.state_dir.mkdir(parents=True, exist_ok=True)
        self.state_file = self.state_dir / "pool_state.json"
        self.lock_file = self.state_dir / "pool_state.lock"

    def _acquire_lock(self):
        """Acquire a file lock for thread safety"""
        self.lock_fd = open(self.lock_file, 'w')
        fcntl.flock(self.lock_fd, fcntl.LOCK_EX)

    def _release_lock(self):
        """Release the file lock"""
        fcntl.flock(self.lock_fd, fcntl.LOCK_UN)
        self.lock_fd.close()

    def save_state(self, state: Dict[str, Any]) -> None:
        """Save state to persistent storage"""
        try:
            self._acquire_lock()
            with open(self.state_file, 'w') as f:
                json.dump(state, f, indent=2)
        finally:
            self._release_lock()

    def load_state(self) -> Optional[Dict[str, Any]]:
        """Load state from persistent storage"""
        try:
            self._acquire_lock()
            if not self.state_file.exists():
                return None
            with open(self.state_file, 'r') as f:
                return json.load(f)
        except (json.JSONDecodeError, FileNotFoundError):
            return None
        finally:
            self._release_lock()

    def update_pool_state(self, pool_name: str, pool_state: Dict[str, Any]) -> None:
        """Update state for a specific pool"""
        try:
            self._acquire_lock()
            current_state = self.load_state() or {}
            current_state[pool_name] = pool_state
            self.save_state(current_state)
        finally:
            self._release_lock()

    def get_pool_state(self, pool_name: str) -> Optional[Dict[str, Any]]:
        """Get state for a specific pool"""
        state = self.load_state()
        return state.get(pool_name) if state else None

    def delete_pool_state(self, pool_name: str) -> None:
        """Delete state for a specific pool"""
        try:
            self._acquire_lock()
            current_state = self.load_state()
            if current_state and pool_name in current_state:
                del current_state[pool_name]
                self.save_state(current_state)
        finally:
            self._release_lock()
