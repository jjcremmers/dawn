input =
{
  file = "$(CASE_NAME).dat";
};

debug =
{
  noiseLevel = 2;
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

    processStrategy =
    {
      type               = "wall";
      layerThickness     = 0.0008;         //m
      radius             = 0.010;          //m 0.125

      length             = 0.025;
      width              = 0.0020;         //mm
      elementSize        = 0.0005;         //mm 0.00704
      nelementWidth      = 3;              //0.000666667; //mm
      nelementHeight     = 3;              //0.000266666666666666; //mm
      feederSpeed        = 0.05;          // mm/ss 0.0352 0.04
      layerIntervalTime  = 25.5;           //s
      initialTemperature = 556.0;          //283C    580.0; //307C
      numberOfLayers     = 5;
    };

    thermalBoundaryConditions =
    {
      convCoefficient    = 40.0;
      emissivity         = 0.93;
      chamberTemperature = 407.0;
    };

    Mat2 =
    {
      type    = "Isotropic";
      Emod    = 13000.0;
      Pois    = 0.3;
      Cp      = 0.7;
      k       = 0.001;
      density = 0.5;
      thermalExpansion 	= 66.1e-6;  //m/m/degC

      heatCapacity  = 1.0e6;                   //J/kg/degC
      thermalConductivity   = 0.210;                  //W/m/K
    };
  };
};

modules = [ "solv" , "vtk" , "h5" ];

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
  deltat    = 0.01;
  endTime   = 2.5;
};

vtk =
{
  type      = "AMVTKWriter";
  interval  = 1;
  prefix    = "$(CASE_NAME)";
};

h5 =
{
  type = "HDF5Writer";

  prefix = "$(CASE_NAME)";

  constantMesh = false;
};
