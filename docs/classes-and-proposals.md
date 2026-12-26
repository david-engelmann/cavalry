# Classes and proposals

Every stored record carries a rescue class, and every class with records carries one drafted hook or rule. A draft is a proposal for a person to act on. Cavalry never applies it anywhere.

## The class list

The classes live in [cavalry/classes.json](../cavalry/classes.json), a versioned list that ships with the tool. Each class has an id, a list of keywords, and the proposal text it drafts. The list also carries the proposal for records no class claims.

| Class | Keywords |
| --- | --- |
| `prompt-rephrase` | rephrase, rephrased, rephrasing, rewrote the prompt, prompt wording, unclear prompt |
| `run-interruption` | killed, interrupt, interrupted, interrupting, interruption, stopped the run, cancelled the run |
| `manual-edit` | edited, manual edit, patched, corrected the file |

## Keyword classification

At capture, cavalry joins the record's `stalled` and `human_action` texts, lowercases them, and walks the classes in list order. The first class with a keyword that stands in the text as whole words, or followed by a plural `s`, wins. A record no keyword matches is stored as `unclassified`, which reports itself in every listing rather than passing silently.

The four committed example records show each outcome.

```console
$ ./target/debug/cavalry list examples/records.jsonl
rec-001 prompt-rephrase run-synthetic-001 2026-01-01T09:00:00Z The task finished on the next run
rec-002 run-interruption run-synthetic-002 2026-01-02T11:30:00Z The bad output was removed and the run was queued again
rec-003 manual-edit run-synthetic-003 2026-01-03T14:15:00Z The file went out with the right heading
rec-004 unclassified run-synthetic-004 2026-01-04T16:45:00Z The number was explained in the note and no run was changed
```

A recorded judgment may propose a different class at capture. The keyword class still stands in `rescue_class`, and the proposal waits in `proposed_class` for review, as [Judgment fixtures](judgment-fixtures.md) shows.

## The proposals document

`cavalry propose <records-file>` prints one block for each class that has at least one counted record, in class list order, with the unclassified block last. Each block names the class and prints its drafted text.

```console
$ ./target/debug/cavalry propose examples/records.jsonl
proposal for class prompt-rephrase
Draft a hook that checks a prompt for the wording pattern in these records before a run starts and suggests clearer wording in its place. This is a proposal only and is never applied anywhere.

proposal for class run-interruption
Draft a rule that flags a run showing the pattern in these records early enough that a human no longer has to stop it by hand. This is a proposal only and is never applied anywhere.

proposal for class manual-edit
Draft a hook that validates the generated output before handover so the manual edit in these records is no longer needed. This is a proposal only and is never applied anywhere.

proposal for class unclassified
Draft a review that reads each unclassified record and proposes either a new class or wider keywords for an existing class. This is a proposal only and is never applied anywhere.
```

This output is committed as [examples/proposals.txt](../examples/proposals.txt), and the test suite holds the two byte for byte.

A record a confirmation has settled counts only through the confirmation entry, under the class the review confirmed. [Review flow](review-flow.md) shows a confirmation moving a record from one proposal block to another.
