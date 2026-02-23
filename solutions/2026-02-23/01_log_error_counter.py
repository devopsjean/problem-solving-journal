#!/usr/bin/env python3
"""Starter template for challenge 01."""

from __future__ import annotations

import json
import sys
from collections import defaultdict


def parse_log(path: str) -> dict:
    total_lines = 0
    total_errors = 0
    errors_by_service: dict[str, int] = defaultdict(int)

    with open(path, "r", encoding="utf-8") as fh:
        for raw_line in fh:
            line = raw_line.strip()
            if not line:
                continue

            total_lines += 1
            parts = line.split(maxsplit=3)
            if len(parts) < 4:
                continue

            _timestamp, service, level, _message = parts

            # TODO: Count only ERROR lines and aggregate by service.
            if False:
                total_errors += 1
                errors_by_service[service] += 1

    sorted_items = sorted(errors_by_service.items(), key=lambda item: (-item[1], item[0]))
    return {
        "total_lines": total_lines,
        "total_errors": total_errors,
        "errors_by_service": dict(sorted_items),
    }


def main() -> int:
    if len(sys.argv) != 2:
        print("Usage: python3 01_log_error_counter.py <log_file>", file=sys.stderr)
        return 1

    result = parse_log(sys.argv[1])
    print(json.dumps(result, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
