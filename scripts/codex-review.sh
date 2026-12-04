#!/usr/bin/env bash
# Cross-model review with Codex CLI, read-only. Run it from inside the project repo.
#
#   codex-review.sh --base <rev>  [--focus "<text>"]   review the commits <rev>..HEAD (qa)
#   codex-review.sh --base root   [--focus "<text>"]   review all of the commits, the first commit too
#   codex-review.sh --uncommitted [--focus "<text>"]   review the uncommitted changes (one stage)
#   codex-review.sh --plan <file> [--focus "<text>"]   review the plan of a stage before «go» (review)
#   add --print-brief to print the brief only (for the Claude reviewer) and run nothing
#
# Prints the findings to stdout.
# Exit: 0 ok · 2 usage · 3 codex missing or logged out · 4 codex failed or empty output.
set -euo pipefail
skill="$(cd "$(dirname "$0")/.." && pwd)"
mode="" base="" plan="" focus="" print_only=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --base) mode=base; base="${2:?--base needs a revision}"; shift 2 ;;
    --uncommitted) mode=uncommitted; shift ;;
    --plan) mode=plan; plan="${2:?--plan needs a file}"; shift 2 ;;
    --focus) focus="${2:?--focus needs text}"; shift 2 ;;
    --print-brief) print_only=1; shift ;;
    *) echo "codex-review: unknown argument: $1" >&2; exit 2 ;;
  esac
done
[ -n "$mode" ] || { sed -n '2,11p' "$0" >&2; exit 2; }

root="$(git rev-parse --show-toplevel)"
if [ "$mode" = base ] && [ "$base" = root ]; then
  # No earlier review: the range starts at the empty tree, so the first commit is in it.
  empty="$(git -C "$root" hash-object -t tree /dev/null)"
  scope="Range: all of the commits up to HEAD, the first commit too. Run \`git log --oneline HEAD\` and \`git diff $empty HEAD\`."
elif [ "$mode" = base ]; then
  # A commit hash only: a raw ref could break the sed replacement below.
  base="$(git -C "$root" rev-parse --verify --quiet "$base^{commit}")" \
    || { echo "codex-review: unknown revision" >&2; exit 2; }
  scope="Range: the commits $base..HEAD. Run \`git log --oneline $base..HEAD\` and \`git diff $base..HEAD\`."
elif [ "$mode" = uncommitted ]; then
  scope="Range: the uncommitted changes of one stage. Run \`git status --short\` and \`git diff HEAD\`, and read every untracked file that \`git status\` lists."
else
  [ -s "$plan" ] || { echo "codex-review: the plan file is missing or empty: $plan" >&2; exit 2; }
fi

brief() {
  if [ "$mode" = plan ]; then
    # The plan goes into the brief: Codex does not need to read a file outside the repo.
    cat "$skill/references/plan-review-brief.md"
    if [ -n "$focus" ]; then
      printf '\nExtra focus: %s\n' "$focus"
    fi
    printf '\n## The plan\n\n'
    cat "$plan"
    return
  fi
  sed "s|{scope}|$scope|" "$skill/references/review-brief.md"
  if [ -n "$focus" ]; then
    printf '\nExtra focus: %s\n' "$focus"
  fi
}

if [ "$print_only" = 1 ]; then
  brief
  exit 0
fi

command -v codex >/dev/null 2>&1 || { echo "codex-review: codex is not installed" >&2; exit 3; }
codex login status >/dev/null 2>&1 || { echo "codex-review: codex is not logged in (run: codex login)" >&2; exit 3; }

tmp="$(mktemp -d)"
out="$tmp/review.md"
before="$(git -C "$root" status --porcelain)"
if ! brief | codex exec -s read-only --ephemeral --color never -C "$root" -o "$out" - >"$tmp/codex.log" 2>&1; then
  echo "codex-review: codex exited with an error (log: $tmp/codex.log)" >&2
  tail -5 "$tmp/codex.log" >&2 || true
  exit 4
fi
[ -s "$out" ] || { echo "codex-review: empty output (log: $tmp/codex.log)" >&2; exit 4; }
after="$(git -C "$root" status --porcelain)"
if [ "$before" != "$after" ]; then
  echo "codex-review: WARNING — git status changed during the review; check it" >&2
fi
cat "$out"
