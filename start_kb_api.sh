#!/bin/bash
# Start HermesKB API Server v2.0.0 (Secure, Read-Only)
# Usage: ./start_kb_api.sh

# Configuration - generate token if not set
export HERMES_API_TOKEN="${HERMES_API_TOKEN:-$(date +%s | md5sum | head -c 16)}"
export HERMES_DIR="${HERMES_DIR:-$HOME/.hermes}"
PORT=8765

echo "=========================================="
echo "  HermesKB API v2.0.0 (Secure, Read-Only)"
echo "=========================================="
echo ""
echo "  Exposed: skills/ + memories/ only"
echo "  API Token:  $HERMES_API_TOKEN"
echo "  Port:       $PORT"
echo ""
echo "  BLOCKED: .env, auth, config, state.db,"
echo "           sessions, cron, terminal access"
echo "=========================================="
echo ""

# Install dependencies if needed
pip install fastapi uvicorn 2>/dev/null || uv pip install fastapi uvicorn 2>/dev/null

# Start the server
python3 "$HERMES_DIR/kb_api_server.py"
