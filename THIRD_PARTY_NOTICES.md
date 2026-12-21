# Third Party Notices

This file was generated from `CMakeLists.txt`.

It lists third-party packages referenced by the CMake build. Review packaged binaries separately to confirm the exact license texts that must be redistributed.

| Package | Version | License | Copyleft | Homepage | Required | Components | Optional components | Detected from |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Armadillo | 12.6.7 | Apache-2.0 | no | https://arma.sourceforge.net/ | no | - | - | build/CMakeCache.txt, find_package |
| Eigen3 | 3.4.0 (requested 3.3) | MPL-2.0 | yes | https://eigen.tuxfamily.org/ | yes | - | - | build/CMakeCache.txt, find_package, target_link_libraries |
| HDF5 | 1.10.10 | HDF5 License | no | https://www.hdfgroup.org/solutions/hdf5/ | yes | C, CXX | - | build/CMakeCache.txt, find_package, target_include_directories |
| Jem | 2024 | LGPL-2.1-or-later | yes | https://jive.dynaflow.com/ | no | - | - | /home/jremmers/JemJiveLibs/jive/jem-2024, JEMDIR/JEM_LIBS, build/CMakeCache.txt |
| Jive | 2024 | LGPL-2.1-or-later | yes | https://jive.dynaflow.com/ | no | - | - | /home/jremmers/JemJiveLibs/jive/jive-2024, JIVEDIR/JIVE_LIBS, build/CMakeCache.txt |
| MPI | 3.1 | Implementation dependent | unknown | https://www.mpi-forum.org/ | no | - | - | build/CMakeCache.txt, find_package, target_link_libraries |
| Python3 | 3.12.3 | Python Software Foundation License | no | https://www.python.org/ | no | Development.Module, Interpreter | - | build/CMakeCache.txt, find_package, target_link_libraries |
| TIFF | 4.5.1 | libtiff License | no | http://www.simplesystems.org/libtiff/ | no | - | - | build/CMakeCache.txt, target_link_libraries |
| VTK | 9.1 (requested 9.0) | BSD-3-Clause | no | https://vtk.org/ | yes | CommonCore, CommonDataModel, FiltersCore, FiltersGeneral, FiltersGeometry, FiltersSources, IOLegacy, IOXML, InteractionStyle, RenderingCore, RenderingOpenGL2 | IOImage, RenderingFreeType | build/CMakeCache.txt, find_package |
| ZLIB | 1.3 | Zlib License | no | https://zlib.net/ | no | - | - | build/CMakeCache.txt, target_link_libraries |
| pybind11 | - | BSD-3-Clause | no | https://github.com/pybind/pybind11 | no | - | - | find_package, target_link_libraries |

## Notes

- Jem and Jive are configured through `JEMDIR` and `JIVEDIR` rather than `find_package`.
- The `Version` column uses `CMakeCache.txt` when available; otherwise it falls back to versions requested in `find_package`.
- `Copyleft` is based on the package-level license metadata in the generator script and should be reviewed when package versions or distributions change.
- MPI is an API standard; the actual notice depends on the MPI implementation used for a given build.
- Python3 and pybind11 are only needed when the optional Python control module is enabled.
