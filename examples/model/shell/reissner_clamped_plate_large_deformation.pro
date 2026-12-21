input =
{
  file = "reissner_clamped_plate_tipload.dat";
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
    models = [ "shell" ];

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
  };
};

modules = [ "solv" , "vtk" , "gnu" ];

solv =
{
  type = "NonlinearModule";

  solver =
  {
    type = "LU";
  };

  loadCases = [ "mainLoad" ];

  mainLoad =
  {
    prescribedState = "disp1";
    lambda          = "t/5";
  };

  fixedStep = true;
  deltat    = 1.0;
  endTime   = 5.0;
  maxIter   = 30;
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

  labels = [ "time" , "tipDx" , "tipDy" , "tipDz" , "reactionZ" ];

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

  reactionZ =
  {
    type = "intforce";
    nodeGroup = "tip";
    component = "dz";
  };
};
