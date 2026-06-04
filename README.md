# agent-P



agent-P is a self-hosted AI workspace for people who want their assistant, models, tools, memory, files, and research workflow under their own control.

It gives you a ChatGPT-like workspace with a local-first mindset: run it on your own machine or server, connect your own model endpoints, keep your own data, and decide which integrations are allowed.

## What It Is For

agent-P is for:

- chatting with local models, hosted APIs, and OpenAI-compatible providers
- running tool-using agents with files, shell, web, memory, skills, and MCP
- comparing model outputs side by side
- doing deep research runs that gather and synthesize sources
- writing and editing documents with AI help
- managing notes, tasks, email, calendar, memory, and reusable skills
- testing local model workflows through Cookbook recommendations and serving tools

It is built as a practical AI desk, not just a chat box.

## How It Is Different

Most AI tools make you work inside someone else's platform. agent-P is designed to be owned, configured, and deployed by you.

| Difference | What it means |
| --- | --- |
| Local-first | Run it privately on your machine, server, LAN, or VPN. |
| Model-flexible | Use Ollama, llama.cpp, vLLM, LM Studio, OpenRouter, OpenAI, or other compatible APIs. |
| Tool-ready | Give the assistant access to tools such as files, shell, web, memory, MCP, email, and calendar. |
| Workflow-based | Use chat, agents, compare, research, notes, documents, tasks, and model setup in one place. |
| Deployable | Use it for personal work, labs, studios, teams, internal tools, and custom AI operations. |

## Basic Setup

For full platform-specific setup, troubleshooting, environment variables, optional dependencies, and developer notes, read [setup.md](setup.md).

### Windows

```powershell
git clone https://github.com/buckleson/agent-p.git
cd agent-p
powershell -ExecutionPolicy Bypass -File .\launch-windows.ps1
```

Open:

```text
http://127.0.0.1:7000
```

### Linux Or macOS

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

### Docker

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

## First Use

On first launch, create the first admin account from the login page. After login, open Settings to add model providers, search services, email accounts, calendar connections, memory options, themes, and app preferences.

Keep `AUTH_ENABLED=true` for any shared or network-accessible deployment.

## Company

agent-P is maintained as part of the Buckleson / Pavii ecosystem of open-source and custom AI tooling.

We build practical AI systems for private workflows, self-hosted deployments, internal tools, automations, and integration-heavy environments.

## Links

- Reach us out for custom integration and deployment: [pavii.tech](https://pavii.tech)
- Check out our other open-source applications: [github.com/buckleson](https://github.com/buckleson)

## License

MIT. See [LICENSE](LICENSE).
