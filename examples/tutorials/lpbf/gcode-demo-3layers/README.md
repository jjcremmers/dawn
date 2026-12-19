# G-code demo at LPBF scale: three layers of Ti6Al4V

The pattern of the general G-code demo (`examples/gcode-demo`: a rectangle, a
circle and a mixed layer with lines, arcs, dwells, relative moves and `G92`),
scaled by 0.1 onto a 1 x 1 mm powder bed, with the Ti6Al4V model and the
process parameters of the single melt line of the paper (`../single-line`).
The same path runs with the thermal and with the thermo-mechanical model, and
it can be read either directly from the G-code file or as NDJSON actions sent
by the ControlModule.

| File | Content |
|---|---|
| `gcode_demo_lpbf.gcode` | the source path (three layers) |
| `gcode_demo_lpbf_thermal.pro` | thermal model, path read from the G-code file |
| `gcode_demo_lpbf_thermomech.pro` | thermo-mechanical model, path read from the G-code file |
| `gcode_demo_lpbf_thermal_ndjson.pro` | thermal model, path sent as NDJSON actions |
| `gcode_demo_lpbf_thermomech_ndjson.pro` | thermo-mechanical model, path sent as NDJSON actions |
| `gcode_demo_lpbf.ndjson` | the actions, made from the G-code with `gcode_time_control.py` |
| `gcode_time_control.py` | G-code to NDJSON converter (Python 3, standard library only) |
| `time_control_lpbf.json` | converter settings for this example |
| `material/` | material and thermal boundary conditions (as `../single-line`) |
| `empty_mesh.dat` | empty mesh file: the bed-based model builds its own mesh |

All inputs use mm, s, tonne and N (stress in MPa, energy in mJ, power in mW,
temperature in K). Dawn does not convert units: 116 W is `1.16e5` in
`processStrategy.power` and in `M106 S1.16e5`.

## Model and process

| | |
|---|---|
| powder bed | 1.0 x 1.0 mm, three layers of 50 um (Z = 0.05, 0.10, 0.15 mm); the base plate is not meshed (Robin condition at the bottom) |
| mesh | 20 um in the plane, 3 elements per layer (`elementHeight = 0.02`), 7500 elements per layer |
| laser | 116 W at 464 mm/s (0.25 J/mm), `NormalizedGaussianSource` with 1/e^2 radius 40 um, absorptivity 0.6 (70 W absorbed), decay in depth 1/`halfWidth` + `attenuation` = 26.7 1/mm, 10 source positions per time step along the path |
| jumps | `G0` at 5000 mm/s (galvo jump, source off) |
| boundary conditions | convection, radiation and evaporation at the top with phase-dependent surface properties; bed, base and chamber at 383 / 383 / 313 K; base plate `baseConvCoefficient = 100` mW/(mm^2 K) |
| material | powder / melt / solid with temperature-dependent properties, melting point 1903 K, mushy range 100 K, latent heat 290 kJ/kg (`apparentCp`), melt-fraction relaxation `etaZeta = 20` K |
| thermo-mechanical | `AMThermoSmallStrainCont` with B-bar, `ThermoMech3PhasesConsistent` (viscoelastic melt, viscoplastic solid, compliant powder with E = 120 MPa), mechanical dissipation as heat source |
| time step | adaptive: initial 1e-5 s, `optIter = 6`, at most 1e-3 s (in the dwells); about 2.8e-5 s (13 um of path) during the scans |

Timeline (source on in bold):

| t [ms] | |
|---|---|
| **0 - 5.17** | layer 1: rectangle |
| 5.17 - 30.23 | dwell 25 ms, layer 2 spread, jump |
| **30.23 - 33.62** | layer 2: circle |
| 33.62 - 58.72 | dwell 25 ms, layer 3 spread, `G92`, jump |
| **58.72 - 64.04** | layer 3: mixed pattern |
| 64.04 - 114.04 | cooling 50 ms |

Laser on for 13.88 ms: 1609.6 mJ commanded, 965.8 mJ absorbed. The log
shows the commanded energy of every step (`energyAudit = true`):
`grep energyAudit <case>.log`, the last `Ecum` is the total.

## Pattern

The commands of `examples/gcode-demo`, with the coordinates divided by 10.
The feed rate of the scans is `F27840` (mm/min, = 464 mm/s).

- **Layer 1 (Z = 0.05 mm)**: rectangle (0.2,0.2) -> (0.8,0.2) -> (0.8,0.8) ->
  (0.2,0.8) -> (0.2,0.2) with four `G1` moves, 2.4 mm. The first `G0` sets the
  start position (the first XY position of a G-code is a jump without travel
  time).
- **Layer 2 (Z = 0.10 mm)**: `G4 P25` (25 ms between the layers), jump with
  `G0`, full circle around (0.5,0.5) with radius 0.25 mm from two `G3` half
  arcs (`I/J` form).
- **Layer 3 (Z = 0.15 mm)**: `G4 P25`; `G92 X0 Y0` moves the source to (0,0)
  (source off; unlike on a printer, the coordinate system is not shifted);
  `M106 S1.16e5` switches the source on with the power from the G-code; L
  (0.1,0.5) -> (0.5,0.5) -> (0.5,0.9); `G4 P0.1` dwell with the source on at
  the corner (0.1 ms, about 0.6 times the time the spot needs to pass a point);
  `G2` quarter arc to (0.6,0.8); `G1` to (0.9,0.8); `G91` relative move
  `Y-0.3` to (0.9,0.5), `G90`; `G3` quarter arc to (0.8,0.6); closing line to
  (0.1,0.5), which crosses the vertical leg of the L and runs onto its first
  segment (remelting).
- **End**: `G4 P50`, 50 ms cooling.

`G1 Z...` adds a new powder layer at once (Z moves take no time). `M104`
(nozzle temperature) is read but has no effect in the bed-based model;
`M140`/`M190` set the temperature of new powder only if
`thermalBoundaryConditions.bedTemperature` is not set (here it is set, 383 K).
Commands such as `M17`, `M115`, `M114`, `M201`, `M203`, `M220`, `M73`, `M117`,
`M400` and `M84` are accepted and skipped.

## Running

From this folder, with Dawn's `bin/` in the `PATH`:

```bash
mkdir -p output checkpoints          # Dawn does not create them
dawn gcode_demo_lpbf_thermal.pro
dawn gcode_demo_lpbf_thermomech.pro
```

and in the same way the two `_ndjson.pro` inputs. Runtimes on a laptop
(Intel Core i5-1335U, one core), estimated from the first layer:

| Input | Runtime |
|---|---|
| `gcode_demo_lpbf_thermal.pro` | about 30 min |
| `gcode_demo_lpbf_thermomech.pro` | about 6-7 h |

The cost per step grows with the number of layers (7500, 15000, 22500
elements). For a first test, set `solv.endTime` to a few ms (layer 1 only).

### Output

- `output/<case>.pvd` with `output/<case>_t*.vtu`, every 1 ms simulated time
  (and every step when the steps are larger), for ParaView: temperature, phase
  fractions (`MassFraction*`, `VolumeFraction*`) and, in the
  thermo-mechanical model, displacements and stresses;
- `output/<case>_source.pvd`: position of the heat source;
- `checkpoints/`: restart files every 5 ms simulated time, the last three are
  kept. To continue an interrupted run, set `checkpoint.resumeFrom = "latest"`
  and start the same input again.

## G-code file or NDJSON actions

Both ways run the same path with the same model; they differ in who controls
the time step at the start of a move.

### G-code file (`gcode_demo_lpbf_thermal.pro`, `gcode_demo_lpbf_thermomech.pro`)

```text
processStrategy = { type = "gcode"; file = "gcode_demo_lpbf.gcode"; ... };
modules = [ "solv" , "vtk" ];
```

The G-code reader advances through the file by the time step of the solver.
One step may contain several commands, for example the end of a dwell, the
jump and the start of the next scan. The time step is set only by the adaptive
step control: in a dwell it grows up to `maxDeltat`, and at the start of the
next scan the too large step is rejected and halved until Newton's method
converges (a few restarts at each layer start). A rejected step is
repeated from the G-code state at its beginning, so no part of the path is
skipped.

The run does not stop at the end of the G-code: `solv.endTime` (here 0.1141 s)
must be set to the end of the path.

### NDJSON actions (`gcode_demo_lpbf_thermal_ndjson.pro`, `gcode_demo_lpbf_thermomech_ndjson.pro`)

```text
processStrategy = { type = "gcode"; ... };            // no file
modules = [ "solv" , "control" , "vtk" ];
control =
{
  type = "ControlModule";
  controller = { mode = "file"; file = "gcode_demo_lpbf.ndjson"; };
  output     = { info = ["gcode"]; maxInlineValues = 0; };
  triggers   = { mode = "event"; };
};
```

The ControlModule reads `gcode_demo_lpbf.ndjson` line by line; each line is
an action with one G-code command:

```json
{"type": "gcode", "commands": ["G1 Z0.05 F300000"], "deltat": 1e-05}
{"type": "gcode", "commands": ["G0 X0.2 Y0.2 F300000"], "deltat": 1e-05}
{"type": "gcode", "commands": ["M106"]}
{"type": "gcode", "commands": ["G1 X0.8 Y0.2 F27840"], "deltat": 1e-05}
...
{"terminate": true}
```

- `deltat` is the time step of the solver at the start of the action; the
  adaptive step control takes over afterwards. Here every move, arc and dwell
  starts with 1e-5 s (as the action files of the paper), so each scan starts
  with a small step instead of being reached by restarts.
- Actions without `deltat` (`M106`, `M107`, `G90`, `G91`, `G92`, `M140`, ...)
  take no time; they are sent together with the next action that has a
  `deltat`. Give a `deltat` only to commands that take time.
- The next action is sent when the previous one is completed. The step that
  crosses the end of an action can overshoot it by up to one time step, which
  is why `maxDeltat` is 1e-3 s: a dwell of 25 ms becomes at most about 1-2 ms
  longer than in the G-code-file run.
- The run ends with the `terminate` action; `solv.endTime` (1 s) is only an
  upper bound.

Besides `file`, `controller.mode` can be `auto` (actions from a Python
controller, `env.step(action)`, for example to change the power during the
run), `manual` (interactive in the terminal) or `rules` (actions defined in
the input); the file mode shown here is the simplest case.

### Making the NDJSON file from the G-code

```bash
python3 gcode_time_control.py --gcode gcode_demo_lpbf.gcode \
  --config time_control_lpbf.json --output gcode_demo_lpbf.ndjson
```

`gcode_time_control.py` is a copy of `src/python/control/gcode_time_control.py`
of the Dawn sources. It writes one action per G-code command (comments are
removed) and computes `deltat` from the settings in the JSON file (comments
with `//` are allowed):

| Key | Meaning | Here |
|---|---|---|
| `start.position`, `start.absolute_mode` | position and `G90`/`G91` state before the first command | (0,0,0), absolute |
| `deltat.min`, `deltat.max` | every computed `deltat` is clipped to this range | both 1e-5 s: every time-consuming action gets 1e-5 s |
| `deltat.travel_resolution` | for moves with the source on: `deltat` = time for this distance (mm), so the move is split into steps of equal length | 0 (off) |
| `commands.skip` | commands left out | `G28` |
| `commands.overrides` | list of `{"match": <regex>, "deltat": ...}` or `{"match": ..., "skip": true}` | arcs (`G2`, `G3`) get 1e-5 s; without it the script gives arcs no `deltat` |
| `end.append_terminate` | add `{"terminate": true}` at the end | yes |
| `end.end_dwell` | add a final dwell (s) | 0: the G-code has its own `G4 P50` |
| `end.baseplate` | `none`, `lock` or `release` of the base plate at the end | `none` |

Without a config file the script uses `min = 0.01` s, `max = 10` s and
`travel_resolution = 0.2` mm, settings for slow FFF-type moves: for LPBF
(hundreds of mm/s, steps of 1e-5 s) set `min` and `max` as here.

After changing the G-code, run the converter again; the `.pro` files do not
change.
