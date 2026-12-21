from math import cos, pi, sin, sqrt


n = 5

nx = 80*n
ny = n
nz = 4*n

show_plot = False

r0 = 14.0
r1 = 46.0

t = 2.0
h = 20.0

t0 = t / 2



s = r0 * pi / 3.0 + 5.0 * pi * r1 / 6.0

ds = s / nx

print(s,ds)

nx0 = round(r0 * pi / 3.0 / ds)
nx1 = round(5.0 * pi * r1 / 6.0 / ds)

print(nx0,nx1)

da0 = pi / 3.0 / nx0
da1 = 5.0 * pi / 6.0 / nx1

dt = t / ny
dh = h / nz

x0 = 0.5*sqrt(3)*(r0+r1)
y0 = r0 - 0.5*(r0+r1)

xplot = []
yplot = []

coords = []
nodes_per_section = nx0 + nx1 + 1
section_count = (ny + 1) * (nz + 1)


def node_index(ix, iy, iz):
    return iz * (ny + 1) * nodes_per_section + iy * nodes_per_section + ix + 1

for iz in range(nz+1):  
    for iy in range(ny+1):
        for ix in range(nx0):
            x = ( r0 + t0 - iy*dt ) * sin(ix*da0)
            y = r0 - ( r0 + t0 - iy*dt ) * cos(ix*da0)
            z = iz * dh

            xplot.append(x)
            yplot.append(y)

            coords.append((x, y, z))


        for ix in range(nx1+1):
            x = x0 - ( r1 - t0 + iy*dt ) * cos(pi/6+ix*da1)
            y = y0 + ( r1 - t0 + iy*dt ) * sin(pi/6+ix*da1)
            z = iz * dh

            xplot.append(x)
            yplot.append(y)

            coords.append((x, y, z))

if show_plot:
    import matplotlib.pyplot as plt

    fig, ax = plt.subplots(figsize=(10, 6))
    ax.scatter(xplot, yplot, color="darkorange", s=18, zorder=3)
    ax.set_title("Raasch Curve")
    ax.set_xlabel("x")
    ax.set_ylabel("y")
    ax.set_aspect("equal", adjustable="box")
    ax.grid(True, linestyle="--", linewidth=0.6, alpha=0.7)
    ax.margins(x=0.05, y=0.08)

    plt.tight_layout()
    plt.show()

with open("raasch.dat", "w", encoding="ascii") as output_file:
    output_file.write("<Nodes>\n")
    for node_number, (x, y, z) in enumerate(coords, start=1):
        output_file.write(f"  {node_number:d} {x:.6f} {y:.6f} {z:.6f} ;\n")

    output_file.write("</Nodes>\n")
    output_file.write("<Elements>\n")

    element_id = 1

    for iz in range(nz):
        for iy in range(ny):
            for ix in range(nodes_per_section - 1):
                n1 = node_index(ix, iy, iz)
                n2 = node_index(ix + 1, iy, iz)
                n3 = node_index(ix + 1, iy + 1, iz)
                n4 = node_index(ix, iy + 1, iz)
                n5 = node_index(ix, iy, iz + 1)
                n6 = node_index(ix + 1, iy, iz + 1)
                n7 = node_index(ix + 1, iy + 1, iz + 1)
                n8 = node_index(ix, iy + 1, iz + 1)

                output_file.write(
                    f"  {element_id:d} {n1:d} {n2:d} {n3:d} {n4:d} {n5:d} {n6:d} {n7:d} {n8:d} ;\n"
                )
                element_id += 1


    bulk_elements = element_id - 1

    far_ix = nodes_per_section - 1
    surface_start = element_id

    for iz in range(nz):
        for iy in range(ny):
            n1 = node_index(far_ix, iy, iz)
            n2 = node_index(far_ix, iy + 1, iz)
            n3 = node_index(far_ix, iy + 1, iz + 1)
            n4 = node_index(far_ix, iy, iz + 1)

            output_file.write(
                f"  {element_id:d} {n1:d} {n2:d} {n3:d} {n4:d} ;\n"
            )
            element_id += 1

    output_file.write("</Elements>\n")

    x0_last_node = 1 + (section_count - 1) * nodes_per_section

    output_file.write("\n<NodeGroup name = \"x0\" >\n")
    output_file.write(f"  {{ [ 1 : {x0_last_node:d} ; {nodes_per_section:d} ] }}\n")
    output_file.write("</NodeGroup>\n")

    surface_end = element_id - 1

    output_file.write("\n<ElementGroup name = \"bulk\" >\n")
    output_file.write(f"  {{ [ 1 : {bulk_elements+1:d} ] }}\n")
    output_file.write("</ElementGroup>\n")

    output_file.write("\n<ElementGroup name = \"surface\" >\n")
    output_file.write(f"  {{ [ {surface_start:d} : {surface_end+1:d} ] }}\n")
    output_file.write("</ElementGroup>\n")

    output_file.write("\n<NodeConstraints>\n\n")
    output_file.write("  dx[x0] =  0.0;\n")
    output_file.write("  dy[x0] =  0.0;\n")
    output_file.write("  dz[x0] =  0.0;\n")
    output_file.write("</NodeConstraints>\n")

print("Wrote raasch.dat")

