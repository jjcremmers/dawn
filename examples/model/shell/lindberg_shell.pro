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
    type   = "Multi";
    models = [ "shell" , "load" ];

    load =
    {
      type      = "PointLoad";
      loadTable = "load1";
      loadCase  = "mainLoad";
    };

    shell =
    {
      type     = "ReissnerMindlinShell";
      elements = "all";

      material  = "Aluminium";
      thickness = 1.0;
      theta     = 0.0;

      Aluminium =
      {
        E   = 30000.0;
        nu  = 0.3;
        rho = 10.0;
      };
    };
  };
};

modules = [ "solv" , "gnu" , "vtk" ];

solv =
{
  type = "RiksModule";

  solver =
  {
    type = "Skyline";
    useThreads = true;
  };

  convergence =
  {
    type      = "state";
    precision = 1.0e-3;
  };

  mainLoad =
  {
    lambda    = 10.0;
    maxLambda = 3000.0;
  };
};

gnu =
{
  type = "Gnuplot";

  file = "$(CASE_NAME).gnu";

  labels = [ "dispz" , "load" , "iter" ];

  dispz =
  {
    type      = "state";
    nodes     = 1681;
    component = "dz";
    factors   = -1.0;
  };

  dispy =
  {
    type      = "state";
    nodes     = 41;
    component = "dy";
    factors   = 1.0;
  };

  load =
  {
    type = "loadScale";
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
