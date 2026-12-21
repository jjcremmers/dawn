input =
{
  file = "$(CASE_NAME).dat";
};

debug =
{
  noiseLevel = 2;
};

gnu =
{
  type = "Gnuplot";

  file = "$(CASE_NAME).gnu";

  labels =[ "dispx" , "dispy" , "load" ];

  dispx =
  {
    type = "state";
    nodes = 3;
    component = "temp";
  };

  dispy =
  {
    type = "state";
    nodes = 3;
    component = "temp";
  };
};

model =
{
  type  = "Matrix";
  matrix.type = "Sparse";
  matrix.findSuperNodes = true;
  matrix.symmetric      = true;

  model =
  {
    type  = "Multi";
    models = [ "mech"];

    mech =
    {
      type     = "AMThermoCont";

      AMType   = "General";

      thermalBoundaryConditions =
      {
         baseTemperature = 200.;
         chamberTemperature = 150.;
         initialTemperature = 300.;
         tempField = "exponential";
         
         tempExt = 303.0;
         convCoefficient = 0.001;
         emissivity = 0.001;
         
               };

      Material = "Mat1";

    thermal =
    {
      baseTemperature    = 443.0;    //170 degC
      chamberTemperature = 407.0; 
      tempField          = "exponential";
      
    };
    
      initialTemperature = 556.0;          //283C    580.0; //307C

      Mat1 =
      {
      type = "ThermoStandard";
      Emod = 13000.0;
      Pois = 0.4;
      thermalExpansion = 1.0e-3;
      specificHeatCapacity  = 0.7;
      thermalConductivity   = 0.001;
      density = 0.5;
      };
    };
  };
};

modules = [ "solv" , "vtk" ];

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
// Option1:
//    type = "LU";

// Option2:
    type = "AGMRES";

    precon = "ILUd"{};

// Option3:
//    type = "Skyline";
  };

  deltat    = 0.2;
  endTime   = 20.;
  fixedStep = true;
};

vtk =
{
  type = "AMVTKWriter";

  prefix = "$(CASE_NAME)";
};

test =
{
  name      = "Standard 2D patch test";
  type      = "fast";
  precision = 1.0e-4;
  compare   = [ 0.0001755 , 4.087e-05 ];
  author    = "joris";
};
