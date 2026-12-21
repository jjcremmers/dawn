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
    type  = "Multi";
    models = [ "mech" ];
    
    mech =
    {
      type     = "SmallStrainCont";
      elements = "all";

      Material = "Mat";

      Mat =
      {
        type = "PlaneStress";
        Emod = 1.0e6;
        Pois = 0.25;
        rho = 3.45;
        density = 3.45;
      };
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
  type = "LinearModule";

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

  loadCases = ["mainLoad"];

  mainLoad =
  {
    prescribedState = "load1";
  };
};

info =
{
  type = "LoadStepInfo";

   interval = 2.0;

   hotData = [ "tip" ];

   tip =
   {
     node = 3;
     dof  = "dx";
   };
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

  labels = ["dispx5","dispx6","dispy5","dispy6","stressxx","stressyy","stressxy","intx3","inty4","time","load","energy"];

  dispx5 =
  {
    type = "state";
    nodes = 5;
    component = "dx";
  };

  dispx6 =
  {
    type = "state";
    nodes = 6;
    component = "dx";
  };

  dispy5 =
  {
    type = "state";
    nodes = 5;
    component = "dy";
  };

  dispy6 =
  {
    type = "state";
    nodes = 6;
    component = "dy";
  };

  stressxx =
  {
    type = "S11";
    nodes = 5;
  };

  stressyy =
  {
    type = "S22";
    nodes = 5;
  };

  stressxy =
  {
    type = "S12";
    nodes = 5;
  };

  intx3 =
  {
    type = "intforce";
    nodes = 3;
    component = "dx";
  };

  inty4 =
  {
    type = "intforce";
    nodes = 4;
    component = "dy";
  };

  time =
  { 
    type = "time";
  };
  
  load = 
  {
    type = "loadfactor";
  };
};
test =
{
  name      = "MacNeal_Harder_Test";
  type      = "fast";
  precision = 1.0e-4;
  compare   = [ 5.000e-05 , 0.0001950 , 4.000e-05 , 0.0001200 , 1333.3 , 1333.3 , 400.0 , 128.0 , 136.0 ];
  author    = "joris";
};
