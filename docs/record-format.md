# Record format

A records file is a book of rescues, one JSON object per line. Cavalry appends to it and never edits, reorders, or deletes a line already stored.

## The input record

`cavalry capture <input-file> <records-file>` reads one JSON object from the input file. It must carry these nine fields, each a non blank text.

| Field | Meaning |
| --- | --- |
| `id` | The record's identifier, unique in the book |
| `run_ref` | The run the rescue touched |
| `rescued_role` | The role that stalled, written as a role label |
| `rescuer_role` | The role of the person who stepped in, written as a role label |
| `rescuer_kind` | Who performed the rescue, and only `human` is accepted |
| `stalled` | What stalled, in a sentence |
| `human_action` | What the person did |
| `occurred_at` | When it happened, in the form `2026-01-05T09:30:00Z`, the trailing `Z` optional |
| `outcome` | What happened after the rescue |

A role label starts with a lowercase letter and holds only lowercase letters, digits, and hyphens, such as `on-call-operator`. No field may contain a line break, since each record is stored on one line. An input may also carry `corrects`, naming an earlier record it corrects. Any other field is refused.

The committed example input is [examples/rescue.json](../examples/rescue.json).

```console
$ cat examples/rescue.json
{"human_action":"The operator rephrased the prompt and restarted the task","id":"rec-101","occurred_at":"2026-01-05T09:30:00Z","outcome":"The task finished on the next run","rescued_role":"support-operator","rescuer_kind":"human","rescuer_role":"on-call-operator","run_ref":"run-synthetic-101","stalled":"The task stalled because the prompt wording sent the worker in a circle"}
```

## The stored record

When the record passes, cavalry adds the fields of the review discipline and appends one line with its keys in sorted order.

| Field | When it is present |
| --- | --- |
| `rescue_class` | Always, the class the keyword rules chose or `unclassified` |
| `review_state` | Always on a newly stored record, one of `unreviewed`, `proposed`, or `confirmed`. An older record that omits it, as every line of `examples/records.jsonl` does, is read as `unreviewed` |
| `proposed_class` | When a trusted classification judgment proposed a class |
| `quality_flag` | When a trusted quality judgment scored the rescue below the bar, as `below-bar` |
| `confirmed_class` | On a confirmation entry, the class the review settled |
| `corrects` | On a captured record whose input named an earlier record it corrects, and on a confirmation entry, the id of the record it confirms |

```console
$ ./target/debug/cavalry capture examples/rescue.json stored.jsonl
stored rec-101 as prompt-rephrase
$ cat stored.jsonl
{"human_action": "The operator rephrased the prompt and restarted the task", "id": "rec-101", "occurred_at": "2026-01-05T09:30:00Z", "outcome": "The task finished on the next run", "rescue_class": "prompt-rephrase", "rescued_role": "support-operator", "rescuer_kind": "human", "rescuer_role": "on-call-operator", "review_state": "unreviewed", "run_ref": "run-synthetic-101", "stalled": "The task stalled because the prompt wording sent the worker in a circle"}
```

## Refusals

A refused record is never written, and the command exits with status 2 and one error line. Capturing the same record twice is refused because the id is already on the books, and a rescue an automated system performed is refused at the `rescuer_kind` check.

```console
$ ./target/debug/cavalry capture examples/rescue.json refusals.jsonl
stored rec-101 as prompt-rephrase
$ ./target/debug/cavalry capture examples/rescue.json refusals.jsonl
error: duplicate field: id is already present
$ sed 's/"rescuer_kind":"human"/"rescuer_kind":"automatic"/' examples/rescue.json > automatic.json
$ ./target/debug/cavalry capture automatic.json automatic.jsonl
error: invalid field: rescuer_kind must be human
```

A records file holding a line cavalry cannot read as a stored record is refused by every command that reads it, and nothing is written.

```console
$ echo 'not a record' > broken.jsonl
$ ./target/debug/cavalry list broken.jsonl
error: records file holds an invalid line: Expecting value: line 1 column 1 (char 0)
```
