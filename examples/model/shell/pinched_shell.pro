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
      thickness = 0.04;
      theta     = 0.0;

      Aluminium =
      {
        E   = 6.8253e7;
        nu  = 0.3;
        rho = 1.0;
      };
    };
  };
};

modules = [ "solv" , "gnu" , "h5" , "vtk" ];

solv =
{
  type = "RiksModule";

  solver =
  {
    type = "Skyline";
    useThreads = true;
  };

  mainLoad =
  {
    lambda    = 2.0;
    maxLambda = 202.0;
  };

  convergence =
  {
    type      = "residue";
    precision = 1.0e-4;
  };
};

gnu =
{
  type = "Gnuplot";

  file = "$(CASE_NAME).gnu";

  labels = [ "dispx" , "dispy" , "load" ];

  dispx =
  {
    type      = "state";
    nodes     = 1;
    component = "dx";
    factors   = 1.0;
  };

  dispy =
  {
    type      = "state";
    nodes     = 17;
    component = "dy";
    factors   = -1.0;
  };

  load =
  {
    type = "loadScale";
  };
};

vtk =
{
  type = "VTKWriter";

  prefix = "$(CASE_NAME)";
  format = "ascii";
};

h5 =
{
  type = "HDF5Writer";

  prefix = "$(CASE_NAME)";

  constantMesh = true;
  store = "stateOnly";
};
