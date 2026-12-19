# G-Code Demo Example

General-purpose example that exercises the full set of simulation-relevant
G-code commands in a single run.  Each layer isolates a different group of
features; Layer 3 combines most of them in one pattern.

The G-code is run with three inputs: `gcode_demo.pro` (thermo-elastic,
`ThermoElastic`: constant material properties, no melting or phase change)
and two powder / melt / solid inputs with temperature-dependent properties
(see [Three-phase examples](#three-phase-examples-powder--melt--solid)).
Each input has an NDJSON variant `*_ndjson.pro` that reads the same path from
`gcode_demo.ndjson` (see [NDJSON variants](#ndjson-variants)).
All inputs use mm, s and N. Dawn does not convert units, so power values (in
`processStrategy` and as `S` value in the G-code) are in mW: 40 W = `4.0e4`.

## G-code Commands Demonstrated

| Command | Description | Where in gcode_demo.gcode |
|---------|-------------|---------------------------|
| **G0**  | Rapid move (travel) | Layer 1 travel to start corner |
| **G1**  | Linear move (print) | Layer 1 rectangle edges |
| **G2**  | Clockwise arc (I/J) | Layer 3 quarter-arc at (5,9) |
| **G3**  | Counter-clockwise arc (I/J) | Layer 2 full circle; Layer 3 quarter-arc at (9,5) |
| **G4**  | Dwell | Before layer 2 (1 s) and layer 3 (0.5 s); Layer 3 mid-pattern (0.5 s) |
| **G90** | Absolute positioning | Default mode; restored after G91 in Layer 3 |
| **G91** | Relative positioning | Layer 3 — one relative Y move |
| **G92** | Set position: the source jumps to the given coordinates (no coordinate offset as on a printer) | Layer 3 — before the pattern |
| **M104** | Set nozzle temperature (read, no effect in the bed-based model) | Startup block |
| **M106/M107** | Source ON / OFF; `M106` without `S` uses `processStrategy.power`, an `S` value is taken as the power in the units of the input (mW here) | Around every printed pattern |
| **M140** | Set bed temperature: initial temperature of new material, unless `thermalBoundaryConditions.bedTemperature` is set (that value then wins; `S0`, heater off, is ignored); without both, new material starts at 0 K (with a warning) | Startup and end-of-print |
| **M149** | Temperature units (K/C) of the M104/M140 values | Startup block |

Startup, between-layer, and end-of-print blocks also include representative
**acknowledged-but-skipped** commands (M17, M18, M73, M84, M105, M114, M115,
M117, M201, M203–M205, M220, M221, M400, M420, G10, G11, G28, G29, etc.).

## Arc Parameters

Arcs can be specified using either:

1. **I/J offset** (offset from current position to arc center):
   ```gcode
   G3 X5.0 Y7.5 I0 J2.5 F100
   ```
   - I = X offset to center
   - J = Y offset to center

2. **R radius** (arc radius — not used in this example but supported):
   ```gcode
   G2 X7.5 Y5.0 R3.0 F100
   ```
   - R > 0: shorter arc
   - R < 0: longer arc

## Pattern Description

- **Layer 1 (Z = 0.5 mm)** — Rectangle traced with four G1 moves.
  Perimeter path: (2,2) → (8,2) → (8,8) → (2,8) → (2,2).

- **Layer 2 (Z = 1.0 mm)** — Full circle traced with two G3 CCW half-arcs.
  Center (5, 5), radius 2.5 mm.  A 1 s G4 dwell precedes the circle to
  model inter-layer cooling.

- **Layer 3 (Z = 1.5 mm)** — Mixed pattern exercising most commands:
  1. G92 sets the source position to (0, 0) (source off, so no heat input).
  2. Two G1 segments form an L: (1,5) → (5,5) → (5,9).
  3. A 0.5 s G4 dwell at the corner while the source stays on.
  4. A G2 CW quarter-arc: (5,9) → (6,8), center (5,8), radius 1.
  5. A G1 segment: (6,8) → (9,8).
  6. G91 relative move: Y −3 mm, arriving at (9,5).  G90 restores absolute.
  7. A G3 CCW quarter-arc: (9,5) → (8,6), center (8,5), radius 1.
  8. A closing G1 segment: (8,6) → (1,5).

## Running the Example

From the repository root (the executables are in `bin/`):

```bash
cd examples/model/amcontinuum/bedbased/gcode-demo
dawn gcode_demo.pro
```

Or with optimized build:
```bash
dawn gcode_demo.pro
```

`gcode_demo.pro` uses a fixed time step of 0.05 s up to 100 s (2000 steps),
which takes several hours on a laptop. For a first test, set `endTime` in the
`solv` block to a few seconds.

On a Slurm cluster, `slurm_gcode_demos.sh` runs the six inputs of this
folder as an array job: tasks 0–2 are the G-code inputs, tasks 3–5 their
NDJSON variants. Adapt the partition first, then submit from this folder:
```bash
sbatch slurm_gcode_demos.sh               # all six inputs
sbatch --array=0-2 slurm_gcode_demos.sh   # only the G-code inputs
```
The script takes `dawn` from `DAWN_BIN` if set, else from `PATH`, else
from the `bin/` folder of this Dawn checkout.

## Output

The simulation produces VTK files in the `output/` subfolder
(`output/gcode_demo.pvd` with `output/gcode_demo_t*.vtu`) that can be
visualized in ParaView; the source position is written to
`output/gcode_demo_source.pvd`. `gcode_demo.pro` also writes a restart file
to `checkpoints/` at every step (the last 5 are kept).
The heat-source path should follow each layer's geometry smoothly
with no jumps at command boundaries (except at G92).

## G-code Path Visualization (VTU)

To visualize only the tool path directly from the G-code file:

From the repository root:

```bash
python3 src/python/visualization/gcode_path_vtu.py \
  --gcode examples/model/amcontinuum/bedbased/gcode-demo/gcode_demo.gcode \
  --output-dir examples/model/amcontinuum/bedbased/gcode-demo/output \
  --basename gcode_demo_path \
  --output-units mm
```

This writes:

- `examples/model/amcontinuum/bedbased/gcode-demo/output/gcode_demo_path.vtu`

For this BedBased example, simulation VTK coordinates are in **mm**, so
`--output-units mm` is required for direct overlay with `gcode_demo_t*.vtu`.

Useful VTU cell fields in this file:

- `command` (G-code move type: G0/G1/G2/G3)
- `source_active` (0/1)
- `speed`, `start_time`, `end_time`, `duration`, `length`

## Visualization Utilities

For interactive PVD/VTU browsing via the notebook viewer:

```bash
scripts/pvd_viewer    # from the repository root
```

The main viewer script now lives in:

- `src/python/visualization/pvd_viewer`

The `scripts/pvd_viewer` command is kept as a compatibility launcher.

## Three-phase examples (powder / melt / solid)

Two further inputs run the same G-code with the Ti6Al4V model and parameters
of the paper "A Fully Coupled Thermo-Mechanical FE Framework for Bed-Based
Metal Additive Manufacturing with Phase-Dependent Constitutive Behaviour"
(`material/`, see the tables of the material, thermal flux, melting and
evaporation parameters there: temperature-dependent powder, melt and solid
properties, latent heat as apparent heat capacity, eta_zeta = 20 K, radiation,
convection and evaporation with phase-dependent surface properties):

| Input | Element | Material model |
|---|---|---|
| `gcode_demo_thermal_3phases.pro` | `AMThermoCont` | `ThermoStandard3PhasesConsistent` |
| `gcode_demo_thermomech_3phases.pro` | `AMThermoSmallStrainCont`, B-bar | `ThermoMech3PhasesConsistent` |

Apart from the element and the material model the two inputs are identical:
source `NormalizedGaussianSource` (radius 0.6 mm, absorptivity 0.6,
attenuation 2/mm), power 60 W, of which 36 W are absorbed (`gcode_demo.pro`
uses the `gaussian` source with radius 0.4 mm and the default absorptivity 1,
so there all 40 W are absorbed), coarse mesh (0.4 mm in-plane, two elements of
0.25 mm per layer), adaptive time step (at most 0.1 s, i.e. 0.17 mm source
travel per step), end time 60 s. With the larger radius the melt track covers
three node rows of the coarse mesh (about 1.2 mm wide); with 0.4 mm only the
centre row melts completely.

The base plate below the first layer is not part of the mesh. Its cooling is
modelled by a heat flux `baseConvCoefficient` * (T - `baseTemperature`) at the
bottom of the mesh. A large value acts like a cold plate that takes the heat
away quickly, so the first layer melts only near the top; a small value lets
the melt reach deeper.

Rule of thumb: inside the plate, the temperature drops from the bottom of the
mesh to `baseTemperature` over a certain depth L, so
`baseConvCoefficient` = k / L with the plate conductivity k and L is the thermal penetration depth, i.e. how far
the heat diffuses into the plate while the source passes a point:
L = sqrt(alpha t), with the thermal diffusivity alpha = k / (rho c) (about
5 mm^2/s for Ti6Al4V) and t = spot diameter / scan speed. With k in W/(m K) = mW/(mm K)) and L in mm, k / L is directly
in the model unit mW/(mm^2 K)

- This demo (Ti6Al4V plate, k of about 15 W/(m K)): t = 1.2 mm / 1.67 mm/s = 0.7 s, L = sqrt(5 x 0.7) = 1.9 mm, and k / L = 15 / 1.9 = 8.
  Both inputs use `baseConvCoefficient = 10.0`: the melt then reaches the
  bottom of the first layer, whereas 100 would only melt the upper half of the
  layer.
- Paper line case: the scan is much faster, so the plate heats up only a
  fraction of a millimetre deep; the value 100 in
  `material/thermalBC_radiation_convection_evaporation.pro` corresponds to
  L = 0.15 mm.

```bash
dawn gcode_demo_thermal_3phases.pro
dawn gcode_demo_thermomech_3phases.pro
```

## NDJSON variants

`gcode_demo.ndjson` holds the commands of `gcode_demo.gcode`, one JSON object
per line. The three `*_ndjson.pro` inputs read it with the `ControlModule` in
file mode instead of reading the G-code file:

| G-code input | NDJSON input |
|---|---|
| `gcode_demo.pro` | `gcode_demo_ndjson.pro` |
| `gcode_demo_thermal_3phases.pro` | `gcode_demo_thermal_3phases_ndjson.pro` |
| `gcode_demo_thermomech_3phases.pro` | `gcode_demo_thermomech_3phases_ndjson.pro` |

Apart from the `control` block, an NDJSON input differs from its G-code input
only in:

- `processStrategy` has no `file`. Without it, `type = "gcode"` must be set
  (the three-phase inputs set it already).
- `gcode_demo_ndjson.pro` uses the convergence check `statePerDof` instead of
  `state`. With NDJSON, the first travel move (G0 to (2,2), laser off) is a
  time step of its own (about 0.85 s) in which nothing changes. `state`
  scales the Newton correction by the increment of the step, which is then
  practically zero, and the solver stops. `statePerDof` scales it by the total
  state of each DOF type instead. The three-phase inputs run with `state`.

After changing the G-code, regenerate the NDJSON file (from the repository
root):

```bash
python3 src/python/control/gcode_time_control.py \
  --gcode examples/model/amcontinuum/bedbased/gcode-demo/gcode_demo.gcode \
  --output examples/model/amcontinuum/bedbased/gcode-demo/gcode_demo.ndjson
```

```bash
dawn gcode_demo_ndjson.pro
dawn gcode_demo_thermal_3phases_ndjson.pro
dawn gcode_demo_thermomech_3phases_ndjson.pro
```
