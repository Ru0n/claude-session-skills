---
name: persist-session
description: Use when the user says "persist session", "/persist-session", "save this session", "save what we learned", "write session memory", "update memory with this", "remember this session", "commit this to memory", "end of session save", or any near-equivalent — wraps up a working session by WRITING files to a durable memory store (a structured `feedback_session_YYYY-MM-DD_<topic>.md`, an optional narrative `sessions/YYYY-MM-DD-<topic>.md`, and a one-line update to a `MEMORY.md` index) so the next session inherits the corrections, preferences, hard facts, recipes, and deferred items. Distinct from session-handoff (chat-only); this one persists to disk. Trigger this aggressively whenever the user is wrapping up real work — undertriggering loses learnings forever.
---

# Persist Session

End-of-session memory writer. Converts the live conversation into durable memory files the next session will auto-load.

This is **the writing counterpart to `session-handoff`** (which produces chat-only output). Use both together when wrapping up: `session-handoff` for "what was running, where to pick up" → `persist-session` for "what we learned, what to do differently".

## Prerequisite: the memory convention

This skill writes into a specific, lightweight file convention — typed markdown files with frontmatter, indexed by a thin `MEMORY.md` pointer file. Read **`references/memory-convention.md`** the first time you use this skill on a machine, or whenever `detect_paths.sh` (Step 1) reports nothing exists yet. It documents the full layout and a 3-step bootstrap if you're starting from zero. Everything below assumes that convention is in place.

## When to invoke

Triggers (use the skill if any of these or near-equivalents appear):

- `/persist-session`
- "save this session" / "save what we learned"
- "write session memory" / "update memory" / "update memory with this"
- "remember this session" / "commit this to memory"
- "end of session save" / "persist learnings"

Also invoke **proactively** if:

- The user is about to `/clear` or `/compact` and the session contained real corrections or non-obvious learnings
- A long session is wrapping up (≥1 hour or ≥10 file edits or a PR merged) and you have learnings worth preserving
- The user explicitly accepted a non-obvious approach you proposed (a quiet confirmation — these are the most-missed learnings)

**Do not invoke** for:

- Pure information-lookup sessions where nothing was learned and no corrections were made
- Sessions where the user already updated memory manually mid-conversation (you'll create duplicates)

## Why this skill exists

End-of-session is the highest-value moment to write memory: you have the full conversation in context and know what was hard-won. Left to itself, that knowledge evaporates the moment the session ends.

Two failure modes to prevent:

1. **Drift** — Each session you re-discover the same correction because the last session never persisted it.
2. **Index bloat** — A `MEMORY.md` that grows without discipline stops getting read. Keep index entries to one line under ~200 chars; the detail lives in the topic file, not the index (see `references/memory-convention.md`).

## Workflow (linear — do not skip steps)

### Step 1: Detect paths

Run the bundled detection script to compute the target directory. Use this skill's own base directory (given to you when the skill was invoked) rather than assuming a fixed install location — the same skill may be installed as a user-level, project-level, or plugin-provided skill:

```bash
bash "<this skill's base directory>/scripts/detect_paths.sh"
```

It emits absolute paths:

- `PROJECT_MEMORY_DIR` — e.g. `$HOME/.claude/projects/-Users-you-code-some-project/memory`
- `PROJECT_SESSIONS_DIR` — `$PROJECT_MEMORY_DIR/sessions`
- `MEMORY_INDEX` — `$PROJECT_MEMORY_DIR/MEMORY.md`
- `GLOBAL_SESSIONS_DIR` — `$HOME/.claude/memory/sessions` (the narrative companion lives here, NOT in per-project `sessions/` — see `references/memory-convention.md`)

If `PROJECT_MEMORY_DIR` does not exist, ask the user before creating it — the skill should not silently invent project memory dirs. If it's clear no memory convention exists on this machine at all (first run), point the user at `references/memory-convention.md` instead of guessing.

### Step 2: Scan the conversation (review everything, not just the last few turns)

Pull learnings into a working tally **in chat** (not yet written to disk). Use the seven-section structure from `assets/feedback-template.md`:

- **§A Corrections** — every time the user said "no", "stop", "wrong", "actually it's X" — number them A1, A2, A3…
- **§B Preferences** — every time the user said "yes exactly", "perfect, keep doing that", or accepted a non-obvious approach silently — these are easy to miss
- **§C What I'd do differently** — pure reflection on hindsight: "I should have grepped before theorizing"; "I should have run the test first"
- **§D Hard facts** — non-obvious technical truths discovered or confirmed (constants, schemas, SHAs, version-specific gotchas)
- **§E Recipes** — reusable commands, scripts, or step sequences that worked
- **§F Deferred** — things explicitly punted to a future session, with the threshold/condition for revisiting
- **§G Caveats** — limits of what was verified ("only tested on the happy path, not edge X")

Rules for the tally:

1. **One line per entry.** If an entry needs more than one line, it belongs in §D, not §A/B.
2. **Quote the user verbatim where possible** for §A and §B. "no don't mock the DB" is more useful than "user wants integration tests".
3. **Include the why.** For §A: why was the prior approach wrong? For §B: why was the accepted approach right? Future-you needs to judge edge cases.
4. **Skip the recap.** Do NOT include "what we built" or "what was decided" — that's `session-handoff` territory. This file is about *what to do differently next time*.

### Step 3: Pick a topic slug + check for supersedes

**Topic slug:** kebab-case, ≤6 words, describes the session's *theme* — not "tuesday-work". Look at the dominant subject (e.g., `rotation-and-form-qa`, `rbac-scope-intersection`, `pricing-rootcause-and-backfill`).

**Date:** today's date in `YYYY-MM-DD` (use `date +%Y-%m-%d`).

**Supersede check:** scan filenames in `PROJECT_MEMORY_DIR` for existing rules that your §A corrections **contradict**, not just touch. Examples of true supersede:

- Old rule: "use `git stash` before pull". New correction: "stash-pop dance — use `git stash` only if there are tracked changes; new files survive". → mark old as superseded.
- Old rule: "always squash". New: "use --merge not --squash for PRs". → supersede.

Examples of **not** supersede (do NOT mark these):

- Old rule applies to feature X, new applies to feature Y.
- New rule *extends* old rule (additive, not contradictory).

If unsure, ask the user once: "I see `feedback_X.md` may conflict with new correction A3 — supersede it, or leave alone?"

### Step 4: Show the user a preview and confirm

Output the preview in chat with this exact structure — do not write any files yet:

```
## Preview — persist-session

**Will write:**
1. <abs path>/feedback_session_<date>_<topic>.md  (~<line count> lines)
2. <abs path>/sessions/<date>-<topic>.md  (~<line count> lines)   [only if warranted]

**Will update:**
- MEMORY.md → add line: `- [<Title>](feedback_session_<date>_<topic>.md) — <hook under 200 chars>`

**Will mark superseded (if any):**
- <abs path>/feedback_X.md  ← reason: A3 contradicts its core rule about Y

**§A count:** <N>   **§B count:** <N>   **§C count:** <N>   **§D count:** <N>   **§E count:** <N>   **§F count:** <N>   **§G count:** <N>

Write all of this? (y/n, or tell me what to change)
```

Wait for explicit `y`. If the user says "change X", revise and re-show the preview. Do not write on ambiguous responses like "ok" or "looks good but…".

### Step 5: Decide if a narrative `sessions/` file is warranted

Write the narrative companion **only when**:

- Session had >10 distinct decisions or PRs, OR
- Multi-hour, multi-PR debugging arc the user will want to retrace, OR
- User explicitly said "big session" / "this was a marathon" / "save the full story"

Otherwise the feedback file alone is enough. The narrative file mirrors the conversation arc; the feedback file is the distilled rules.

When you do write it, place it at `$HOME/.claude/memory/sessions/<date>-<topic>.md` (the global narrative location, per `references/memory-convention.md`) — NOT in the project memory dir.

### Step 6: Write the files

Use `Write` for new files. Use `Edit` for `MEMORY.md` and any superseded files.

**Feedback file frontmatter (required — the memory convention expects this):**

```markdown
---
name: session-<date>-<topic>
description: <one-line summary, ~120 chars max — this is what a future session reads to decide relevance>
metadata:
  type: feedback
---
```

**Feedback file body:** follow `assets/feedback-template.md` exactly. Keep the §A-§G headings even if a section is empty — write "_(none)_" rather than omitting, so structure is stable across sessions and future-you can grep `§E` reliably.

**MEMORY.md update:** insert the new line under the feedback heading, at the TOP of that list (most recent first). The line format:

```
- [<Short Title> (<date>)](<filename>.md) — <hook≤200 chars including the most-actionable rule or the trigger condition>
```

**Hook quality matters.** It's what makes the next session reload the file. Bad hook: "stuff we learned". Good hook: "RELOAD before any RBAC scope work / location_scope vs visible_sellers — location_scope INTERSECTS record_scope, not overrides".

**Superseded files:** add this line at the top of the body (after frontmatter, before any existing content):

```markdown
> ⚠️ **SUPERSEDED <date>** by [[session-<date>-<topic>]] — see §A3 for the new rule. Kept for history.
```

### Step 7: Confirm + report

After writing, report in chat:

```
✅ Persisted session memory.
  - Feedback: <abs path>
  - Narrative: <abs path or "skipped — short session">
  - MEMORY.md: 1 line added
  - Superseded: <list or "none">

Next session will auto-load this via MEMORY.md.
```

## Hard rules

1. **Never write without preview + confirm.** The user picked the preview-once mode — honor it.
2. **One line per MEMORY.md entry, under 200 chars.** This is a strict cap — indexes that ignore it stop being readable at a glance. If your hook is too long, trim. Detail belongs in the feedback file body, not the index.
3. **Absolute paths in chat output.** Relative paths confuse the next agent.
4. **Frontmatter is mandatory.** The memory convention uses `metadata.type` to route. Missing frontmatter = memory invisible at session start.
5. **Don't fabricate corrections.** If §A is empty because the session was smooth, write "_(none)_" — do not pad with weak corrections.
6. **Don't write the narrative file by default.** Only when warranted (Step 5). Noise hurts more than it helps.
7. **Don't update CLAUDE.md from this skill.** That's a separate workflow with stricter gates. If a learning belongs in CLAUDE.md, surface that in chat: "This belongs in the repo's CLAUDE.md too — want me to add it?" but don't auto-edit it.

## Anti-patterns

- Writing a "status report" instead of a feedback file. This skill captures *what to do differently*, not *what we did*.
- Padding §A with weak corrections like "user said `make it nicer`" — that's not a learning, it's a request.
- Letting MEMORY.md index lines exceed 200 chars to "include more context". The body of the feedback file holds context; the index points to it.
- Skipping the supersede check because it's tedious. Outdated feedback files make memory worse, not better — stale rules will be applied to new situations and cause harm.
- Auto-invoking on every session. If a session genuinely had no learnings, persist nothing — empty memory writes train future-you to ignore memory.

## Examples

### Example 1: small session, single correction

**Conversation:** user asked you to add a Django filter. You implemented it. User corrected one thing: "use `.distinct()` after M2M joins — count() inflates without it."

**Preview:**

```
## Preview — persist-session
**Will write:**
1. $HOME/.claude/projects/<slug>/memory/feedback_session_2026-05-23_m2m-distinct.md  (~25 lines)

**Will update:**
- MEMORY.md → add: `- [M2M distinct (2026-05-23)](feedback_session_2026-05-23_m2m-distinct.md) — RELOAD before M2M filter QuerySets — add .distinct() or count() inflates`

§A: 1   §B: 0   §C: 1   §D: 1   §E: 0   §F: 0   §G: 1

Write? (y/n)
```

No narrative file — too small.

### Example 2: marathon session with supersede

**Conversation:** 4-hour session, 3 PRs merged, rotated secrets, found 6 corrections including one that contradicts an old rule about `git stash`.

**Preview:**

```
## Preview — persist-session
**Will write:**
1. $HOME/.claude/projects/<slug>/memory/feedback_session_2026-05-23_secrets-and-stash.md  (~180 lines)
2. $HOME/.claude/memory/sessions/2026-05-23-secrets-and-stash.md  (~250 lines)

**Will update:**
- MEMORY.md → add: `- [Secrets rotation + stash dance (2026-05-23)](feedback_session_2026-05-23_secrets-and-stash.md) — RELOAD before any prod secret rotation / git stash w/ untracked files / .env audit / cherry-pick trailer-strip`

**Will mark superseded:**
- $HOME/.claude/projects/<slug>/memory/feedback_git_stash_basic.md  ← reason: A2 contradicts core rule (new: stash only if tracked changes exist; old: stash always before pull)

§A: 6   §B: 4   §C: 5   §D: 11   §E: 8   §F: 3   §G: 5

Write? (y/n)
```

Narrative file warranted (multi-PR + 4h + secrets work the user will revisit).

## Cross-skill notes

- **`session-handoff`** — pairs with this skill. Run `session-handoff` first to get the chat summary, then `persist-session` to write the durable memory. Different audiences: handoff is for the *next agent*; persist is for the *long-running memory system*.
- **`CLAUDE.md`** — the global convention doc typically points at the memory index (see `references/memory-convention.md`). This skill writes only `type: feedback` files. Other types (`user`, `project`, `reference`) are written ad-hoc during normal conversation, not through this skill.
