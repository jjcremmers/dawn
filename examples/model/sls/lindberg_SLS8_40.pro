input =
{
  file = "lindberg_SLS8_40.dat";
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

modules = [ "solv" , "test" , "gnu" , "vtk" ];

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

view =
{
  type = "FemView";

  window.quality = 2;

  dataSets = [  "dispstress" , "state" ];

  state =
  {
    type = "Vector";
  };

  dispstress = 
  {
    type = "Table";
  };

  plugins = "mesh";

   mesh = 
  {
    type = "MeshView";

    deformation = "state";
	
    plugins = [ "colors" ];


    colors =
    {
      type = "MeshColorView";

      data = "dispstress[S11]";
    };
  };
};

gnu =
{
  type = "Gnuplot";

  file = "$(CASE_NAME).gnu";

  labels =[ "dispz" , "dispy" , "load" , "iter" ];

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

  iter =
  {
     type = "iter";
  };
};

vtk =   
{
  type ="VTKWriter";
  
  prefix = "$(CASE_NAME)";
};
