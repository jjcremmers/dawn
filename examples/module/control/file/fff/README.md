# FFF File-Control Warping Check

This example is intentionally simple: a thin wall made of multiple stacked lines.
The generated NDJSON uses one G-code command per record; `ControlModule`
drains zero-time records internally until it reaches the next timed action.

It is prepared in two variants so you can check whether base release changes warping:

- `AMControl_locked.pro` : base remains locked for the full run.
- `AMControl.pro` : identical run, but end actions include `{"baseplate":"release"}`.

## Run

```bash
cd examples/module/control/file/fff

# Baseline: base locked
../../../../../bin/dawn AMControl_locked.pro

# Comparison: release base support near the end
../../../../../bin/dawn AMControl.pro
```

## Compare

Use the VTK outputs in `vtk/` (`vtk/AMControl_locked*.vtu`, `vtk/AMControl_release*.vtu`) and compare displacement/stress near the end of the run.

- `AMControl_locked` should keep the plate fixed.
- `AMControl` (release) should allow additional relaxation/warping after release.

## Regenerate actions

```bash
cd examples/module/control/file/fff
python3 ../../../../../src/python/control/gcode_time_control.py \
  --gcode wall.gcode \
  --config time_control_release.json \
  --output actions_release.ndjson

python3 ../../../../../src/python/control/gcode_time_control.py \
  --gcode wall.gcode \
  --config time_control_locked.json \
  --output actions_locked.ndjson
```
