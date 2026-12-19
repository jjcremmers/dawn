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

    shell =
    {
      type     = "ReissnerMindlinShell";
      elements = "Plate";

      material  = "Mat";
      thickness = 0.05;
      theta     = 0.0;

      Mat =
      {
        E   = 1.0e5;
        nu  = 0.3;
        rho = 1.0;
      };
    };

    load =
    {
      type      = "PointLoad";
      loadTable = "load1";
      loadCase  = "mainLoad";
    };
  };
};

modules = [ "solv" , "vtk" , "gnu" ];

solv =
{
  type = "LinearModule";

  solver =
  {
    type = "LU";
  };

  loadCases = ["mainLoad"];

  mainLoad =
  {
    lambda = "1.0";
  };
};

vtk =
{
  type = "VTKWriter";
  prefix = "$(CASE_NAME)";
};

gnu =
{
  type = "GnuplotModule";

  file = "$(CASE_NAME).gnu";

  labels = [ "tipDx" , "tipDy" , "tipDz" , "load" ];

  tipDx =
  {
    type = "state";
    nodes = 19;
    component = "dx";
  };

  tipDy =
  {
    type = "state";
    nodes = 19;
    component = "dy";
  };

  tipDz =
  {
    type = "state";
    nodes = 19;
    component = "dz";
  };

  load =
  {
    type = "loadScale";
  };
};
