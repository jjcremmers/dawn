//----------------------------------------------------------
//  G-Code Demo - General example exercising G0, G1, G2, G3,
//  G4, G90, G91, G92, M104, M106/M107, M140, M149
//  Additive Manufacturing (LPBF) Thermo-Mechanical Model
//  Units: mm, s, N, kg (energy mJ, power mW, temperature K)
//  NDJSON variant of gcode_demo.pro: the ControlModule reads the
//  source path from gcode_demo.ndjson instead of the G-code file.
//----------------------------------------------------------

input =
{
  file = "mesh.dat";
};

checkpoint =
{
  prefix      = "checkpoints/$(CASE_NAME)";
  resumeFrom  = ""; // use "latest" to continue from the newest checkpoint
  interval    = 1;
  deltat      = 0.0;
  keepLast    = 5;
  saveInitial = true;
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

    //------------------------------------------------------
    // Printing / Process Parameters
    //------------------------------------------------------

    processStrategy =
    {
      type = "gcode";   // needed without a G-code file

      // --- Consistent units: mm, s, N ---
      elementSize    = 0.2;   // mm
      length         = 10.0;  // mm
      width          = 10.0;  // mm
      layerThickness = 0.5;   // mm (Agglomerated)
      elementHeight  = 0.1;   // mm (vertical discretization)

      source =
      {
        type = "gaussian";
        mode = "power";
        power = 4.0e4;         // mW (40 W); used by M106 without S
        radius = 0.4;          // mm
        halfWidth = 0.4;       // mm
        attenuation = 0.0;     // 1/mm
        birth =
        {
          type = "continuous";
        };
        powerIntegration =
        {
          type = "substep";
          points = 1;
        };
      };
    };

    //------------------------------------------------------
    // Thermal Boundary Conditions
    //------------------------------------------------------
    thermalBoundaryConditions =
    {
      convCoefficient    = 0.015;    // mW/(mm^2*K) = 15 W/(m^2*K)
      emissivity         = 0.0;
      chamberTemperature = 353.15;   // K
      baseTemperature    = 353.15;   // K
      bedTemperature     = 353.15;   // K
    };

    //------------------------------------------------------
    // Material Definition
    //------------------------------------------------------
    Material = ["Ti6Al4V"];

    Ti6Al4V =
    {
      type = "ThermoElastic";

      // --- Mechanical Properties ---
      Emod             = 114000.0;   // N/mm^2  (114 GPa)
      Pois             = 0.33;
      thermalExpansion = 9.0e-6;     // 1/K
      Tg               = 293.15;     // K (reference temperature)

      // --- Thermal Properties ---
      specificHeatCapacity = 565000.0;  // N*mm/(kg*K)
      thermalConductivity  = 6.7;       // mW/(mm*K) = W/(m*K)
      density              = 4.43e-6;   // kg/mm^3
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
  type = "NonlinearSolver";

  solver =
  {
    type = "AGMRES";
    precon = "ILUd"{};
  };

  convergence =
  {
    type = "statePerDof";   // "state" fails in the laser-off travel step (README)
  };

  deltat    = 0.05;   // s (smaller for better arc resolution)
  endTime   = 100.0;   // s
  fixedStep = true;
};


vtk =
{
  type = "AMVTKWriter";
  interval = 1;
  prefix = "output/$(CASE_NAME)";
};
