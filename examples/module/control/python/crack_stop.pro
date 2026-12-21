input =
{
  file = "../../../model/phasefield/smallstrain/dogbone2D.dat";
};

quiet = true;

debug =
{
  noiseLevel = 0;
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
      type = "PlaneStrain";
      Emod = 2.1e5;
      Pois = 0.3;

      l0 = 0.015;
      Toughness = 2.7;
    };
  };
};

modules = [ "solv", "control" ];

solv =
{
  type = "StaggeredSolver";

  method = [ "phaseField", "mech" ];

  phaseField =
  {
    mode = "linear";
    dofTypes = "phase";
  };

  mech =
  {
    mode = "linear";
    dofTypes = ["dx", "dy"];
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

  loadCases = ["mainLoad"];

  mainLoad =
  {
    prescribedState = "pres1";
    lambda = "t";
  };

  maxStep = 50;
};

control =
{
  type = "ControlModule";
  mode = "manual";

  output =
  {
    info = ["state"];
    globdat = ["cracklength"];
    mode = "inline";
    maxInlineValues = 0;
  };

  triggers =
  {
    mode = "steps";
    interval = 1.0;
  };
};
