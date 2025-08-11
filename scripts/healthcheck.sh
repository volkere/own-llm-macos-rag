
#!/usr/bin/env bash
set -euo pipefail

OPENWEBUI_PORT="${1:-3000}"
QDRANT_PORT="${2:-6333}"

echo "== Open WebUI =="
curl -s -o /dev/null -w "%{http_code}\n" "http://localhost:${OPENWEBUI_PORT}/api/health" || true

echo "== Qdrant =="
curl -s -o /dev/null -w "%{http_code}\n" "http://localhost:${QDRANT_PORT}/readyz" || true

echo "== Docker PS =="
docker compose ps || true
