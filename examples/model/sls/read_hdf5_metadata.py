#!/usr/bin/env python3
"""Print Dawn HDF5 file metadata."""

import argparse
from pathlib import Path

import h5py


def decode_value(value):
    if isinstance(value, bytes):
        return value.decode("utf-8", errors="replace")

    if hasattr(value, "tolist"):
        value = value.tolist()

    if isinstance(value, list):
        if value and all(isinstance(item, int) for item in value):
            return bytes(value).decode("utf-8", errors="replace")
        return ", ".join(str(item) for item in value)

    return str(value)


def main():
    parser = argparse.ArgumentParser(
        description="Read metadata from a Dawn HDF5 file."
    )
    parser.add_argument(
        "file",
        nargs="?",
        default="pinched8.h5",
        help="HDF5 file to read (default: pinched8.h5)",
    )
    args = parser.parse_args()

    path = Path(args.file)

    with h5py.File(path, "r") as h5:
        if "metadata" not in h5:
            raise SystemExit(f"{path}: no /metadata group found")

        metadata = h5["metadata"]

        for name in ("createdAt", "userId", "userName"):
            if name in metadata:
                print(f"{name}: {decode_value(metadata[name][()])}")
            else:
                print(f"{name}: <missing>")


if __name__ == "__main__":
    main()
