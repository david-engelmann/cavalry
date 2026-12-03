# Judgment fixtures

Cavalry judges nothing itself. With `capture --fixtures <directory>`, it asks a judgment source for a classification and a quality score, and the source it ships is a player that answers from a directory of recorded judgments. The tool validates each answer, decides whether to trust it, and writes down what stands.

## The two judgment points

| Point | The request names | A trusted answer |
| --- | --- | --- |
| `classification` | The record id, its `stalled` and `human_action` texts, and the classes offered | A choice sets `proposed_class` and moves the record to `proposed` |
| `quality` | The record id, its `stalled`, `human_action`, and `outcome` texts | A score below the bar of 0.5 sets `quality_flag` to `below-bar` |

An answer is trusted when it is a choice or a score whose confidence reaches 0.6. An abstention, an answer below that confidence, or a missing fixture leaves the record exactly as a capture without fixtures leaves it at that point. The quality point never moves the review state.

## The fixture document

A fixture file is a JSON object with exactly four fields.

| Field | Meaning |
| --- | --- |
| `judgment_point` | `classification` or `quality` |
| `request` | The request the answer is for, matched in full against the request capture builds |
| `response` | An abstention, a score with its confidence, or a choice with its confidence and a probability for every label offered |
| `synthetic` | `true`, marking the judgment as written for this repo |

Each response kind carries exactly its own fields, and a fixture that does not validate is refused before any record is written. A classification choice may name `new-class`, which proposes that no class on the books fits.

## The committed fixtures

The [fixtures directory](../fixtures) holds one recorded judgment for each case the seam distinguishes.

| File | Record | Answer |
| --- | --- | --- |
| `classification-agree.json` | fox-001 | Chooses the class the keywords also choose, trusted |
| `classification-differ.json` | fox-002 | Chooses a different class from the keywords, trusted |
| `classification-new-class.json` | fox-003 | Chooses `new-class`, trusted |
| `classification-abstain.json` | fox-004 | Abstains |
| `classification-below-threshold.json` | fox-005 | Chooses a class with confidence under the threshold, not trusted |
| `quality-above-bar.json` | fox-001 | Scores above the bar, trusted |
| `quality-below-bar.json` | fox-003 | Scores below the bar, trusted |
| `quality-abstain.json` | fox-004 | Abstains |

## A capture through the fixtures

The record below matches the requests in `classification-new-class.json` and `quality-below-bar.json`. The keyword rules find no class, the classification judgment proposes `new-class`, and the quality judgment flags the rescue.

```console
$ mkdir judged
$ cat > judged/fox-003.json <<'EOF'
{"human_action":"The maintainer checked the source by hand and wrote a note for follow up","id":"fox-003","occurred_at":"2026-01-08T13:00:00Z","outcome":"The number was explained in the note and no run was changed","rescued_role":"dashboard-builder","rescuer_kind":"human","rescuer_role":"maintainer","run_ref":"run-synthetic-203","stalled":"A dashboard number looked odd for a reason nobody could name"}
EOF
$ ./target/debug/cavalry capture --fixtures fixtures judged/fox-003.json judged/book.jsonl
stored fox-003 as unclassified
$ cat judged/book.jsonl
{"human_action": "The maintainer checked the source by hand and wrote a note for follow up", "id": "fox-003", "occurred_at": "2026-01-08T13:00:00Z", "outcome": "The number was explained in the note and no run was changed", "proposed_class": "new-class", "quality_flag": "below-bar", "rescue_class": "unclassified", "rescued_role": "dashboard-builder", "rescuer_kind": "human", "rescuer_role": "maintainer", "review_state": "proposed", "run_ref": "run-synthetic-203", "stalled": "A dashboard number looked odd for a reason nobody could name"}
$ ./target/debug/cavalry queue judged/book.jsonl
fox-003 unclassified run-synthetic-203 2026-01-08T13:00:00Z The number was explained in the note and no run was changed awaiting confirmation as new-class and flagged below-bar
```

The stored record keeps the keyword class in `rescue_class` and carries the judgment beside it in `proposed_class` and `quality_flag`.

Since `new-class` names no class on the books, a confirmation cannot name it. A reviewer either confirms the record as `unclassified`, or adds a class to [cavalry/classes.json](../cavalry/classes.json), rebuilds cavalry with `cargo build` (the binary embeds the class list at compile time), and then runs `cavalry confirm` naming that class. Adding the class alone leaves the record in the queue until a confirmation entry settles it.
