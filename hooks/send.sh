#!/bin/sh
# VibeBar hook: sends the hook's JSON (stdin) to the bar and prints the bar's answer.
#   sh send.sh <max seconds>     (run as a shell-form hook: through sh on macOS and Linux, Git Bash on Windows)
# The bar's address, token and computer name come from the plugin's settings, which Claude Code exports to hooks as
# CLAUDE_PLUGIN_OPTION_HOST, _TOKEN and _COMPUTER. Reading them from the environment (not the command line) keeps a
# computer name with spaces or quotes from breaking the command. The old form, send.sh <host> <token> <computer>
# <max>, still works.
# Always exits 0, so a bar that is off, asleep or on another network never shows up as "hook failed". When the bar
# can't be reached it prints nothing: for PermissionRequest that means no decision, so Claude Code asks as usual.
# After a failed send the bar is skipped for 60 s (a marker file per address), so a dead bar costs nothing per event.

if [ $# -ge 4 ]; then
    host=$1 token=$2 computer=$3 max=$4
else
    host=$CLAUDE_PLUGIN_OPTION_HOST token=$CLAUDE_PLUGIN_OPTION_TOKEN computer=$CLAUDE_PLUGIN_OPTION_COMPUTER max=${1:-5}
fi
[ -n "$host" ] || { cat >/dev/null; exit 0; }   # not set up yet: stay quiet
mark="${TMPDIR:-/tmp}/vibebar-down-$(printf %s "$host" | tr -c 'A-Za-z0-9.-' _)"

if [ -f "$mark" ] && [ -n "$(find "$mark" -mmin -1 2>/dev/null)" ]; then
    cat >/dev/null
    exit 0
fi

if out=$(curl -s --connect-timeout 2 -m "$max" -X POST \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $token" \
        -H "X-VibeBar-Computer: $computer" \
        --data-binary @- "http://$host:7480/hook" 2>/dev/null); then
    rm -f "$mark"
    # Only the bar's JSON goes back to Claude Code; something else answering on that port is ignored
    case $out in "{"*) printf '%s\n' "$out" ;; esac
else
    : >"$mark" 2>/dev/null
fi
exit 0
