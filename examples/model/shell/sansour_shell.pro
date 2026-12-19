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
      thickness = 9.40020623279e-2;
      theta     = 0.0;

      Aluminium =
      {
        E   = 10500.0;
        nu  = 0.3125;
        rho = 1.0;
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
    lambda    = 1.0;
    maxLambda = 40.0;
  };

  maxIter = 20;
};

gnu =
{
  type = "Gnuplot";

  file = "$(CASE_NAME).gnu";

  labels = [ "disp" , "load" , "iter" ];

  disp =
  {
    type      = "state";
    nodes     = 561;
    component = "dz";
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
