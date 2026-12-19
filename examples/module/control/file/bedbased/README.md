# File-Based Control Example

This folder contains bed-based `ControlModule` examples driven by an NDJSON action file. Each line contains one logical action, and the runtime drains consecutive zero-time records until it reaches the next time-advancing action.

## Run

```
cd examples/module/control/file/bedbased
# run from this directory so the relative action file path resolves
dawn AMControl.pro
```

## Checkpoint / Resume

`AMControl.pro` is now checkpoint-enabled directly:

```bash
cd examples/module/control/file/bedbased
dawn AMControl.pro
```

That writes:

- `checkpoints/AMControl.cycle0000000000.h5` after initialization
- one new checkpoint per accepted step after that

To resume after an interrupted run, edit `AMControl.pro` and set:

```pro
checkpoint.resumeFrom = "latest";
```

Then rerun:

```bash
cd examples/module/control/file/bedbased
dawn AMControl.pro
```

On resume, the model state, AM mesh state, G-code reader state, and file-control
cursor are restored from the newest `checkpoints/AMControl.cycle*.h5` file.

For a fresh run again, switch `checkpoint.resumeFrom` back to `""`.

## Generate Actions

Use the helper script to convert a G-code file into `actions.ndjson` with
computed `deltat` values:

```
cd examples/module/control/file/bedbased
python3 ../../../../../src/python/control/gcode_time_control.py \
  --gcode 02_Lshape.gcode \
  --config ../../../../../src/python/control/time_control.json \
  --output actions.ndjson
```

Notes:
- Feed rates are treated as mm/min, so `deltat = distance / (F/60)`.
- Dwell uses `G4 P` (milliseconds) or `G4 S` (seconds).
- The `commands.skip` list omits commands entirely.
- Set `travel_resolution` (mm) to pick a target travel distance per step. The
  generator snaps `deltat` so each XY move ends exactly on a step boundary
  (avoids corner drift).
- Use `source_toggle` to set the step time for `M106/M107`.
- Config is grouped into `start`, `deltat`, `commands`, and `end` sections.
- `end.end_dwell` appends a fixed dwell.
- `end.baseplate` attaches `{"baseplate":"release"}` or
  `{"baseplate":"lock"}` to the final G-code action before termination.
- `end.append_terminate` adds a final `{"terminate": true}` action.

## Action File

`actions.ndjson` contains one JSON object per line. In this setup, the source starts OFF and `deltat` is only set on actions that should advance the solver:

```
{"type": "gcode", "commands": ["G90"]}
{"type": "gcode", "commands": ["G21"]}
{"type": "gcode", "commands": ["G1 F150"]}
{"type": "gcode", "commands": ["G1 Z0.5"]}
{"type": "gcode", "commands": ["G1 X2.5 Y2.5"], "deltat": 1.4142135623730951}
{"type": "gcode", "commands": ["M106 S1000"]}
{"type": "gcode", "commands": ["G1 X7.5 Y2.5 F100"], "deltat": 0.12}
...
{"type": "gcode", "commands": ["M107"]}
{"type": "gcode", "commands": ["G4 S25"], "deltat": 10.0}
{"type": "gcode", "commands": ["G4 P200"], "deltat": 0.2, "baseplate": "release"}
{"terminate": true}
```

Notes:
- Lines starting with `#` are ignored.
- Source power: `M106` without `S` uses `processStrategy.power` of `AMControl.pro`
  (10000 = 10 W in the mm, s, N units); an `S` value is used directly as the power
  in the same units, without scaling (`M106 S1000` = 1 W).
- `{"terminate": true}` ends the simulation.
- `{"baseplate":"release"}` releases base support with auto-anchors.
  Keep it on the final G-code action (same JSON line).
- Zero-time actions are applied immediately and drained by `ControlModule`
  before the next timed action triggers a solver step.
- With `triggers.mode = "event"`, the model pauses when injected G-code finishes.
- VTK output is written under `vtk/` in this folder via `prefix = "vtk/$(CASE_NAME)"`.

## Folder Contents

Source/example files in this folder are:
- `AMControl.pro`
- `actions.ndjson`
- `02_Lshape.gcode`
- `P.gcode`
- `line_actions.ndjson`

Generated output such as `AMControl.log`, `control_output/`, `vtk/`, and `checkpoints/` can appear after running the examples and can be removed safely.
