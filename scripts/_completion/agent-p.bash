#!/usr/bin/env bash
# Tab-completion for the `agent-p` umbrella + every `agent-p-*` CLI.
#
# Source from your shell rc:
#     source /path/to/agent-p-ui/scripts/_completion/agent-p.bash
#
# Or wire it once per machine:
#     sudo install -m 644 agent-p.bash /etc/bash_completion.d/agent-p
#
# What it does:
#   - On the first word after `agent-p`, complete with the list of
#     subcommands (`mail`, `calendar`, ...).
#   - On subsequent words, complete with the subcommand's first-token
#     subcommands (`list`, `show`, ...) which we cache by parsing the
#     tool's own --help output. Updates lazily; refresh by running
#     `_agent_p_refresh_cache`.
#   - Same completion works for the individual `agent-p-foo` scripts.

_agent_p_scripts_dir() {
    # Resolve the scripts/ dir from the script that sources us. We assume
    # the user sourced the file directly out of scripts/_completion/.
    local self="${BASH_SOURCE[0]}"
    while [ -L "$self" ]; do self=$(readlink "$self"); done
    cd "$(dirname "$self")/.." && pwd
}

declare -A _AGENT_P_SUBS_CACHE=()

_agent_p_refresh_cache() {
    local dir="$(_agent_p_scripts_dir)"
    _AGENT_P_SUBS_CACHE=()
    # Prefer the project venv's Python so deps (bcrypt, sqlalchemy, ...)
    # resolve. Falls back to system `python3` for container installs.
    local py="$dir/../venv/bin/python"
    [ -x "$py" ] || py="$(command -v python3)"
    local f
    for f in "$dir"/agent-p-*; do
        [ -x "$f" ] || continue
        case "$f" in *.bak|*.pyc|*.pre-*) continue ;; esac
        local name="$(basename "$f")"
        local sub="${name#agent-p-}"
        local help_out
        help_out=$("$py" "$f" --help 2>/dev/null) || continue
        local commands
        commands=$(echo "$help_out" | grep -oE '\{[a-z0-9_,-]+\}' | head -1 \
            | tr -d '{}' | tr ',' ' ')
        _AGENT_P_SUBS_CACHE[$sub]="$commands"
    done
}

_agent_p_complete() {
    [ ${#_AGENT_P_SUBS_CACHE[@]} -eq 0 ] && _agent_p_refresh_cache

    local cur="${COMP_WORDS[COMP_CWORD]}"
    local cmd="${COMP_WORDS[0]}"

    # `agent-p <tab>` → list every subcommand
    if [ "$cmd" = "agent-p" ]; then
        if [ "$COMP_CWORD" -eq 1 ]; then
            local subs="${!_AGENT_P_SUBS_CACHE[@]} help"
            COMPREPLY=($(compgen -W "$subs" -- "$cur"))
            return 0
        fi
        # `agent-p foo <tab>` — complete with foo's own subcommands
        local sub="${COMP_WORDS[1]}"
        # `agent-p help <tab>` lists every subcommand
        if [ "$sub" = "help" ] && [ "$COMP_CWORD" -eq 2 ]; then
            COMPREPLY=($(compgen -W "${!_AGENT_P_SUBS_CACHE[*]}" -- "$cur"))
            return 0
        fi
        if [ "$COMP_CWORD" -eq 2 ]; then
            COMPREPLY=($(compgen -W "${_AGENT_P_SUBS_CACHE[$sub]}" -- "$cur"))
            return 0
        fi
        return 0
    fi

    # Direct `agent-p-foo <tab>` (no umbrella)
    local sub="${cmd#agent-p-}"
    if [ "$COMP_CWORD" -eq 1 ]; then
        COMPREPLY=($(compgen -W "${_AGENT_P_SUBS_CACHE[$sub]}" -- "$cur"))
        return 0
    fi
}

# Register the completion for every agent-p-* script + the umbrella.
complete -F _agent_p_complete agent-p
for f in "$(_agent_p_scripts_dir)"/agent-p-*; do
    [ -x "$f" ] || continue
    case "$f" in *.bak|*.pyc|*.pre-*) continue ;; esac
    complete -F _agent_p_complete "$(basename "$f")"
done
