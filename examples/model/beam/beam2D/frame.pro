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
   
      area     = 6.0;
      emod     = 7.2e3;
      I        = 2.0;
    };
  };
};

modules = [ "solv" , "gnu" , "vtk" ];

solv = 
{
  type = "RiksSolver";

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
  precision = 1.0e-8;
  maxIter   = 20;

  mainLoad = 
  {
    lambda    = 0.5;
    maxLambda = 60.0;
  };

  convergence =
  {
    method    = "residue";
    precision = 1.0e-8;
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

  labels =[ "dispx" , "dispy" , "load" ];

  dispx =
  {
    type = "state";
    nodes = 8;
    component = "dx";
    factors = 1.0;
  };
  
  dispy = 
  {
    type = "state";
    nodes = 8;
    component = "dy";
    factors = -1.0;
  };

  load =
  {
    type = "loadScale";
    factors = 1.0;
  };
};

output = 
{
  type     = "tt";
  file     = "$(CASE_NAME).out";
  append   = false;
  interval = 1;

  vectors  = [ "state = solution" ];
};

vtk =
{
  type = "VTKWriter";

  prefix = "$(CASE_NAME)";
};
 

test =
{
  name      = "Beam Frame Model";
  type      = "fast";
  precision = 1.0e-4;
  compare   = [ 89.065, 98.279, 60.0 ];
  author    = "joris";
};
