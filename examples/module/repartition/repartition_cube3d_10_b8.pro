input =
{
  file = "repartition_cube3d_10.dat";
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
      type = "Isotropic";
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
  blockCount     = 8;
  mode           = "quadrantXY";
  mapFile        = "repartition_cube3d_10_b8.map";
  stopAfterWrite = true;
};

vtk =
{
  type = "VTKWriter";
  prefix = "$(CASE_NAME)";
};
