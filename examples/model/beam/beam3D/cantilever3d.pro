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
    models = [ "beam" , "load" ];

    beam =
    {
      type     = "BeamNonLin3D";
      elements = "all";

      Emod    = 2.10e5;
      Gmod    = 8.10e4;
      Area    = 1.00e2;
      Iy      = 8.00e2;
      Ix      = 8.00e2;
      J       = 1.60e3;
      Dens    = 1.0;
    };

    load =
    {
      type      = "PointLoad";
      loadTable = "load1";
      loadCase  = "mainLoad";
    };
  };
};

modules = [ "solv" , "gnu" , "vtk" ];

solv =
{
  type = "LinearModule";

  solver =
  {
    type = "LU";
  };

  loadCases = [ "mainLoad" ];

  mainLoad =
  {
    lambda = "1.0";
  };
};

gnu =
{
  type = "GnuplotModule";

  file = "$(CASE_NAME).gnu";

  labels = [ "tipDx" , "tipDy" , "tipDz" , "tipRx" , "tipRy" , "tipRz" , "load" ];

  tipDx =
  {
    type = "state";
    nodes = 6;
    component = "dx";
  };

  tipDy =
  {
    type = "state";
    nodes = 6;
    component = "dy";
  };

  tipDz =
  {
    type = "state";
    nodes = 6;
    component = "dz";
  };

  tipRx =
  {
    type = "state";
    nodes = 6;
    component = "rx";
  };

  tipRy =
  {
    type = "state";
    nodes = 6;
    component = "ry";
  };

  tipRz =
  {
    type = "state";
    nodes = 6;
    component = "rz";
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
};
