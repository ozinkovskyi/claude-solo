#!/usr/bin/env bash
# The QA guard of one stage. State lives in .git/solo-qa/<Sxx>/ (not tracked).
#
#   qa-lock.sh snapshot <Sxx>          before QA runs: checksums of every changed or untracked file
#   qa-lock.sh changed <Sxx>           after QA runs: the paths that QA created, changed or deleted
#   qa-lock.sh lock <Sxx> <file>...    copy + checksum the QA test files (the developer must not change them)
#   qa-lock.sh check <Sxx>             exit 0 = the working copies match the lock, 1 = changed or missing
#   qa-lock.sh restore <Sxx>           put the locked versions back
#   qa-lock.sh list <Sxx>              print the locked paths
#   qa-lock.sh clear <Sxx>             remove the stage's state (after the stage commit, or to abandon it)
#   qa-lock.sh prune                   remove every lock whose `Solo-Stage: <id>` (or `Solo-Slice: <id>`) commit exists (stale)
#
# The project's .githooks/pre-commit checks every lock against the staged files.
set -euo pipefail
cmd="${1:-}"
id="${2:-}"
if [ -z "$cmd" ] || { [ -z "$id" ] && [ "$cmd" != prune ]; }; then
  sed -n '2,14p' "$0" >&2
  exit 2
fi
if [ "$cmd" = prune ]; then
  id=S00
elif ! [[ "$id" =~ ^[SC][0-9]{2,3}[a-z]?$ ]]; then
  echo "qa-lock: not a stage id: '$id' (expected S05, S05a or C01)" >&2
  exit 2
fi
cd "$(git rev-parse --show-toplevel)"
store="$(git rev-parse --git-dir)/solo-qa"
dir="$store/$id"
for p in "$store" "$dir"; do
  if [ -L "$p" ]; then
    echo "qa-lock: refusing a symlinked lock directory: $p" >&2
    exit 2
  fi
done

# Every changed, deleted, staged or untracked file, one record per line, sorted as whole lines:
# "<working-copy sha1 | DELETED>  <index object id | ->  <path>".
state() {
  {
    git -c core.quotePath=false ls-files -m -d -o --exclude-standard
    git -c core.quotePath=false diff --cached --name-only
  } | LC_ALL=C sort -u | while IFS= read -r f; do
    if [ -f "$f" ] && [ ! -L "$f" ]; then
      wt="$(shasum < "$f" | cut -c1-40)"
    elif [ -L "$f" ]; then
      wt="LINK:$(readlink "$f" | shasum | cut -c1-40)"
    else
      wt=DELETED
    fi
    idx="$(git --literal-pathspecs ls-files -s -- "$f" | cut -d' ' -f2)"
    printf '%s  %s  %s\n' "$wt" "${idx:--}" "$f"
  done | LC_ALL=C sort
}

case "$cmd" in
  snapshot)
    mkdir -p "$dir"
    state > "$dir/pre.state"
    echo "qa-lock: snapshot for $id ($(wc -l < "$dir/pre.state" | tr -d ' ') changed file(s) before QA)"
    ;;
  changed)
    [ -f "$dir/pre.state" ] || { echo "qa-lock: no snapshot for $id" >&2; exit 1; }
    state > "$dir/post.state"
    LC_ALL=C comm -3 "$dir/pre.state" "$dir/post.state" \
      | sed -e 's/^[[:space:]]*//' -e 's/^[^ ]*  [^ ]*  //' | LC_ALL=C sort -u
    ;;
  lock)
    shift 2
    [ "$#" -gt 0 ] || { echo "qa-lock: no files to lock" >&2; exit 2; }
    for f in "$@"; do
      if [ ! -f "$f" ] || [ -L "$f" ]; then echo "qa-lock: not a regular file: $f" >&2; exit 2; fi
    done
    mkdir -p "$dir"
    rm -f "$dir/files.tar" "$dir/files.sha"
    tar -cf "$dir/files.tar" -- "$@"
    shasum -- "$@" > "$dir/files.sha"
    echo "qa-lock: locked $# file(s) for $id"
    ;;
  check)
    [ -f "$dir/files.sha" ] || { echo "qa-lock: no lock for $id" >&2; exit 1; }
    if shasum -c --quiet "$dir/files.sha" >/dev/null 2>&1; then
      echo "qa-lock: QA tests of $id unchanged"
    else
      echo "qa-lock: QA tests of $id CHANGED:" >&2
      shasum -c "$dir/files.sha" 2>&1 | grep -v ': OK$' >&2 || true
      exit 1
    fi
    ;;
  restore)
    [ -f "$dir/files.tar" ] || { echo "qa-lock: no lock for $id" >&2; exit 1; }
    tar -xf "$dir/files.tar"
    echo "qa-lock: restored the QA tests of $id"
    ;;
  list)
    [ -f "$dir/files.sha" ] || { echo "qa-lock: no lock for $id" >&2; exit 1; }
    cut -c43- "$dir/files.sha"
    ;;
  clear)
    rm -rf "$dir"
    echo "qa-lock: cleared $id"
    ;;
  prune)
    [ -d "$store" ] || exit 0
    for d in "$store"/*/; do
      [ -d "$d" ] || continue
      sid="$(basename "$d")"
      if [ -n "$(git log -1 -E --format=%H --grep="^Solo-(Stage|Slice): $sid\$")" ]; then
        rm -rf "$d"
        echo "qa-lock: pruned the stale lock of $sid (its stage commit exists)"
      fi
    done
    ;;
  *)
    echo "qa-lock: unknown command: $cmd" >&2
    exit 2
    ;;
esac
