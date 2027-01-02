# Review flow

The book answers one practical question for a reviewer, which records still need a human decision. This page follows a record from capture to a settled confirmation.

## Review states

| State | How a record gets there | Waits in the queue |
| --- | --- | --- |
| `unreviewed` | Captured with no trusted classification judgment, the state of every capture without `--fixtures` | Yes, as awaiting review |
| `proposed` | Captured with a trusted classification judgment that proposed a class | Yes, as awaiting confirmation of the proposed class |
| `confirmed` | Written by `cavalry confirm` as a new entry beside the record it settles | No, and the record it settles leaves the queue too |

A record with the `below-bar` quality flag carries that standing at the end of its queue line. The flag alone never moves a record between states.

## The queue

`cavalry queue <records-file>` prints the records that still wait, each with the list fields and the reason it waits.

```console
$ ./target/debug/cavalry queue examples/records.jsonl
rec-001 prompt-rephrase run-synthetic-001 2026-01-01T09:00:00Z The task finished on the next run awaiting review
rec-002 run-interruption run-synthetic-002 2026-01-02T11:30:00Z The bad output was removed and the run was queued again awaiting review
rec-003 manual-edit run-synthetic-003 2026-01-03T14:15:00Z The file went out with the right heading awaiting review
rec-004 unclassified run-synthetic-004 2026-01-04T16:45:00Z The number was explained in the note and no run was changed awaiting review
```

## Confirming a proposal

`cavalry confirm <confirmation-file> <records-file>` takes a JSON object with exactly two fields, `record` naming a record in the `proposed` state and `class` naming a class on the books or `unclassified`. It appends one confirmation entry whose id is the record's id with `--confirmed` added, and edits nothing already stored.

The session below captures a rescue the keyword rules read as `run-interruption`, while the recorded judgment in [fixtures/classification-differ.json](../fixtures/classification-differ.json) proposes `manual-edit`. The reviewer confirms the proposal.

```console
$ mkdir review
$ cat > review/fox-002.json <<'EOF'
{"human_action":"The reviewer killed the run and removed the bad output","id":"fox-002","occurred_at":"2026-01-07T08:00:00Z","outcome":"The run was queued again","rescued_role":"report-writer","rescuer_kind":"human","rescuer_role":"reviewer","run_ref":"run-synthetic-202","stalled":"The run kept writing to the wrong output and would not stop"}
EOF
$ ./target/debug/cavalry capture --fixtures fixtures review/fox-002.json review/book.jsonl
stored fox-002 as run-interruption
$ ./target/debug/cavalry queue review/book.jsonl
fox-002 run-interruption run-synthetic-202 2026-01-07T08:00:00Z The run was queued again awaiting confirmation as manual-edit
$ echo '{"record":"fox-002","class":"manual-edit"}' > review/confirm.json
$ ./target/debug/cavalry confirm review/confirm.json review/book.jsonl
confirmed fox-002 as manual-edit
$ ./target/debug/cavalry queue review/book.jsonl
$ ./target/debug/cavalry list review/book.jsonl
fox-002 run-interruption run-synthetic-202 2026-01-07T08:00:00Z The run was queued again
fox-002--confirmed run-interruption run-synthetic-202 2026-01-07T08:00:00Z The run was queued again
$ ./target/debug/cavalry propose review/book.jsonl
proposal for class manual-edit
Draft a hook that validates the generated output before handover so the manual edit in these records is no longer needed. This is a proposal only and is never applied anywhere.
```

The queue is empty after the confirmation. The list still shows both lines with the keyword class, because nothing stored is rewritten. The confirmation entry carries `confirmed_class` as `manual-edit`, and the proposals document counts the rescue under that class only.

## What confirm refuses

A refused confirmation writes nothing and exits with status 2.

- A record in the `unreviewed` state carries no proposal, so it cannot be confirmed. A capture without `--fixtures` always stores `unreviewed`.
- A record already confirmed cannot be confirmed again.
- The `new-class` label a judgment may propose names no class on the books, so a confirmation cannot settle on it. Adding a class is a change to [cavalry/classes.json](../cavalry/classes.json).

```console
$ ./target/debug/cavalry capture examples/rescue.json unreviewed.jsonl
stored rec-101 as prompt-rephrase
$ echo '{"record":"rec-101","class":"prompt-rephrase"}' > confirm.json
$ ./target/debug/cavalry confirm confirm.json unreviewed.jsonl
error: record carries no proposal under review: rec-101
```
