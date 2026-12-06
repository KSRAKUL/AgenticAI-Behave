#!/usr/bin/env bash
# Behave Kyndryl: set up once (offline, from vendor/wheels) and start the app on http://127.0.0.1:8000
# macOS and Linux. Needs Python 3.12, 3.13 or 3.14. Run:  bash start.sh
set -eu
cd "$(dirname "$0")"

PY=""
for candidate in python3.14 python3.13 python3.12 python3 python; do
  if command -v "$candidate" >/dev/null 2>&1 &&
     "$candidate" -c 'import sys; sys.exit(0 if (3, 12) <= sys.version_info[:2] <= (3, 14) else 1)' 2>/dev/null; then
    PY="$candidate"; break
  fi
done
if [ -z "$PY" ]; then
  echo "Python 3.12, 3.13 or 3.14 is required (all dependencies are bundled for these). Install one from https://www.python.org/downloads/ and run this again."
  exit 1
fi

if [ ! -f .venv/.installed ]; then
  echo "First run: setting up the Python environment with $($PY --version) (about a minute)..."
  rm -rf .venv
  "$PY" -m venv .venv
  if ! .venv/bin/python -m pip install -q --no-index --find-links vendor/wheels -r backend/requirements.txt; then
    echo "A package is not bundled for this Python version; fetching it from the internet..."
    .venv/bin/python -m pip install -q --find-links vendor/wheels -r backend/requirements.txt
  fi
  touch .venv/.installed
fi

[ -f .env ] || cp .env.example .env

URL="http://127.0.0.1:8000"
echo ""
echo "  Behave Kyndryl is starting on $URL"
echo "  Press Ctrl+C to stop."
echo ""
( sleep 4; (open "$URL" || xdg-open "$URL") >/dev/null 2>&1 || true ) &
exec .venv/bin/python -m uvicorn backend.app:app --host 127.0.0.1 --port 8000
