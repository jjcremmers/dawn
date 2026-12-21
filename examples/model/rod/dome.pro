log =
{
  level = "Normal";
  file  = "-$(CASE_NAME).log";
  rank  = -1;

  debugPrefix = "DEBUG(%p): ";
  infoPrefix  = "INFO(%p) : ";
//  outPrefix   = "%t > ";
  warnPrefix  = "WARN(%p) : ";
  errPrefix   = "ERR(%p)  : ";
};

checkpoint =
{
  prefix      = "checkpoints/$(CASE_NAME)";
  resumeFrom  = ""; // use "latest" to continue from the newest checkpoint
  interval    = 500;
  deltat      = 0.0;
  keepLast    = 2;
  saveInitial = true;
};

control =
{
  cmdFile = "-";
  maxRuntime  = 1.0e10;
  maxSteps    = 1000;
};

input =
{
  file = "$(CASE_NAME).dat";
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
    type  = "Multi";
    models = [ "mech" , "load" ];

   load =
    {
      type      = "PointLoad";
      loadTable = "load1";
      loadCase  = "mainLoad";	
    };
    
    mech =
    {
      type     = "Rod";
      elements = "all";
   
      area     = 10000.0;
      emod     = 10000.0;
    };
  };
};

modules = [ "solv" , "gnu" , "vtk" ];

solv = 
{
  type = "RiksSolver";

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

  method    = "Total";
  precision = 1.0e-5;
  maxIter   = 20;

  mainLoad = 
  {
    lambda = 50.;
    maxLambda = 1000.; 
    fixedStep = true;
  };

  fixedStep = true;
};

gnu =
{
  type = "Gnuplot";

  file = "$(CASE_NAME).gnu";

  labels =[ "disp" , "load" ];

  disp =
  {
    type = "state";
    nodes = 19;
    component = "dz";
    factors = -1.0;
  };

  load =
  {
    type = "loadfactor";
    factors = 1.0;
  };
};

view =
{
  type = "FemView";
 
  window.quality = 2;

  dataSets = [ "state" ];

  state =
  {
    type = "Vector";
  };

  plugins = "mesh";

  mesh =
  {
    type = "MeshView";
    deformation = "state";

   material        =
       {
         specular      = "white";
         shininess     = 100.000;
       };


   plugins = [ "colors" ];

    color = [ 0.1 ,0.1 , 0.8 , 0.2 ];
    colors =
    {
      type = "MeshColorView";

      data = "state";
    };
  };
};

vtk =
{
  type = "VTKWriter";

  prefix = "$(CASE_NAME)";
};

test =
{
  name      = "Rod element - Dome test";
  type      = "fast";
  precision = 1.0e-4;
  compare   = [ 1.1329e+00 , 1.0000e+03 ];
  author    = "joris";
};
