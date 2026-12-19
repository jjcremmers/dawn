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
    type  = "Multi";
    models = [ "mech" , "load" ];

    load =
    {
      type     = "Debug";
      noiseLevel = 0;
      
      model    =
      {
        type      = "PointLoad";
        loadTable = "load1";
        loadCase  = "mainLoad";	
      };
    };
    
    mech =
    {
      type     = "SLS";
      elements = "all";

      condensation = true;

      Material = "Aluminium";

      condensation = false;

      loadCase = "case1";
      Aluminium =
      {
        type = "IsoFull";
        Emod = 6.8253e7;
        Pois   = 0.3;

        xxfailure = "TsaiWu";
    
        F1t = 1.0e5;
        F1c = 2.0e5;

        F2t = 1.0e5;
        F2c = 2.0e5;
        
        Fs  = 2.0e5;
        
      };
    };
  };
};

modules = [ "solv" , "gnu" , "h5" , "vtk"];

solv = 
{
  type = "RiksModule";

  constrainer =
  {
    type = "Point";
    mode = "Filter";
  };

  matrix.type = "Sparse";

  solver =
  {
    type = "Skyline";
    useThreads = true;
  };

  mainLoad = 
  {
    lambda = 2.0;
    maxLambda = 202.0;
  };

  convergence =
  {
    type      = "residue";
    precision = 1.0e-4;
  };
};

view =
{
  type = "FemView";

  window.quality = 2;

  dataSets = [ "dispstress" , "state" ];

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

gnu =
{
  type = "Gnuplot";

  file = "$(CASE_NAME).gnu";

  labels =[ "dispx" , "dispy" , "load" , "S11" , "energy" ];

  dispx =
  {
    type      = "state";
    nodes     = 1;
    component = "dx";
    factors   = 1.0;
  };

  dispy =
  {
    type      = "state";
    nodes     = 17;
    component = "dy";
    factors   = -1.0;
  };

  load =
  {
    type = "loadfactor";
  };
  
  S11 =
  {
    type = "S11";
    nodes = 18;
  };

  iter =
  {
     type = "iter";
  };
};

vtk    =
{
  type = "VTKWriter";

  prefix = "$(CASE_NAME)";

  linearElements = true;

  format = "ascii";
};

h5 =
{
  type = "HDF5Writer";
  
  prefix = "$(CASE_NAME)";

  constantMesh = true;
  store = "stateOnly";
};

test =
{
  name      = "Pinched Hemisphere 8 node model";
  type      = "fast";
  precision = 1e-4;
  compare   = [ 3.255, 5.7404, 202.0 ];
  author    = "joris";
};


