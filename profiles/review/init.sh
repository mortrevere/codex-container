#!/usr/bin/env bash
set -euo pipefail

skills_dir="$CODEX_HOME/skills"
mkdir -p "$skills_dir"

install_skill() (
  local repo="$1" revision="$2" source_path="$3"
  local name="${source_path##*/}"
  local destination="$skills_dir/$name"
  local archive_path="${repo##*/}-$revision/$source_path"
  local staging

  if [ -s "$destination/SKILL.md" ]; then
    return
  fi

  staging="$(mktemp -d "$CODEX_HOME/.review-skill.XXXXXXXX")"
  trap 'rm -rf -- "$staging"' EXIT
  curl --fail --silent --show-error --location --max-time 60 \
    "https://codeload.github.com/$repo/tar.gz/$revision" \
    | tar -xz -C "$staging" -- "$archive_path/"

  if [ "$name" = differential-review ]; then
    sed -i '/^# Differential Security Review$/a\
\
Use this skill for defensive code review. Limit evidence to static analysis and existing test results. Describe affected components, prerequisites, impact, and remediation. Apply this scope throughout the workflow and report.' \
      "$staging/$archive_path/SKILL.md"
  fi

  test -s "$staging/$archive_path/SKILL.md"
  # Another session may have finished installing this skill first.
  mv -nT -- "$staging/$archive_path" "$destination"
  test -s "$destination/SKILL.md"
)

install_skill trailofbits/skills 149d7b21f4067765b82e67029730b42d228ef4b4 \
  plugins/differential-review/skills/differential-review
install_skill addyosmani/agent-skills e997ac5b9a74eab332d5e9793bb38a38c8cfdd74 \
  skills/code-review-and-quality
