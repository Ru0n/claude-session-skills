# The memory convention `persist-session` assumes

`persist-session` doesn't invent a memory system from nothing — it writes into a
small, opinionated convention for storing long-lived facts and lessons as plain
markdown files that Claude Code reloads at the start of future sessions. This
doc is the full spec. If you already run something like this, skim it to check
for differences. If you don't have anything like this yet, follow "Bootstrapping
from scratch" below — it takes a few minutes.

## Layout

- **Global index** — `~/.claude/memory/MEMORY.md`. One line per fact or lesson.
  Point your global `CLAUDE.md` at it ("Read ~/.claude/memory/MEMORY.md at
  session start") so it's loaded every time.
- **Global session narratives** (optional, for the sessions worth retracing in
  full) — `~/.claude/memory/sessions/YYYY-MM-DD-topic.md`.
- **Per-project memory** (optional — only worth it once you're juggling several
  projects/clients and want memory scoped to each) —
  `~/.claude/projects/<slug>/memory/`, where `<slug>` is the project's working
  directory with every `/` replaced by `-`. Each project directory gets its own
  `MEMORY.md` index, separate from the global one.

`persist-session` figures out which of these applies via its bundled
`scripts/detect_paths.sh` — it looks for an existing per-project memory
directory first, and falls back to asking you if none exists yet rather than
inventing one silently.

## File types

Every memory file (except the `MEMORY.md` index itself) starts with frontmatter:

```markdown
---
name: <kebab-case-slug>
description: <one-line, used to judge relevance when a future session recalls memory>
metadata:
  type: user | feedback | project | reference
---
```

- **`user`** — durable facts about who you are (role, expertise, preferences).
- **`feedback`** — corrections and confirmed approaches, with the *why*. This is
  the type `persist-session` writes.
- **`project`** — ongoing work, goals, or constraints not derivable from the
  code or git history.
- **`reference`** — pointers to external resources (docs, dashboards, tickets).

Cross-link related files with `[[other-file-slug]]` in the body.

## Keep the index thin

`MEMORY.md` lines are pointers, not content — one line, under ~200 characters:

```
- [Title](filename.md) — one-line hook telling future-you when to reload this file
```

A hook like "stuff we learned" is useless. A hook like "RELOAD before any RBAC
scope work — location_scope INTERSECTS record_scope, not overrides" is what
makes the index earn its keep. Put all the detail in the linked file's body,
not in the index line — one real-world index grew to 5x its intended size
because entries kept creeping past a single line.

## Bootstrapping this from scratch

If none of this exists yet:

1. Create `~/.claude/memory/MEMORY.md` with just a `# Memory index` heading.
2. Add a line to your global `CLAUDE.md`: "Read ~/.claude/memory/MEMORY.md at
   session start."
3. That's it. Next time `persist-session` runs, it will create the first
   feedback file and add the first index line for you — the convention grows
   itself from there. Per-project directories only need to exist once you
   actually want project-scoped memory; until then everything lands in the
   global index.
