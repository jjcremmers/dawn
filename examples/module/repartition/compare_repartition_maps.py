#!/usr/bin/env python3

import re
import sys
from pathlib import Path


def parse_map(path: Path):
    block_map = {}
    current_block = None

    for raw_line in path.read_text().splitlines():
        line = raw_line.strip()

        if not line or line.startswith("<") or line == ";":
            continue

        line = line.rstrip(";")
        ints = [int(x) for x in re.findall(r"-?\d+", line)]

        if not ints:
            continue

        if current_block is not None and ints[0] not in (0, 1, 2, 3):
            block = current_block
            values = ints
        else:
            block = ints[0]
            values = ints[1:]
            current_block = block

        block_map.setdefault(block, []).extend(values)

    return block_map


def main() -> int:
    if len(sys.argv) != 3:
        print("usage: compare_repartition_maps.py expected.map actual.map", file=sys.stderr)
        return 2

    expected = parse_map(Path(sys.argv[1]))
    actual = parse_map(Path(sys.argv[2]))

    if expected != actual:
        print("repartition maps differ", file=sys.stderr)
        print(f"expected blocks: {sorted(expected)}", file=sys.stderr)
        print(f"actual blocks:   {sorted(actual)}", file=sys.stderr)

        for block in sorted(set(expected) | set(actual)):
            if expected.get(block) != actual.get(block):
                exp_count = len(expected.get(block, []))
                act_count = len(actual.get(block, []))
                print(
                    f"block {block}: expected {exp_count} ids, got {act_count}",
                    file=sys.stderr,
                )

        return 1

    print("repartition maps match")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
