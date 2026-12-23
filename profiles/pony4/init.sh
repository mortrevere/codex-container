#!/usr/bin/env bash
set -euo pipefail

# Load the skill body even when Codex omits the automatic skill list.
sed '1,/^---$/d' "${CODEX_PROFILE_INIT%/*}/SKILL.md" >> "$CODEX_HOME/AGENTS.md"
