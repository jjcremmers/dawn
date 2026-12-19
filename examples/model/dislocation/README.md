# Discrete dislocation examples

Examples for the model `SmallStrainDisloc` (source: `src/model/dislocation`):
planar discrete dislocation plasticity at small strains after
E. van der Giessen and A. Needleman, *Discrete dislocation plasticity: a
simple planar model*, Modelling Simul. Mater. Sci. Eng. 3 (1995) 689–735.

All examples use micrometres, seconds and MPa. Run them with

    dawn dislsmall.pro

| Input           | Problem                                                                  |
|-----------------|--------------------------------------------------------------------------|
| `dislsmall.pro` | 12 x 4 µm strip in tension, two sources on slip systems at 30° and 150°   |
| `dislobs.pro`   | same strip, one source and one obstacle on its slip plane (pile-up)      |
| `shear.pro`     | 2 x 2 µm cell in simple shear, random sources and obstacles on one slip system, free sides |

Each run writes `<case>.gnu` (time, mean strain, mean stress),
`<case>.disl` (dislocation positions, one block per output step) and
VTK files with the nodal fields `displacement.x/y` (total), `S11`, `S22`,
`S12` (total), `S11hat` … (finite element part), `S11tilde` … (analytical
dislocation fields) and `reaction.x/y`.

`makemesh.py` writes the `.dat` files: a rectangle of crossed linear
triangles with the node groups `left`, `right`, `bottom`, `top` and the
node table `prescribedDisplacements` for tension or simple shear, e.g.

    python3 makemesh.py shear.dat 0 0 2 2 20 20 shear 2.0e4

## Model input

```
disl =
{
  type     = "SmallStrainDisloc";
  elements = "all";                 // linear triangles only

  material =
  {
    emod    = 7.0e4;                // Young's modulus
    poisson = 0.33;
    burgers = 2.5e-4;               // magnitude of the Burgers vector b
    tnuc    = 1.0e-8;               // nucleation time
    lann    = 1.5e-3;               // annihilation distance
    drag    = 1.0e-10;              // drag coefficient B, v = tau b / B
    vcutoff = 2.0e7;                // optional maximum velocity
    // coreRadius = 5.0e-4;         // optional, default 2 b
  };

  slipSystems =
  {
    angles  = [ 30.0 , 150.0 ];     // degrees, numbered from 0
    spacing = 0.025;                // optional slip plane spacing (random points)
  };

  sources =                         // explicit points and/or random points
  {
    coords      = [ x0 , y0 , x1 , y1 ];
    slipSystems = [ 0 , 1 ];
    strength    = [ 45.0 , 51.0 ];  // or one value for all
    random      = { density = 25.0; strength = 50.0; deviation = 10.0; seed = 1; };
  };

  obstacles    = { ... };           // same keys; random deviation defaults to 0
  dislocations = { coords = [ ... ]; slipSystems = [ ... ]; burgers = [ 1 , -1 ]; };

  prescribedDisplacements = "prescribedDisplacements";   // node table (default)
  // loadCase = "mainLoad";         // default: the load scale of the solver

  output = { file = "$(CASE_NAME).disl"; interval = 100; };

  // planeTolerance            = b;   // obstacle on slip plane tolerance
  // boundaryIntegrationPoints = 6;   // Gauss points per edge segment
  // maxEdgeSubdivisions       = 64;  // adaptive edge integration
};
```

The model prescribes the displacements of the node table itself
(u^ = u0 − u~). Do not prescribe the same dofs in the solver or with
`<NodeConstraints>`. Use a fixed time step (`fixedStep = true`): the motion
of the dislocations is integrated explicitly with the solver time step.
