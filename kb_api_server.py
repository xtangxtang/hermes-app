"""
HermesKB API Server (Secure Version)
FastAPI server for browsing the Hermes knowledge base (read-only).

Security design:
- EXPOSED: skills/ and memories/ directories only
- BLOCKED: all other dirs (.env, auth.json, config.yaml, state.db, sessions, cron, etc.)
- NO terminal/command execution endpoint
- File reads restricted to text-based formats (.md, .json, .yaml, .txt, .log)
- Rate limiting on search to prevent DoS
- Path traversal protection
"""

import os
import sys
import time
import json
from pathlib import Path
from typing import Optional

from fastapi import FastAPI, Header, HTTPException, Query, Request
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

# ======================== Configuration ========================

HERMES_DIR = os.environ.get("HERMES_DIR", os.path.expanduser("~/.hermes"))
API_TOKEN = os.environ.get("HERMES_API_TOKEN", "")

if not API_TOKEN:
    print("ERROR: HERMES_API_TOKEN environment variable is not set!")
    print("Set it with: export HERMES_API_TOKEN='your-secure-token'")
    sys.exit(1)

# Only these subdirectories are exposed
ALLOWED_DIRS = {"skills", "memories"}

# Only these file extensions can be read (text-based, non-sensitive)
ALLOWED_EXTENSIONS = {".md", ".txt", ".json", ".yaml", ".yml", ".toml"}

# Deny these specific filenames even if in allowed dirs
DENIED_FILES = {
    ".env", ".env.local",
    "auth.json", "auth.lock",
    "config.yaml",
    "state.db", "state.db-shm", "state.db-wal",
    "processes.json",
    ".hermes_history",
    ".skills_prompt_snapshot.json",
    "models_dev_cache.json",
    "interrupt_debug.log",
    ".update_check",
    "gateway.pid", "gateway_state.json",
    "channel_directory.json",
}

# Rate limiting: max 5 searches per 10 seconds
rate_limit_state = {"count": 0, "window_start": time.time()}
RATE_LIMIT_MAX = 5
RATE_LIMIT_WINDOW = 10

# ======================== App Setup ========================

app = FastAPI(title="HermesKB API", version="2.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)


# ======================== Helpers ========================

def verify_token(x_token: Optional[str] = Header(None)):
    """Verify the API token."""
    if not x_token or x_token != API_TOKEN:
        raise HTTPException(status_code=401, detail="Invalid API token")


def check_rate_limit():
    """Simple in-memory rate limiter."""
    now = time.time()
    if now - rate_limit_state["window_start"] > RATE_LIMIT_WINDOW:
        rate_limit_state["count"] = 0
        rate_limit_state["window_start"] = now
    rate_limit_state["count"] += 1
    if rate_limit_state["count"] > RATE_LIMIT_MAX:
        raise HTTPException(status_code=429, detail="Rate limit exceeded")


def is_allowed_file(rel_path: str, base_dir: str) -> bool:
    """Check if a file is safe to expose."""
    full_path = os.path.normpath(os.path.join(base_dir, rel_path))
    real_base = os.path.realpath(base_dir)
    real_path = os.path.realpath(full_path)

    # Path traversal check
    if not real_path.startswith(real_base):
        return False

    # Must be inside an allowed subdirectory
    rel = os.path.relpath(real_path, real_base)
    top_dir = rel.split(os.sep)[0] if os.sep in rel else ""
    if top_dir not in ALLOWED_DIRS:
        return False

    # Check filename
    fname = os.path.basename(real_path)
    if fname in DENIED_FILES:
        return False

    # Check extension
    ext = os.path.splitext(fname)[1].lower()
    if ext not in ALLOWED_EXTENSIONS:
        return False

    return True


def build_tree(directory: str, base_path: str, depth: int = 0, max_depth: int = 5) -> list:
    """Build a file tree, only including allowed directories and files.
    
    At the root level, only show allowed subdirectories (skills/, memories/).
    Inside those subdirectories, show allowed files recursively.
    """
    if depth > max_depth:
        return []

    is_root = (os.path.normpath(directory) == os.path.normpath(base_path))
    tree = []
    try:
        entries = sorted(os.listdir(directory))
    except (PermissionError, OSError):
        return tree

    for entry in entries:
        if entry.startswith("."):
            continue

        full_path = os.path.join(directory, entry)

        if os.path.isdir(full_path):
            # At root level: only recurse into allowed directories
            if is_root and entry not in ALLOWED_DIRS:
                continue
            rel_path = os.path.relpath(full_path, base_path)
            children = build_tree(full_path, base_path, depth + 1, max_depth)
            tree.append({
                "name": entry,
                "type": "directory",
                "path": rel_path,
                "children": children,
            })
        else:
            # Skip root-level files entirely
            if is_root:
                continue
            # Only include files with allowed extensions
            ext = os.path.splitext(entry)[1].lower()
            if ext not in ALLOWED_EXTENSIONS:
                continue
            if entry in DENIED_FILES:
                continue
            rel_path = os.path.relpath(full_path, base_path)
            tree.append({
                "name": entry,
                "type": "file",
                "path": rel_path,
                "size": os.path.getsize(full_path),
            })

    return tree


# ======================== Models ========================

class SearchRequest(BaseModel):
    query: str
    sub_dir: Optional[str] = None  # "skills" or "memories"


# ======================== Endpoints ========================

@app.get("/api/status")
async def get_status(x_token: Optional[str] = Header(None)):
    """Server status - minimal info, no path leakage."""
    verify_token(x_token)
    return {
        "status": "ok",
        "version": "2.0.0",
        "mode": "read-only",
    }


@app.get("/api/kb/tree")
async def get_kb_tree(x_token: Optional[str] = Header(None)):
    """Get knowledge base file tree (skills + memories only)."""
    verify_token(x_token)
    tree = build_tree(HERMES_DIR, HERMES_DIR)
    return {"tree": tree}


@app.get("/api/kb/file")
async def get_kb_file(path: str = Query(...), x_token: Optional[str] = Header(None)):
    """Get file content (allowed files only, max 200KB)."""
    verify_token(x_token)

    if not is_allowed_file(path, HERMES_DIR):
        raise HTTPException(status_code=403, detail="Access denied: file not in allowed scope")

    full_path = os.path.normpath(os.path.join(HERMES_DIR, path))

    if not os.path.isfile(full_path):
        raise HTTPException(status_code=404, detail="File not found")

    # Size limit: 200KB
    file_size = os.path.getsize(full_path)
    if file_size > 200 * 1024:
        raise HTTPException(status_code=413, detail="File too large (max 200KB)")

    try:
        with open(full_path, "r", encoding="utf-8") as f:
            content = f.read()
        return {"path": path, "content": content, "size": len(content)}
    except UnicodeDecodeError:
        raise HTTPException(status_code=400, detail="Cannot read binary file")
    except PermissionError:
        raise HTTPException(status_code=403, detail="Permission denied")


@app.post("/api/kb/search")
async def search_files(req: SearchRequest, x_token: Optional[str] = Header(None)):
    """Search files in allowed directories only."""
    verify_token(x_token)
    check_rate_limit()

    # Determine search scope
    if req.sub_dir and req.sub_dir in ALLOWED_DIRS:
        search_dir = os.path.join(HERMES_DIR, req.sub_dir)
    else:
        search_dir = HERMES_DIR

    if not os.path.isdir(search_dir):
        return {"query": req.query, "results": [], "count": 0}

    results = []
    query_lower = req.query.lower()
    max_results = 50

    for root, dirs, files in os.walk(search_dir):
        # Only walk into allowed directories
        dirs[:] = [d for d in dirs if d in ALLOWED_DIRS and not d.startswith(".")]

        if len(results) >= max_results:
            break

        for fname in files:
            if len(results) >= max_results:
                break
            if query_lower not in fname.lower():
                continue
            full_path = os.path.join(root, fname)
            rel_path = os.path.relpath(full_path, HERMES_DIR)
            if is_allowed_file(rel_path, HERMES_DIR):
                results.append({
                    "name": fname,
                    "path": rel_path,
                    "size": os.path.getsize(full_path),
                })

    return {"query": req.query, "results": results, "count": len(results)}


# ======================== Start ========================

if __name__ == "__main__":
    import uvicorn

    port = int(os.environ.get("PORT", 8765))
    print(f"Starting HermesKB API v2.0.0 (secure, read-only) on 0.0.0.0:{port}")
    print(f"Exposed directories: {', '.join(sorted(ALLOWED_DIRS))}")
    print(f"API Token: {API_TOKEN[:8]}...{API_TOKEN[-4:] if len(API_TOKEN) > 12 else '****'}")
    uvicorn.run(app, host="0.0.0.0", port=port)
