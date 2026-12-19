//----------------------------------------------------------
//  Single melt line, thermal model (thermal part of case A00 of the paper)
//
//  Same track, mesh, material, boundary conditions and solver as
//  A00_thermomech.pro; only the element (AMThermoCont, temperature
//  only) and the material model (ThermoStandard3PhasesConsistent)
//  differ. The mechanical dissipation r_mech of the coupled model is
//  missing here.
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
    type = "AMThermoCont";
    elements = "all";
    AMType = "BedBased";
    heatCapacityMatrix = "lumped";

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
      type = "ThermoStandard3PhasesConsistent";
      include "material/10_baseline_all_active_tempdep_surface_phase_dependent.pro";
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

// HDF5 output every 2e-5 s as for the paper evaluation:
// use modules = [ "solv" , "vtk" , "h5" ]; and uncomment the next line.
// include "additional/output_h5.pro";
