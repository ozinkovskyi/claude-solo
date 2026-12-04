#!/usr/bin/env bash
# Copy the solo agents (developer, architect, designer, QA, reviewer) into ~/.claude/agents/.
# Claude Code usually loads new or changed agents at once; if not, restart it.
# Edit the agents in the skill folder (agents/), never in ~/.claude/agents/ — this script overwrites them.
set -euo pipefail
src="$(cd "$(dirname "$0")/../agents" && pwd)"
dst="$HOME/.claude/agents"
mkdir -p "$dst"
changed=0
for f in "$src"/solo-*.md; do
  name="$(basename "$f")"
  if cmp -s "$f" "$dst/$name"; then
    echo "up to date: $name"
  else
    cp "$f" "$dst/$name"
    echo "installed:  $name"
    changed=1
  fi
done
if [ "$changed" = 1 ]; then
  echo "Claude Code usually loads them at once. If an agent type is missing, restart Claude Code."
fi
