//----------------------------------------------------------
//  ControlModule checkpoint/resume example
//  File-driven control on a transient thermal problem
//
//  Fresh run:
//    checkpoint.resumeFrom = "";
//
//  Resume run:
//    checkpoint.resumeFrom = "latest";
//
//  Run from this directory so the relative paths resolve.
//----------------------------------------------------------

input =
{
  file = "../../../../model/continuum/temp/thermal_patchtest.dat";
};

checkpoint =
{
  prefix      = "checkpoints/Control_checkpoint";
  resumeFrom  = "";
  interval    = 1;
  deltat      = 0.0;
  keepLast    = 5;
  saveInitial = true;
};

model =
{
  type  = "Matrix";

  matrix.type = "Sparse";
  matrix.findSuperNodes = true;
  matrix.symmetric      = true;

  model =
  {
    type     = "ThermoCont";
    elements = "all";

    Material = "Mat";

    Mat =
    {
      type = "ThermoStandard";
      specificHeatCapacity = 0.7;
      thermalConductivity  = 0.020;
      density              = 0.5;
    };
  };
};

modules = [ "solv", "control" ];

solv =
{
  type = "NonlinearModule";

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

  lambda = "1.0";

  fixedStep = true;
  deltat    = 0.1;
  endTime   = 0.2;
};

control =
{
  type = "ControlModule";

  controller =
  {
    mode = "file";
    file = "actions_checkpoint.ndjson";
  };

  output =
  {
    info = ["state"];
    maxInlineValues = 0;
  };

  triggers =
  {
    mode = "steps";
    interval = 1.0;
  };
};
