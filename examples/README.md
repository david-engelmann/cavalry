# Examples

Every file here is synthetic and written for this repo. The README and the [documentation](../docs/README.md) run their commands against these files.

| File | What it holds |
| --- | --- |
| [records.jsonl](records.jsonl) | A book of four stored records, one in each shipped class and one unclassified |
| [proposals.txt](proposals.txt) | The output of `cavalry propose examples/records.jsonl`, held byte for byte by the test suite |
| [rescue.json](rescue.json) | One input record for `cavalry capture` |
| [check.sh](check.sh) | A script that reruns the examples and compares the results |

## Rerun the examples

From the repository root, after `cargo build`.

```console
$ ./examples/check.sh
ok propose matches examples/proposals.txt
ok list prints the four example records
ok queue holds all four example records awaiting review
ok capture stores examples/rescue.json as prompt-rephrase
ok fixture capture, confirm, and an empty queue
all example checks passed
```

The script writes only to a scratch directory it removes on exit, and it exits with a non zero status on the first result that differs. Set `CAVALRY` to point it at a binary other than `./target/debug/cavalry`.
