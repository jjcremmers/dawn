# LPBF tutorial examples

Input files for the laser powder bed fusion tutorial: Ti6Al4V in laser powder
bed fusion, with the powder / melt / solid model of the paper "A
Phase-Dependent Process-Resolved Thermo-Mechanical Finite Element Framework for
Laser Powder Bed Fusion", each with the thermal and with the thermo-mechanical
model. The single melt line is an example from the paper; the three-layer
G-code demo is not part of the paper, but uses the same model and parameters.

| Folder | Content |
|---|---|
| [`single-line/`](single-line/README.md) | the single melt line of the paper (case A00, baseline of Table 2): one track of 1 mm, 116 W, 464 mm/s, 50 ms |
| [`gcode-demo-3layers/`](gcode-demo-3layers/README.md) | three layers on a 1 x 1 mm powder bed with a rectangle, a circle and a mixed layer with arcs, dwells and relative moves, the same material and process; the path read from the G-code file or sent as NDJSON actions by the ControlModule, with the G-code to NDJSON converter |

Both folders are self-contained (material and boundary condition files are
copied into each). Run an input from its folder:

```bash
cd single-line
dawn A00_thermal.pro
```

All inputs use mm, s, tonne and N (stress in MPa, energy in mJ, power in mW,
temperature in K); Dawn does not convert units.

The thermo-mechanical inputs use the B-bar element
(`volumetricIntegration = "bbar"`) against volumetric locking of the nearly
incompressible melt and inelastic flow.
