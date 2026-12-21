//----------------------------------------------------------
//  Single melt line, thermo-mechanical model (case A00 of the paper)
//
//  Ti6Al4V, one track of 1 mm, P = 116 W, v = 464 mm/s (0.25 J/mm),
//  layer 50 um, 50 ms (scan 2.2 ms, then cooling).
//  Element AMThermoSmallStrainCont with B-bar, material
//  ThermoMech3PhasesConsistent (powder / melt / solid).
//  Model, material, process and solver settings as A00 (= Table 2
//  baseline); only the output differs (VTK instead of HDF5).
//
//  Units: mm, s, tonne, N (stress MPa, energy mJ, power mW, temperature K)
//----------------------------------------------------------

input =
{
  file = "empty_mesh.dat";   // the bed-based model builds its own mesh
};

model =
{
  type = "Matrix";

  matrix.type = "Sparse";
  matrix.findSuperNodes = true;
  matrix.symmetric = true;

  model =
  {
    type = "AMThermoSmallStrainCont";
    elements = "all";
    AMType = "BedBased";
    heatCapacityMatrix = "lumped";
    volumetricIntegration = "bbar";   // against volumetric locking (code default: "full")

    // Domain, mesh, heat source and G-code path
    processStrategy =
    {
      include "additional/printStrategy_thin_small.pro";
    };

    // Radiation, convection, evaporation, base plate (Robin) and bed temperature
    thermalBoundaryConditions =
    {
      include "material/thermalBC_radiation_convection_evaporation.pro";
      phaseDependentSurfaceThermal = true;   // surface h and emissivity mixed from the phases
    };

    Material = ["Ti6Al4V"];

    Ti6Al4V =
    {
      type = "ThermoMech3PhasesConsistent";
      include "material/10_baseline_all_active_tempdep_surface_phase_dependent.pro";
      outputLabelSet = "smallOutput";
      etaZeta = 20.0;          // K, relaxation of the melt fraction
      latentHeat = 2.9e11;     // mJ/t = 290 kJ/kg
      latentMode = "apparentCp";
    };
  };
};

modules = [ "solv" , "vtk" ];

// Adaptive time step, Newton-Raphson, end time 50 ms
include "additional/solver_adaptive.pro";

vtk =
{
  type = "AMVTKWriter";
  prefix = "output/$(CASE_NAME)";
  deltat = 2.5e-4;   // s; every step once the steps are larger (cooling)
};

// Output as for the paper evaluation (HDF5 every 2e-5 s, about 160 MB):
// use modules = [ "solv" , "vtk" , "h5" ]; and uncomment the next line.
// include "additional/output_h5.pro";
