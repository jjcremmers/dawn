include "10_baseline_all_active_tempdep.pro";

// Explicit per-phase surface properties so `phaseDependentSurfaceThermal = true`
// uses phase-mixed convection/emissivity instead of falling back to the global BC.
powder_convCoefficient = 0.01;
powder_emissivity      = 0.85;

solid_convCoefficient  = 0.025;
solid_emissivityFunc   = "0.30+1.6e-4*(temp-293)";

melt_convCoefficient   = 0.04;
melt_emissivityFunc    = "6.99e-5 * (temp - 1928.0) + 0.357";
