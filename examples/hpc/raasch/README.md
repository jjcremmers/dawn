# Raasch Example

The Raasch hook is a classic benchmark: a curved strip, clamped at one end
and loaded by a total shear force of 1 at the other end. This example
models it with 8-node solid elements (40 000 elements, about 150 000
degrees of freedom) and is meant to try out parallel runs.

The script `raasch.py` writes the mesh file `raasch.dat`, and `raasch.pro`
runs the analysis.

## Prerequisites

- A working Python 3 installation
- `dawn`; MPI is not needed, as `-np` runs the processes as threads on
  one computer

## 1. Generate the mesh file

From this directory, run:

```bash
python3 raasch.py
```

This writes `raasch.dat` in the current directory. Generate it again after
a change of `raasch.py`, and delete `raasch.map` then.

## 2. Run the problem in parallel

From the same directory, for example on 4 processes:

```bash
dawn -np 4 raasch.pro
```

The input file `raasch.pro` reads `raasch.dat`, writes a partition map
`raasch.map`, and produces result files with the `raasch` prefix, one per
process (`raasch_p0.h5`, `raasch_p1.h5`, …).

The analysis is linear and applies the load in 10 steps
(`deltat = 0.1`); on 4 processes, a step takes a few seconds. For a
longer test of a parallel run, use more steps:

```bash
dawn -np 4 raasch.pro -p 'solv.deltat = 0.01;'
```

At the end (load factor 1), the tip moves about 5.0 in the direction of
the load (the z-direction); the reference value of the benchmark is 5.02.

The solver is GMRES with a two-level preconditioner (`ILUd` per process
plus a `Coarse` rigid-body correction). `CG` or `GMRES` with only `ILUd`
does not converge for this thin hook in parallel runs; see "Parallel runs"
in the User Manual.

## Optional post-processing

If `h5tovtk` is available, you can convert the generated HDF5 output afterward:

```bash
h5tovtk raasch
```
`h5tovtk` is part of the oscar library, which can be
 downloaded here 
 [github.com/jjcremmers/oscar](https://github.com/jjcremmers/oscar).



## Typical workflow

```bash
cd examples/hpc/raasch
python3 raasch.py
dawn -np 4 raasch.pro
h5tovtk raasch
```