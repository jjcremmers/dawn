//----------------------------------------------------------
//  G-Code Demo - FFF (Fused Filament Fabrication)
//  Uses FFF processStrategy.type = "gcode"
//  Model uses m, s, N; processStrategy below is written in mm
//  via processStrategy.units = "mm" (auto-converted internally).
//----------------------------------------------------------

input =
{
  file = "DATFILE.dat";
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
    AMType   = "FFF";

    Material = "Mat2";

    birthModel = {
      stressFreeReference = false;
      stiffnessRamp =
      {
        mode           = "off";
        minScale       = 1e-3;
        durationFactor = 0.3;
        minDuration    = 0.1;
      };
    };

    processStrategy =
    {
      type = "gcode";
      units = "mm";
      file  = "gcode_fff_demo.gcode";

      length = 20.0; // mm
      width  = 20.0; // mm

      feederSpeed           = 30.0;   // mm/s
      spotSize              = 0.8;    // mm

      elementSize = 0.05; // mm (finer XY to make bead side curvature visible)
      layerThickness = 0.2; // mm (fallback/reference; G-code remains primary for FFF)
      elementHeight  = 0.05; // mm (vertical activation discretization)

      source =
      {
        shape = "capsule";
        mode = "temperature";
        birthTemperature = 503.15; // K (230 C extrusion temperature)
        radius = 0.3; // mm (narrower bead to emphasize rounded corners)
        birth =
        {
          type = "continuous";
          samples = 5;
          threshold = 0.20;
        };
        powerIntegration =
        {
          type = "substep";
          points = 1;
        };
      };
    };

    thermalBoundaryConditions =
    {
      convCoefficient    = 15.0;
      emissivity         = 0.95;
      chamberTemperature = 313.15; // K (40 C chamber / enclosure)
    };

    Mat2 =
    {
      type    = "ThermoElastic";
      Emod    = 2500.0;            // effective ABS-like stiffness (example scale)
      Pois    = 0.35;
      thermalExpansion = 85.0e-6;
      Tg      = 378.15;            // K (~105 C)
      specificHeatCapacity = 1700.0;
      thermalConductivity  = 0.18;
      density = 1.04;
    };
  };
};

modules = [ "solv", "vtk"];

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

  fixedStep = true;
  deltat    = 0.02;
  endTime   = 20.0;
};

vtk =
{
  type      = "AMVTKWriter";
  interval  = 1;
  prefix    = "output/$(CASE_NAME)";
};
