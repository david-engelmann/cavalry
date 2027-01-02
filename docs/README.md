# Cavalry documentation

Cavalry keeps the book of rescues a person made when an automated run stalled. These pages describe the book and the commands that read and write it. Every command shown here runs from the repository root after `cargo build`, and every output block was captured from a real run.

| Page | What it covers |
| --- | --- |
| [Record format](record-format.md) | The fields a rescue record carries, the fields cavalry adds when it stores one, and the checks that refuse a record |
| [Classes and proposals](classes-and-proposals.md) | The versioned class list, keyword classification, the unclassified state, and how the proposals document counts records |
| [Review flow](review-flow.md) | The three review states, the queue, and a worked capture to confirmation session |
| [Judgment fixtures](judgment-fixtures.md) | The recorded judgment seam behind `capture --fixtures`, the fixture document, and when a judgment is trusted |

The [examples directory](../examples/README.md) holds the synthetic records the README uses and a script that reruns them. The contract in [CONTRACT.md](../CONTRACT.md) is the specification these pages summarize, and where the two disagree the contract governs.
