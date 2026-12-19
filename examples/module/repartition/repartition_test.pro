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
    type     = "SmallStrainCont";
    elements = "all";

    Material = "Mat";

    Mat =
    {
      type = "PlaneStress";
      Emod = 1.0e6;
      Pois = 0.25;
    };
  };
};

modules = [ "solv", "repart" , "vtk" ];

solv =
{
  type = "LinearSolver";

  solver =
  {
    type = "CG";
    //precon.type = "ILUd";
  };

  loadCases = [ "mainLoad" ];

  mainLoad =
  {
    prescribedState = "load1";
  };
};

repart =
{
  type = "Repartition";

  firstCycle     = 1;
  interval       = 1;
  blockCount     = 4;
  mode           = "quadrantXY";
  mapFile        = "$(CASE_NAME).map";
  stopAfterWrite = true;
};

vtk = 
{
  type = "VTKWriter";
  prefix = "$(CASE_NAME)";
};
