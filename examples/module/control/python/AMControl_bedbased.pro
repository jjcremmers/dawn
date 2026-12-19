//----------------------------------------------------------
//  Minimal Python-controlled BedBased fill task.
//----------------------------------------------------------

quiet = true;

input =
{
  file = "../../../model/amcontinuum/bedbased/L-shape/01_layers.dat";
};

checkpoint =
{
  prefix = "checkpoints/AMControl_bedbased";
  resumeFrom = "";
  interval = 0;
  deltat = 0.0;
  keepLast = 1;
  saveInitial = false;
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
      type = "gcode";

      elementSize    = 1.0;
      length         = 2.0;
      width          = 2.0;
      layerThickness = 0.5;
      elementHeight  = 0.5;

      source =
      {
        type = "gaussian";
        mode = "power";
        power = 10000.0;
        sourcePwmMax = 255.0;
        radius = 0.4;
        halfWidth = 0.4;
        attenuation = 0.0;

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

    thermalBoundaryConditions =
    {
      convCoefficient    = 1.5e-10;
      emissivity         = 0.0;
      chamberTemperature = 353.15;
      baseTemperature    = 353.15;
      bedTemperature     = 353.15;
    };

    Material = ["Ti6Al4V"];

    Ti6Al4V =
    {
      type = "ThermoElastic";
      Emod = 114000.0;
      Pois = 0.33;
      thermalExpansion = 9.0e-6;
      Tg = 293.15;
      specificHeatCapacity = 565000.0;
      thermalConductivity = 0.0067;
      density = 4.43e-6;
    };
  };
};

modules = [ "solv", "control" ];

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
    type = "state";
  };

  deltat = 0.1;
  endTime = 2.0;
  fixedStep = false;
  maxIter = 6;
};

control =
{
  type = "ControlModule";
  mode = "manual";

  output =
  {
    info = ["gcode", "meshMetadata"];
    mode = "inline";
    maxInlineValues = 0;
  };

  triggers =
  {
    mode = "event";
  };
};
