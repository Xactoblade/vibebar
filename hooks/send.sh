#!/bin/sh
# VibeBar hook: sends the hook's JSON (stdin) to the bar and prints the bar's answer.
#   sh send.sh <max seconds>     (run as a shell-form hook: through sh on macOS and Linux, Git Bash on Windows)
# The bar's address, token and computer name come from the plugin's settings, which Claude Code exports to hooks as
# CLAUDE_PLUGIN_OPTION_HOST, _TOKEN and _COMPUTER. Reading them from the environment (not the command line) keeps a
# computer name with spaces or quotes from breaking the command. The old form, send.sh <host> <token> <computer>
# <max>, still works.
#   sh send.sh <max seconds> codex   (Codex: it has no plugin settings form, so the three settings come from the file
#   ~/.vibebar, lines host=, token=, computer=, or from VIBEBAR_HOST, VIBEBAR_TOKEN and VIBEBAR_COMPUTER)
# Always exits 0, so a bar that is off, asleep or on another network never shows up as "hook failed". When the bar
# can't be reached it prints nothing: for PermissionRequest that means no decision, so Claude Code asks as usual.
# After a failed send the bar is skipped for 60 s (a marker file per address), so a dead bar costs nothing per event.

agent=
if [ $# -ge 4 ]; then
    host=$1 token=$2 computer=$3 max=$4
elif [ "$2" = codex ]; then
    agent=codex max=${1:-5}
    host=$VIBEBAR_HOST token=$VIBEBAR_TOKEN computer=$VIBEBAR_COMPUTER
    if [ -z "$host" ] && [ -f "$HOME/.vibebar" ]; then
        while IFS='=' read -r k v; do
            v=$(printf %s "$v" | tr -d '\r')
            case $k in host) host=$v ;; token) token=$v ;; computer) computer=$v ;; esac
        done < "$HOME/.vibebar"
    fi
else
    host=$CLAUDE_PLUGIN_OPTION_HOST token=$CLAUDE_PLUGIN_OPTION_TOKEN computer=$CLAUDE_PLUGIN_OPTION_COMPUTER max=${1:-5}
fi
[ -n "$host" ] || { cat >/dev/null; exit 0; }   # not set up yet: stay quiet
mark="${TMPDIR:-/tmp}/vibebar-down-$(printf %s "$host" | tr -c 'A-Za-z0-9.-' _)"

if [ -f "$mark" ] && [ -n "$(find "$mark" -mmin -1 2>/dev/null)" ]; then
    cat >/dev/null
    exit 0
fi

# curl appends a last line with the HTTP status and whether it ever connected; only "never connected" counts as the
# bar being away. A request that was cut short (Claude Code cancels a held PermissionRequest when it is answered on
# the keyboard) or answered with an error leaves the bar marked as present.
input=$(cat)
case $input in *'"hook_event_name":"SessionStart"'*|*'"hook_event_name": "SessionStart"'*) start=1 ;; *) start= ;; esac
out=$(printf '%s' "$input" | curl -s --connect-timeout 2 -m "$max" -X POST \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $token" \
        -H "X-VibeBar-Computer: $computer" \
        -H "X-VibeBar-Agent: ${agent:-claude}" \
        -w '\n%{http_code} %{time_connect}' \
        --data-binary @- "http://$host:7480/hook" 2>/dev/null)
tail=${out##*
}
body=${out%
*}
code=${tail%% *}
case $tail in
    000\ 0.000*|000\ 0) : >"$mark" 2>/dev/null; exit 0 ;;   # never connected: the bar is off or elsewhere
esac
rm -f "$mark"
if [ "$code" = 401 ]; then
    # A wrong token: say so once per session, at its start (a bar that is merely off stays silent)
    if [ -n "$start" ]; then
        if [ "$agent" = codex ]; then
            printf '%s\n' '{"systemMessage":"VibeBar: the bar refused this computer'"'"'s token. Put the token from VibeBar'"'"'s Connect screen in ~/.vibebar (token=...), then start a new session."}'
        else
            printf '%s\n' '{"systemMessage":"VibeBar: the bar refused this computer'"'"'s token. Enter the token from VibeBar'"'"'s Connect screen with /plugin configure vibebar@vibebar, then start a new session."}'
        fi
    fi
    exit 0
fi
# Only the bar's JSON goes back to Claude Code; something else answering on that port is ignored
# Codex takes Allow and Deny but refuses "interrupt" (stop the turn), so a hold-Deny goes to Codex as a plain Deny
[ "$agent" = codex ] && body=$(printf %s "$body" | sed 's/,"interrupt":true//')
case $body in "{"*) printf '%s\n' "$body" ;; esac
exit 0
