//----------------------------------------------------------
//  G-Code Demo - three-phase thermo-mechanical model
//  Same G-code path as gcode_demo.pro (G0, G1, G2, G3, G4, G90,
//  G91, G92, M104, M106/M107, M140, M149), with the powder / melt /
//  solid model ThermoMech3PhasesConsistent (B-bar) and the Ti6Al4V
//  material of the paper revision runs (material/); thermal part as
//  gcode_demo_thermal_3phases.pro.
//  Units: mm, s, t, MPa (power in mW, temperature in K)
//  NDJSON variant of gcode_demo_thermomech_3phases.pro: the ControlModule reads the
//  source path from gcode_demo.ndjson instead of the G-code file.
//----------------------------------------------------------

input =
{
  file = "mesh.dat";
};

model =
{
  type  = "Matrix";

  matrix.type = "Sparse";
  matrix.findSuperNodes = true;
  matrix.symmetric      = true;

  model =
  {
    type     = "AMThermoSmallStrainCont";
    elements = "all";
    AMType   = "BedBased";
    heatCapacityMatrix    = "lumped";
    volumetricIntegration = "bbar";

    //------------------------------------------------------
    // Printing / Process Parameters
    //------------------------------------------------------

    processStrategy =
    {
      type = "gcode";

      elementSize    = 0.4;    // mm (coarse demo mesh)
      elementHeight  = 0.25;   // mm (2 elements per layer)
      length         = 10.0;   // mm
      width          = 10.0;   // mm
      layerThickness = 0.5;    // mm
      power          = 6.0e4;  // mW (60 W)

      source =
      {
        type         = "NormalizedGaussianSource";
        radius       = 0.6;    // mm
        halfWidth    = 0.9;    // mm
        attenuation  = 2.0;    // 1/mm (depth scale = one layer)
        absorptivity = 0.6;

        powerIntegration =
        {
          type   = "substep";
          points = 10;
        };
      };
    };

    //------------------------------------------------------
    // Thermal Boundary Conditions (radiation, convection,
    // evaporation; phase-dependent surface properties)
    //------------------------------------------------------

    thermalBoundaryConditions =
    {
      include "material/thermalBC_radiation_convection_evaporation.pro";
      phaseDependentSurfaceThermal = true;
      baseConvCoefficient = 10.0;   // mW/(mm^2*K), base plate estimate (README)
    };

    //------------------------------------------------------
    // Material Definition
    //------------------------------------------------------

    Material = ["Ti6Al4V"];

    Ti6Al4V =
    {
      type = "ThermoMech3PhasesConsistent";
      outputLabelSet = "smallOutput";
      include "material/10_baseline_all_active_tempdep_surface_phase_dependent.pro";
      etaZeta    = 20.0;
      latentHeat = 2.9e11;
      latentMode = "apparentCp";
    };
  };
};


//----------------------------------------------------------
//  Solver / Output Settings
//----------------------------------------------------------

modules = [ "solv" , "control" , "vtk" ];

control =
{
  type = "ControlModule";

  controller =
  {
    mode = "file";
    file = "gcode_demo.ndjson";   // converted from gcode_demo.gcode (README)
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
  optIter = 6;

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

  deltat         = 1.0e-3;  // s, initial time step (adaptive)
  maxDeltat      = 0.1;     // s, at most 0.17 mm source travel per step
  minDeltat      = 1.0e-7;
  endTime        = 60.0;    // s (path ends at about 45 s)
  fixedStep      = false;
  restartMaxIter = true;
};

vtk =
{
  type     = "AMVTKWriter";
  interval = 1;
  prefix   = "output/$(CASE_NAME)";
};
