
#!/usr/bin/env bash
set -euo pipefail

echo ">>> Installiere/Starte Ollama (macOS)"
if ! command -v ollama >/dev/null 2>&1; then
  echo "Homebrew wird benötigt. Falls nicht vorhanden: https://brew.sh"
  brew install ollama
fi

# Serve starten, falls nicht schon als Dienst
if ! curl -s http://localhost:11434/api/tags >/dev/null 2>&1; then
  (ollama serve >/tmp/ollama.log 2>&1 &) && sleep 2
fi

echo ">>> Modelle ziehen (kann dauern)"
ollama pull llama3.1:8b-instruct-q4_K_M || true
ollama pull bge-m3 || true

echo ">>> Fertig. Starte nun Docker-Stack: docker compose up -d"
