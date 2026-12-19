# FFF G-code Demo Example

Minimal FFF example that uses `processStrategy.type = "gcode"` in
`AMThermoSmallStrainCont`.

## Files

- `gcode_fff_demo.pro`: FFF thermo-mechanical setup
- `gcode_fff_demo.gcode`: two-layer rectangular path
- `gcode_fff_demo_arcs.gcode`: two-layer `DAWN` path with arc commands
- `DATFILE.dat`: empty input mesh file (elements are added during AM process)

## Running

```bash
cd /home/rschmeitz/dawn/examples/model/amcontinuum/fff/gcode-demo
dawn gcode_fff_demo.pro
```

or

```bash
dawn gcode_fff_demo.pro
```

## G-code Path Visualization (VTU)

```bash
cd /home/rschmeitz/dawn
python3 src/python/visualization/gcode_path_vtu.py \
  --gcode examples/model/amcontinuum/fff/gcode-demo/gcode_fff_demo.gcode \
  --output-dir examples/model/amcontinuum/fff/gcode-demo/output \
  --basename gcode_fff_demo_path
```

Output:

- `examples/model/amcontinuum/fff/gcode-demo/output/gcode_fff_demo_path.vtu`

## Notes

This FFF demo is intentionally limited to the command subset used by the current
FFF G-code manager (`G0/G1/G4/G28/G90/G91/G21`, `M101/M103`, `Q1/Q2/Q3`).
