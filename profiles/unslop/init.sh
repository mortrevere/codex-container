#!/usr/bin/env bash
set -euo pipefail

revision=96380cb5ef7fa0440499fd3641347949b52defa7
skill="$CODEX_HOME/skills/avoid-ai-writing"

if [ ! -s "$skill/SKILL.md" ]; then
  mkdir -p "$CODEX_HOME/skills"
  staging="$(mktemp -d "$CODEX_HOME/.unslop.XXXXXXXX")"
  trap 'rm -rf -- "$staging"' EXIT
  source_path="avoid-ai-writing-$revision/skills/avoid-ai-writing"
  curl --fail --silent --show-error --location --max-time 60 \
    "https://codeload.github.com/conorbronsdon/avoid-ai-writing/tar.gz/$revision" \
    | tar -xz -C "$staging" -- "$source_path/"
  test -s "$staging/$source_path/SKILL.md"
  mv -nT -- "$staging/$source_path" "$skill"
  test -s "$skill/SKILL.md"
fi

cat >> "$CODEX_HOME/AGENTS.md" <<'INSTRUCTIONS'

# Prose

Use `$avoid-ai-writing` when you write, edit, or review prose.
Read `$CODEX_HOME/skills/avoid-ai-writing/SKILL.md` before you start.
INSTRUCTIONS
