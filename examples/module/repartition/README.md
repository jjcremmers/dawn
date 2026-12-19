# Repartition Module Example

This example is a minimal regression case for `RepartitionModule`.
It uses a `2 x 2` quadrilateral mesh whose element centroids fall
exactly into the four XY quadrants, so the expected repartition map
is known in advance.

## Files

- `repartition_test.dat`: four-element square mesh
- `repartition_test.pro`: one-step linear solve followed by `Repartition`
- `repartition_expected.map`: expected element-to-block map
- `generate_cube3d_example.py`: generates the `10 x 10 x 10` 3D cube case
- `repartition_cube3d_10.dat`: generated 3D hexahedral cube mesh
- `repartition_cube3d_10.pro`: generated 3D repartition input
- `repartition_cube3d_10_expected.map`: expected map for the 3D case

## Run

From this directory, run:

```bash
dawn repartition_test.pro
```

The module writes `repartition_test.map` and stops the run after the
map is generated.

## Verify

Compare the generated map with the expected one:

```bash
diff -u repartition_expected.map repartition_test.map
```

No output from `diff` means the test passed.

## 3D Cube Example

The same directory also contains a generated `10 x 10 x 10` hexahedral
cube example. Regenerate its input files with:

```bash
python3 generate_cube3d_example.py
```

Run it with:

```bash
dawn repartition_cube3d_10.pro
python3 compare_repartition_maps.py \
  repartition_cube3d_10_expected.map \
  repartition_cube3d_10.map
```

This case exercises `quadrantXY` on a 3D mesh, so the expected map
still contains four blocks; the `z` direction is intentionally ignored
by the repartitioning mode.
