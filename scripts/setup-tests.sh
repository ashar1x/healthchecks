#!/usr/bin/env bash
# Install the test-only dependencies used by our own suites and scripts.
# Run after scripts/setup.sh on a fresh clone.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ -x .venv/Scripts/python.exe ]; then
    PY=.venv/Scripts/python.exe
else
    PY=.venv/bin/python
fi

"$PY" -m pip install --upgrade pip
"$PY" -m pip install pytest pytest-django pytest-json-report coverage mutmut pip-audit time-machine
npm install

echo "test dependencies installed: $("$PY" -m pytest --version), mutmut $("$PY" -m mutmut --version 2>/dev/null | head -1)"
