# 02 - JSON Service Filter (Python)

## Problem

You are given a JSON file containing a list of service health objects.

## Task

Write a script that:

1. Reads a JSON file path from CLI argument.
2. Filters services where:
   - `status == "active"` and
   - (`p95_ms > 300` or `error_rate > 0.02`)
3. Sorts filtered services by:
   - `error_rate` desc
   - `p95_ms` desc
   - `name` asc
4. Prints CSV to stdout with header:
   - `name,owner,p95_ms,error_rate`

## Constraints

- Skip malformed objects safely.
- Use Python standard library only.

## Example Command

```bash
python3 solutions/2026-02-23/02_json_service_filter.py challenges/2026-02-23/data/services.json
```
