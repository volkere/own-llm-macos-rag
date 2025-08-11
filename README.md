
# own-llm-macos-rag

Lokale, cloudunabhängige LLM-Umgebung für **macOS (Apple Silicon/M1-M4)** mit **RAG**.  
Stack: **Ollama (nativ)** + **Open WebUI (Docker)** + **Qdrant (Docker)**.

> Ziel: Eine private, offline-fähige Chat-/RAG-Umgebung, die deine eigenen Dokumente durchsucht und zitiert – ohne Cloud.

---

## Schnellstart (TL;DR)

```bash
# 1) Repo klonen
git clone <DEIN-REPO>.git
cd own-llm-macos-rag

# 2) Ollama auf macOS installieren + Modelle ziehen
brew install ollama || true
ollama serve &   # falls nicht als Dienst
ollama pull llama3.1:8b-instruct-q4_K_M
ollama pull bge-m3

# 3) .env anlegen
cp .env.example .env

# 4) Docker-Stack starten (Open WebUI + Qdrant)
docker compose up -d

# 5) Browser öffnen
open http://localhost:3000
```

---

## Komponenten

- **Ollama** (nativ auf dem Mac): Lädt/servt LLMs & Embeddings (nutzt Apple Metal).
- **Open WebUI**: Chat-Frontend mit integriertem RAG-Flow.
- **Qdrant**: Vektor-Datenbank zum Ablegen der Dokument-Embeddings.

**Warum nativ + Docker gemischt?**  
Ollama läuft nativ am schnellsten (Metal). UI & DB sind schön kapselbar in Docker.

---

## Voraussetzungen

- macOS 12+ auf Apple Silicon (M1/M2/M3/M4)
- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- Homebrew (für `brew install ollama`), alternativ Ollama-PKG von deren Website

---

## Installation im Detail

### 1) Ollama + Modelle
```bash
brew install ollama
ollama serve &
# Chat-Modell (DE/EN okay, kompakt)
ollama pull llama3.1:8b-instruct-q4_K_M
# Embedding-Modell (multilingual, gut für RAG)
ollama pull bge-m3
```
> Check: `curl http://localhost:11434/api/tags` sollte JSON mit deinen Modellen liefern.

### 2) Environment
```bash
cp .env.example .env
# Falls Ports / Modelle etc. anpassen willst, mach das hier.
```

### 3) Stack hochfahren
```bash
docker compose up -d
docker compose ps
```
- **Open WebUI**: http://localhost:3000  
- **Qdrant**: http://localhost:6333 (REST/UI)

### 4) Open WebUI einrichten
Im Browser (Open WebUI):
- **Settings → Models**: `llama3.1:8b-instruct-q4_K_M` auswählen (oder anderes Ollama-Modell).
- **Settings → Embeddings**: `bge-m3`.
- **Settings → Vector DB**: `Qdrant` mit URL `http://qdrant:6333` (bereits per Env vorkonfiguriert).
- **Knowledge**: Ordner/Dateien hinzufügen (z. B. `./knowledge`), indexieren und losfragen.

---

## Dateien & Struktur

```
own-llm-macos-rag/
├─ docker-compose.yml
├─ .env.example        # Vorlage für Ports/Modelle
├─ scripts/
│  ├─ setup_ollama_mac.sh
│  └─ healthcheck.sh
├─ knowledge/.gitkeep  # dein Dokumentenordner
├─ .gitignore
├─ LICENSE
└─ README.md
```

---

## Healthchecks & Troubleshooting

**Basis-Checks**
```bash
# WebUI erreichbar?
curl -v http://localhost:3000/api/health

# Läuft Qdrant?
curl -s http://localhost:6333/readyz

# Siehst du die Container?
docker compose ps
docker logs -f openwebui
docker logs -f qdrant
```

**Typische Stolpersteine (macOS):**
- **Container beendet mit Strg+C**: immer mit `-d` (detached) laufen lassen oder via Compose.
- **Firefox „Lokales Netzwerk“**: Systemeinstellungen → Datenschutz & Sicherheit → „Lokales Netzwerk“ → Firefox erlauben (oder Safari/Chrome testen).
- **Port-Kollision**: `lsof -i :3000`/`:8080` prüfen; Ports in `.env` anpassen.
- **Ollama nicht erreichbar**: `ollama serve` muss laufen. Test: `curl http://localhost:11434/api/tags`.
- **Volumes/Schreibrechte**: Wenn das WebUI-Data-Volume nicht beschreibbar ist, ohne Volume testen -> Ursache eingrenzen.

**Reset**
```bash
docker compose down
docker compose up -d --pull=always
```

---

## Anpassungen

- **Modelle wechseln**: In `.env` `OWUI_DEFAULT_MODEL`/`OWUI_EMBEDDING_MODEL` ändern und in Open WebUI bestätigen.
- **Mehr Leistung**: Größere Modelle (z. B. 12/70B quantisiert) sind möglich, aber brauchen mehr RAM/VRAM → auf M‑Macs ggfs. langsam.
- **Reverse-Proxy & Auth**: Caddy/Traefik vor `openwebui`, falls du den Dienst im LAN teilen willst.

---

## Lizenz
MIT – siehe `LICENSE`.
