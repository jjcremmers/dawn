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
    type     = "AMHygroSmallStrainCont";

    elements = "all";

    AMType   = "FFF";

    Material = "Mat";

    processStrategy =
    {
      type               = "wall";
      layerThickness     = 0.0008;
      length             = 0.025;
      width              = 0.0020;
      elementSize        = 0.0005;
      nelementWidth      = 3;
      nelementHeight     = 3;
      feederSpeed        = 0.05;
      layerIntervalTime  = 25.5;
      initialTemperature = 0.80;
      numberOfLayers     = 5;
    };

    hygroBoundaryConditions =
    {
      convCoefficient = 10.0;
      humidity        = 0.20;
    };

    thermalBoundaryConditions =
    {
      chamberTemperature = 0.20;
    };

    Mat =
    {
      type = "Isotropic";

      Emod = 13000.0;
      Pois = 0.30;

      hygroExpansion    = 1.0e-3;
      hygroCapacity     = 0.70;
      hygroConductivity = 0.020;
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
  deltat    = 0.01;
  endTime   = 2.5;
};

vtk =
{
  type      = "AMVTKWriter";
  interval  = 1;
  prefix    = "$(CASE_NAME)";
};

gnu =
{
  type = "Gnuplot";

  file = "$(CASE_NAME).gnu";

  labels = [ "modelSize" , "time" ];
};
