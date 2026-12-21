//----------------------------------------------------------
//  File-based control: FFF flat detailed wall with base release
//----------------------------------------------------------

input =
{
  file = "../../../../model/amcontinuum/fff/gcode-demo/DATFILE.dat";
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

    birthModel =
    {
      stressFreeReference = true;
      stiffnessRamp =
      {
        minScale       = 1e-3;
        durationFactor = 0.3;
        minDuration    = 0.1;
      };
    };

    processStrategy =
    {
      type  = "gcode";
      units = "mm";
      mode  = "injected";
      file  = "wall.gcode";

      length      = 9.0; // keep the bead fully inside the domain with visible end-caps
      width       = 3.0;
      feederSpeed = 20.0;
      spotSize    = 1.4; // mm (effective cylindrical bead width for FFF sweeps)
      elementSize = 0.1;
      layerThickness = 0.3;   // mm (matches wall.gcode layer step for a flat FFF wall)
      elementHeight  = 0.025; // mm (fine Z detail for the bead surface)

      source =
      {
        shape = "cylindrical";
        mode = "temperature";
        birthTemperature = 623.15;
        radius    = 0.7;  // mm (bead width = 1.4 mm)
        feedrateControlsSpotSize = false; // keep demo bead width fixed; otherwise F240 scales it to 5.6 mm
        birth =
        {
          type      = "continuous";
          samples   = 8;
          threshold = 0.18;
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
      convCoefficient    = 35.0;
      emissivity         = 0.95;
      chamberTemperature = 293.15;
      baseTemperature    = 333.15; // K (60 C heated build plate)
    };

    Mat2 =
    {
      type    = "ThermoElastic";
      Emod    = 1500.0;
      Pois    = 0.35;
      thermalExpansion     = 220.0e-6;
      Tg                   = 378.15;
      specificHeatCapacity = 1700.0;
      thermalConductivity  = 0.18;
      density              = 1.04;
    };
  };
};

modules = [ "solv", "control", "vtk" ];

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
  endTime   = 60.0;
};

control =
{
  type = "ControlModule";

  controller =
  {
    mode = "file";
    file = "actions_release.ndjson";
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

vtk =
{
  type = "AMVTKWriter";
  interval = 1;
  sourceStyle = "auto";   // auto -> FFF nozzle for AMType=FFF
  sourceShowJet = true;    // show extrusion hint when source is active
  sourceScale = 1.0;       // scales nozzle with live bead width
  sourceSegments = 24;     // smoother source geometry
  prefix = "vtk/AMControl_release_flatbead";
};
