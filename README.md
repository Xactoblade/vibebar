# VibeBar for Claude Code

Shows your Claude Code sessions on the **UltraBar X** touch strip and lets you answer Claude's requests from the bar:
**Allow**, **Always**, or **Deny** a command, approve a plan, or pick an answer to Claude's question, without
switching back to the terminal. This plugin is the computer side; the bar side is the **VibeBar** app on the UltraBar X.

It works on macOS, Windows and Linux: the hooks only need `curl`, which ships with macOS and with Windows 10 and later.

## Setup

1. Open VibeBar on the bar. Its **Connect** screen (Settings → Connect a computer) shows the bar's address and a token.
2. In Claude Code, run:

   ```
   /plugin marketplace add Xactoblade/vibebar
   /plugin install vibebar@vibebar
   ```

3. When asked (or with `/plugin configure vibebar@vibebar`), enter the bar's **address**, the **token**, and a **computer name** (shown on each session's card, so
   you can tell computers apart, e.g. "Laptop" or "Studio").
4. Start a new Claude Code session. Its card appears on the bar.

Repeat on each computer you want on the bar; they share the same address and token.

**Keep the bar's address from changing.** Your router may give the bar a new address after a power cut or a router
restart, and sessions then stop appearing until you enter the new one. In your router's app, reserve the bar's
current address (often called a "DHCP reservation", "reserved IP" or "fixed address"; look for the UltraBar in the
list of connected devices).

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

- Sessions stopped appearing? Compare the address on VibeBar's Connect screen with the one you entered; if the bar
  got a new one, run `/plugin configure vibebar@vibebar` and enter it (then reserve it in your router).
- Check the bar is reachable: open `http://<bar address>:7480/ping` in a browser. It answers `{"app":"vibebar",...}`.
- If the bar is not reachable, Claude Code is not slowed down: the hooks give up after 2 seconds and the terminal
  asks as usual.
- Changed the token on the bar (or its address)? In Claude Code run `/plugin configure vibebar@vibebar`, enter the
  new one, then start a new session.
- Turn it off for a while: `/plugin disable vibebar@vibebar`.

## License

MIT. Claude and Claude Code are trademarks of Anthropic. VibeBar is not made by or affiliated with Anthropic.
