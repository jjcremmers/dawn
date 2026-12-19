input =
{
  file = "hygrosmallstrain_patchtest02.dat";
};

model =
{
  type  = "Matrix";
  matrix.type = "Sparse";
  matrix.findSuperNodes = true;
  matrix.symmetric      = true;

  model =
  {
    type     = "HygroSmallStrainCont";

    Material = "Mat";
    
    Mat =
    {
      type = "PlaneStrain";
      
      Emod = 1000.0;
      Pois =    0.3;

      hygroExpansion    = 1.0e-3;      
      hygroCapacity     = 0.7;
      hygroConductivity = 0.020;
    };
  };
};

modules = [ "solv" , "vtk" , "h5", "gnu" ];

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
  
  lambda    = "0.1*t*(t<=10)+(t>10)";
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

  labels = ["time","moist1"];

  moist1 =
  {
    type = "state";
    nodes = 2;
    component = "humidity";
  };
};
