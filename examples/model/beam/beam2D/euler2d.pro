input =
{
  file = "euler2d.dat";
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
    models = [ "mech" , "load" ];

    load =
    {
      type      = "PointLoad";
      loadTable = "load1";
      loadCase  = "mainLoad";	
    };
    
    mech =
    {
      type     = "BeamNonLin2D";
      elements = "all";
   
      area     = 100.0;
      emod     = 1.0e3;
      I        = 800.0;
    };
  };
};

modules = [ "solv" , "gnu" , "vtk" ];

solv = 
{
  type = "RiksModule";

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

  method    = "Total";
  precision = 1.0e-4;
  maxIter   = 20;

  mainLoad = 
  {
    lambda = 1.0;
    maxLambda = 100.0;
  };	
};

solvinfo =
{
  type = "LoadStepInfo";
};

gnu =
{
  type = "Gnuplot";

  file = "$(CASE_NAME).gnu";

  labels =[ "dispx" , "dispy" , "loadScale" ];

  dispx =
  {
    type = "state";
    nodes = 11;
    component = "dx";
    factors = -1.0;
  };
  
  dispy = 
  {
    type = "state";
    nodes = 6;
    component = "dy";
    factors = 1.0;
  };
};

vtk =
{
  type = "VTKWriter";
  
  prefix = "$(CASE_NAME)";
};

test =
{
  name      = "Beam Euler Model";
  type      = "fast";
  precision = 1.0e-2;
  compare   = [ 3.7632e+02 , 1.5899e+02 , 1.0000e+02 ];
  author    = "joris";
};
