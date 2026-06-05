# agent-P Setup Guide

This file keeps the detailed install, configuration, developer, and deployment notes for agent-P.

For a shorter product overview, read [README.md](README.md).

## Requirements

Minimum:

- Python 3.11 or newer
- Git
- A browser

Recommended:

- Docker and Docker Compose for container installs
- Git for Windows on Windows
- `tmux` on Linux for Cookbook background model downloads and serving
- Ollama, llama.cpp, vLLM, LM Studio, or another model endpoint

## Install On Windows

### One-command launcher

```powershell
git clone https://github.com/buckleson/agent-p.git
cd agent-p
powershell -ExecutionPolicy Bypass -File .\launch-windows.ps1
```

Open:

```text
http://127.0.0.1:7000
```

The launcher creates a virtual environment, installs dependencies, runs setup, and starts the app. It is safe to run again if setup was interrupted.

### Manual Windows install

```powershell
git clone https://github.com/buckleson/agent-p.git
cd agent-p
py -3.11 -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
python setup.py
python -m uvicorn app:app --host 127.0.0.1 --port 7000
```

If Python 3.11 is not available, check installed versions:

```powershell
py -0p
```

Then create the environment with another 3.11+ version:

```powershell
py -3.12 -m venv venv
```

For local models on Windows, Ollama is usually the easiest path. For vLLM or SGLang GPU serving, use Linux or WSL2.

## Install On Linux

```bash
git clone https://github.com/buckleson/agent-p.git
cd agent-p
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python setup.py
python -m uvicorn app:app --host 127.0.0.1 --port 7000
```

Open:

```text
http://127.0.0.1:7000
```

Install `tmux` if you want full Cookbook background downloads and model serving.

## Install On macOS

```bash
git clone https://github.com/buckleson/agent-p.git
cd agent-p
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python setup.py
python -m uvicorn app:app --host 127.0.0.1 --port 7000
```

Open:

```text
http://127.0.0.1:7000
```

### Apple Silicon helper

Docker on macOS does not use the Metal GPU. For a native Apple Silicon path:

```bash
git clone https://github.com/buckleson/agent-p.git
cd agent-p
./start-macos.sh
```

Open:

```text
http://127.0.0.1:7860
```

To expose it on a trusted LAN or VPN:

```bash
APP_BIND=0.0.0.0 ./start-macos.sh
```

Keep authentication enabled before binding outside localhost.

## Install With Docker

```bash
git clone https://github.com/buckleson/agent-p.git
cd agent-p
cp .env.example .env
docker compose up -d --build
```

Open:

```text
http://127.0.0.1:7000
```

To include optional packages such as PDF viewing and Office document extraction:

```bash
docker compose build --build-arg INSTALL_OPTIONAL=true
docker compose up -d
```

Check logs:

```bash
docker compose logs -f
```

Stop the app:

```bash
docker compose down
```

If the app service name differs, inspect services:

```bash
docker compose ps
```

## First Login

After a fresh install, open the app and create the first admin account.

If the app prints a temporary password in the terminal or Docker logs, use it for the first login and then change it from Settings.

Docker logs:

```bash
docker compose logs -f
```

## Add A Model Provider

agent-P supports local and hosted model providers.

Common options:

- Ollama
- llama.cpp
- vLLM
- LM Studio
- OpenRouter
- OpenAI
- GitHub Copilot compatible setup
- Any OpenAI-compatible API

### Ollama example

Install Ollama, pull a model, and start the server:

```bash
ollama pull llama3.1
ollama serve
```

In agent-P:

```text
Settings -> Providers -> Add OpenAI-compatible provider
Base URL: http://127.0.0.1:11434/v1
API Key: ollama
```

### OpenAI-compatible API example

```text
Base URL: https://your-provider.example.com/v1
API Key: your_api_key
```

Most model setup can be done inside Settings or `/setup`.

## Environment Variables

Most users do not need to edit `.env` immediately. Use it for deployment-level defaults.

```env
APP_BIND=127.0.0.1
APP_PORT=7000
AUTH_ENABLED=true
LOCALHOST_BYPASS=false
SECURE_COOKIES=false
DATABASE_URL=sqlite:///./data/app.db

LLM_HOST=localhost
LLM_HOSTS=
OPENAI_API_KEY=

SEARXNG_INSTANCE=http://localhost:8080
SEARXNG_SECRET=

CHROMADB_HOST=localhost
CHROMADB_PORT=8100
EMBEDDING_URL=
```

| Variable | Default | Meaning |
| --- | --- | --- |
| `APP_BIND` | `127.0.0.1` | Network address for the web UI. Use localhost unless you need LAN or proxy access. |
| `APP_PORT` | `7000` | Web UI port. |
| `AUTH_ENABLED` | `true` | Enables login. Keep this on for real use. |
| `LOCALHOST_BYPASS` | `false` | Development-only auth bypass. Keep false for shared deployments. |
| `SECURE_COOKIES` | `false` | Set true when serving through HTTPS. |
| `DATABASE_URL` | `sqlite:///./data/app.db` | App database path or connection string. |
| `LLM_HOST` | `localhost` | Default model server host. |
| `LLM_HOSTS` | empty | Comma-separated discovery hosts. |
| `OPENAI_API_KEY` | empty | Optional pre-seeded OpenAI key. Settings UI is usually better. |
| `SEARXNG_INSTANCE` | `http://localhost:8080` | Search service URL. |
| `CHROMADB_HOST` | `localhost` | ChromaDB host for vector memory. |
| `CHROMADB_PORT` | `8100` | ChromaDB port for local runs. |
| `EMBEDDING_URL` | empty | Optional OpenAI-compatible embeddings endpoint. |

## Optional Dependencies

`requirements-optional.txt` includes extras that are not installed by default.

| Package | Unlocks |
| --- | --- |
| `faster-whisper` | Local speech-to-text. |
| `kokoro` + `soundfile` | Local Kokoro text-to-speech for spoken replies. |
| `duckduckgo-search` | DuckDuckGo search provider support. |
| `PyMuPDF` | PDF page rendering and form support. Note: AGPL-3.0. |
| `markitdown` | Office, spreadsheet, presentation, EPUB, and document extraction. |

Install optional packages:

```bash
pip install -r requirements-optional.txt
```

## Built-In MCP Servers

agent-P can auto-register built-in MCP servers at startup.

Some MCP tools use `npx`. Those servers only start when the package is already installed or cached locally, so a fresh install does not hang during a large download.

Enable the browser MCP server:

```bash
npx -y @playwright/mcp@latest --version
```

Restart agent-P after that command.

## Data Location

User data lives in `data/`, which is ignored by Git.

Typical files and folders:

```text
data/app.db
data/memory.json
data/presets.json
data/settings.json
data/uploads/
data/personal_docs/
data/chroma/
```

Reset the app like a fresh install:

```bash
mv data data.backup
mkdir data
```

PowerShell:

```powershell
Rename-Item data data.backup
New-Item -ItemType Directory data
```

Restart the app after resetting data.

## Security Checklist

agent-P can use powerful tools: shell access, files, model downloads, web research, email, calendar, memory, API tokens, webhooks, and local services.

Treat it like an admin console.

Before exposing it to anyone else:

- Keep `AUTH_ENABLED=true`.
- Keep `LOCALHOST_BYPASS=false`.
- Use `SECURE_COOKIES=true` when serving through HTTPS.
- Keep `.env`, `data/`, `logs/`, uploads, databases, backups, and API keys out of Git.
- Keep raw service ports private, including ChromaDB, SearXNG, ntfy, Ollama, vLLM, llama.cpp, and databases.
- Expose only the authenticated web app through a trusted reverse proxy, VPN, or private access layer.
- Review users and privileges before sharing the deployment.
- Rotate any token that was pasted into a demo, screenshot, chat, or log.

Do not expose agent-P directly to the public internet without HTTPS and a trusted access layer.

## LAN, VPN, And HTTPS

For local personal use:

```bash
python -m uvicorn app:app --host 127.0.0.1 --port 7000
```

For a trusted LAN, VPN, or reverse proxy:

```bash
python -m uvicorn app:app --host 0.0.0.0 --port 7000
```

For local HTTPS with `mkcert`:

```bash
mkcert -install
mkcert -cert-file cert.pem -key-file key.pem 192.168.1.100 your-tailnet-name.ts.net
python -m uvicorn app:app --host 0.0.0.0 --port 7000 --ssl-certfile=cert.pem --ssl-keyfile=key.pem
```

Common internal ports:

| Port | Service |
| --- | --- |
| `7000` | agent-P web app |
| `8080` | SearXNG |
| `8091` | ntfy |
| `8100` | ChromaDB host port |
| `11434` | Ollama |
| `8000-8020` | Common local model APIs |

## Troubleshooting

### Port 7000 is already in use

Use another port:

```bash
python -m uvicorn app:app --host 127.0.0.1 --port 7001
```

Or set:

```env
APP_PORT=7001
```

### Python is too old

Use Python 3.11 or newer:

```bash
python3 --version
```

PowerShell:

```powershell
py -0p
py -3.11 -m venv venv
```

### ChromaDB is broken after install

If `chromadb-client` is installed together with the full `chromadb` package, memory can fail.

Fix:

```bash
pip uninstall chromadb-client -y
pip install --force-reinstall chromadb
```

### Docker container starts but UI does not open

```bash
docker compose ps
docker compose logs -f
```

If the port is taken, change `APP_PORT` in `.env`, then recreate:

```bash
docker compose down
docker compose up -d --build
```

### Cookbook model serving is slow

The app UI is light. Local model serving is the heavy part.

Speed depends on model size, quantization, CPU, GPU, VRAM, runtime, and driver setup. Small machines can still use API models or remote model servers.

## Project Structure

```text
app.py              FastAPI application entry point
core/               auth, database, middleware, constants
routes/             HTTP route modules
services/           app services for docs, memory, search, hardware fit
src/                model calls, agents, tools, search, research, memory
static/             web UI assets
docs/               landing page and previews
scripts/            helper scripts and diagnostics
mcp_servers/        built-in MCP servers
data/               runtime user data, ignored by Git
```

## Development

Create an environment:

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

Run setup:

```bash
python setup.py
```

Start the app:

```bash
python -m uvicorn app:app --host 127.0.0.1 --port 7000
```

Run tests:

```bash
pytest
```

Check Git status before committing:

```bash
git status --short
```

## Contributing

Good first areas:

- fresh install testing
- provider setup bugs
- mobile UI polish
- editor and document workflows
- docs
- small focused refactors
- model setup notes

See `CONTRIBUTING.md` and `ROADMAP.md` when available.
