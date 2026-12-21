input =
{
  file = "$(CASE_NAME).dat";
};

model =
{
  type  = "Matrix";
  matrix.type = "Sparse";
  matrix.findSuperNodes = true;
  matrix.symmetric      = true;

  model =
  {
    type   = "AMThermoCont";
    AMType = "FFF";

    thermalBoundaryConditions =
    {
      convCoefficient    = 40.0;
      emissivity         = 0.93;
      baseTemperature    = 443.0;
      chamberTemperature = 407.0;
    };

    processStrategy =
    {
      type               = "cylinder";
      layerThickness     = 0.0008;
      radius             = 0.010;
      width              = 0.0020;
      elementSize        = 0.0010;
      nelementWidth      = 1;
      nelementHeight     = 1;
      feederSpeed        = 0.025;
      layerIntervalTime  = 5.0;
      initialTemperature = 556.0;
      numberOfLayers     = 8;
    };

    Material = "Mat";

    Mat =
    {
      type = "ThermoElastic";

      Emod = 3.1696e9;
      Pois = 0.37;
      Tg       = 422.0;

      thermalExpansion    = 66.1e-6;
      specificHeatCapacity = 1.0e6;
      thermalConductivity = 0.210;
      density             = 1200.0;
    };
  };
};

modules = [ "solv" , "vtk" , "gnu" ];

solv =
{
  type = "NonlinearSolver";

  solver =
  {
    type = "AGMRES";
    precon = "ILUd"{};
  };

  fixedStep = true;
  deltat    = 0.1;
  endTime   = 20.0;
};

vtk =
{
  type     = "AMVTKWriter";
  interval = 1;
  prefix   = "$(CASE_NAME)";
};

gnu =
{
  type = "Gnuplot";

  file = "$(CASE_NAME).gnu";

  labels = [ "modelSize" , "time" ];
};
