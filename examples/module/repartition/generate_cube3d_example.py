#!/usr/bin/env python3

from pathlib import Path


CASE_NAME = "repartition_cube3d_10"
NX = 10
NY = 10
NZ = 10
LX = 1.0
LY = 1.0
LZ = 1.0


def node_id(i: int, j: int, k: int) -> int:
    return 1 + i + (NX + 1) * j + (NX + 1) * (NY + 1) * k


def elem_id(i: int, j: int, k: int) -> int:
    return 1 + i + NX * j + NX * NY * k


def format_id_block(ids):
    return "{ " + ", ".join(str(i) for i in ids) + " }"


def write_mesh(path: Path) -> None:
    dx = LX / NX
    dy = LY / NY
    dz = LZ / NZ

    lines = ["<Nodes>"]

    for k in range(NZ + 1):
        z = k * dz
        for j in range(NY + 1):
            y = j * dy
            for i in range(NX + 1):
                x = i * dx
                nid = node_id(i, j, k)
                lines.append(f"{nid:4d} {x:6.3f} {y:6.3f} {z:6.3f} ;")

    lines.extend(["</Nodes>", "", "<Elements>"])

    for k in range(NZ):
        for j in range(NY):
            for i in range(NX):
                eid = elem_id(i, j, k)
                n000 = node_id(i, j, k)
                n100 = node_id(i + 1, j, k)
                n110 = node_id(i + 1, j + 1, k)
                n010 = node_id(i, j + 1, k)
                n001 = node_id(i, j, k + 1)
                n101 = node_id(i + 1, j, k + 1)
                n111 = node_id(i + 1, j + 1, k + 1)
                n011 = node_id(i, j + 1, k + 1)

                lines.append(
                    f"{eid:4d} {n000:4d} {n100:4d} {n110:4d} {n010:4d} "
                    f"{n001:4d} {n101:4d} {n111:4d} {n011:4d} ;"
                )

    left = [node_id(0, j, k) for k in range(NZ + 1) for j in range(NY + 1)]
    right = [node_id(NX, j, k) for k in range(NZ + 1) for j in range(NY + 1)]
    bottom = [node_id(i, 0, k) for k in range(NZ + 1) for i in range(NX + 1)]
    top = [node_id(i, NY, k) for k in range(NZ + 1) for i in range(NX + 1)]
    back = [node_id(i, j, 0) for j in range(NY + 1) for i in range(NX + 1)]
    front = [node_id(i, j, NZ) for j in range(NY + 1) for i in range(NX + 1)]

    lines.extend(
        [
            "</Elements>",
            "",
            "<NodeGroup name = \"left\">",
            format_id_block(left),
            "</NodeGroup>",
            "",
            "<NodeGroup name = \"right\">",
            format_id_block(right),
            "</NodeGroup>",
            "",
            "<NodeGroup name = \"bottom\">",
            format_id_block(bottom),
            "</NodeGroup>",
            "",
            "<NodeGroup name = \"top\">",
            format_id_block(top),
            "</NodeGroup>",
            "",
            "<NodeGroup name = \"back\">",
            format_id_block(back),
            "</NodeGroup>",
            "",
            "<NodeGroup name = \"front\">",
            format_id_block(front),
            "</NodeGroup>",
            "",
            "<NodeConstraints>",
            "  dx[left]   = 0.0;",
            "  dy[bottom] = 0.0;",
            "  dz[back]   = 0.0;",
            "</NodeConstraints>",
            "",
            "<NodeTable name = \"load1\">",
            "  <Section columns = \"dx\">",
            f"    {node_id(NX, NY, NZ)}  1.0e-4;",
            "  </Section>",
            "</NodeTable>",
            "",
        ]
    )

    path.write_text("\n".join(lines))


def write_pro(path: Path) -> None:
    content = f"""input =
{{
  file = "$(CASE_NAME).dat";
}};

model =
{{
  type  = "Matrix";
  matrix.type = "Sparse";
  matrix.findSuperNodes = true;
  matrix.symmetric      = true;

  model =
  {{
    type     = "SmallStrainCont";
    elements = "all";

    Material = "Mat";

    Mat =
    {{
      type = "Isotropic";
      Emod = 1.0e6;
      Pois = 0.25;
    }};
  }};
}};

modules = [ "solv", "repart" ];

solv =
{{
  type = "LinearSolver";

  solver =
  {{
    type = "LU";
  }};

  loadCases = [ "mainLoad" ];

  mainLoad =
  {{
    prescribedState = "load1";
  }};
}};

repart =
{{
  type = "Repartition";

  firstCycle     = 1;
  interval       = 1;
  blockCount     = 4;
  mode           = "quadrantXY";
  mapFile        = "$(CASE_NAME).map";
  stopAfterWrite = true;
}};
"""
    path.write_text(content)


def write_expected_map(path: Path) -> None:
    blocks = [[] for _ in range(4)]

    for k in range(NZ):
        for j in range(NY):
            for i in range(NX):
                eid = elem_id(i, j, k)
                block = 0

                if i >= NX // 2:
                    block += 1

                if j >= NY // 2:
                    block += 2

                blocks[block].append(eid)

    lines = ["", "<ElementMap>", ""]

    for block, ids in enumerate(blocks):
        id_list = " ".join(str(i) for i in ids)
        lines.append(f"  {block} {id_list};")

    lines.extend(["</ElementMap>", ""])
    path.write_text("\n".join(lines))


def main() -> None:
    root = Path(__file__).resolve().parent
    write_mesh(root / f"{CASE_NAME}.dat")
    write_pro(root / f"{CASE_NAME}.pro")
    write_expected_map(root / f"{CASE_NAME}_expected.map")


if __name__ == "__main__":
    main()
