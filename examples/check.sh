#!/usr/bin/env bash
# Rerun the committed examples and compare each result with the
# committed output or the output the README shows. Run from the
# repository root after cargo build. Every file this script writes
# goes to a scratch directory that is removed on exit.
set -euo pipefail

cavalry="${CAVALRY:-./target/debug/cavalry}"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT

fail() {
  echo "FAIL $1" >&2
  exit 1
}

"$cavalry" propose examples/records.jsonl > "$scratch/proposals.txt"
cmp -s "$scratch/proposals.txt" examples/proposals.txt || fail "propose differs from examples/proposals.txt"
echo "ok propose matches examples/proposals.txt"

[ "$("$cavalry" list examples/records.jsonl | wc -l | tr -d ' ')" = 4 ] || fail "list does not print four records"
echo "ok list prints the four example records"

[ "$("$cavalry" queue examples/records.jsonl | grep -c ' awaiting review$')" = 4 ] || fail "queue does not hold all four records"
echo "ok queue holds all four example records awaiting review"

[ "$("$cavalry" capture examples/rescue.json "$scratch/book.jsonl")" = "stored rec-101 as prompt-rephrase" ] || fail "capture of examples/rescue.json"
echo "ok capture stores examples/rescue.json as prompt-rephrase"

cat > "$scratch/fox-001.json" <<'JSON'
{"human_action":"The operator rephrased the prompt and restarted the task","id":"fox-001","occurred_at":"2026-01-06T10:00:00Z","outcome":"The task finished on the next run","rescued_role":"support-operator","rescuer_kind":"human","rescuer_role":"on-call-operator","run_ref":"run-synthetic-201","stalled":"The task stalled because the prompt wording sent the worker in a circle"}
JSON
echo '{"record":"fox-001","class":"prompt-rephrase"}' > "$scratch/confirm.json"
"$cavalry" capture --fixtures fixtures "$scratch/fox-001.json" "$scratch/review.jsonl" > /dev/null
"$cavalry" queue "$scratch/review.jsonl" | grep -q 'awaiting confirmation as prompt-rephrase$' || fail "fixture capture did not propose prompt-rephrase"
[ "$("$cavalry" confirm "$scratch/confirm.json" "$scratch/review.jsonl")" = "confirmed fox-001 as prompt-rephrase" ] || fail "confirm"
after="$("$cavalry" queue "$scratch/review.jsonl")" || fail "queue exited non zero after confirm"
[ -z "$after" ] || fail "queue not empty after confirm"
echo "ok fixture capture, confirm, and an empty queue"

echo "all example checks passed"
