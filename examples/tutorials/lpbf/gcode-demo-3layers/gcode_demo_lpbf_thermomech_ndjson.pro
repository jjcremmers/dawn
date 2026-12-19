//----------------------------------------------------------
//  G-code demo at LPBF scale - three layers, thermo-mechanical model
//
//  The pattern of the G-code demo (rectangle, circle, mixed layer with
//  G0, G1, G2, G3, G4, G90, G91, G92, M104, M106/M107, M140, M149),
//  scaled onto a 1 x 1 mm powder bed, with the Ti6Al4V model and the
//  process of the paper: 116 W, 464 mm/s, spot radius 40 um, layers of
//  50 um, elements of 20 um.
//  Element AMThermoSmallStrainCont with B-bar, material
//  ThermoMech3PhasesConsistent (powder / melt / solid); thermal part
//  as gcode_demo_lpbf_thermal_ndjson.pro.
//
//  NDJSON variant of gcode_demo_lpbf_thermomech.pro: the ControlModule
//  sends the source path as actions from gcode_demo_lpbf.ndjson
//  (made from the G-code by gcode_time_control.py, see README.md)
//  instead of the G-code file; everything else is the same.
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

    //------------------------------------------------------
    // Powder bed, mesh, heat source
    //------------------------------------------------------

    processStrategy =
    {
      type = "gcode";
      // no file: the path comes from the ControlModule (control below);
      // M106 without S: power below

      length         = 1.0;      // mm (x)
      width          = 1.0;      // mm (y)
      layerThickness = 0.05;     // mm
      elementSize    = 0.02;     // mm, in-plane
      elementHeight  = 0.02;     // mm, gives 3 elements per layer
      power          = 1.16e5;   // mW (116 W)

      source =
      {
        type         = "NormalizedGaussianSource";
        radius       = 0.04;     // mm (1/e^2 radius)
        halfWidth    = 0.06;     // mm
        attenuation  = 10.0;     // 1/mm, absorption in depth
        absorptivity = 0.6;      // 70 W of the 116 W are absorbed

        powerIntegration =
        {
          type   = "substep";
          points = 10;           // source positions per time step along the path
        };
      };

      energyAudit = true;   // log: commanded laser energy per step (grep energyAudit *.log)
    };

    //------------------------------------------------------
    // Radiation, convection, evaporation (phase-dependent
    // surface properties), base plate, bed temperature 383 K
    //------------------------------------------------------

    thermalBoundaryConditions =
    {
      include "material/thermalBC_radiation_convection_evaporation.pro";
      phaseDependentSurfaceThermal = true;
    };

    //------------------------------------------------------
    // Material
    //------------------------------------------------------

    Material = ["Ti6Al4V"];

    Ti6Al4V =
    {
      type = "ThermoMech3PhasesConsistent";
      outputLabelSet = "smallOutput";
      include "material/10_baseline_all_active_tempdep_surface_phase_dependent.pro";
      etaZeta    = 20.0;         // K, relaxation of the melt fraction
      latentHeat = 2.9e11;       // mJ/t = 290 kJ/kg
      latentMode = "apparentCp";
    };
  };
};

//----------------------------------------------------------
//  Solver, output, checkpoints
//----------------------------------------------------------

modules = [ "solv" , "control" , "vtk" ];

control =
{
  type = "ControlModule";

  controller =
  {
    mode = "file";
    file = "gcode_demo_lpbf.ndjson";
  };

  output =
  {
    info = ["gcode"];
    maxInlineValues = 0;
  };

  triggers =
  {
    mode = "event";
  };
};

solv =
{
  type    = "NonlinearSolver";
  maxIter = 15;
  optIter = 6;               // dt is scaled by 0.5^(0.25 (iter - optIter)) per step
  maxRestartInc   = 100;
  maxRestartTotal = 100000;

  solver =
  {
    type   = "AGMRES";
    precon = "ILUd"{};
  };

  convergence =
  {
    type      = "state";
    precision = 1.0e-5;
  };

  deltat         = 1.0e-5;   // s, initial time step (adaptive)
  maxDeltat      = 1.0e-3;   // s, in the dwells; scan steps are about 2e-5 s
  minDeltat      = 1.0e-7;
  endTime        = 1.0;      // s, upper bound: the run ends with the "terminate" action
  fixedStep      = false;
  restartMaxIter = true;
};

vtk =
{
  type     = "AMVTKWriter";
  prefix   = "output/$(CASE_NAME)";
  deltat   = 1.0e-3;         // s
};

checkpoint =
{
  prefix      = "checkpoints/$(CASE_NAME)";
  resumeFrom  = "";          // "latest" continues from the newest checkpoint
  deltat      = 5.0e-3;      // s, simulated time
  keepLast    = 3;
  saveInitial = false;
};
