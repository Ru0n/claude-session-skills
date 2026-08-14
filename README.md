# claude-session-skills

Two [Claude Code](https://claude.com/claude-code) skills for session continuity — for when you're wrapping up a working session and either want to hand off cleanly or make sure what you learned actually sticks.

- **`session-handoff`** — produces a structured, chat-only summary (decisions made, files touched, running processes, open questions, where to pick up) so you can `/clear` and have a fresh session continue seamlessly. Never writes a file.
- **`persist-session`** — writes what the session actually taught you (corrections, preferences, hard facts, recipes, deferred items) into durable memory files that future sessions auto-load. Never just a status recap.

They're built to pair: run `session-handoff` for "what to tell the next agent", then `persist-session` for "what to remember long-term." Each works completely standalone too — install just the one you want.

## Install

### Option A — Plugin marketplace (recommended)

```
/plugin marketplace add Ru0n/claude-session-skills
/plugin install session-handoff@claude-session-skills
/plugin install persist-session@claude-session-skills
```

Restart Claude Code (or run `/reload-plugins` if prompted) after installing.

### Option B — manual

```bash
git clone https://github.com/Ru0n/claude-session-skills.git
cp -r claude-session-skills/plugins/session-handoff  ~/.claude/skills/session-handoff
cp -r claude-session-skills/plugins/persist-session   ~/.claude/skills/persist-session
```

Restart Claude Code. Skills trigger the same way either install path — the leftover `.claude-plugin/plugin.json` in each folder is harmless metadata and can be ignored (or deleted) under manual install.

## Prerequisite for `persist-session`

`persist-session` writes into a specific, lightweight memory-file convention (typed markdown files + a thin index). It's documented in full — including a 3-step bootstrap if you don't have anything like it yet — in [`plugins/persist-session/references/memory-convention.md`](plugins/persist-session/references/memory-convention.md). `session-handoff` has no such prerequisite; it only reads the current conversation.

## Usage

Both skills trigger on natural phrasing — you don't need to remember exact commands:

- "wrap up session" / "hand off" / "handoff summary" → `session-handoff`
- "persist session" / "save what we learned" / "remember this session" → `persist-session`

See each skill's `SKILL.md` for the full trigger list, output format, and hard rules.

## License

MIT — see [LICENSE](LICENSE).
