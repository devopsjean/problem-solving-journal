# 01 - Log Error Counter (Python)

## Problem

You are given an application log file.

Each line follows this format:

```text
<timestamp> <service> <level> <message>
```

Example:

```text
2026-02-23T09:00:06Z worker ERROR queue_timeout
```

## Task

Write a script that:

1. Reads a log file path from CLI argument.
2. Counts total lines and total `ERROR` lines.
3. Counts `ERROR` lines per service.
4. Prints a JSON object with:
   - `total_lines`
   - `total_errors`
   - `errors_by_service` (sorted by count desc, then service asc)

## Constraints

- Ignore malformed lines (do not crash).
- Use Python standard library only.

## Example Command

```bash
python3 solutions/2026-02-23/01_log_error_counter.py challenges/2026-02-23/data/app.log
```
