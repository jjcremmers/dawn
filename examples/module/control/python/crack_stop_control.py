#!/usr/bin/env python3
"""Stop when the exported crack length first exceeds a threshold."""

from pathlib import Path

from dawn_control import dawn


HERE = Path(__file__).resolve().parent
THRESHOLD = 1.0e-8
MAX_STEPS = 50


def cracklength(result):
    return result["snapshot"]["outputs"]["globals"].get("cracklength", 0.0)


env = dawn.control(str(HERE / "crack_stop.pro"), seed=0, options={"quiet": True})

try:
    result = env.reset()

    for step in range(MAX_STEPS + 1):
        if not result["ok"]:
            raise RuntimeError(result)

        value = cracklength(result)
        print(f"step={step} time={result['snapshot']['time']} cracklength={value}")

        if value > THRESHOLD:
            env.step({"terminate": True})
            print(f"stopped: cracklength > {THRESHOLD}")
            break

        result = env.step({"dt_scale": 1.0})
    else:
        env.step({"terminate": True})
        print(f"stopped: threshold not reached after {MAX_STEPS} steps")
finally:
    env.close()
