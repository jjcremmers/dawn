# Thermal File-Control Checkpoint Example

This folder contains a file-driven `ControlModule` example that is set up to
exercise checkpoint save/load on a transient thermal problem.

## Run

```bash
cd examples/module/control/file/thermal
dawn Control_checkpoint.pro
```

This writes:
- an initial checkpoint at `checkpoints/Control_checkpoint.cycle0000000000.h5`
- one checkpoint after each accepted step

## Resume

Set:

```pro
checkpoint.resumeFrom = "latest";
```

and run the same `.pro` file again from this directory after an interrupted run.
This is intended to continue from the newest valid nonterminal checkpoint.

## Action File

`actions_checkpoint.ndjson` contains one JSON action per line:

```json
{"deltat": 0.1}
{"deltat": 0.1}
{"terminate": true}
```

The first two records advance one accepted step each. The final record stops
the run cleanly.

## Notes

- This is the supported checkpoint/control smoke test example.
- The bed-based file-control examples in the neighboring folder are still useful
  for control development, but they are not a stable checkpoint-resume smoke
  test on this branch.
