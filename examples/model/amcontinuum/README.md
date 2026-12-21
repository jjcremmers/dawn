# AM Continuum Examples

This subtree has grown a lot of near-duplicates. The compact version should keep
one example per distinct idea and move the rest into an "advanced" bucket.

## Core Set

- `bedbased/L-shape/02_layers_Isotropic.pro`
  - baseline bed-based thermo-mechanical run
- `bedbased/gcode-demo/gcode_demo.pro`
  - G-code reader coverage and path visualisation
- `fff/gcode-demo/gcode_fff_demo.pro`
  - FFF G-code handling, including arc commands
- `fff/shapes/wall_am_thermomech.pro`
  - mechanically relevant FFF wall / release case

## Advanced Set

- `bedbased/L-shape/02_layers_3Phases_Solid_standard.pro`
  - phase-change / temperature-dependent material response
- `bedbased/Block_Tungsten/03_Cube_Tungsten_Thermo_3Phases.pro`
  - high-temperature tungsten benchmark

## Good Candidates For Removal From The Main Index

- `bedbased/L-shape/02_layers_3Phases.pro`
- `bedbased/L-shape/02_layers_3Phases_Solid.pro`
- `bedbased/L-shape/02_layers_3Phases_Solid_inelastic.pro`
- `bedbased/L-shape/02_layers_3Phases_Solid_mod.pro`
- `bedbased/L-shape/02_layers_Isotropic_test.pro`
- `bedbased/L-shape/10_layers_Isotropic.pro`
- `bedbased/L-shape/10_layers_buildplate.pro`
- `bedbased/Block_Tungsten/03_Lshape_Tungsten_Thermo.pro`
- `bedbased/Block_Tungsten/03_Lshape_Tungsten_Thermo_3Phases.pro`
- `fff/amthermoss_test01.pro`
- `fff/amthermoss_test02.pro`
- checked-in `*.log`, `*.pvd`, and `*.vtu` outputs

## Suggested Shape Of The Tree

If we later reshuffle the folders, I would use:

- `bedbased/core/`
- `bedbased/advanced/`
- `fff/core/`
- `fff/advanced/`

The current files can stay where they are for now; this file is just the
curated entry point.
