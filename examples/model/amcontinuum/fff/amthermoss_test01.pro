input =
{
  file = "DATFILE.dat";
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

    AMType   = "FFF";

    thermalBoundaryConditions =
    {
      convCoefficient    = 40.0;
      emissivity         = 0.93;
      chamberTemperature = 407.0;
    };

    processStrategy =
    {
      type               = "cylinder";
      layerThickness     = 0.0008;         //m
      radius             = 0.010;          //m 0.125
      width              = 0.0020;         //mm
      elementSize        = 0.0005;         //mm 0.00704
      nelementWidth      = 3;              //0.000666667; //mm
      nelementHeight     = 3;              //0.000266666666666666; //mm
      feederSpeed        = 0.05;          // mm/ss 0.0352 0.04
      layerIntervalTime  = 25.5;           //s
      initialTemperature = 556.0;          //283C    580.0; //307C
      numberOfLayers     = 35;             // 30 mm total height
    };

    thermal =
    {
      baseTemperature    = 443.0;    //170 degC
      chamberTemperature = 407.0;
      tempField          = "exponential";

    };

    Material = ["Simple_PC"];

    Simple_PC =
    {
      type = "ThermoViscoElastic";

      Emod = 3.1696e9;
      mu   = [0.00854,-0.034861,0.118051,0.355763,0.273696,0.118663,0.126063,0.032086,0.001738,1.43e-04];
      dtau = [2.99e12,2.99e13,2.99e14,2.99e15,2.99e16,2.99e17,2.99e18,2.99e19,2.99e20,2.99e21];

      EmodHigh = 2360.0;                //MPa
      EmodLow = 500.0;                  //MPa
      Tg = 422.0;                     // 150.0 degC

      Pois = 0.37;                  //-
      thermalExpansion 	= 66.1e-6;  //m/m/degC
      //Cp  = 1.54;                   //J/g/degC
      heatCapacity  = 1.0e6;                   //J/kg/degC
      thermalConductivity   = 0.210;                  //W/m/K
      rho = 1200.0;                    //kg/m3
    };
  };
};

modules = [ "solv" , "vtk" , "gnu" , "h5" ];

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
  deltat    = 5.0;
  endTime   = 1500.;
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

h5 =
{
  type = "HDF5Writer";

  prefix = "$(CASE_NAME)";

  constantMesh = false;
};

