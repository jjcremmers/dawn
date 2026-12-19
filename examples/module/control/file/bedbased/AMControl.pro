//----------------------------------------------------------
//  ControlModule test - file-based action injection
//  Additive Manufacturing (LPBF) injection-only mode
//  Units: mm, s, N   (Temperature in K)
//----------------------------------------------------------

input =
{
  file = "../../../../model/amcontinuum/bedbased/L-shape/01_layers.dat";
};

checkpoint =
{
  prefix      = "checkpoints/AMControl";
  resumeFrom  = "";
  interval    = 1;
  deltat      = 0.0;
  keepLast    = 5;
  saveInitial = true;
};

debug =
{
  noiseLevel = 0;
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

    processStrategy =
    {
      type = "gcode"; // injection-only (no GCode file)

      elementSize = 0.2;
      length      = 10.0;
      width       = 10.0;
      layerThickness = 0.5;
      elementHeight  = 0.5;
      energyAudit= true;
      power = 10000.0;      // W (physical source power)

      source =
      {
        type = "NormalizedGaussianSource";     
        radius = 0.4;         // mm
        halfWidth = 0.4;      // mm
         attenuation = 10.0;     // 1/mm
 	       absorptivity = 0.6;
  
        birth =
        {
          type = "continuous";
        };
        powerIntegration =
        {
          type = "substep";
          points = 10;
        };
      };
    };

    thermalBoundaryConditions =
    {
      convCoefficient    = 0.0;
      emissivity         = 0.0;
      chamberTemperature = 353.15;
      baseTemperature    = 353.15;
      bedTemperature     = 353.15;
    };

    Material = ["Ti6Al4V"];

    Ti6Al4V =
    {
      type = "ThermoElastic";
      Emod             = 114000.0;
      Pois             = 0.33;
      thermalExpansion = 9.0e-6;
      Tg               = 293.15;
      specificHeatCapacity = 565000.0;
      thermalConductivity  = 0.0067;
      density              = 4.43e-6;
    };
  };
};

modules = [ "solv", "control", "h5","vtk"];

solv =
{
  type = "NonlinearSolver";

  constrainer =
  {
    type = "Point";
    mode = "Filter";
  };

  matrix.type = "Sparse";

  solver =
  {
    type = "AGMRES";
    precon = "ILUd"{};
  };

  convergence =
  {
    type = "state"; // checks for incremental solution vector (state)
  };

  deltat    = 0.1;  // s
  endTime   = 200.0; // s
  fixedStep = true; // Use fixed timestep for proper G-code timing
};

control =
{
  type = "ControlModule";

  controller = {
    mode = "file";
    file = "actions.ndjson";
  };

  output = {
    info = ["gcode"]; // keep output small; still shows progress
    maxInlineValues = 0;
  };

  triggers = {
    mode = "event";  // Model sets pauseRequest when action completes
  };
};

h5 =
{
  type = "HDF5Writer";
  interval = 1;
  singleFile = true;
  store = "all";
  constantMesh = false;
  prefix = "vtk/lshape_input_test";
};

vtk =
{
  type = "AMVTKWriter";
  interval = 1;
  sourceStyle = "auto";   // auto -> laser spot/beam for AMType=BedBased
  sourceShowJet = true;   // show beam when source is active
  sourceScale = 1.0;      // scales with live spot size
  sourceSegments = 24;    // smoother source geometry
  // allData = true;  // include surface elements, etc.
  prefix = "vtk/$(CASE_NAME)";
};
