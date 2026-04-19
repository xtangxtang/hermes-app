#!/bin/bash
# Start Hermes Knowledge Base API Server
# Usage: ./start_kb_api.sh

# Configuration
export HERMES_API_TOKEN="${HERMES_API_TOKEN:-hermes-secure-token-$(date +%s | md5sum | head -c 16)}"
export HERMES_DIR="${HERMES_DIR:-$HOME/.hermes}"
PORT=8765

echo "=========================================="
echo "  Hermes Knowledge Base API Server"
echo "=========================================="
echo ""
echo "  Hermes Dir: $HERMES_DIR"
echo "  API Token:  $HERMES_API_TOKEN"
echo "  Port:       $PORT"
echo ""
echo "  Save this token for your iOS app!"
echo "=========================================="
echo ""

# Install dependencies if needed
pip install fastapi uvicorn pyyaml 2>/dev/null || uv pip install fastapi uvicorn pyyaml 2>/dev/null

# Start the server
python3 "$HERMES_DIR/kb_api_server.py"
