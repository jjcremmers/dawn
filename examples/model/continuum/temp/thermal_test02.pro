input =
{
  file = "thermal_patchtest.dat";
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
    type     = "ThermoCont";
    elements = "all";

    Material = "Mat";

    Mat =
    {
      type = "ThermoStandard";
      specificHeatCapacity = 0.7;
      thermalConductivity  = 0.020;
      density              = 0.5;
    };
  };
};

modules = [ "solv" , "view" , "vtk" , "gnu" , "h5" ];

h5 =
{
  type = "HDF5Writer";
  
  prefix = "$(CASE_NAME)";  
};

solv = 
{
  type = "NonlinearModule";

  constrainer =
  {
    type = "Point";
    mode = "Filter";
  };

  matrix.type = "Sparse";

  solver =
  {
    type = "LU";
  };
  
  lambda = "1.0";
    
  fixedStep = true;
  deltat    = 0.1;
  endTime   = 20.0;
};

vtk =
{
  type = "VTKWriter";
  
  prefix = "$(CASE_NAME)";

  format = "ascii";
};

gnu =
{ 
  type = "GnuplotModule";

  file = "$(CASE_NAME).gnu";

  labels = ["time","temp"];

  temp =
  {
    type = "state";
    nodes = 2;
    component = "temp";
  };
};
