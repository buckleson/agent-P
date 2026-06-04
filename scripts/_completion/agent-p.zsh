#compdef agent-p agent-p-backup agent-p-calendar agent-p-contacts agent-p-cookbook agent-p-docs agent-p-gallery agent-p-mail agent-p-mcp agent-p-memory agent-p-notes agent-p-personal agent-p-preset agent-p-research agent-p-sessions agent-p-signature agent-p-skills agent-p-tasks agent-p-theme agent-p-webhook
# Zsh tab-completion for the agent-p umbrella + sub-CLIs.
#
# Drop in any directory on $fpath, e.g.:
#     fpath=(/path/to/agent-p-ui/scripts/_completion $fpath)
#     autoload -U compinit; compinit
#
# Then `agent-p <tab>` completes subcommands; `agent-p mail <tab>`
# completes mail subcommands; `agent-p-mail <tab>` works the same.

_agent_p_scripts_dir() {
    local self="${(%):-%x}"
    while [[ -L "$self" ]]; do self="$(readlink "$self")"; done
    cd "${self:h}/.." && pwd
}

typeset -gA _agent_p_subs

_agent_p_refresh() {
    _agent_p_subs=()
    local dir="$(_agent_p_scripts_dir)"
    local py="$dir/../venv/bin/python"
    [[ -x "$py" ]] || py="$(command -v python3)"
    local f sub help_out commands
    for f in "$dir"/agent-p-*; do
        [[ -x "$f" ]] || continue
        case "$f" in
            *.bak|*.pyc|*.pre-*) continue ;;
        esac
        sub="${${f:t}#agent-p-}"
        help_out=$("$py" "$f" --help 2>/dev/null) || continue
        commands=$(echo "$help_out" | grep -oE '\{[a-z0-9_,-]+\}' | head -1 \
            | tr -d '{}' | tr ',' ' ')
        _agent_p_subs[$sub]="$commands"
    done
}

_agent_p() {
    [[ ${#_agent_p_subs} -eq 0 ]] && _agent_p_refresh

    local cmd="${words[1]}"

    if [[ "$cmd" == "agent-p" ]]; then
        if (( CURRENT == 2 )); then
            local -a subs=(${(k)_agent_p_subs} help)
            _describe 'subcommand' subs
            return
        fi
        local sub="${words[2]}"
        if [[ "$sub" == "help" ]] && (( CURRENT == 3 )); then
            local -a subs=(${(k)_agent_p_subs})
            _describe 'subcommand' subs
            return
        fi
        if (( CURRENT == 3 )); then
            local -a sc=(${(s/ /)_agent_p_subs[$sub]})
            _describe 'command' sc
            return
        fi
        return
    fi

    # agent-p-foo <tab>
    local sub="${cmd#agent-p-}"
    if (( CURRENT == 2 )); then
        local -a sc=(${(s/ /)_agent_p_subs[$sub]})
        _describe 'command' sc
        return
    fi
}

_agent_p "$@"
