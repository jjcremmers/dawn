# Single melt line (case A00 of the paper)

The single melt line of the paper "A Phase-Dependent Process-Resolved
Thermo-Mechanical Finite Element Framework for Laser Powder Bed Fusion":
case A00, the baseline of the parameter study (Table 2) and of the
computational cost study (appendix). The track runs once with the
thermo-mechanical model, as in the paper, and once with the thermal model
alone.

| File | Content |
|---|---|
| `A00_thermomech.pro` | thermo-mechanical model (case A00) |
| `A00_thermal.pro` | thermal model, otherwise the same input |
| `additional/printStrategy_thin_small.pro` | powder bed, mesh, heat source, G-code file |
| `additional/1line_thin_small.gcode` | the track |
| `additional/solver_adaptive.pro` | Newton-Raphson solver with adaptive time step |
| `additional/output_h5.pro` | HDF5 output as used for the evaluation in the paper |
| `material/10_baseline_all_active_tempdep.pro` | Ti6Al4V: powder, melt and solid properties, melting, latent heat |
| `material/10_baseline_all_active_tempdep_surface_phase_dependent.pro` | the same plus the phase-dependent surface properties (convection, emissivity) |
| `material/thermalBC_radiation_convection_evaporation.pro` | thermal boundary conditions: convection, radiation, evaporation, base plate, bed and chamber temperature |
| `empty_mesh.dat` | empty mesh file: the bed-based model builds its own mesh |

All inputs use mm, s, tonne and N: stress in MPa, density in t/mm^3, energy in
mJ, power in mW, specific heat in mJ/(t K), conductivity in mW/(mm K)
(= W/(m K)), heat transfer coefficient in mW/(mm^2 K) (= 1000 W/(m^2 K)),
temperature in K.

## Case

| | |
|---|---|
| powder bed | 1.5 x 0.5 mm, one layer of 50 um; the base plate is not meshed |
| mesh | 20 um in the plane, 3 elements per layer (`elementHeight = 0.02`), 5625 elements |
| track | x = 0.25 -> 1.25 mm at y = 0.25 mm, 116 W at 464 mm/s (0.25 J/mm), 2.16 ms |
| heat source | `NormalizedGaussianSource`: 1/e^2 radius 40 um, absorptivity 0.6, decay in depth 1/`halfWidth` + `attenuation` = 1/0.06 + 10 = 26.7 1/mm; 10 source positions per time step along the path |
| thermal boundary conditions | top: convection, radiation and evaporation (Ti and Al), h and emissivity mixed from the phases at the surface (`phaseDependentSurfaceThermal = true`); chamber 313 K; bed and base 383 K; base plate as heat flux `baseConvCoefficient` (T - `baseTemperature`) with 100 mW/(mm^2 K) |
| material | powder (40 % porosity), melt and solid with temperature-dependent density, conductivity and heat capacity; melting point 1903 K, mushy range `deltaTemp` = 100 K, melt-fraction relaxation `etaZeta` = 20 K, latent heat 290 kJ/kg as apparent heat capacity, `referenceDensity` = powder density at 293 K |
| thermo-mechanical part | `AMThermoSmallStrainCont` with B-bar (`volumetricIntegration = "bbar"`) and `ThermoMech3PhasesConsistent`: viscoelastic melt, viscoplastic solid with temperature-dependent yield stress, compliant powder; transformation strain from the phase densities; mechanical dissipation as heat source |
| solver | lumped heat capacity, Newton-Raphson (monolithic in the coupled model, temperature tangent `tempTangent = "simple"`, the default), `state` convergence check (1e-5), adaptive time step (initial 1e-5 s, `optIter = 6`, `maxIter = 15`), end time 50 ms |

The two inputs differ in four lines, all in the element and the material model:

| | `A00_thermomech.pro` | `A00_thermal.pro` |
|---|---|---|
| element `type` | `AMThermoSmallStrainCont` | `AMThermoCont` |
| `volumetricIntegration` | `"bbar"` (B-bar) | not set (no displacements) |
| material `type` | `ThermoMech3PhasesConsistent` | `ThermoStandard3PhasesConsistent` |
| `outputLabelSet` | `"smallOutput"` | not set (a keyword of the coupled material only) |
| unknowns | displacements and temperature, monolithic | temperature |

The thermal model has the same heat equation without the mechanical
dissipation of the coupled model.

## Running

From this folder, with Dawn's `bin/` in the `PATH`:

```bash
dawn A00_thermal.pro
dawn A00_thermomech.pro
```

Runtimes on a laptop (Intel Core i5-1335U, one core):

| Input | Runtime |
|---|---|
| `A00_thermal.pro` | about 4 min (77 steps) |
| `A00_thermomech.pro` | about 25 min (estimated from the first steps) |

During the scan the time step is about 2.8e-5 s (13 um of path per step, 5-7
Newton iterations); afterwards it grows during the cooling to 50 ms.

## Output

`output/<case>.pvd` with `output/<case>_t*.vtu` every 0.25 ms simulated time
(every step when the steps are larger), for ParaView: temperature, phase
fractions (`MassFraction*`, `VolumeFraction*`) and, in the thermo-mechanical
model, displacements and stresses. The source position is in
`output/<case>_source.pvd`.

For the evaluation of the paper the results were written as HDF5 every 2e-5 s
(about 160 MB): add `"h5"` to `modules` and uncomment
`include "additional/output_h5.pro";` at the end of the inputs. The metrics of
Table 2 are taken at the probe, the top-surface node at (0.74, 0.26, 0.05) mm:
peak temperature and largest cooling rate from the probe history, sigma_xx,
sigma_yy and the von Mises inherent strain at the end; the track width is the
y-extent of the top-surface nodes with solid mass fraction above 0.5 at the
probe x.
