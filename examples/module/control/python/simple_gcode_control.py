#!/usr/bin/env python3
"""Minimal canonical G-code control example through ControlModule stdin/stdout."""

from __future__ import annotations

import json
import pathlib
import subprocess
import sys
from typing import Any


HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[3]
DAWN_BIN = ROOT / "bin" / "dawn"


def main() -> int:
    actions: list[dict[str, Any]] = [
        {"type": "gcode", "commands": ["G90", "G21", "G1 Z0.5"]},
        {"type": "gcode", "commands": ["M106", "G1 X1.0 Y1.0 F100"], "deltat": 0.05},
        {"type": "gcode", "commands": ["M107", "G4 P100"], "deltat": 0.1},
        {"terminate": True},
    ]

    proc = subprocess.Popen(
        [str(DAWN_BIN), "AMControl_bedbased.pro"],
        cwd=HERE,
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        bufsize=1,
    )

    assert proc.stdin is not None
    assert proc.stdout is not None

    pause_count = 0
    action_index = 0
    for line in proc.stdout:
        stripped = line.strip()
        if not stripped.startswith("{"):
            continue

        try:
            payload = json.loads(stripped)
        except json.JSONDecodeError:
            continue

        if payload.get("type") == "PAUSE":
            pause_count += 1
            outputs = payload.get("outputs", {})
            gcode = outputs.get("gcode", {})
            print(
                f"pause {pause_count}: time={payload.get('time')} "
                f"source={gcode.get('position')} enabled={gcode.get('laserActive')}"
            )

            action = actions[action_index] if action_index < len(actions) else {"terminate": True}
            action_index += 1
            proc.stdin.write(json.dumps(action) + "\n")
            proc.stdin.flush()
        elif payload.get("type") == "DONE":
            break

    ret = proc.wait(timeout=10)
    if ret != 0:
        print(f"dawn returned {ret}", file=sys.stderr)
        return ret
    if pause_count == 0:
        print("no pause payload received", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
