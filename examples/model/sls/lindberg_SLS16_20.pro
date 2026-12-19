input =
{
  file = "lindberg_SLS16_20.dat";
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
      type     = "SLS";
      elements = "all";

      condensation = true;

      Material = "Aluminium";

      Aluminium =
      {
        type = "Isotropic";
        Emod = 30000.00;
        Pois = 0.3;
        Rho  = 10.0;
      };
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
    type = "Skyline";
    useThreads = true;
  };
 
  convergence =
  {
    type      = "residue";
    precision = 1.0e-4;
  };
	
  mainLoad =
  {
    loadCase = "case1";
    deltaLambda = 100.0;
    maxLambda = 3000.0; 
  };
};

gnu =
{
  type = "Gnuplot";

  file = "$(CASE_NAME).gnu";

  labels =[ "dispz" , "dispy" , "load" , "step" ];

  dispz =
  {
    type = "state";
    nodes = 3362;
    component = "dz";
    factors = -1.0;
  };

  dispy =
  {
    type = "state";
    nodes = 41;
    component = "dy";
    factors = 1.0;
  };

  load =
  {
    type = "loadfactor";
  };

  step =
  {
     type = "cycle";
  };
};

vtk =   
{
  type ="VTKWriter";
  
  prefix = "$(CASE_NAME)";
};
