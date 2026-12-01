#!/bin/bash
# End-to-end tests of the solo gate (pre-commit, pre-merge-commit, guard, qa-lock).
# Run after any change to templates/pre-commit.sh, solo-guard.sh or scripts/qa-lock.sh:
#   ~/.claude/skills/solo/scripts/test-gate.sh      (needs git, node, jq; uses a temp dir)
SK="$HOME/.claude/skills/solo"
T="$(mktemp -d)/gate-e2e"
L="$SK/scripts/qa-lock.sh"
pass=0; fail=0
ok()  { if [ "$1" = "$2" ]; then echo "  ✓ $3"; pass=$((pass+1)); else echo "  ✗ $3 (got: $1, want: $2)"; fail=$((fail+1)); fi; }
try() { if git "$@" >/dev/null 2>&1; then echo allowed; else echo blocked; fi; }
guard() { printf '%s' "$1" | CLAUDE_PROJECT_DIR="$T" .claude/hooks/solo-guard.sh | grep -q '"ask"' && echo ask || echo pass; }
bj() { jq -nc --arg c "$1" '{tool_name:"Bash",tool_input:{command:$c}}'; }
ej() { jq -nc --arg p "$1" '{tool_name:"Edit",tool_input:{file_path:$p}}'; }
good='export function total(items) { return items.reduce((s, i) => s + i.amount, 0); }'
bad='export function total() { return 0; }'

rm -rf "$T"; mkdir -p "$T"; cd "$T" || exit 1
git init -q; git config user.email t@t; git config user.name t
mkdir -p src tests scripts .githooks .claude/hooks
echo '{ "name": "t", "type": "module" }' > package.json
echo "$good" > src/total.js
printf '%s\n' "import test from 'node:test'; import assert from 'node:assert';" "import { total } from '../src/total.js';" "test('two', () => assert.equal(total([{amount: 2}, {amount: 3}]), 5));" > tests/smoke.test.js
sed -e '/^run format/d' -e '/^run lint/d' -e '/^run types/d' -e '/^run build/d' -e 's#^run tests .*#run tests node --test tests/#' "$SK/templates/gate.sh" > scripts/gate.sh
cp "$SK/templates/pre-commit.sh" .githooks/pre-commit; cp "$SK/templates/pre-merge-commit.sh" .githooks/pre-merge-commit
cp "$SK/templates/solo-guard.sh" .claude/hooks/solo-guard.sh; cp "$SK/templates/claude-settings.json" .claude/settings.json
chmod +x scripts/gate.sh .githooks/* .claude/hooks/solo-guard.sh; git config core.hooksPath .githooks
git add -A
echo "== commit forms"
ok "$(try commit -qm 'skeleton: walking skeleton (node)')" allowed "green gate, clean tree"
echo "$bad" > src/total.js; git add -A
ok "$(try commit -qm x)" blocked "red gate"
ok "$(try -c user.name=x commit -qm x)" blocked "red gate via git -c … commit"
echo "$good" > src/total.js
ok "$(try commit -qm x)" blocked "broken code staged, working copy fixed (round-2 #1)"
git add -A; git reset -q
echo "$bad" > src/total.js
ok "$(try commit -qam x)" blocked "commit -a with red code"
echo "$good" > src/total.js; echo '// note' >> src/total.js
ok "$(try commit -qam 'chore: note')" allowed "commit -a, green, tracked changes go in"
touch stray.txt
ok "$(try commit -q --allow-empty -m x)" blocked "untracked file in the tree"
ok "$(SOLO_GATE_SKIP=1 git commit -q --allow-empty -m wip >/dev/null 2>&1 && echo allowed || echo blocked)" allowed "SOLO_GATE_SKIP skips the tree check and the gate"
rm stray.txt; chmod -x scripts/gate.sh
ok "$(try commit -q --allow-empty -m x)" blocked "gate.sh not executable"
chmod +x scripts/gate.sh

echo "== QA lock"
printf '%s\n' "import test from 'node:test'; test('s02', () => {});" > tests/s02.test.js
"$L" lock S02 tests/s02.test.js >/dev/null
ok "$(SOLO_GATE_SKIP=1 git commit -q --allow-empty -m x >/dev/null 2>&1 && echo allowed || echo blocked)" blocked "locked test not staged (even with SOLO_GATE_SKIP)"
echo '// weakened' >> tests/s02.test.js; git add tests/s02.test.js; "$L" restore S02 >/dev/null
ok "$(SOLO_GATE_SKIP=1 git commit -qm x >/dev/null 2>&1 && echo allowed || echo blocked)" blocked "weakened version staged"
cp tests/s02.test.js $T.s02-copy; rm tests/s02.test.js; ln -s $T.s02-copy tests/s02.test.js; git add tests/s02.test.js
ok "$(SOLO_GATE_SKIP=1 git commit -qm x >/dev/null 2>&1 && echo allowed || echo blocked)" blocked "locked test staged as a symlink"
rm tests/s02.test.js; "$L" restore S02 >/dev/null; rm -f $T.s02-copy; git add tests/s02.test.js
ok "$(guard "$(ej "$T/tests/s02.test.js")")" ask "guard: edit of a locked test"
ok "$(guard "$(bj "$L lock S02 tests/s02.test.js")")" ask "guard: re-lock over an active lock"
ok "$(guard "$(bj "$L clear S02")")" ask "guard: clear before the slice commit"
ok "$(guard "$(bj "$L lock S03 tests/s03.test.js")")" pass "guard: first lock of a new slice"
ok "$(try commit -qm 'slice(S02): x' -m 'Solo-Slice: S02')" allowed "exact locked test staged"
ok "$(guard "$(bj "$L clear S02")")" pass "guard: clear after the slice commit"
echo '// later change' >> tests/s02.test.js; git add -A
ok "$(try commit -qm 'qa: x')" allowed "stale lock is ignored after its slice commit"
ok "$("$L" prune | grep -c pruned)" 1 "prune removes the stale lock"

echo "== stage trailer (Solo-Stage)"
printf '%s\n' "import test from 'node:test'; test('s05', () => {});" > tests/s05.test.js
"$L" lock S05 tests/s05.test.js >/dev/null
ok "$(guard "$(bj "$L clear S05")")" ask "guard: clear before the stage commit"
git add -A
ok "$(try commit -qm 'stage(S05): x' -m 'Solo-Stage: S05')" allowed "stage commit with the exact locked test"
ok "$(guard "$(bj "$L clear S05")")" pass "guard: clear after the stage commit"
echo '// later change' >> tests/s05.test.js; git add -A
ok "$(try commit -qm 'qa: y')" allowed "stale stage lock is ignored after its stage commit"
ok "$("$L" prune | grep -c pruned)" 1 "prune removes the stale stage lock"

echo "== merge commit"
git checkout -q -b side; echo "$bad" > src/total.js; git commit -q --no-verify -am "side: red"; git checkout -q -
echo '// main' >> tests/smoke.test.js; git commit -qam "main: change"
ok "$(git merge -q --no-edit side >/dev/null 2>&1 && echo allowed || echo blocked)" blocked "merge commit with red code (pre-merge-commit)"
git merge --abort 2>/dev/null; git reset -q --hard

echo "== snapshot / changed"
printf 'b\n' > zz.txt; printf 'a\n' > aa.txt; echo '// staged only' >> src/total.js; git add src/total.js
"$L" snapshot S04 >/dev/null
ok "$("$L" changed S04 | wc -l | tr -d ' ')" 0 "no change by QA → empty (whole-record sort)"
git reset -q src/total.js; git checkout -q -- src/total.js
ok "$("$L" changed S04 | tr '\n' ' ')" "src/total.js " "a staged-only change undone is seen"
echo x > "tests/тест-ü.test.js"
ok "$("$L" changed S04 | grep -c 'тест-ü')" 1 "a non-ASCII file name is reported as is"
"$L" clear S04 >/dev/null; rm -f zz.txt aa.txt "tests/тест-ü.test.js"

echo "== guard: the words of a Bash command"
ok "$(guard "$(bj 'ls .git/solo-qa; cat .git/solo-qa/*/files.sha | head')")" pass "guard: a read of the QA locks"
ok "$(guard "$(bj "python3 - <<'EOF'
s = 'git commit -n .git/solo-qa core.hooksPath=/dev/null SOLO_GATE_SKIP=1'
EOF")")" pass "guard: the body of a heredoc is data"
ok "$(guard "$(bj 'sed -n 1,5p docs/PLAN.md | grep -n commit')")" pass "guard: -n and commit in other commands"
ok "$(guard "$(bj 'git commit -m "Fix the -n check of .githooks/" -m "Solo-Stage: S01"')")" pass "guard: -n in a commit message"
ok "$(guard "$(bj 'git config core.hooksPath .githooks')")" pass "guard: the hooks path set to .githooks"
ok "$(guard "$(bj 'cd "$(mktemp -d)" && git init -q && git -c core.hooksPath=/dev/null commit -qm x')")" pass "guard: a demo repo in a temp folder"
ok "$(guard "$(bj 'scripts/gate.sh && .githooks/pre-commit; echo $?')")" pass "guard: a run of the gate"
ok "$(guard "$(bj 'git commit -qnm x')")" ask "guard: -n in a flag cluster of git commit"
ok "$(guard "$(bj 'git commit "--no-verify" -m x')")" ask "guard: --no-verify in quotes"
ok "$(guard "$(bj 'git commit -m "Привет — тест" --no-verify')")" ask "guard: --no-verify after a UTF-8 message"
ok "$(guard "$(bj 'SOLO_GATE_SKIP=1 git commit -m x')")" ask "guard: SOLO_GATE_SKIP"
ok "$(guard "$(bj 'git -c core.hooksPath=/dev/null commit -m x')")" ask "guard: git -c core.hooksPath"
ok "$(guard "$(bj 'git merge --no-verify side')")" ask "guard: git merge --no-verify"
ok "$(guard "$(bj 'rm -rf .git/solo-qa/S02')")" ask "guard: a removal of a QA lock"
ok "$(guard "$(bj "sed -i '' 's/run/#run/' scripts/gate.sh")")" ask "guard: sed -i on the gate"
ok "$(guard "$(bj "cat > .githooks/pre-commit <<'EOF'
exit 0
EOF")")" ask "guard: a redirection into a git hook"
ok "$(guard "$(bj 'echo "$(chmod -x .githooks/pre-commit)"')")" ask "guard: a command substitution in quotes"
ok "$(guard "$(bj 'echo "a <<EOF b"
git commit --no-verify -m x')")" ask "guard: a heredoc marker in quotes does not hide the next line"
ok "$(guard "$(bj '# see <<EOF
git commit -nm x')")" ask "guard: a heredoc marker in a comment does not hide the next line"
ok "$(guard "$(bj "git commit -m \"\$(cat <<'EOF'
Fix the -n and --no-verify checks of .githooks/
EOF
)\"")")" pass "guard: a heredoc in a command substitution in quotes is data"
ok "$(guard "$(bj 'cat <<< "x"; git commit -m y')")" pass "guard: a here-string is not a heredoc"
ok "$(guard "$(bj 'ls /tmp/x; git -c core.hooksPath=/dev/null commit -m x')")" ask "guard: a temporary path in another command"
ok "$(guard "$(bj 'echo $TMPDIR; git config core.hooksPath /dev/null')")" ask "guard: TMPDIR in another command"
ok "$(guard "$(bj 'cd /tmp/x && cd /Users/me/p && git config core.hooksPath /dev/null')")" ask "guard: the last cd is not temporary"
ok "$(guard "$(bj 'git -C /tmp/demo -c core.hooksPath=/dev/null commit -m x')")" pass "guard: git -C a temporary folder"
ok "$(guard "$(bj 'S=/private/tmp/x/scratchpad && cd $S/repo && git -c core.hooksPath=/dev/null commit -m x')")" pass "guard: cd to a variable of a temporary folder"
ok "$(guard "$(bj 'd=$(mktemp -d) && git -C "$d" config core.hooksPath /dev/null')")" pass "guard: git -C a folder from mktemp"

echo "== guard without jq (notebook)"
P="$T/.nojq"; mkdir -p "$P"; for t in /usr/bin/sed /usr/bin/grep /usr/bin/git /usr/bin/cut /usr/bin/head /usr/bin/tr /bin/cat /usr/bin/basename; do ln -s "$t" "$P/"; done
out="$(printf '%s' "{\"tool_name\":\"NotebookEdit\",\"tool_input\":{\"notebook_path\":\"$T/.githooks/x.ipynb\"}}" | PATH="$P" CLAUDE_PROJECT_DIR="$T" /bin/bash .claude/hooks/solo-guard.sh)"
ok "$(printf '%s' "$out" | grep -c '"ask"')" 1 "NotebookEdit path read without jq"
rm -rf "$P"

echo "== ids"
ok "$("$L" clear '../..' >/dev/null 2>&1; echo $?)" 2 "path traversal id refused"
echo; echo "passed $pass, failed $fail"
[ "$fail" = 0 ]
