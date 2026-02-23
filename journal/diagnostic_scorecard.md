# Diagnostic Scorecard

Use this before each focused prep cycle to identify gaps quickly.

## Scoring Rule

- Score each item from `0` to `2`.
- `0`: cannot solve or explain.
- `1`: partial solve, frequent hint/debug dependency.
- `2`: can solve and explain confidently within time.

## A. Python Practical Coding

| Item | Score (0-2) | Evidence |
|---|---:|---|
| File I/O (`open`, line loop) |  |  |
| String parsing (`split`, `strip`) |  |  |
| Dictionary counting/sorting |  |  |
| JSON load/transform |  |  |
| CLI args (`sys.argv`) |  |  |
| Error handling (`try/except`) |  |  |
| Output formatting (JSON/CSV) |  |  |

Subtotal: `/14`

## B. Bash Foundations

| Item | Score (0-2) | Evidence |
|---|---:|---|
| Quoting (`"$var"`) |  |  |
| Strict mode (`set -euo pipefail`) |  |  |
| Conditionals (`[[ ]]`, `if`) |  |  |
| Looping (`for`, `while`) |  |  |
| Functions and return codes |  |  |
| Pipeline tools (`grep`, `awk`, `sort`, `uniq`) |  |  |
| Basic file checks (`-f`, `-d`) |  |  |
| Fail-safe behavior on empty input |  |  |

Subtotal: `/16`

## C. DevOps Open-Ended Thinking

| Item | Score (0-2) | Evidence |
|---|---:|---|
| CI/CD pipeline explanation (7 lines) |  |  |
| Rollback strategy with trigger criteria |  |  |
| Incident response sequence |  |  |
| Monitoring/alerting minimum design |  |  |
| Tradeoff explanation (speed vs safety) |  |  |

Subtotal: `/10`

## D. Time and Code Quality

| Item | Score (0-2) | Evidence |
|---|---:|---|
| Reads requirements before coding |  |  |
| Finishes at least one problem end-to-end in time |  |  |
| Names variables clearly |  |  |
| Handles malformed input without crashing |  |  |
| Leaves 10+ min for review |  |  |

Subtotal: `/10`

## Total

- Python: `/14`
- Bash: `/16`
- DevOps Design: `/10`
- Execution Quality: `/10`
- Grand Total: `/50`

## Interpretation

- `0-24`: foundation-first mode.
- `25-37`: mixed mode (foundation + timed drills).
- `38-50`: timed drill-first mode with short gap patching.

## Next Actions

1. Circle top 3 lowest-scoring items.
2. Attach one concrete exercise per gap.
3. Re-run this sheet after 3 days.
