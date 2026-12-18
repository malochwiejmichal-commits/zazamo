#!/bin/bash
# Uruchomienie ZaZaMo: ./start.sh  (potem http://localhost:8000)
# Asystent AI: ustaw klucz przed startem:  export ANTHROPIC_API_KEY=...
cd "$(dirname "$0")"
[ -d .venv ] || python3 -m venv .venv
.venv/bin/pip install -q -r requirements.txt
[ -f data/zazamo.db ] || { .venv/bin/python -m app.cli ingest; .venv/bin/python -m app.cli create-admin admin@zazamo.local Administrator; }
exec .venv/bin/uvicorn app.server:app --host 0.0.0.0 --port "${PORT:-8000}"
