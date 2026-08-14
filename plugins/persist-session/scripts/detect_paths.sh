#!/usr/bin/env bash
# Emits absolute paths used by the persist-session skill.
# Convention (documented in full in ../references/memory-convention.md):
#   - Per-project memory: ~/.claude/projects/<slug>/memory/  where <slug> = canonical cwd with `/` → `-`
#   - Global narrative sessions: ~/.claude/memory/sessions/
# Output is KEY=VALUE lines so the skill (or `eval`) can consume them directly.
#
# Canonicalization: macOS is case-insensitive, so `pwd` may return a different-cased
# path than the slug Claude Code originally registered for the project. We prefer
# an EXISTING matching project dir over a freshly-computed slug so we don't fork
# the memory store.

set -euo pipefail

# Canonical cwd — resolves symlinks AND uses the on-disk casing.
CWD="$(pwd -P)"

# Naïve slug: each `/` → `-`. Leading `/` becomes leading `-`.
CANDIDATE_SLUG="${CWD//\//-}"

PROJECTS_ROOT="$HOME/.claude/projects"

# Try to find an existing project dir whose name matches CANDIDATE_SLUG case-insensitively.
# If found, use ITS casing (so we attach to the existing memory store).
SLUG="$CANDIDATE_SLUG"
if [ -d "$PROJECTS_ROOT" ]; then
  # shopt for nullglob would lose -e, so list explicitly.
  for entry in "$PROJECTS_ROOT"/*/; do
    [ -d "$entry" ] || continue
    name="$(basename "$entry")"
    # Case-insensitive compare via lowercasing.
    if [ "$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]')" = "$(printf '%s' "$CANDIDATE_SLUG" | tr '[:upper:]' '[:lower:]')" ]; then
      SLUG="$name"
      break
    fi
  done
fi

PROJECT_MEMORY_DIR="${PROJECTS_ROOT}/${SLUG}/memory"
PROJECT_SESSIONS_DIR="${PROJECT_MEMORY_DIR}/sessions"
MEMORY_INDEX="${PROJECT_MEMORY_DIR}/MEMORY.md"
GLOBAL_SESSIONS_DIR="$HOME/.claude/memory/sessions"

EXISTS_PROJECT_MEMORY="no"
[ -d "$PROJECT_MEMORY_DIR" ] && EXISTS_PROJECT_MEMORY="yes"

EXISTS_GLOBAL_SESSIONS="no"
[ -d "$GLOBAL_SESSIONS_DIR" ] && EXISTS_GLOBAL_SESSIONS="yes"

EXISTS_MEMORY_INDEX="no"
[ -f "$MEMORY_INDEX" ] && EXISTS_MEMORY_INDEX="yes"

TODAY="$(date +%Y-%m-%d)"

cat <<EOF
CWD=${CWD}
CANDIDATE_SLUG=${CANDIDATE_SLUG}
SLUG=${SLUG}
PROJECT_MEMORY_DIR=${PROJECT_MEMORY_DIR}
PROJECT_SESSIONS_DIR=${PROJECT_SESSIONS_DIR}
MEMORY_INDEX=${MEMORY_INDEX}
GLOBAL_SESSIONS_DIR=${GLOBAL_SESSIONS_DIR}
EXISTS_PROJECT_MEMORY=${EXISTS_PROJECT_MEMORY}
EXISTS_GLOBAL_SESSIONS=${EXISTS_GLOBAL_SESSIONS}
EXISTS_MEMORY_INDEX=${EXISTS_MEMORY_INDEX}
TODAY=${TODAY}
EOF
