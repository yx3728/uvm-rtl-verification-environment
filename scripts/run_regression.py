#!/usr/bin/env python3
import argparse
import subprocess
from pathlib import Path

TESTS = [
    {"name": "fifo_random_test", "seeds": [1, 7, 19, 42]},
    {"name": "fifo_random_test", "seeds": [101, 202, 303]},
]


def run(cmd: list[str], dry_run: bool) -> int:
    print("+", " ".join(cmd))
    if dry_run:
        return 0
    return subprocess.call(cmd)


def main() -> int:
    parser = argparse.ArgumentParser(description="Run FIFO UVM regressions")
    parser.add_argument("--sim", default="dryrun", help="Simulator target passed to Makefile")
    parser.add_argument("--dry-run", action="store_true", help="Print commands without executing")
    args = parser.parse_args()

    Path("logs").mkdir(exist_ok=True)
    failures = 0
    for entry in TESTS:
        for seed in entry["seeds"]:
            cmd = ["make", "test", f"SIM={args.sim}", f"TEST={entry['name']}", f"SEED={seed}"]
            failures += int(run(cmd, args.dry_run) != 0)

    print(f"regression_complete failures={failures}")
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())

