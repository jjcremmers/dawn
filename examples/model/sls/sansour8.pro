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
      type     = "SLS";
      elements = "all";

      condensation = true;
    
      thickShape = 
      {
        ipCount = 2;
      };
    
      Material = "Aluminium";

      Aluminium =
      {
        type = "Isotropic";
        Emod = 10500.0;
        Pois = 0.3125;
      };
    };
  };
};

modules = [ "solv" , "gnuplot" , "vtk" ];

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
    type = "Skyline";
    precon.type = "ILU";
  };

  convergence =
  {
    precision = 1.0e-5;
  };

  mainLoad = 
  {
    loadCase    = "case1";
    lambda      = 0.1;
    maxLambda   = 40.0;
  };

  method    = "Total";
  precision = 1.0e-5;
  maxIter   = 20;

};

view =
{
  type = "FemView";

  window.quality = 2;

  dataSets = [  "dispstress" , "state" ];

  state =
  {
    type = "Vector";
  };

  dispstress = 
  {
    type = "Table";
  };

  plugins = "mesh";

   mesh = 
  {
    type = "MeshView";

    deformation = "state";
	
    plugins = [ "colors" ];


    colors =
    {
      type = "MeshColorView";

      data = "dispstress[S11]";
    };
  };
};

gnuplot =
{
  type = "Gnuplot";
  
  file = "$(CASE_NAME).gnu";

  labels =[ "disp" , "load" ];

  load =
  {
    type = "loadfactor";
  };

  disp =
  {
    type = "state";
    nodes = 1122;
    component = "dz";
    factors = 1.0;
  };
};

vtk    =
{
  type = "VTKWriter";

  prefix = "$(CASE_NAME)";
};
