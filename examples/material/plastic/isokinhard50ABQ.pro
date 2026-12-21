input =
{
  file = "dogbone.dat";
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

      Material = "Aluminium";

      Aluminium =
      {
        type   = "IsotropicKinematicHardeningABQ";
        Emod   = 100.0;
        Pois   = 0.3;
        Syield = 10.0;
        Hard   = 50.;
      };
    };
  };
};

modules = [ "solv" , "gnu" , "vtk" ];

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
    type = "Skyline";
    useThreads = true;
  };

  loadCases = [ "case1" ];

  case1 = 
  {
    prescribedState = "pres1";
  };

  fixedStep = true;
  endTime = 50.0;

  method    = "Total";
  precision = 1.0e-4;
  maxIter   = 50;
};

view =
{
  type = "FemView";

  window.quality = 2;

  dataSets = [ "dispstress" , "state" ];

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

  labels =[ "dispy" , "fint" , "loadfactor"  , "iter" ];

  dispy =
  {
    type      = "state";
    nodes     = 37;
    component = "dx";
    factors   = 1.0;
  };

  fint =
  {
    type      = "intforce";
    nodes     = 37;
    component = "dx";
    factors   = 1.0;
  };

  loadfactor =
  {
    type = "loadfactor";
    factors = 1.0;
  };

  iter =
  {
     type = "iter";
  };
};

vtk = 
{
  type = "VTKWriter";

  prefix = "$(CASE_NAME)";
};

test =
{
  name      = "isotropic kinematic hardening Hard =50 (ABAQUS)";
  type      = "fast";
  precision = 1.0e-4;
  compare   = [ 5.000 , 0.6781 ];
  author    = "joris";
};

