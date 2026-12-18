#!/bin/sh
# VibeBar hook: sends the hook's JSON (stdin) to the bar and prints the bar's answer.
#   sh send.sh <host> <token> <computer> <max seconds>
# Always exits 0, so a bar that is off, asleep or on another network never shows up as "hook failed". When the bar
# can't be reached it prints nothing: for PermissionRequest that means no decision, so Claude Code asks as usual.
# After a failed send the bar is skipped for 60 s (a marker file per address), so a dead bar costs nothing per event.

host=$1 token=$2 computer=$3 max=${4:-5}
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
