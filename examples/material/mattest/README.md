# Material test inputs

Example inputs for `dawn-mattest`, which tests one material model at a single
material point: no mesh, no element, no solver. It works for continuum models
(strain in, stress out) and cohesive models (displacement jump in, traction
out).

Run the examples from their directory, so that the output files are written
there:

```bash
cd examples/material/mattest
dawn-mattest isotropic.pro          # continuum: uniaxial strain

cd ../materialfiles
dawn-mattest cohesive.pro           # cohesive: open, unload, reopen
dawn-mattest steel.pro uniaxial.pro # a material file with a load file
```

(`dawn-mattest` is in `bin/` of the repository.)

| File | Contents |
|---|---|
| `mattest/isotropic.pro` | linear elastic steel under uniaxial strain |
| `mattest/test.pro` | heating of an isotropic material at zero strain |
| `mattest/thermo_elasticity.pro`, `mattest/thermo_elasticity_tensor.pro` | thermo-elastic models under strain and temperature |
| `materialfiles/cohesive.pro` | Xu-Needleman cohesive law: opened past the peak, unloaded, reopened to failure, with a tangent check |
| `materialfiles/steel.pro` | a material file: only the material block |
| `materialfiles/uniaxial.pro` | a load file: uniaxial strain, loaded and unloaded, with a tangent check |

## Testing a material file

Several input files can be given; they are read in order, and later files
override earlier ones. A material file only needs the material block. When
the input contains exactly one block with a `type`, that block is the
material, so `material = "..."` is not needed. In
`examples/material/materialfiles`:

```bash
dawn-mattest steel.pro uniaxial.pro
```

Properties can also be set on the command line, after the files are read:

```bash
dawn-mattest steel.pro -p "load.strain1 = [0.001, 0.0, 0.0, 0.0, 0.0, 0.0]"
dawn-mattest cohesive.pro -p "load.steps = 100"
```

## Input format

```text
// The material: the name of a block, the block itself, or nothing when the
// input contains exactly one block with a `type'.
material = "Steel";
Steel    = { type = "Isotropic"; Emod = 210000.0; Pois = 0.3; };

load =
{
  // Corner points of a piecewise-linear path, starting from the unloaded
  // material. A non-zero strain0 adds a first segment.
  strain1 = [ 0.001, 0.0, 0.0, 0.0, 0.0, 0.0 ];
  strain2 = [ 0.0,   0.0, 0.0, 0.0, 0.0, 0.0 ];

  temp0 = 293.15;   // optional: temperature at corner point K is tempK
  steps = 10;       // increments per segment (default 10)
  dtime = 1.0;      // time increment (default 1)
};

output = { fileName = "steel.out"; interval = 1; };   // optional
check  = { tangent = true; tolerance = 1.0e-4; };      // optional
```

- **Continuum models:** the strain components in the order of the model:
  `E11 E22 E33 E23 E13 E12` in 3D (engineering shear strains), `E11 E22 E12`
  for 2D models such as `PlaneStress`.
- **Cohesive models:** the displacement jumps `[normal, shear]` or
  `[normal, shear1, shear2]`. The corner points may also be called `jump1`,
  `jump2`, ... instead of `strain1`, `strain2`, ...
- **3D models in 2D:** three strain components test a 3D continuum model in
  plane strain, and two jumps test a 3D cohesive model in 2D, exactly as the
  2D elements use them.
- Older inputs with `endtime` instead of `steps` still work: they use
  `endtime / dtime` increments per segment.

## Output

The output file (default: the name of the first input file with `.out`) has a
header and one line per increment:

```text
step time <strains or jumps> temp <stresses or tractions> <outputs> [tangentError]
```

`<outputs>` are the additional outputs of the model, such as damage or
dissipation. The file can be plotted directly with gnuplot, or read with
`numpy.loadtxt`. At the end, `dawn-mattest` prints the final state.

## Tangent check

With `check.tangent = true`, every increment compares the tangent stiffness
returned by the model with forward differences of its stress. The largest
relative difference is written in the last column and in the summary. A wrong
tangent does not change the result of this test, but it ruins the convergence
of Newton's method in an analysis, so check every new model.

`check.perturbation` (default `1.0e-6`) is the size of the perturbation
relative to the largest strain of the path; `check.tolerance` (default
`1.0e-4`) is the largest accepted difference.

## Exit status

| Status | Meaning |
|---|---|
| 0 | success |
| 1 | wrong command line |
| 2 | error in the input or the material model |
| 3 | the tangent check failed |
