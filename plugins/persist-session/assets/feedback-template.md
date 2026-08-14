---
name: session-<YYYY-MM-DD>-<topic-slug>
description: <one-line, ~120 chars, leads with "RELOAD before X" trigger phrase so future-Claude knows when to consult this file>
metadata:
  type: feedback
---

# Session: <Title> — <YYYY-MM-DD>

**One-line summary:** <what this session was about in 20 words or less>

**Companions:** <"narrative at ~/.claude/memory/sessions/<date>-<topic>.md" or "none">, <"PR #N" or "no PR">

---

## §A Corrections — what the user pushed back on

Each entry is a single line. Quote the user verbatim where possible. Include the WHY so future-you can judge edge cases.

- **A1** — <correction in user's own words if possible>. **Why it matters:** <why prior approach was wrong>. **Apply when:** <trigger condition>.
- **A2** — …

_(If none: write a single line `_(none — session ran smooth)_` and move on.)_

## §B Preferences — non-obvious approaches the user accepted

Easy to miss because they're quiet confirmations. Watch for "yes exactly", "perfect", or the user accepting an unusual choice without pushback.

- **B1** — <preference + context where it applies>
- **B2** — …

## §C What I'd do differently next time

Pure hindsight. No need to attribute to corrections; this is about workflow improvements you noticed yourself.

- <e.g. "Grep before theorizing — I burned 20 min on the wrong hypothesis">
- <e.g. "Run the test first, then theorize about why it failed">

## §D Hard facts — non-obvious technical truths discovered

Constants, schemas, SHAs, version-specific gotchas. The "I never want to re-derive this" stuff.

- **D1** — <fact + where it's verified / source>
- **D2** — …

## §E Recipes — reusable command/code sequences that worked

Step-by-step or one-liner. Include the WHEN-TO-USE so future-you knows the trigger.

- **E1** — <recipe name>. **When:** <trigger>. **Steps:**
  ```bash
  <commands>
  ```
- **E2** — …

## §F Deferred — explicitly punted to a future session

Each entry MUST have a trigger condition for revisiting — otherwise it rots silently.

- **F1** — <item>. **Revisit when:** <threshold or condition, e.g. "disk usage >20GB" or "after PR #N ships">
- **F2** — …

## §G Caveats — limits of what was verified

What was NOT tested. What edge cases remain. What assumptions are riding on hope.

- **G1** — <caveat + what would break it>
- **G2** — …

---

## End-of-file checklist (delete this section before saving)

Before the skill writes this file, confirm:
- [ ] Every §A entry quotes the user or paraphrases tightly
- [ ] Every §B/§D/§E/§F entry has a "when to apply" / "when to revisit" trigger
- [ ] No entry is multi-paragraph — those belong in the narrative file, not here
- [ ] description in frontmatter starts with "RELOAD before…" so it surfaces in future MEMORY.md scans
- [ ] Empty sections written as `_(none)_`, not omitted
