#!/usr/bin/env python3
"""Starter template for challenge 02."""

from __future__ import annotations

import csv
import json
import sys


def load_services(path: str) -> list[dict]:
    with open(path, "r", encoding="utf-8") as fh:
        data = json.load(fh)

    if not isinstance(data, list):
        return []

    output: list[dict] = []
    for item in data:
        if not isinstance(item, dict):
            continue
        output.append(item)
    return output


def filter_and_sort(services: list[dict]) -> list[dict]:
    filtered: list[dict] = []
    for svc in services:
        # TODO: implement the filtering logic from challenge 02.
        if False:
            filtered.append(svc)

    # TODO: implement sorting by error_rate desc, p95_ms desc, name asc.
    return filtered


def print_csv(rows: list[dict]) -> None:
    writer = csv.writer(sys.stdout)
    writer.writerow(["name", "owner", "p95_ms", "error_rate"])
    for row in rows:
        writer.writerow(
            [
                row.get("name", ""),
                row.get("owner", ""),
                row.get("p95_ms", ""),
                row.get("error_rate", ""),
            ]
        )


def main() -> int:
    if len(sys.argv) != 2:
        print("Usage: python3 02_json_service_filter.py <services_json>", file=sys.stderr)
        return 1

    services = load_services(sys.argv[1])
    result = filter_and_sort(services)
    print_csv(result)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
