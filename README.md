# VibeBar for Claude Code

Shows your Claude Code sessions on the **UltraBar X** touch strip and lets you answer Claude's requests from the bar:
**Allow**, **Always**, or **Deny** a command, approve a plan, or pick an answer to Claude's question, without
switching back to the terminal. This plugin is the computer side; the bar side is the **VibeBar** app on the UltraBar X.

It works on macOS, Linux and Windows. On macOS and Linux it needs nothing extra. On Windows it needs **Git for
Windows** (Git Bash), which Claude Code itself recommends there: the hooks are a small shell script that sends each
event with `curl`. Without Git for Windows the hooks can't run, and Claude Code simply asks in the terminal as usual.

## Setup

1. Open VibeBar on the bar. Its **Connect** screen (Settings → Connect a computer) shows the bar's address,
   `vibebar.local`, and a token.
2. In Claude Code, run:

   ```
   /plugin marketplace add Xactoblade/vibebar
   /plugin install vibebar@vibebar
   ```

3. When asked (or with `/plugin configure vibebar@vibebar`), enter the bar's **address**, the **token**, and a **computer name** (shown on each session's card, so
   you can tell computers apart, e.g. "Laptop" or "Studio").
4. Start a new Claude Code session. Its card appears on the bar.

Repeat on each computer you want on the bar; they share the same address and token.

**Use the name, `vibebar.local`.** The bar answers to it on your network, so it keeps working when your router gives
the bar a new number (after a power cut, or when you take the bar to another network). If your computer can't look
up `.local` names, enter the number shown under the name instead, and reserve it in your router's app so it doesn't
change (often called a "DHCP reservation", "reserved IP" or "fixed address").

## Codex (beta)

The same repository is also a Codex plugin, for Codex CLI and Codex in the ChatGPT desktop app (macOS and Linux).

1. In a terminal:

   ```
   codex plugin marketplace add Xactoblade/vibebar
   codex plugin add vibebar@vibebar
   ```

2. Codex has no settings form for plugins, so put the three settings in a file named `.vibebar` in your home folder:

   ```
   host=vibebar.local
   token=ABCD-2345
   computer=Laptop
   ```

   (the address and token from VibeBar's Connect screen; the computer name is shown on each session's card).
3. Start Codex and trust VibeBar's hooks: in the terminal open `/hooks`; in the Codex app choose **Review hooks** in the
   message box or open **Settings > Hooks**. Codex runs no plugin hook until you do.

After each VibeBar update, Codex asks you to trust the hooks again (it re-checks them whenever the plugin's script
changes); until you do, Codex sessions don't show on the bar.

VibeBar isn't in OpenAI's plugin directory: the directory doesn't accept plugins with lifecycle hooks yet, so you
install it from GitHub with the two commands above. Codex on Windows is untested.

With Codex you get the session cards and **Allow** / **Deny** for approval requests. Codex doesn't accept "Always"
rules or "stop the turn" from a hook yet, so a hold-Deny is a plain Deny there.

## What you can do from the bar

- See every session at a glance: working, needs you, your turn, done.
- Answer permission requests: Allow, Always (adds the rule Claude Code suggests), Deny, or hold Deny to deny and stop
  Claude's turn. Risky commands are marked, and Always is hidden for them.
- Approve or reject a plan, and answer Claude's multiple-choice questions.
- The terminal keeps working as usual: whichever answers first, the bar or the keyboard, wins.

## Privacy

Everything stays on your own network. The hooks send each session's events straight to the bar's address on port
7480, with your token; nothing goes to any other server. A wrong token is refused.

## Troubleshooting

- Sessions stopped appearing? If you entered a number, the bar may have a new one: enter `vibebar.local` (or the
  new number) with `/plugin configure vibebar@vibebar`.
- Check the bar is reachable: open `http://vibebar.local:7480/ping` in a browser. It answers `{"app":"vibebar",...}`.
- The browser reaches the bar but Claude Code does not? On a Mac, a Claude Code started inside tmux, screen or an
  SSH session can be blocked from the local network by macOS (Local Network privacy), and macOS shows no prompt for
  it. Run Claude Code from a normal Terminal window or the Claude app, and allow local network access if macOS asks.
- If the bar is not reachable (off, asleep or on another network), the plugin stays quiet: no "hook failed" lines,
  no slowdown, and the terminal asks for permissions as usual. After a failed try it leaves the bar alone for a
  minute, then tries again by itself.
- A session starts with "VibeBar: the bar refused this computer's token"? The bar's token changed (or was typed
  wrong): enter the one on VibeBar's Connect screen with `/plugin configure vibebar@vibebar`, then start a new session.
- Changed the token on the bar (or its address)? In Claude Code run `/plugin configure vibebar@vibebar`, enter the
  new one, then start a new session.
- Windows and nothing shows on the bar? Install Git for Windows (git-scm.com) and start a new session. If Git Bash
  is somewhere Claude Code doesn't look, set `CLAUDE_CODE_GIT_BASH_PATH` in Claude Code's settings.
- Turn it off for a while: `/plugin disable vibebar@vibebar`.

## License

MIT. Claude and Claude Code are trademarks of Anthropic, and Codex of OpenAI. VibeBar is not made by or affiliated with either.
