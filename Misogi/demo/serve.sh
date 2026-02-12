#!/bin/bash
# Serve the Misogi demo locally and show your local IP for phone access.
PORT=${1:-8000}
IP=$(hostname -I 2>/dev/null | awk '{print $1}' || ipconfig getifaddr en0 2>/dev/null || echo "localhost")
echo ""
echo "  🏔️  Misogi is running!"
echo ""
echo "  Local:   http://localhost:$PORT"
echo "  Phone:   http://$IP:$PORT"
echo ""
echo "  Open the Phone URL in Safari, then tap Share → Add to Home Screen"
echo ""
cd "$(dirname "$0")"
python3 -m http.server "$PORT" --bind 0.0.0.0
