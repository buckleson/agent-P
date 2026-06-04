# agent-P Claude Code Integration

This directory contains the Claude Code skill bundle for agent-P.

## User Flow

1. Open agent-P Settings > Integrations.
2. Add a Claude Agent.
3. Copy the full setup commands shown after the generated token.
4. Toggle the tools Claude is allowed to use.
5. Configure the terminal Claude Code session:

```bash
export AGENT_P_URL=http://your-agent-p-host:7000
export AGENT_P_API_TOKEN=ody_generated_token
mkdir -p ~/.claude
curl -fsSL -H "Authorization: Bearer $AGENT_P_API_TOKEN" "$AGENT_P_URL/api/claude/plugin.zip" -o /tmp/agent-p-claude-skill.zip
python3 -m zipfile -e /tmp/agent-p-claude-skill.zip ~/.claude/
```

Claude Code auto-loads anything under `~/.claude/skills/`, so the `agent-p` skill is
available in any session that has `AGENT_P_URL` and `AGENT_P_API_TOKEN` in its
environment.

## What's in the bundle

- `skills/agent-p/SKILL.md` — the skill definition Claude Code reads.
- `skills/agent-p/scripts/agent_p_api.py` — small helper that calls the scoped
  `/api/codex/*` endpoints (these are the canonical scope-gated agent API; the
  `codex` path is historic and shared by all agent integrations).

## Scope enforcement

The token is scope-gated. Every tool surface is checked server-side in agent-P,
so even if Claude tries to call a forbidden endpoint, it gets `403` until the
user enables the matching toggle in Settings > Integrations > Claude Agent.
