input =
{
  file = "dogbone3D.dat";
};

debug =
{
  noiseLevel = 2;
};

model =
{
  type  = "Matrix";
  matrix.type = "Sparse";
  matrix.findSuperNodes = true;
  matrix.symmetric      = true;

  model =
  {
    type     = "PhaseFieldSmallStrain";
    elements = "all";

    Material = "Mat";

    Mat =
    {
      type = "Isotropic";
      Emod = 2.1e5;
      Pois = 0.3;

      l0 = 0.015;
      Toughness= 2.7;
    };
  };
};

modules = [ "solv" , "view" , "vtk", "gnu" ];

solv = 
{
  type = "StaggeredSolver";
  
  method = [ "phaseField" , "mech" ];

  phaseField =
  {
    mode = "linear";
    dofTypes = "phase";
  };

  mech =
  {
    mode = "linear";
    dofTypes = ["dx","dy","dz"];
  };

  constrainer =
  {
    type = "Point";
    mode = "Filter";
  };

  matrix.type = "Sparse";

  solver =
  {
    type = "LU";
  };

  loadCases = ["mainLoad" ];

  mainLoad =
  {
    prescribedState = "pres1";
    lambda = "t";
  };

  maxStep = 1200;
};

info =
{
  type = "LoadStepInfo";

  interval = 2.0;
};

vtk =
{
  type = "VTKWriter";
  
  prefix = "$(CASE_NAME)";

  format = "ascii";
};

gnu =
{
  type = "GnuplotModule";

  file = "$(CASE_NAME).gnu";

  labels =[ "cycle", "disp" , "force" ];

  force =
  {
    type = "intforce";
    nodeGroup = "load_nodes1";
    component = "dx";
    factors = 1.0;
  };

  disp =
  {
    type      = "state";
    node      = 17;
    component = "dx";
    factors   = 1.0;
  };

  cycle =
  {
     type = "cycle";
  };  
  
  interval = 1;

};
